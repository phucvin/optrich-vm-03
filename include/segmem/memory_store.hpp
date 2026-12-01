#pragma once

#include "segmem/types.hpp"

#include <array>
#include <csetjmp>
#include <cstdint>
#include <cstring>
#include <memory>
#include <unordered_map>
#include <utility>
#include <vector>

namespace segmem {

struct Block {
    uint8_t* data = nullptr; // nullptr when freed
    uint32_t size = 0;       // 0 when freed
};

static_assert(sizeof(Block) == 16, "Block descriptor should be 16 bytes on 64-bit");

// 32-byte direct-mapped Software TLB entry for MemoryMode::SoftVAddr.
// Power-of-2 size allows single-shift (LSL #5) indexing in the AArch64 baseline JIT.
struct SoftTlbEntry {
    uint32_t  vpage = 0;       // virtual page tag (0 = invalid / uncached)
    uint32_t  base  = 0;       // owning block's virtual base address
    uint32_t  size  = 0;       // owning block's byte length
    uint32_t  flags = 0;       // kFlagReadOnly, etc.
    uint8_t*  data  = nullptr; // host pointer to block start
    uintptr_t pad_  = 0;       // pad to exactly 32 bytes
};

static_assert(sizeof(SoftTlbEntry) == 32, "SoftTlbEntry must be 32 bytes");

struct SharedBuffer {
    PtrVal   ptr  = kNullPtr;
    uint8_t* data = nullptr;
    uint32_t size = 0;
};

struct MemoryStats {
    size_t   liveBlocks          = 0;
    size_t   liveBytes           = 0;
    uint64_t totalAllocs         = 0;
    uint64_t totalFrees          = 0;
    uint64_t totalBytesAllocated = 0;
    size_t   peakLiveBlocks      = 0;
    size_t   peakLiveBytes       = 0;
};

// Out-of-band TLSF block node for MemoryMode::MmapTlsf (lives in host C++ memory,
// completely isolated from guest writes).
struct TlsfNode {
    uint32_t  offset   = 0;
    uint32_t  size     = 0; // aligned allocation/region size in arena
    uint32_t  reqSize  = 0; // guest-requested byte length
    bool      isFree   = true;
    uint8_t   flags    = 0;
    TlsfNode* prevPhys = nullptr;
    TlsfNode* nextPhys = nullptr;
    TlsfNode* prevFree = nullptr;
    TlsfNode* nextFree = nullptr;
};

class MemoryStore {
public:
    // Default cap per single block (256 MiB) to keep guest OOM traps deterministic.
    static constexpr uint32_t kDefaultMaxBlockSize = 256u * 1024u * 1024u;

    // Packed32 layout: 12-bit segment_id (4,095 live) | 20-bit offset (~1 MiB max).
    static constexpr uint32_t kPackedOffsetBits   = 20u;
    static constexpr uint32_t kPackedOffsetMask   = (1u << kPackedOffsetBits) - 1u; // 0xFFFFF
    static constexpr uint32_t kPackedMaxSegId     = (1u << (32u - kPackedOffsetBits)) - 1u; // 4095
    static constexpr uint32_t kPackedMaxBlockSize = kPackedOffsetMask - 15u; // 1,048,560 B

    // SoftVAddr layout: 4 KiB virtual pages, 2-level 1024x1024 page table, 256-entry L1 TLB.
    static constexpr uint32_t kVAddrPageShift     = 12u;
    static constexpr uint32_t kVAddrPageSize      = 1u << kVAddrPageShift; // 4096
    static constexpr uint32_t kVAddrMinPage       = 16u; // 0x0001_0000 (low 64 KiB reserved for null + funcref)
    static constexpr uint32_t kVAddrMaxPages      = 1u << (32u - kVAddrPageShift); // 1,048,576
    static constexpr uint32_t kTlbBits            = 8u;
    static constexpr uint32_t kTlbSize            = 1u << kTlbBits; // 256 entries (8 KiB)
    static constexpr uint32_t kTlbMask            = kTlbSize - 1u;

