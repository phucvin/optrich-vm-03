#include "segmem/memory_store.hpp"

#include <algorithm>
#include <csignal>
#include <cstdlib>
#include <cstring>
#include <mutex>
#include <string>
#include <sys/mman.h>
#include <unistd.h>

namespace segmem {

namespace {

// Thread-local SIGSEGV guard state for MemoryMode::MmapTlsf.
struct MmapGuardState {
    sigjmp_buf*    buf       = nullptr;
    const uint8_t* base      = nullptr;
    size_t         size      = 0;
    uintptr_t      faultAddr = 0;
};

thread_local MmapGuardState tlsMmapGuard{};
struct sigaction gPrevSigsegvAction{};
std::once_flag   gSigsegvInitOnce;

void segmemSigsegvHandler(int sig, siginfo_t* info, void* uctx) {
    if (tlsMmapGuard.buf != nullptr && info != nullptr) {
        uintptr_t addr = reinterpret_cast<uintptr_t>(info->si_addr);
        uintptr_t lo   = reinterpret_cast<uintptr_t>(tlsMmapGuard.base);
        uintptr_t hi   = lo + tlsMmapGuard.size;
        if (addr >= lo && addr < hi) {
            tlsMmapGuard.faultAddr = addr - lo;
            siglongjmp(*tlsMmapGuard.buf, 1);
        }
    }
    // Not inside our mmap arena: chain to previous handler or default crash.
    if ((gPrevSigsegvAction.sa_flags & SA_SIGINFO) && gPrevSigsegvAction.sa_sigaction) {
        gPrevSigsegvAction.sa_sigaction(sig, info, uctx);
    } else if (gPrevSigsegvAction.sa_handler != SIG_DFL && gPrevSigsegvAction.sa_handler != SIG_IGN) {
        gPrevSigsegvAction.sa_handler(sig);
    } else {
        std::signal(sig, SIG_DFL);
        std::raise(sig);
    }
}

void ensureSigsegvHandlerInstalled() {
    std::call_once(gSigsegvInitOnce, []() {
        struct sigaction sa{};
        sa.sa_sigaction = segmemSigsegvHandler;
        sigemptyset(&sa.sa_mask);
        sa.sa_flags = SA_SIGINFO | SA_NODEFER;
        sigaction(SIGSEGV, &sa, &gPrevSigsegvAction);
    });
}

inline uint32_t alignUpU32(uint32_t v, uint32_t align) noexcept {
    return (v + (align - 1u)) & ~(align - 1u);
}

inline uint32_t pagesForBytes(uint32_t size) noexcept {
    if (size == 0) return 1u;
    return (size + MemoryStore::kVAddrPageSize - 1u) >> MemoryStore::kVAddrPageShift;
}

} // namespace

MemoryStore::MmapGuardScope::MmapGuardScope(const uint8_t* base, size_t size) {
    ensureSigsegvHandlerInstalled();
    prevBuf  = tlsMmapGuard.buf;
    prevBase = tlsMmapGuard.base;
    prevSize = tlsMmapGuard.size;
    tlsMmapGuard.buf  = &env;
    tlsMmapGuard.base = base;
    tlsMmapGuard.size = size;
}

MemoryStore::MmapGuardScope::~MmapGuardScope() {
    tlsMmapGuard.buf  = prevBuf;
    tlsMmapGuard.base = prevBase;
    tlsMmapGuard.size = prevSize;
}

void MemoryStore::throwMmapFault() {
    const uintptr_t off = tlsMmapGuard.faultAddr;
    if (off < kMmapStaticStart) {
        throw TrapError("memory trap: null/funcref dereference in mmap guard page (addr=" +
                        std::to_string(off) + ")");
    }
    if (off < kMmapHeapStart) {
        throw TrapError("memory trap: write to read-only static data or unmapped mmap page (addr=" +
                        std::to_string(off) + ")");
    }
    throw TrapError("memory trap: out-of-bounds mmap guard-page fault (addr=" +
                    std::to_string(off) + ")");
}

// ---- Lifecycle ----

MemoryStore::MemoryStore(MemoryMode mode, uint32_t maxBlockSize)
    : mode_(mode),
      maxBlockSize_(mode == MemoryMode::Packed32
                        ? std::min(maxBlockSize, kPackedMaxBlockSize)
                        : maxBlockSize) {
    // Index 0 is the reserved null sentinel.
    blocks_.push_back(Block{nullptr, 0});
    blockFlags_.push_back(0);
    if (mode_ == MemoryMode::SoftVAddr) {
        blockBases_.push_back(0);
        blockPages_.push_back(0);
        pageDir_.resize(1024);
    } else if (mode_ == MemoryMode::MmapTlsf) {
        initMmapArena();
    }
}

MemoryStore::~MemoryStore() {
    for (size_t i = 0; i < blocks_.size(); ++i) {
        if ((blockFlags_[i] & (kFlagFrame | kFlagExternal)) == 0) {
            std::free(blocks_[i].data);
        }
        blocks_[i].data = nullptr;
        blocks_[i].size = 0;
    }
    for (uint8_t* p : smallPool_) {
        std::free(p);
    }
    smallPool_.clear();
    destroyMmapArena();
}

MemoryStore::MemoryStore(MemoryStore&& other) noexcept
    : mode_(other.mode_),
      blocks_(std::move(other.blocks_)),
      blockFlags_(std::move(other.blockFlags_)),
      blockBases_(std::move(other.blockBases_)),
      blockPages_(std::move(other.blockPages_)),
      freeList_(std::move(other.freeList_)),
      smallPool_(std::move(other.smallPool_)),
      frameArena_(std::move(other.frameArena_)),
      frameArenaTop_(other.frameArenaTop_),
      frameStack_(std::move(other.frameStack_)),
      pageDir_(std::move(other.pageDir_)),
      tlb_(other.tlb_),
      nextVPage_(other.nextVPage_),
      freeSinglePages_(std::move(other.freeSinglePages_)),
      freePageRuns_(std::move(other.freePageRuns_)),
      mmapBase_(other.mmapBase_),
      mmapStaticTop_(other.mmapStaticTop_),
      mmapHeapCommitted_(other.mmapHeapCommitted_),
      tlsfFlBitmap_(other.tlsfFlBitmap_),
      tlsfSlBitmap_(other.tlsfSlBitmap_),
      tlsfBlocks_(other.tlsfBlocks_),
      tlsfTailNode_(other.tlsfTailNode_),
      tlsfNodes_(std::move(other.tlsfNodes_)),
      mmapLiveMap_(std::move(other.mmapLiveMap_)),
      mmapStaticMap_(std::move(other.mmapStaticMap_)),
      maxBlockSize_(other.maxBlockSize_),
      liveBlocks_(other.liveBlocks_),
      liveBytes_(other.liveBytes_),
      totalAllocs_(other.totalAllocs_),
      totalFrees_(other.totalFrees_),
      totalBytesAllocated_(other.totalBytesAllocated_),
      peakLiveBlocks_(other.peakLiveBlocks_),
      peakLiveBytes_(other.peakLiveBytes_) {
    other.blocks_.clear();
    other.blocks_.push_back(Block{nullptr, 0});
    other.blockFlags_.clear();
    other.blockFlags_.push_back(0);
    other.blockBases_.clear();
    other.blockPages_.clear();
    other.freeList_.clear();
    other.smallPool_.clear();
    other.frameArenaTop_     = 0;
    other.frameStack_.clear();
    other.tlb_.fill(SoftTlbEntry{});
    other.nextVPage_         = kVAddrMinPage;
    other.mmapBase_          = nullptr;
    other.mmapStaticTop_     = kMmapStaticStart;
    other.mmapHeapCommitted_ = kMmapHeapStart;
    other.tlsfFlBitmap_      = 0;
    other.tlsfSlBitmap_.fill(0);
    for (auto& row : other.tlsfBlocks_) row.fill(nullptr);
    other.tlsfTailNode_      = nullptr;
    other.liveBlocks_          = 0;
    other.liveBytes_           = 0;
    other.totalAllocs_         = 0;
    other.totalFrees_          = 0;
    other.totalBytesAllocated_ = 0;
    other.peakLiveBlocks_      = 0;
    other.peakLiveBytes_       = 0;
}

MemoryStore& MemoryStore::operator=(MemoryStore&& other) noexcept {
    if (this != &other) {
        for (size_t i = 0; i < blocks_.size(); ++i) {
            if ((blockFlags_[i] & (kFlagFrame | kFlagExternal)) == 0) {
                std::free(blocks_[i].data);
            }
        }
        for (uint8_t* p : smallPool_) {
            std::free(p);
        }
        destroyMmapArena();

        mode_                = other.mode_;
        blocks_              = std::move(other.blocks_);
        blockFlags_          = std::move(other.blockFlags_);
        blockBases_          = std::move(other.blockBases_);
        blockPages_          = std::move(other.blockPages_);
        freeList_            = std::move(other.freeList_);
        smallPool_           = std::move(other.smallPool_);
        frameArena_          = std::move(other.frameArena_);
        frameArenaTop_       = other.frameArenaTop_;
        frameStack_          = std::move(other.frameStack_);
        pageDir_             = std::move(other.pageDir_);
        tlb_                 = other.tlb_;
        nextVPage_           = other.nextVPage_;
        freeSinglePages_     = std::move(other.freeSinglePages_);
        freePageRuns_        = std::move(other.freePageRuns_);
        mmapBase_            = other.mmapBase_;
        mmapStaticTop_       = other.mmapStaticTop_;
        mmapHeapCommitted_   = other.mmapHeapCommitted_;
        tlsfFlBitmap_        = other.tlsfFlBitmap_;
        tlsfSlBitmap_        = other.tlsfSlBitmap_;
        tlsfBlocks_          = other.tlsfBlocks_;
        tlsfTailNode_        = other.tlsfTailNode_;
        tlsfNodes_           = std::move(other.tlsfNodes_);
        mmapLiveMap_         = std::move(other.mmapLiveMap_);
        mmapStaticMap_       = std::move(other.mmapStaticMap_);
        maxBlockSize_        = other.maxBlockSize_;
        liveBlocks_          = other.liveBlocks_;
        liveBytes_           = other.liveBytes_;
        totalAllocs_         = other.totalAllocs_;
        totalFrees_          = other.totalFrees_;
        totalBytesAllocated_ = other.totalBytesAllocated_;
        peakLiveBlocks_      = other.peakLiveBlocks_;
        peakLiveBytes_       = other.peakLiveBytes_;

        other.blocks_.clear();
        other.blocks_.push_back(Block{nullptr, 0});
        other.blockFlags_.clear();
        other.blockFlags_.push_back(0);
        other.blockBases_.clear();
        other.blockPages_.clear();
        other.freeList_.clear();
        other.smallPool_.clear();
        other.frameArenaTop_     = 0;
        other.frameStack_.clear();
        other.tlb_.fill(SoftTlbEntry{});
        other.nextVPage_         = kVAddrMinPage;
        other.mmapBase_          = nullptr;
        other.mmapStaticTop_     = kMmapStaticStart;
        other.mmapHeapCommitted_ = kMmapHeapStart;
        other.tlsfFlBitmap_      = 0;
        other.tlsfSlBitmap_.fill(0);
        for (auto& row : other.tlsfBlocks_) row.fill(nullptr);
        other.tlsfTailNode_      = nullptr;
        other.liveBlocks_          = 0;
        other.liveBytes_           = 0;
        other.totalAllocs_         = 0;
        other.totalFrees_          = 0;
        other.totalBytesAllocated_ = 0;
        other.peakLiveBlocks_      = 0;
        other.peakLiveBytes_       = 0;
    }
    return *this;
}

// ---- Trap helpers ----

void MemoryStore::trapReadAccess(uint32_t id, uint32_t off, uint32_t len) const {
    if (id == kNullHandle || id >= blocks_.size()) {
        trapInvalidHandle(id);
    }
    const Block& blk = blocks_[id];
    if (blk.data == nullptr) {
        trapFreedHandle(id);
    }
    trapOutOfBounds(id, off, len, blk.size);
}

void MemoryStore::trapWriteAccess(uint32_t id, uint32_t off, uint32_t len) const {
    if (id == kNullHandle || id >= blocks_.size()) {
        trapInvalidHandle(id);
    }
    const Block& blk = blocks_[id];
    if (blk.data == nullptr) {
        trapFreedHandle(id);
    }
    if (blockFlags_[id] & kFlagReadOnly) {
        trapReadOnlyHandle(id);
    }
    trapOutOfBounds(id, off, len, blk.size);
}

void MemoryStore::trapInvalidHandle(uint32_t id) {
    if (id == kNullHandle) {
        throw TrapError("memory trap: null handle dereference");
    }
    throw TrapError("memory trap: invalid handle id " + std::to_string(id));
}

void MemoryStore::trapFreedHandle(uint32_t id) {
    throw TrapError("memory trap: use-after-free on handle " + std::to_string(id));
}

void MemoryStore::trapOutOfBounds(uint32_t id, uint32_t off, uint32_t len, uint32_t size) {
    throw TrapError("memory trap: out-of-bounds access on handle " + std::to_string(id) +
                    " (off=" + std::to_string(off) + ", len=" + std::to_string(len) +
                    ", size=" + std::to_string(size) + ")");
}

void MemoryStore::trapReadOnlyHandle(uint32_t id) {
    throw TrapError("memory trap: write to read-only handle " + std::to_string(id));
}

// ---- SoftVAddr 2-level page table + TLB ----

uint32_t MemoryStore::pageLookup(uint32_t vpage) const noexcept {
    const uint32_t dirIdx = vpage >> 10u;
    if (dirIdx >= pageDir_.size() || !pageDir_[dirIdx]) return 0;
    return pageDir_[dirIdx][vpage & 0x3FFu];
}

void MemoryStore::pageMapRange(uint32_t startPage, uint32_t pageCount, uint32_t entry) {
    for (uint32_t i = 0; i < pageCount; ++i) {
        const uint32_t vp     = startPage + i;
        const uint32_t dirIdx = vp >> 10u;
        if (!pageDir_[dirIdx]) {
            pageDir_[dirIdx] = std::make_unique<uint32_t[]>(1024);
            std::memset(pageDir_[dirIdx].get(), 0, 1024 * sizeof(uint32_t));
        }
        pageDir_[dirIdx][vp & 0x3FFu] = entry;
    }
}

void MemoryStore::tlbInvalidateRange(uint32_t startPage, uint32_t pageCount) noexcept {
    if (pageCount >= kTlbSize) {
        tlb_.fill(SoftTlbEntry{});
        return;
    }
    for (uint32_t i = 0; i < pageCount; ++i) {
        const uint32_t vp = startPage + i;
        SoftTlbEntry& e = tlb_[vp & kTlbMask];
        if (e.vpage == vp) {
            e.vpage = 0;
            e.size  = 0;
            e.data  = nullptr;
        }
    }
}

uint32_t MemoryStore::allocVPages(uint32_t pageCount) {
    if (pageCount == 1u && !freeSinglePages_.empty()) {
        uint32_t p = freeSinglePages_.back();
        freeSinglePages_.pop_back();
        return p;
    }
    if (pageCount > 1u && !freePageRuns_.empty()) {
        for (size_t i = 0; i < freePageRuns_.size(); ++i) {
            if (freePageRuns_[i].second >= pageCount) {
                uint32_t start = freePageRuns_[i].first;
                if (freePageRuns_[i].second == pageCount) {
                    freePageRuns_[i] = freePageRuns_.back();
                    freePageRuns_.pop_back();
                } else {
                    freePageRuns_[i].first  += pageCount;
                    freePageRuns_[i].second -= pageCount;
                }
                return start;
            }
        }
    }
    if (pageCount > kVAddrMaxPages - nextVPage_) {
        throw TrapError("memory trap: 32-bit virtual address space exhausted");
    }
    uint32_t start = nextVPage_;
    nextVPage_ += pageCount;
    return start;
}

void MemoryStore::freeVPages(uint32_t startPage, uint32_t pageCount) {
    if (startPage + pageCount == nextVPage_) {
        nextVPage_ = startPage;
        return;
    }
    if (pageCount == 1u) {
        freeSinglePages_.push_back(startPage);
    } else {
        freePageRuns_.emplace_back(startPage, pageCount);
    }
}

uint32_t MemoryStore::resolveBlockIdExact(PtrVal p, const char* opName) const {
    if (mode_ == MemoryMode::Packed32) {
        if ((p & kPackedOffsetMask) != 0) {
            throw TrapError(std::string(opName) + ": non-zero pointer offset");
        }
        return p >> kPackedOffsetBits;
    }
    // SoftVAddr
    if (p == kNullPtr) {
        trapInvalidHandle(0);
    }
    const uint32_t vp    = p >> kVAddrPageShift;
    const uint32_t entry = pageLookup(vp);
    if (entry == 0) {
        trapInvalidHandle(p);
    }
    if (entry & kFreedPageBit) {
        const uint32_t oldId = entry & ~kFreedPageBit;
        if (std::strcmp(opName, "ptr.free") == 0 || std::strcmp(opName, "ptr.frame_free") == 0) {
            throw TrapError("memory trap: double-free on handle " + std::to_string(oldId));
        }
        trapFreedHandle(oldId);
    }
    if (p != blockBases_[entry]) {
        throw TrapError(std::string(opName) + ": non-zero pointer offset");
    }
    return entry;
}

uint8_t* MemoryStore::softVAddrMiss(PtrVal p, uint32_t off, uint32_t len, bool isWrite) const {
    const uint32_t addr  = p + off;
    const uint32_t vpage = addr >> kVAddrPageShift;
    const uint32_t entry = pageLookup(vpage);
    if (entry == 0) {
        // Check if base p is a valid block (so out-of-page OOB reports OOB on that block).
        if (off != 0) {
            const uint32_t pEntry = pageLookup(p >> kVAddrPageShift);
            if (pEntry != 0 && (pEntry & kFreedPageBit) == 0 && pEntry < blocks_.size() && blocks_[pEntry].data != nullptr) {
                if (isWrite && (blockFlags_[pEntry] & kFlagReadOnly)) {
                    trapReadOnlyHandle(pEntry);
                }
                trapOutOfBounds(pEntry, static_cast<uint32_t>(p - blockBases_[pEntry]) + off, len, blocks_[pEntry].size);
            }
        }
        trapInvalidHandle(addr == 0 ? 0u : addr);
    }
    if (entry & kFreedPageBit) {
        trapFreedHandle(entry & ~kFreedPageBit);
    }
    if (entry >= blocks_.size() || blocks_[entry].data == nullptr) {
        trapFreedHandle(entry);
    }

    const Block&   blk   = blocks_[entry];
    const uint32_t base  = blockBases_[entry];
    const uint8_t  flags = blockFlags_[entry];
    const uint32_t blkOff = addr - base;

    if (isWrite && (flags & kFlagReadOnly) != 0) {
        trapReadOnlyHandle(entry);
    }
    if (static_cast<uint64_t>(blkOff) + len > blk.size) {
        trapOutOfBounds(entry, blkOff, len, blk.size);
    }

    // Refill direct-mapped L1 TLB
    SoftTlbEntry& slot = tlb_[vpage & kTlbMask];
    slot.vpage = vpage;
    slot.base  = base;
    slot.size  = blk.size;
    slot.flags = flags;
    slot.data  = blk.data;
    return blk.data + blkOff;
}

// ---- MmapTlsf Arena & Out-of-Band TLSF Allocator ----

void MemoryStore::initMmapArena() {
    void* mem = ::mmap(nullptr, kMmapReserveBytes, PROT_NONE,
                       MAP_PRIVATE | MAP_ANONYMOUS | MAP_NORESERVE, -1, 0);
    if (mem == MAP_FAILED) {
        throw TrapError("memory trap: failed to reserve 8 GiB mmap arena");
    }
    mmapBase_          = static_cast<uint8_t*>(mem);
    mmapStaticTop_     = kMmapStaticStart;
    mmapHeapCommitted_ = kMmapHeapStart;
    tlsfFlBitmap_      = 0;
    tlsfSlBitmap_.fill(0);
    for (auto& row : tlsfBlocks_) row.fill(nullptr);
    tlsfTailNode_      = nullptr;
}

void MemoryStore::destroyMmapArena() noexcept {
    if (mmapBase_ != nullptr) {
        ::munmap(mmapBase_, kMmapReserveBytes);
        mmapBase_ = nullptr;
    }
    tlsfNodes_.clear();
    mmapLiveMap_.clear();
    mmapStaticMap_.clear();
    tlsfTailNode_ = nullptr;
    tlsfFlBitmap_ = 0;
    tlsfSlBitmap_.fill(0);
    for (auto& row : tlsfBlocks_) row.fill(nullptr);
}

void MemoryStore::mmapCommitUpTo(uint32_t endOffset) {
    if (endOffset <= mmapHeapCommitted_) return;
    if (endOffset > kMmapHeapEnd) {
        throw TrapError("memory trap: mmap arena exhausted");
    }
    // Commit in 1 MiB chunks to amortize mprotect syscalls.
    constexpr uint32_t kCommitChunk = 1024u * 1024u;
    uint32_t target = alignUpU32(endOffset, kCommitChunk);
    if (target > kMmapHeapEnd || target < endOffset) {
        target = kMmapHeapEnd;
    }
    const size_t delta = static_cast<size_t>(target - mmapHeapCommitted_);
    if (::mprotect(mmapBase_ + mmapHeapCommitted_, delta, PROT_READ | PROT_WRITE) != 0) {
        throw TrapError("memory trap: mprotect failed committing mmap heap");
    }
    const uint32_t newStart = mmapHeapCommitted_;
    mmapHeapCommitted_ = target;

    if (tlsfTailNode_ && tlsfTailNode_->isFree) {
        tlsfRemoveFree(tlsfTailNode_);
        tlsfTailNode_->size += static_cast<uint32_t>(delta);
        tlsfInsertFree(tlsfTailNode_);
    } else {
        auto node = std::make_unique<TlsfNode>();
        TlsfNode* n = node.get();
        n->offset   = newStart;
        n->size     = static_cast<uint32_t>(delta);
        n->isFree   = true;
        n->prevPhys = tlsfTailNode_;
        if (tlsfTailNode_) tlsfTailNode_->nextPhys = n;
        tlsfTailNode_ = n;
        tlsfNodes_.push_back(std::move(node));
        tlsfInsertFree(n);
    }
}

void MemoryStore::tlsfMapping(uint32_t size, uint32_t& fl, uint32_t& sl) noexcept {
    if (size < 16u) size = 16u;
    fl = 31u - static_cast<uint32_t>(__builtin_clz(size));
    sl = (size >> (fl - 4u)) ^ 16u;
}

void MemoryStore::tlsfInsertFree(TlsfNode* node) noexcept {
    uint32_t fl = 0, sl = 0;
    tlsfMapping(node->size, fl, sl);
    TlsfNode* head = tlsfBlocks_[fl][sl];
    node->prevFree = nullptr;
    node->nextFree = head;
    if (head) head->prevFree = node;
    tlsfBlocks_[fl][sl] = node;
    tlsfFlBitmap_ |= (1u << fl);
    tlsfSlBitmap_[fl] |= static_cast<uint16_t>(1u << sl);
}

void MemoryStore::tlsfRemoveFree(TlsfNode* node) noexcept {
    uint32_t fl = 0, sl = 0;
    tlsfMapping(node->size, fl, sl);
    if (node->prevFree) node->prevFree->nextFree = node->nextFree;
    else                tlsfBlocks_[fl][sl] = node->nextFree;
    if (node->nextFree) node->nextFree->prevFree = node->prevFree;
    node->prevFree = nullptr;
    node->nextFree = nullptr;
    if (tlsfBlocks_[fl][sl] == nullptr) {
        tlsfSlBitmap_[fl] &= static_cast<uint16_t>(~(1u << sl));
        if (tlsfSlBitmap_[fl] == 0) {
            tlsfFlBitmap_ &= ~(1u << fl);
        }
    }
}

TlsfNode* MemoryStore::tlsfFindSuitable(uint32_t size) noexcept {
    if (size < 16u) size = 16u;
    uint32_t fl = 0, sl = 0;
    // Round up to guarantee every block in the selected bin is >= size.
    uint32_t flTmp = 31u - static_cast<uint32_t>(__builtin_clz(size));
    uint32_t round = (1u << (flTmp - 4u)) - 1u;
    uint32_t searchSize = size + round;
    if (searchSize < size) return nullptr;
    tlsfMapping(searchSize, fl, sl);

    uint32_t slMap = static_cast<uint32_t>(tlsfSlBitmap_[fl]) & (~0u << sl);
    if (slMap != 0) {
        sl = static_cast<uint32_t>(__builtin_ctz(slMap));
        return tlsfBlocks_[fl][sl];
    }
    uint32_t flMap = tlsfFlBitmap_ & (~0u << (fl + 1u));
    if (flMap != 0) {
        fl = static_cast<uint32_t>(__builtin_ctz(flMap));
        sl = static_cast<uint32_t>(__builtin_ctz(static_cast<uint32_t>(tlsfSlBitmap_[fl])));
        return tlsfBlocks_[fl][sl];
    }
    return nullptr;
}

PtrVal MemoryStore::mmapAllocImpl(uint32_t size) {
    if (size > maxBlockSize_) {
        throw TrapError("memory trap: allocation size " + std::to_string(size) +
                        " exceeds max block size " + std::to_string(maxBlockSize_));
    }
    const uint32_t aligned = (size == 0) ? 16u : alignUpU32(size, 16u);
    TlsfNode* node = tlsfFindSuitable(aligned);
    if (!node) {
        const uint32_t need = (tlsfTailNode_ && tlsfTailNode_->isFree)
                                  ? (aligned > tlsfTailNode_->size ? aligned - tlsfTailNode_->size : 0u)
                                  : aligned;
        if (need > kMmapHeapEnd - mmapHeapCommitted_) {
            throw TrapError("memory trap: out of memory allocating " + std::to_string(size) + " bytes");
        }
        mmapCommitUpTo(mmapHeapCommitted_ + need);
        node = tlsfFindSuitable(aligned);
        if (!node) {
            throw TrapError("memory trap: out of memory allocating " + std::to_string(size) + " bytes");
        }
    }

    tlsfRemoveFree(node);
    if (node->size >= aligned + 16u) {
        auto rem = std::make_unique<TlsfNode>();
        TlsfNode* r = rem.get();
        r->offset   = node->offset + aligned;
        r->size     = node->size - aligned;
        r->isFree   = true;
        r->prevPhys = node;
        r->nextPhys = node->nextPhys;
        if (node->nextPhys) node->nextPhys->prevPhys = r;
        else                tlsfTailNode_ = r;
        node->nextPhys = r;
        node->size     = aligned;
        tlsfNodes_.push_back(std::move(rem));
        tlsfInsertFree(r);
    }

    node->isFree  = false;
    node->reqSize = size;
    node->flags   = 0;
    if (size > 0) {
        std::memset(mmapBase_ + node->offset, 0, size);
    }
    mmapLiveMap_[node->offset] = node;

    ++liveBlocks_;
    liveBytes_ += size;
    ++totalAllocs_;
    totalBytesAllocated_ += size;
    if (liveBlocks_ > peakLiveBlocks_) peakLiveBlocks_ = liveBlocks_;
    if (liveBytes_ > peakLiveBytes_) peakLiveBytes_ = liveBytes_;
    return node->offset;
}

void MemoryStore::mmapFreeImpl(PtrVal p) {
    auto it = mmapLiveMap_.find(p);
    if (it == mmapLiveMap_.end()) {
        if (p == kNullPtr) trapInvalidHandle(0);
        if (mmapStaticMap_.count(p)) {
            throw TrapError("memory trap: cannot free read-only static handle " + std::to_string(p));
        }
        throw TrapError("memory trap: invalid or double-free on handle " + std::to_string(p));
    }
    TlsfNode* node = it->second;
    mmapLiveMap_.erase(it);

    liveBytes_ -= node->reqSize;
    --liveBlocks_;
    ++totalFrees_;
    node->reqSize = 0;
    node->isFree  = true;

    // Coalesce with physical neighbors
    if (node->nextPhys && node->nextPhys->isFree) {
        TlsfNode* nxt = node->nextPhys;
        tlsfRemoveFree(nxt);
        node->size += nxt->size;
        node->nextPhys = nxt->nextPhys;
        if (nxt->nextPhys) nxt->nextPhys->prevPhys = node;
        else               tlsfTailNode_ = node;
        nxt->size = 0;
    }
    if (node->prevPhys && node->prevPhys->isFree) {
        TlsfNode* prv = node->prevPhys;
        tlsfRemoveFree(prv);
        prv->size += node->size;
        prv->nextPhys = node->nextPhys;
        if (node->nextPhys) node->nextPhys->prevPhys = prv;
        else                tlsfTailNode_ = prv;
        node->size = 0;
        node = prv;
    }
    tlsfInsertFree(node);
}

PtrVal MemoryStore::mmapReallocImpl(PtrVal p, uint32_t newSize) {
    auto it = mmapLiveMap_.find(p);
    if (it == mmapLiveMap_.end()) {
        if (p == kNullPtr) trapInvalidHandle(0);
        trapFreedHandle(p);
    }
    if (newSize > maxBlockSize_) {
        throw TrapError("memory trap: realloc size " + std::to_string(newSize) +
                        " exceeds max block size " + std::to_string(maxBlockSize_));
    }
    TlsfNode* node = it->second;
    const uint32_t oldSize = node->reqSize;
    if (newSize <= node->size) {
        if (newSize > oldSize) {
            std::memset(mmapBase_ + node->offset + oldSize, 0, newSize - oldSize);
        }
        node->reqSize = newSize;
        liveBytes_ = liveBytes_ - oldSize + newSize;
        if (newSize > oldSize) totalBytesAllocated_ += (newSize - oldSize);
        if (liveBytes_ > peakLiveBytes_) peakLiveBytes_ = liveBytes_;
        return p;
    }

    // Allocate new block, copy, and free old
    PtrVal newPtr = mmapAllocImpl(newSize);
    if (oldSize > 0) {
        std::memcpy(mmapBase_ + newPtr, mmapBase_ + p, std::min(oldSize, newSize));
    }
    mmapFreeImpl(p);
    return newPtr;
}

// ---- Public MemoryStore API ----

PtrVal MemoryStore::alloc(uint32_t size) {
    if (mode_ == MemoryMode::MmapTlsf) {
        return mmapAllocImpl(size);
    }
    if (size > maxBlockSize_) {
        throw TrapError("memory trap: allocation size " + std::to_string(size) +
                        " exceeds max block size " + std::to_string(maxBlockSize_));
    }

    uint8_t* ptr = nullptr;
    if (size <= kSmallBlockMax) {
        if (!smallPool_.empty()) {
            ptr = smallPool_.back();
            smallPool_.pop_back();
            if (size > 0) {
                std::memset(ptr, 0, static_cast<size_t>(size));
            }
        } else {
            ptr = static_cast<uint8_t*>(std::calloc(kSmallBlockMax, 1));
        }
    } else {
        ptr = static_cast<uint8_t*>(std::calloc(static_cast<size_t>(size), 1));
    }
    if (!ptr) {
        throw TrapError("memory trap: out of memory allocating " + std::to_string(size) + " bytes");
    }

    const uint32_t maxIds = (mode_ == MemoryMode::Packed32) ? kPackedMaxSegId : (UINT32_MAX - 1u);
    uint32_t id = kNullHandle;
    if (!freeList_.empty()) {
        id = freeList_.back();
        freeList_.pop_back();
        blocks_[id] = Block{ptr, size};
        blockFlags_[id] = 0;
    } else {
        if (blocks_.size() > static_cast<size_t>(maxIds)) {
            std::free(ptr);
            throw TrapError("memory trap: handle table exhausted");
        }
        id = static_cast<uint32_t>(blocks_.size());
        blocks_.push_back(Block{ptr, size});
        blockFlags_.push_back(0);
        if (mode_ == MemoryMode::SoftVAddr) {
            blockBases_.push_back(0);
            blockPages_.push_back(0);
        }
    }

    PtrVal ret = kNullPtr;
    if (mode_ == MemoryMode::Packed32) {
        ret = id << kPackedOffsetBits;
    } else {
        const uint32_t nPages = pagesForBytes(size);
        const uint32_t startP = allocVPages(nPages);
        blockBases_[id] = startP << kVAddrPageShift;
        blockPages_[id] = nPages;
        pageMapRange(startP, nPages, id);
        tlbInvalidateRange(startP, nPages);
        ret = blockBases_[id];
    }

    ++liveBlocks_;
    liveBytes_ += size;
    ++totalAllocs_;
    totalBytesAllocated_ += size;
    if (liveBlocks_ > peakLiveBlocks_) peakLiveBlocks_ = liveBlocks_;
    if (liveBytes_ > peakLiveBytes_) peakLiveBytes_ = liveBytes_;
    return ret;
}

PtrVal MemoryStore::allocFrame(uint32_t size) {
    if (mode_ == MemoryMode::MmapTlsf) {
        return mmapAllocImpl(size);
    }
    if (size > maxBlockSize_) {
        throw TrapError("memory trap: frame allocation size " + std::to_string(size) +
                        " exceeds max block size " + std::to_string(maxBlockSize_));
    }

    const uint32_t alignedSize = (size == 0) ? 16u : ((size + 15u) & ~15u);
    if (size <= kFrameArenaMaxSingle && alignedSize <= kFrameArenaBytes - frameArenaTop_) {
        if (!frameArena_) {
            frameArena_ = std::make_unique<uint8_t[]>(kFrameArenaBytes);
        }
        uint8_t* ptr = frameArena_.get() + frameArenaTop_;
        if (size > 0) {
            std::memset(ptr, 0, static_cast<size_t>(size));
        }
        const uint32_t prevTop = frameArenaTop_;
        frameArenaTop_ += alignedSize;

        const uint32_t maxIds = (mode_ == MemoryMode::Packed32) ? kPackedMaxSegId : (UINT32_MAX - 1u);
        uint32_t id = kNullHandle;
        if (!freeList_.empty()) {
            id = freeList_.back();
            freeList_.pop_back();
            blocks_[id] = Block{ptr, size};
            blockFlags_[id] = kFlagFrame;
        } else {
            if (blocks_.size() > static_cast<size_t>(maxIds)) {
                frameArenaTop_ = prevTop;
                throw TrapError("memory trap: handle table exhausted");
            }
            id = static_cast<uint32_t>(blocks_.size());
            blocks_.push_back(Block{ptr, size});
            blockFlags_.push_back(kFlagFrame);
            if (mode_ == MemoryMode::SoftVAddr) {
                blockBases_.push_back(0);
                blockPages_.push_back(0);
            }
        }

        PtrVal ret = kNullPtr;
        if (mode_ == MemoryMode::Packed32) {
            ret = id << kPackedOffsetBits;
        } else {
            const uint32_t nPages = pagesForBytes(size);
            const uint32_t startP = allocVPages(nPages);
            blockBases_[id] = startP << kVAddrPageShift;
            blockPages_[id] = nPages;
            pageMapRange(startP, nPages, id);
            tlbInvalidateRange(startP, nPages);
            ret = blockBases_[id];
        }

        frameStack_.push_back(FrameEntry{id, prevTop, false});
        ++liveBlocks_;
        liveBytes_ += size;
        ++totalAllocs_;
        totalBytesAllocated_ += size;
        if (liveBlocks_ > peakLiveBlocks_) peakLiveBlocks_ = liveBlocks_;
        if (liveBytes_ > peakLiveBytes_) peakLiveBytes_ = liveBytes_;
        return ret;
    }

    return alloc(size);
}

void MemoryStore::freeFrame(PtrVal p) {
    free(p);
}

void MemoryStore::releaseFrameEntry(uint32_t id) {
    if (!frameStack_.empty() && frameStack_.back().id == id) {
        frameArenaTop_ = frameStack_.back().prevTop;
        frameStack_.pop_back();
        while (!frameStack_.empty() && frameStack_.back().freed) {
            frameArenaTop_ = frameStack_.back().prevTop;
            frameStack_.pop_back();
        }
        return;
    }
    for (auto it = frameStack_.rbegin(); it != frameStack_.rend(); ++it) {
        if (it->id == id && !it->freed) {
            it->freed = true;
            return;
        }
    }
}

void MemoryStore::free(PtrVal p) {
    if (mode_ == MemoryMode::MmapTlsf) {
        mmapFreeImpl(p);
        return;
    }
    const uint32_t id = resolveBlockIdExact(p, "ptr.free");
    if (id == kNullHandle || id >= blocks_.size()) {
        trapInvalidHandle(id);
    }
    Block& blk = blocks_[id];
    if (blk.data == nullptr) {
        throw TrapError("memory trap: double-free on handle " + std::to_string(id));
    }
    if (blockFlags_[id] & kFlagExternal) {
        throw TrapError("memory trap: cannot free host-owned external handle " + std::to_string(id));
    }

    if (blockFlags_[id] & kFlagFrame) {
        releaseFrameEntry(id);
        blockFlags_[id] = 0;
    } else if (blk.size <= kSmallBlockMax && smallPool_.size() < kSmallPoolLimit) {
        smallPool_.push_back(blk.data);
    } else {
        std::free(blk.data);
    }

    if (mode_ == MemoryMode::SoftVAddr) {
        const uint32_t startP = blockBases_[id] >> kVAddrPageShift;
        const uint32_t nPages = blockPages_[id];
        pageMapRange(startP, nPages, kFreedPageBit | id);
        tlbInvalidateRange(startP, nPages);
        freeVPages(startP, nPages);
        blockBases_[id] = 0;
        blockPages_[id] = 0;
    }

    liveBytes_ -= blk.size;
    --liveBlocks_;
    ++totalFrees_;
    blk.data = nullptr;
    blk.size = 0;
    freeList_.push_back(id);
}

PtrVal MemoryStore::realloc(PtrVal p, uint32_t newSize) {
    if (mode_ == MemoryMode::MmapTlsf) {
        return mmapReallocImpl(p, newSize);
    }
    const uint32_t id = resolveBlockIdExact(p, "ptr.realloc");
    if (id == kNullHandle || id >= blocks_.size()) {
        trapInvalidHandle(id);
    }
    Block& blk = blocks_[id];
    if (blk.data == nullptr) {
        trapFreedHandle(id);
    }
    if (blockFlags_[id] & kFlagExternal) {
        throw TrapError("memory trap: cannot realloc host-owned external handle " + std::to_string(id));
    }
    if (newSize > maxBlockSize_) {
        throw TrapError("memory trap: realloc size " + std::to_string(newSize) +
                        " exceeds max block size " + std::to_string(maxBlockSize_));
    }

    const uint32_t oldSize = blk.size;
    uint8_t* newPtr = blk.data;
    if (blockFlags_[id] & kFlagFrame) {
        const size_t allocBytes = newSize <= kSmallBlockMax ? kSmallBlockMax : static_cast<size_t>(newSize);
        newPtr = static_cast<uint8_t*>(std::calloc(allocBytes, 1));
        if (!newPtr) {
            throw TrapError("memory trap: out of memory reallocating handle " + std::to_string(id) +
                            " to " + std::to_string(newSize) + " bytes");
        }
        const uint32_t copyBytes = std::min(oldSize, newSize);
        if (copyBytes > 0) {
            std::memcpy(newPtr, blk.data, copyBytes);
        }
        releaseFrameEntry(id);
        blockFlags_[id] = 0;
    } else if (oldSize <= kSmallBlockMax && newSize <= kSmallBlockMax) {
        if (newSize > oldSize) {
            std::memset(newPtr + oldSize, 0, static_cast<size_t>(newSize - oldSize));
        }
    } else {
        const size_t allocBytes = newSize <= kSmallBlockMax ? kSmallBlockMax : static_cast<size_t>(newSize);
        newPtr = static_cast<uint8_t*>(std::realloc(blk.data, allocBytes));
        if (!newPtr) {
            throw TrapError("memory trap: out of memory reallocating handle " + std::to_string(id) +
                            " to " + std::to_string(newSize) + " bytes");
        }
        if (newSize > oldSize) {
            std::memset(newPtr + oldSize, 0, static_cast<size_t>(newSize - oldSize));
        } else if (newSize == 0) {
            newPtr[0] = 0;
        }
    }

    liveBytes_ = liveBytes_ - oldSize + newSize;
    if (newSize > oldSize) {
        totalBytesAllocated_ += (newSize - oldSize);
    }
    if (liveBytes_ > peakLiveBytes_) peakLiveBytes_ = liveBytes_;
    blk.data = newPtr;
    blk.size = newSize;

    if (mode_ == MemoryMode::Packed32) {
        return id << kPackedOffsetBits;
    }

    // SoftVAddr: keep same virtual base if it fits in existing virtual pages; otherwise remap.
    const uint32_t oldStart = blockBases_[id] >> kVAddrPageShift;
    const uint32_t oldPages = blockPages_[id];
    const uint32_t newPages = pagesForBytes(newSize);
    if (newPages <= oldPages) {
        tlbInvalidateRange(oldStart, oldPages);
        return blockBases_[id];
    }
    const uint32_t newStart = allocVPages(newPages);
    pageMapRange(oldStart, oldPages, kFreedPageBit | id);
    tlbInvalidateRange(oldStart, oldPages);
    freeVPages(oldStart, oldPages);
    blockBases_[id] = newStart << kVAddrPageShift;
    blockPages_[id] = newPages;
    pageMapRange(newStart, newPages, id);
    tlbInvalidateRange(newStart, newPages);
    return blockBases_[id];
}

uint32_t MemoryStore::byteLen(PtrVal p) const {
    if (mode_ == MemoryMode::MmapTlsf) {
        if (auto it = mmapLiveMap_.find(p); it != mmapLiveMap_.end()) {
            return it->second->reqSize;
        }
        if (auto it = mmapStaticMap_.find(p); it != mmapStaticMap_.end()) {
            return it->second;
        }
        trapInvalidHandle(p);
    }
    if (mode_ == MemoryMode::Packed32) {
        const uint32_t id = p >> kPackedOffsetBits;
        if (id == kNullHandle || id >= blocks_.size()) trapInvalidHandle(id);
        if (blocks_[id].data == nullptr) trapFreedHandle(id);
        return blocks_[id].size;
    }
    // SoftVAddr
    const uint32_t entry = pageLookup(p >> kVAddrPageShift);
    if (entry == 0) trapInvalidHandle(p == 0 ? 0u : p);
    if (entry & kFreedPageBit) trapFreedHandle(entry & ~kFreedPageBit);
    if (entry >= blocks_.size() || blocks_[entry].data == nullptr) trapFreedHandle(entry);
    return blocks_[entry].size;
}

bool MemoryStore::isLive(PtrVal p) const noexcept {
    if (p == kNullPtr) return false;
    if (mode_ == MemoryMode::MmapTlsf) {
        return mmapLiveMap_.count(p) != 0 || mmapStaticMap_.count(p) != 0;
    }
    if (mode_ == MemoryMode::Packed32) {
        if ((p & kPackedOffsetMask) != 0) return false;
        const uint32_t id = p >> kPackedOffsetBits;
        return id > kNullHandle && id < blocks_.size() && blocks_[id].data != nullptr;
    }
    const uint32_t entry = pageLookup(p >> kVAddrPageShift);
    if (entry == 0 || (entry & kFreedPageBit) != 0 || entry >= blocks_.size()) return false;
    return blocks_[entry].data != nullptr && blockBases_[entry] == p;
}

MemoryStore::PtrInfo MemoryStore::describePtr(PtrVal p) const {
    if (p == kNullPtr) return PtrInfo{0, 0, 0};
    if (mode_ == MemoryMode::Packed32) {
        const uint32_t id  = p >> kPackedOffsetBits;
        const uint32_t off = p & kPackedOffsetMask;
        if (id == kNullHandle) return PtrInfo{0, off, 0};
        if (id >= blocks_.size() || blocks_[id].data == nullptr) trapInvalidHandle(id);
        return PtrInfo{id, off, blocks_[id].size};
    }
    if (mode_ == MemoryMode::SoftVAddr) {
        const uint32_t entry = pageLookup(p >> kVAddrPageShift);
        if (entry == 0) return PtrInfo{0, p, 0};
        if (entry & kFreedPageBit) trapFreedHandle(entry & ~kFreedPageBit);
        if (entry >= blocks_.size() || blocks_[entry].data == nullptr) trapFreedHandle(entry);
        return PtrInfo{entry, p - blockBases_[entry], blocks_[entry].size};
    }
    // MmapTlsf: find owning live or static block
    if (auto it = mmapLiveMap_.find(p); it != mmapLiveMap_.end()) {
        return PtrInfo{it->second->offset, 0, it->second->reqSize};
    }
    for (const auto& [base, node] : mmapLiveMap_) {
        if (p >= base && p < base + node->reqSize) {
            return PtrInfo{base, p - base, node->reqSize};
        }
    }
    for (const auto& [base, sz] : mmapStaticMap_) {
        if (p >= base && p < base + sz) {
            return PtrInfo{base, p - base, sz};
        }
    }
    return PtrInfo{0, p, 0};
}

SharedBuffer MemoryStore::allocShared(uint32_t size) {
    PtrVal p = alloc(size);
    uint8_t* hostPtr = nullptr;
    if (mode_ == MemoryMode::MmapTlsf) {
        hostPtr = mmapBase_ + p;
    } else if (mode_ == MemoryMode::Packed32) {
        hostPtr = blocks_[p >> kPackedOffsetBits].data;
    } else {
        uint32_t id = pageLookup(p >> kVAddrPageShift);
        hostPtr = blocks_[id].data;
    }
    return SharedBuffer{p, hostPtr, size};
}

PtrVal MemoryStore::allocReadOnlyData(const uint8_t* bytes, uint32_t size) {
    if (mode_ == MemoryMode::MmapTlsf) {
        const uint32_t pageSz = static_cast<uint32_t>(::sysconf(_SC_PAGESIZE));
        const uint32_t aligned = (size == 0) ? pageSz : alignUpU32(size, pageSz);
        if (aligned > kMmapHeapStart - mmapStaticTop_) {
            throw TrapError("memory trap: mmap static data region exhausted");
        }
        const uint32_t base = mmapStaticTop_;
        mmapStaticTop_ += aligned;
        if (::mprotect(mmapBase_ + base, aligned, PROT_READ | PROT_WRITE) != 0) {
            throw TrapError("memory trap: mprotect failed initializing static data");
        }
        if (size > 0 && bytes != nullptr) {
            std::memcpy(mmapBase_ + base, bytes, size);
        }
        if (::mprotect(mmapBase_ + base, aligned, PROT_READ) != 0) {
            throw TrapError("memory trap: mprotect failed sealing read-only static data");
        }
        mmapStaticMap_[base] = size;
        ++liveBlocks_;
        liveBytes_ += size;
        ++totalAllocs_;
        totalBytesAllocated_ += size;
        if (liveBlocks_ > peakLiveBlocks_) peakLiveBlocks_ = liveBlocks_;
        if (liveBytes_ > peakLiveBytes_) peakLiveBytes_ = liveBytes_;
        return base;
    }

    // Packed32 & SoftVAddr: allocate a guest-owned block, populate, and mark read-only.
    PtrVal p = alloc(size);
    if (size > 0 && bytes != nullptr) {
        writeBytes(p, 0, bytes, size);
    }
    const uint32_t id = (mode_ == MemoryMode::Packed32)
                            ? (p >> kPackedOffsetBits)
                            : pageLookup(p >> kVAddrPageShift);
    blockFlags_[id] |= kFlagReadOnly;
    if (mode_ == MemoryMode::SoftVAddr) {
        tlbInvalidateRange(blockBases_[id] >> kVAddrPageShift, blockPages_[id]);
    }
    return p;
}

PtrVal MemoryStore::attachExternal(uint8_t* data, uint32_t size, bool readOnly) {
    if (mode_ == MemoryMode::MmapTlsf) {
        if (readOnly) {
            return allocReadOnlyData(data, size);
        }
        throw TrapError("memory trap: writable attachExternal is unsupported in mmap mode (use allocShared)");
    }
    if (size > maxBlockSize_) {
        throw TrapError("memory trap: external buffer size " + std::to_string(size) +
                        " exceeds max block size " + std::to_string(maxBlockSize_));
    }
    if (size > 0 && data == nullptr) {
        throw TrapError("memory trap: null pointer for non-empty external buffer");
    }
    static uint8_t kEmptyExternalSentinel = 0;
    uint8_t* ptr = (data != nullptr) ? data : &kEmptyExternalSentinel;
    const uint8_t flags = static_cast<uint8_t>(kFlagExternal | (readOnly ? kFlagReadOnly : 0));

    const uint32_t maxIds = (mode_ == MemoryMode::Packed32) ? kPackedMaxSegId : (UINT32_MAX - 1u);
    uint32_t id = kNullHandle;
    if (!freeList_.empty()) {
        id = freeList_.back();
        freeList_.pop_back();
        blocks_[id] = Block{ptr, size};
        blockFlags_[id] = flags;
    } else {
        if (blocks_.size() > static_cast<size_t>(maxIds)) {
            throw TrapError("memory trap: handle table exhausted");
        }
        id = static_cast<uint32_t>(blocks_.size());
        blocks_.push_back(Block{ptr, size});
        blockFlags_.push_back(flags);
        if (mode_ == MemoryMode::SoftVAddr) {
            blockBases_.push_back(0);
            blockPages_.push_back(0);
        }
    }

    PtrVal ret = kNullPtr;
    if (mode_ == MemoryMode::Packed32) {
        ret = id << kPackedOffsetBits;
    } else {
        const uint32_t nPages = pagesForBytes(size);
        const uint32_t startP = allocVPages(nPages);
        blockBases_[id] = startP << kVAddrPageShift;
        blockPages_[id] = nPages;
        pageMapRange(startP, nPages, id);
        tlbInvalidateRange(startP, nPages);
        ret = blockBases_[id];
    }

    ++liveBlocks_;
    liveBytes_ += size;
    ++totalAllocs_;
    totalBytesAllocated_ += size;
    if (liveBlocks_ > peakLiveBlocks_) peakLiveBlocks_ = liveBlocks_;
    if (liveBytes_ > peakLiveBytes_) peakLiveBytes_ = liveBytes_;
    return ret;
}

PtrVal MemoryStore::attachExternalReadOnly(const uint8_t* data, uint32_t size) {
    return attachExternal(const_cast<uint8_t*>(data), size, true);
}

void MemoryStore::detachExternal(PtrVal p) {
    if (mode_ == MemoryMode::MmapTlsf) {
        auto it = mmapStaticMap_.find(p);
        if (it == mmapStaticMap_.end()) {
            throw TrapError("memory trap: handle " + std::to_string(p) + " is not an external buffer");
        }
        liveBytes_ -= it->second;
        --liveBlocks_;
        ++totalFrees_;
        mmapStaticMap_.erase(it);
        return;
    }
    const uint32_t id = resolveBlockIdExact(p, "detachExternal");
    if (id == kNullHandle || id >= blocks_.size()) {
        trapInvalidHandle(id);
    }
    Block& blk = blocks_[id];
    if (blk.data == nullptr) {
        throw TrapError("memory trap: external handle " + std::to_string(id) + " already detached");
    }
    if ((blockFlags_[id] & kFlagExternal) == 0) {
        throw TrapError("memory trap: handle " + std::to_string(id) + " is not an external buffer");
    }

    if (mode_ == MemoryMode::SoftVAddr) {
        const uint32_t startP = blockBases_[id] >> kVAddrPageShift;
        const uint32_t nPages = blockPages_[id];
        pageMapRange(startP, nPages, kFreedPageBit | id);
        tlbInvalidateRange(startP, nPages);
        freeVPages(startP, nPages);
        blockBases_[id] = 0;
        blockPages_[id] = 0;
    }

    liveBytes_ -= blk.size;
    --liveBlocks_;
    ++totalFrees_;
    blk.data = nullptr;
    blk.size = 0;
    blockFlags_[id] = 0;
    freeList_.push_back(id);
}

bool MemoryStore::isExternal(PtrVal p) const noexcept {
    if (!isLive(p)) return false;
    if (mode_ == MemoryMode::MmapTlsf) return mmapStaticMap_.count(p) != 0;
    const uint32_t id = (mode_ == MemoryMode::Packed32)
                            ? (p >> kPackedOffsetBits)
                            : pageLookup(p >> kVAddrPageShift);
    return (blockFlags_[id] & kFlagExternal) != 0;
}

bool MemoryStore::isReadOnly(PtrVal p) const noexcept {
    if (!isLive(p)) return false;
    if (mode_ == MemoryMode::MmapTlsf) return mmapStaticMap_.count(p) != 0;
    const uint32_t id = (mode_ == MemoryMode::Packed32)
                            ? (p >> kPackedOffsetBits)
                            : pageLookup(p >> kVAddrPageShift);
    return (blockFlags_[id] & kFlagReadOnly) != 0;
}

const uint8_t* MemoryStore::checkedReadPtr(PtrVal p, uint32_t off, uint32_t len) const {
    if (mode_ == MemoryMode::Packed32) {
        const uint32_t id       = p >> kPackedOffsetBits;
        const uint32_t finalOff = (p & kPackedOffsetMask) + off;
        if (id == kNullHandle || id >= blocks_.size()) trapInvalidHandle(id);
        const Block& blk = blocks_[id];
        if (blk.data == nullptr) trapFreedHandle(id);
        if (finalOff > blk.size || len > blk.size - finalOff) {
            trapOutOfBounds(id, finalOff, len, blk.size);
        }
        return blk.data + finalOff;
    }
    if (mode_ == MemoryMode::SoftVAddr) {
        return softVAddrMiss(p, off, len, false);
    }
    // MmapTlsf
    const uint32_t addr = p + off;
    if (addr < kMmapStaticStart || static_cast<uint64_t>(addr) + len > kMmapHeapEnd) {
        throw TrapError("memory trap: out-of-bounds mmap access");
    }
    return mmapBase_ + addr;
}

uint8_t* MemoryStore::checkedWritePtr(PtrVal p, uint32_t off, uint32_t len) {
    if (mode_ == MemoryMode::Packed32) {
        const uint32_t id       = p >> kPackedOffsetBits;
        const uint32_t finalOff = (p & kPackedOffsetMask) + off;
        if (id == kNullHandle || id >= blocks_.size()) trapInvalidHandle(id);
        Block& blk = blocks_[id];
        if (blk.data == nullptr) trapFreedHandle(id);
        if (blockFlags_[id] & kFlagReadOnly) trapReadOnlyHandle(id);
        if (finalOff > blk.size || len > blk.size - finalOff) {
            trapOutOfBounds(id, finalOff, len, blk.size);
        }
        return blk.data + finalOff;
    }
    if (mode_ == MemoryMode::SoftVAddr) {
        return softVAddrMiss(p, off, len, true);
    }
    // MmapTlsf
    const uint32_t addr = p + off;
    if (addr < kMmapHeapStart || static_cast<uint64_t>(addr) + len > kMmapHeapEnd) {
        throw TrapError("memory trap: write to read-only or out-of-bounds mmap region");
    }
    return mmapBase_ + addr;
}

void MemoryStore::readBytes(PtrVal p, uint32_t off, void* dst, uint32_t len) const {
    if (mode_ == MemoryMode::MmapTlsf) {
        withMmapGuard([&]() {
            const uint8_t* ptr = checkedReadPtr(p, off, len);
            if (len > 0) std::memcpy(dst, ptr, len);
        });
        return;
    }
    const uint8_t* ptr = checkedReadPtr(p, off, len);
    if (len > 0) {
        std::memcpy(dst, ptr, len);
    }
}

void MemoryStore::writeBytes(PtrVal p, uint32_t off, const void* src, uint32_t len) {
    if (mode_ == MemoryMode::MmapTlsf) {
        withMmapGuard([&]() {
            uint8_t* ptr = checkedWritePtr(p, off, len);
            if (len > 0) std::memcpy(ptr, src, len);
        });
        return;
    }
    uint8_t* ptr = checkedWritePtr(p, off, len);
    if (len > 0) {
        std::memcpy(ptr, src, len);
    }
}

void MemoryStore::copy(PtrVal dst, uint32_t dstOff, PtrVal src, uint32_t srcOff, uint32_t len) {
    if (mode_ == MemoryMode::MmapTlsf) {
        withMmapGuard([&]() {
            uint8_t*       dstPtr = checkedWritePtr(dst, dstOff, len);
            const uint8_t* srcPtr = checkedReadPtr(src, srcOff, len);
            if (len > 0) std::memmove(dstPtr, srcPtr, len);
        });
        return;
    }
    uint8_t*       dstPtr = checkedWritePtr(dst, dstOff, len);
    const uint8_t* srcPtr = checkedReadPtr(src, srcOff, len);
    if (len > 0) {
        std::memmove(dstPtr, srcPtr, len);
    }
}

void MemoryStore::fill(PtrVal dst, uint32_t dstOff, uint8_t val, uint32_t len) {
    if (mode_ == MemoryMode::MmapTlsf) {
        withMmapGuard([&]() {
            uint8_t* dstPtr = checkedWritePtr(dst, dstOff, len);
            if (len > 0) std::memset(dstPtr, val, len);
        });
        return;
    }
    uint8_t* dstPtr = checkedWritePtr(dst, dstOff, len);
    if (len > 0) {
        std::memset(dstPtr, val, len);
    }
}

int32_t MemoryStore::cmp(PtrVal a, uint32_t aOff, PtrVal b, uint32_t bOff, uint32_t len) const {
    if (mode_ == MemoryMode::MmapTlsf) {
        int32_t out = 0;
        withMmapGuard([&]() {
            const uint8_t* aPtr = checkedReadPtr(a, aOff, len);
            const uint8_t* bPtr = checkedReadPtr(b, bOff, len);
            if (len > 0) {
                int r = std::memcmp(aPtr, bPtr, len);
                out = r < 0 ? -1 : (r > 0 ? 1 : 0);
            }
        });
        return out;
    }
    const uint8_t* aPtr = checkedReadPtr(a, aOff, len);
    const uint8_t* bPtr = checkedReadPtr(b, bOff, len);
    if (len == 0) {
        return 0;
    }
    int r = std::memcmp(aPtr, bPtr, len);
    return r < 0 ? -1 : (r > 0 ? 1 : 0);
}

} // namespace segmem