    // MmapTlsf layout: 8 GiB + 64 KiB PROT_NONE reservation (0 RSS), 4 GiB usable guest space.
    // Because any uint64_t(p: u32) + uint64_t(off: u32) + 8 <= 0x2'0000'0006, every access
    // lands inside the guard reservation with zero branches.
    static constexpr size_t   kMmapReserveBytes   = (8ULL * 1024ULL * 1024ULL * 1024ULL) + 65536ULL;
    static constexpr uint32_t kMmapStaticStart    = 0x00010000u; // 64 KiB (page 0..15 = PROT_NONE guard)
    static constexpr uint32_t kMmapHeapStart      = 0x10000000u; // 256 MiB
    static constexpr uint32_t kMmapHeapEnd        = 0xFFFF0000u; // 4 GiB - 64 KiB

    static constexpr uint8_t  kFlagFrame          = 1u << 0;
    static constexpr uint8_t  kFlagExternal       = 1u << 1;
    static constexpr uint8_t  kFlagReadOnly       = 1u << 2;
    static constexpr uint8_t  kReadOnlyFlagBit    = 2u; // bit index of kFlagReadOnly

    explicit MemoryStore(MemoryMode mode = MemoryMode::SoftVAddr,
                         uint32_t maxBlockSize = kDefaultMaxBlockSize);
    explicit MemoryStore(uint32_t maxBlockSize)
        : MemoryStore(MemoryMode::SoftVAddr, maxBlockSize) {}
    ~MemoryStore();

    MemoryStore(const MemoryStore&) = delete;
    MemoryStore& operator=(const MemoryStore&) = delete;
    MemoryStore(MemoryStore&& other) noexcept;
    MemoryStore& operator=(MemoryStore&& other) noexcept;

    MemoryMode mode() const noexcept { return mode_; }

    // Pointer arithmetic (respects active MemoryMode)
    PtrVal ptrAdd(PtrVal p, int32_t delta) const noexcept {
        if (mode_ == MemoryMode::Packed32) {
            return (p & ~kPackedOffsetMask) | ((p + static_cast<uint32_t>(delta)) & kPackedOffsetMask);
        }
        return p + static_cast<uint32_t>(delta);
    }

    // Lifecycle & queries (all accept/return 32-bit PtrVal)
    PtrVal   alloc(uint32_t size);
    void     free(PtrVal p);
    PtrVal   allocFrame(uint32_t size);
    void     freeFrame(PtrVal p);
    PtrVal   realloc(PtrVal p, uint32_t newSize);
    uint32_t byteLen(PtrVal p) const;
    bool     isLive(PtrVal p) const noexcept;

    struct PtrInfo {
        uint32_t handle = 0;
        uint32_t offset = 0;
        uint32_t len    = 0;
    };
    PtrInfo  describePtr(PtrVal p) const;

    // Uniform zero-copy host-shared buffer across all 3 modes (including MmapTlsf).
    SharedBuffer allocShared(uint32_t size);
    // Allocate an immutable static data segment (PROT_READ page in MmapTlsf).
    PtrVal       allocReadOnlyData(const uint8_t* bytes, uint32_t size);

    // Host-owned zero-copy external buffers (Packed32 & SoftVAddr; read-only also supported in MmapTlsf)
    PtrVal   attachExternal(uint8_t* data, uint32_t size, bool readOnly = false);
    PtrVal   attachExternalReadOnly(const uint8_t* data, uint32_t size);
    void     detachExternal(PtrVal p);
    bool     isExternal(PtrVal p) const noexcept;
    bool     isReadOnly(PtrVal p) const noexcept;

    // Raw byte access (for host & static data initialization)
    void readBytes(PtrVal p, uint32_t off, void* dst, uint32_t len) const;
    void writeBytes(PtrVal p, uint32_t off, const void* src, uint32_t len);

    // Typed loads (little-endian, unaligned-safe)
    uint8_t  readU8(PtrVal p, uint32_t off) const     { return readPod<uint8_t>(p, off); }
    int8_t   readI8(PtrVal p, uint32_t off) const     { return readPod<int8_t>(p, off); }
    uint16_t readU16(PtrVal p, uint32_t off) const    { return readPod<uint16_t>(p, off); }
    int16_t  readI16(PtrVal p, uint32_t off) const    { return readPod<int16_t>(p, off); }
    int32_t  readI32(PtrVal p, uint32_t off) const    { return readPod<int32_t>(p, off); }
    int64_t  readI64(PtrVal p, uint32_t off) const    { return readPod<int64_t>(p, off); }
    float    readF32(PtrVal p, uint32_t off) const    { return readPod<float>(p, off); }
    double   readF64(PtrVal p, uint32_t off) const    { return readPod<double>(p, off); }
    PtrVal   readHandle(PtrVal p, uint32_t off) const { return readPod<PtrVal>(p, off); }
    PtrVal   readPtr(PtrVal p, uint32_t off) const    { return readPod<PtrVal>(p, off); }
    FuncRef  readFunc(PtrVal p, uint32_t off) const   { return readPod<FuncRef>(p, off); }

    // Typed stores (little-endian, unaligned-safe)
    void writeU8(PtrVal p, uint32_t off, uint8_t v)     { writePod<uint8_t>(p, off, v); }
    void writeU16(PtrVal p, uint32_t off, uint16_t v)   { writePod<uint16_t>(p, off, v); }
    void writeI32(PtrVal p, uint32_t off, int32_t v)    { writePod<int32_t>(p, off, v); }
    void writeI64(PtrVal p, uint32_t off, int64_t v)    { writePod<int64_t>(p, off, v); }
    void writeF32(PtrVal p, uint32_t off, float v)      { writePod<float>(p, off, v); }
    void writeF64(PtrVal p, uint32_t off, double v)     { writePod<double>(p, off, v); }
    void writeHandle(PtrVal p, uint32_t off, PtrVal v)  { writePod<PtrVal>(p, off, v); }
    void writePtr(PtrVal p, uint32_t off, PtrVal v)     { writePod<PtrVal>(p, off, v); }
    void writeFunc(PtrVal p, uint32_t off, FuncRef v)   { writePod<FuncRef>(p, off, v); }

    // Bulk operations
    void    copy(PtrVal dst, uint32_t dstOff, PtrVal src, uint32_t srcOff, uint32_t len);
    void    fill(PtrVal dst, uint32_t dstOff, uint8_t val, uint32_t len);
    int32_t cmp(PtrVal a, uint32_t aOff, PtrVal b, uint32_t bOff, uint32_t len) const;

    // Diagnostics
    size_t      liveBlockCount() const noexcept      { return liveBlocks_; }
    size_t      liveBytes() const noexcept           { return liveBytes_; }
    uint64_t    totalAllocCount() const noexcept     { return totalAllocs_; }
    uint64_t    totalFreeCount() const noexcept      { return totalFrees_; }
    uint64_t    totalBytesAllocated() const noexcept { return totalBytesAllocated_; }
    size_t      peakLiveBlockCount() const noexcept  { return peakLiveBlocks_; }
    size_t      peakLiveBytes() const noexcept       { return peakLiveBytes_; }
    MemoryStats stats() const noexcept {
        return MemoryStats{liveBlocks_, liveBytes_, totalAllocs_, totalFrees_,
                           totalBytesAllocated_, peakLiveBlocks_, peakLiveBytes_};
    }
    size_t      tableSize() const noexcept           { return blocks_.size(); }
    uint32_t    frameArenaUsed() const noexcept      { return frameArenaTop_; }

    // Low-level accessors for templated VM hot loop and AArch64 baseline JIT fast paths.
    const Block*   blocksData() const noexcept     { return blocks_.data(); }
    uint32_t       blocksCount() const noexcept    { return static_cast<uint32_t>(blocks_.size()); }
    const uint8_t* blockFlagsData() const noexcept { return blockFlags_.data(); }
    SoftTlbEntry*  softTlbData() const noexcept    { return tlb_.data(); }
    uint8_t*       mmapBase() const noexcept       { return mmapBase_; }

    // ---- Mode-specialized hot-path loads/stores (zero per-access mode branch) ----

    // Packed32 fast path
    template <typename T>
    T readPodPacked32(const Block* blocks, uint32_t blockCount, PtrVal p, uint32_t off) const {
        const uint32_t id = p >> kPackedOffsetBits;
        const uint32_t finalOff = (p & kPackedOffsetMask) + off;
        if (id >= blockCount) [[unlikely]] {
            trapInvalidHandle(id);
        }
        const Block& blk = blocks[id];
        if (static_cast<uint64_t>(finalOff) + sizeof(T) > blk.size) [[unlikely]] {
            trapReadAccess(id, finalOff, static_cast<uint32_t>(sizeof(T)));
        }
        T out;
        std::memcpy(&out, blk.data + finalOff, sizeof(T));
        return out;
    }

    template <typename T>
    void writePodPacked32(const Block* blocks, const uint8_t* blockFlags, uint32_t blockCount,
                          PtrVal p, uint32_t off, T val) const {
        const uint32_t id = p >> kPackedOffsetBits;
        const uint32_t finalOff = (p & kPackedOffsetMask) + off;
        if (id >= blockCount) [[unlikely]] {
            trapInvalidHandle(id);
        }
        const Block& blk = blocks[id];
        if (static_cast<uint64_t>(finalOff) + sizeof(T) > blk.size ||
            (blockFlags[id] & kFlagReadOnly) != 0) [[unlikely]] {
            trapWriteAccess(id, finalOff, static_cast<uint32_t>(sizeof(T)));
        }
        std::memcpy(blk.data + finalOff, &val, sizeof(T));
    }

    // SoftVAddr fast path (256-entry L1 Software TLB -> cold 2-level page-table refill)
    template <typename T>
    T readPodSoftVAddr(SoftTlbEntry* tlb, PtrVal p, uint32_t off) const {
        const uint32_t addr  = p + off;
        const uint32_t vpage = addr >> kVAddrPageShift;
        const SoftTlbEntry& e = tlb[vpage & kTlbMask];
        if (e.vpage == vpage) [[likely]] {
            const uint32_t blkOff = addr - e.base;
            if (static_cast<uint64_t>(blkOff) + sizeof(T) <= e.size) [[likely]] {
                T out;
                std::memcpy(&out, e.data + blkOff, sizeof(T));
                return out;
            }
        }
        const uint8_t* hostPtr = softVAddrMiss(p, off, static_cast<uint32_t>(sizeof(T)), false);
        T out;
        std::memcpy(&out, hostPtr, sizeof(T));
        return out;
    }

    template <typename T>
    void writePodSoftVAddr(SoftTlbEntry* tlb, PtrVal p, uint32_t off, T val) const {
        const uint32_t addr  = p + off;
        const uint32_t vpage = addr >> kVAddrPageShift;
        const SoftTlbEntry& e = tlb[vpage & kTlbMask];
        if (e.vpage == vpage && (e.flags & kFlagReadOnly) == 0) [[likely]] {
            const uint32_t blkOff = addr - e.base;
            if (static_cast<uint64_t>(blkOff) + sizeof(T) <= e.size) [[likely]] {
                std::memcpy(e.data + blkOff, &val, sizeof(T));
                return;
            }
        }
        uint8_t* hostPtr = softVAddrMiss(p, off, static_cast<uint32_t>(sizeof(T)), true);
        std::memcpy(hostPtr, &val, sizeof(T));
    }

    // MmapTlsf fast path (zero branches; guard pages + PROT_READ handle null/OOB/RO via SIGSEGV)
    template <typename T>
    static T readPodMmap(const uint8_t* mmapBase, PtrVal p, uint32_t off) noexcept {
        const uint32_t addr = p + off;
        T out;
        std::memcpy(&out, mmapBase + addr, sizeof(T));
        return out;
    }

    template <typename T>
    static void writePodMmap(uint8_t* mmapBase, PtrVal p, uint32_t off, T val) noexcept {
        const uint32_t addr = p + off;
        std::memcpy(mmapBase + addr, &val, sizeof(T));
    }

    // Cold refill helper (also called by AArch64 baseline JIT on SoftVAddr TLB miss)
    uint8_t* softVAddrMiss(PtrVal p, uint32_t off, uint32_t len, bool isWrite) const;

    // Cold trap helpers (also called by JIT)
    [[noreturn]] void trapReadAccess(uint32_t id, uint32_t off, uint32_t len) const;
    [[noreturn]] void trapWriteAccess(uint32_t id, uint32_t off, uint32_t len) const;

    // Checked host accessors
    const uint8_t* checkedReadPtr(PtrVal p, uint32_t off, uint32_t len) const;
    uint8_t*       checkedWritePtr(PtrVal p, uint32_t off, uint32_t len);

    // Execute a callable with SIGSEGV -> TrapError protection when mode_ == MmapTlsf.
    template <typename Fn>
    decltype(auto) withMmapGuard(Fn&& fn) const {
        if (mode_ != MemoryMode::MmapTlsf) {
            return std::forward<Fn>(fn)();
        }
        return runWithMmapGuard(mmapBase_, kMmapReserveBytes, std::forward<Fn>(fn));
    }

private:
    template <typename T>
    T readPod(PtrVal p, uint32_t off) const {
        switch (mode_) {
            case MemoryMode::Packed32:
                return readPodPacked32<T>(blocks_.data(), static_cast<uint32_t>(blocks_.size()), p, off);
            case MemoryMode::SoftVAddr:
                return readPodSoftVAddr<T>(tlb_.data(), p, off);
            case MemoryMode::MmapTlsf: {
                T out{};
                withMmapGuard([&]() { out = readPodMmap<T>(mmapBase_, p, off); });
                return out;
            }
        }
        return T{};
    }

    template <typename T>
    void writePod(PtrVal p, uint32_t off, T val) {
        switch (mode_) {
            case MemoryMode::Packed32:
                writePodPacked32<T>(blocks_.data(), blockFlags_.data(), static_cast<uint32_t>(blocks_.size()), p, off, val);
                return;
            case MemoryMode::SoftVAddr:
                writePodSoftVAddr<T>(tlb_.data(), p, off, val);
                return;
            case MemoryMode::MmapTlsf:
                withMmapGuard([&]() { writePodMmap<T>(mmapBase_, p, off, val); });
                return;
        }
    }

    // SIGSEGV guard plumbing (implemented in memory_store.cpp)
    struct MmapGuardScope {
        MmapGuardScope(const uint8_t* base, size_t size);
        ~MmapGuardScope();
        sigjmp_buf* prevBuf  = nullptr;
        const uint8_t* prevBase = nullptr;
        size_t      prevSize = 0;
        sigjmp_buf  env{};
    };
    [[noreturn]] static void throwMmapFault();

    template <typename Fn>
    static decltype(auto) runWithMmapGuard(const uint8_t* base, size_t size, Fn&& fn) {
        MmapGuardScope guard(base, size);
        if (sigsetjmp(guard.env, 0) != 0) {
            throwMmapFault();
        }
        return std::forward<Fn>(fn)();
    }

    [[noreturn]] static void trapInvalidHandle(uint32_t id);
    [[noreturn]] static void trapFreedHandle(uint32_t id);
    [[noreturn]] static void trapOutOfBounds(uint32_t id, uint32_t off, uint32_t len, uint32_t size);
    [[noreturn]] static void trapReadOnlyHandle(uint32_t id);

    // ---- SoftVAddr 2-level page table helpers ----
    static constexpr uint32_t kFreedPageBit = 0x80000000u;
    uint32_t pageLookup(uint32_t vpage) const noexcept;
    void     pageMapRange(uint32_t startPage, uint32_t pageCount, uint32_t entry);
    void     tlbInvalidateRange(uint32_t startPage, uint32_t pageCount) noexcept;
    uint32_t allocVPages(uint32_t pageCount);
    void     freeVPages(uint32_t startPage, uint32_t pageCount);
    uint32_t resolveBlockIdExact(PtrVal p, const char* opName) const;

    // ---- MmapTlsf out-of-band TLSF helpers ----
    void      initMmapArena();
    void      destroyMmapArena() noexcept;
    void      mmapCommitUpTo(uint32_t endOffset);
    static void tlsfMapping(uint32_t size, uint32_t& fl, uint32_t& sl) noexcept;
    void      tlsfInsertFree(TlsfNode* node) noexcept;
    void      tlsfRemoveFree(TlsfNode* node) noexcept;
    TlsfNode* tlsfFindSuitable(uint32_t size) noexcept;
    PtrVal    mmapAllocImpl(uint32_t size);
    void      mmapFreeImpl(PtrVal p);
    PtrVal    mmapReallocImpl(PtrVal p, uint32_t newSize);

    static constexpr uint32_t kSmallBlockMax       = 256u;
    static constexpr size_t   kSmallPoolLimit      = 64u;
    static constexpr uint32_t kFrameArenaBytes     = 1024u * 1024u;
    static constexpr uint32_t kFrameArenaMaxSingle = 64u * 1024u;

    struct FrameEntry {
        uint32_t id      = 0;
        uint32_t prevTop = 0;
        bool     freed   = false;
    };

    void releaseFrameEntry(uint32_t id);

    MemoryMode mode_ = MemoryMode::SoftVAddr;

    // Packed32 & SoftVAddr block table
    std::vector<Block>         blocks_;
    std::vector<uint8_t>       blockFlags_;
    std::vector<uint32_t>      blockBases_;   // SoftVAddr: virtual base address per blockId
    std::vector<uint32_t>      blockPages_;   // SoftVAddr: virtual page count per blockId
    std::vector<uint32_t>      freeList_;
    std::vector<uint8_t*>      smallPool_;
    std::unique_ptr<uint8_t[]> frameArena_;
    uint32_t                   frameArenaTop_ = 0;
    std::vector<FrameEntry>    frameStack_;

    // SoftVAddr page table + direct-mapped L1 TLB
    std::vector<std::unique_ptr<uint32_t[]>> pageDir_;
    mutable std::array<SoftTlbEntry, kTlbSize> tlb_{};
    uint32_t                   nextVPage_ = kVAddrMinPage;
    std::vector<uint32_t>      freeSinglePages_;
    std::vector<std::pair<uint32_t, uint32_t>> freePageRuns_;

    // MmapTlsf state
    uint8_t*                   mmapBase_          = nullptr;
    uint32_t                   mmapStaticTop_     = kMmapStaticStart;
    uint32_t                   mmapHeapCommitted_ = kMmapHeapStart;
    uint32_t                   tlsfFlBitmap_      = 0;
    std::array<uint16_t, 32>   tlsfSlBitmap_{};
    std::array<std::array<TlsfNode*, 16>, 32> tlsfBlocks_{};
    TlsfNode*                  tlsfTailNode_      = nullptr;
    std::vector<std::unique_ptr<TlsfNode>> tlsfNodes_;
    std::unordered_map<uint32_t, TlsfNode*> mmapLiveMap_;
    std::unordered_map<uint32_t, uint32_t>  mmapStaticMap_; // base -> size (read-only static segments)

    uint32_t                   maxBlockSize_;
    size_t                     liveBlocks_          = 0;
    size_t                     liveBytes_           = 0;
    uint64_t                   totalAllocs_         = 0;
    uint64_t                   totalFrees_          = 0;
    uint64_t                   totalBytesAllocated_ = 0;
    size_t                     peakLiveBlocks_      = 0;
    size_t                     peakLiveBytes_       = 0;
};

} // namespace segmem
