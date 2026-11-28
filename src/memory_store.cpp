#include "optrich/memory_store.hpp"

#include <algorithm>
#include <cstdlib>
#include <cstring>
#include <string>

namespace optrich {

MemoryStore::MemoryStore(uint32_t maxBlockSize)
    : maxBlockSize_(maxBlockSize) {
    // Index 0 is the reserved null sentinel.
    blocks_.push_back(Block{nullptr, 0});
    blockFlags_.push_back(0);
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
}

MemoryStore::MemoryStore(MemoryStore&& other) noexcept
    : blocks_(std::move(other.blocks_)),
      blockFlags_(std::move(other.blockFlags_)),
      freeList_(std::move(other.freeList_)),
      smallPool_(std::move(other.smallPool_)),
      frameArena_(std::move(other.frameArena_)),
      frameArenaTop_(other.frameArenaTop_),
      frameStack_(std::move(other.frameStack_)),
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
    other.freeList_.clear();
    other.smallPool_.clear();
    other.frameArenaTop_ = 0;
    other.frameStack_.clear();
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
        blocks_              = std::move(other.blocks_);
        blockFlags_          = std::move(other.blockFlags_);
        freeList_            = std::move(other.freeList_);
        smallPool_           = std::move(other.smallPool_);
        frameArena_          = std::move(other.frameArena_);
        frameArenaTop_       = other.frameArenaTop_;
        frameStack_          = std::move(other.frameStack_);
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
        other.freeList_.clear();
        other.smallPool_.clear();
        other.frameArenaTop_ = 0;
        other.frameStack_.clear();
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

void MemoryStore::trapReadAccess(HandleId id, uint32_t off, uint32_t len) const {
    if (id == kNullHandle || id >= blocks_.size()) {
        trapInvalidHandle(id);
    }
    const Block& blk = blocks_[id];
    if (blk.data == nullptr) {
        trapFreedHandle(id);
    }
    trapOutOfBounds(id, off, len, blk.size);
}

void MemoryStore::trapWriteAccess(HandleId id, uint32_t off, uint32_t len) const {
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

void MemoryStore::trapInvalidHandle(HandleId id) {
    if (id == kNullHandle) {
        throw TrapError("memory trap: null handle dereference");
    }
    throw TrapError("memory trap: invalid handle id " + std::to_string(id));
}

void MemoryStore::trapFreedHandle(HandleId id) {
    throw TrapError("memory trap: use-after-free on handle " + std::to_string(id));
}

void MemoryStore::trapOutOfBounds(HandleId id, uint32_t off, uint32_t len, uint32_t size) {
    throw TrapError("memory trap: out-of-bounds access on handle " + std::to_string(id) +
                    " (off=" + std::to_string(off) + ", len=" + std::to_string(len) +
                    ", size=" + std::to_string(size) + ")");
}

void MemoryStore::trapReadOnlyHandle(HandleId id) {
    throw TrapError("memory trap: write to read-only handle " + std::to_string(id));
}

HandleId MemoryStore::alloc(uint32_t size) {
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

    HandleId id = kNullHandle;
    if (!freeList_.empty()) {
        id = freeList_.back();
        freeList_.pop_back();
        blocks_[id] = Block{ptr, size};
        blockFlags_[id] = 0;
    } else {
        if (blocks_.size() >= static_cast<size_t>(UINT32_MAX)) {
            std::free(ptr);
            throw TrapError("memory trap: handle table exhausted");
        }
        id = static_cast<HandleId>(blocks_.size());
        blocks_.push_back(Block{ptr, size});
        blockFlags_.push_back(0);
    }

    ++liveBlocks_;
    liveBytes_ += size;
    ++totalAllocs_;
    totalBytesAllocated_ += size;
    if (liveBlocks_ > peakLiveBlocks_) peakLiveBlocks_ = liveBlocks_;
    if (liveBytes_ > peakLiveBytes_) peakLiveBytes_ = liveBytes_;
    return id;
}

HandleId MemoryStore::allocFrame(uint32_t size) {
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

        HandleId id = kNullHandle;
        if (!freeList_.empty()) {
            id = freeList_.back();
            freeList_.pop_back();
            blocks_[id] = Block{ptr, size};
            blockFlags_[id] = kFlagFrame;
        } else {
            if (blocks_.size() >= static_cast<size_t>(UINT32_MAX)) {
                frameArenaTop_ = prevTop;
                throw TrapError("memory trap: handle table exhausted");
            }
            id = static_cast<HandleId>(blocks_.size());
            blocks_.push_back(Block{ptr, size});
            blockFlags_.push_back(kFlagFrame);
        }

        frameStack_.push_back(FrameEntry{id, prevTop, false});
        ++liveBlocks_;
        liveBytes_ += size;
        ++totalAllocs_;
        totalBytesAllocated_ += size;
        if (liveBlocks_ > peakLiveBlocks_) peakLiveBlocks_ = liveBlocks_;
        if (liveBytes_ > peakLiveBytes_) peakLiveBytes_ = liveBytes_;
        return id;
    }

    // Fallback to general heap/pool allocation for very large frames or deep recursion
    return alloc(size);
}

void MemoryStore::freeFrame(HandleId id) {
    free(id);
}

void MemoryStore::releaseFrameEntry(HandleId id) {
    if (!frameStack_.empty() && frameStack_.back().id == id) {
        frameArenaTop_ = frameStack_.back().prevTop;
        frameStack_.pop_back();
        while (!frameStack_.empty() && frameStack_.back().freed) {
            frameArenaTop_ = frameStack_.back().prevTop;
            frameStack_.pop_back();
        }
        return;
    }
    // Out-of-order free: mark deferred until enclosing frames pop
    for (auto it = frameStack_.rbegin(); it != frameStack_.rend(); ++it) {
        if (it->id == id && !it->freed) {
            it->freed = true;
            return;
        }
    }
}

void MemoryStore::free(HandleId id) {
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
    liveBytes_ -= blk.size;
    --liveBlocks_;
    ++totalFrees_;
    blk.data = nullptr;
    blk.size = 0;
    freeList_.push_back(id);
}

HandleId MemoryStore::realloc(HandleId id, uint32_t newSize) {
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
        // Promote arena-backed frame block to a heap/pool buffer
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
        // Backing buffer is already kSmallBlockMax bytes; resize in place!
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
    return id;
}

uint32_t MemoryStore::byteLen(HandleId id) const {
    return checkedBlock(id).size;
}

bool MemoryStore::isLive(HandleId id) const noexcept {
    return id > kNullHandle && id < blocks_.size() && blocks_[id].data != nullptr;
}

HandleId MemoryStore::attachExternal(uint8_t* data, uint32_t size, bool readOnly) {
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

    HandleId id = kNullHandle;
    if (!freeList_.empty()) {
        id = freeList_.back();
        freeList_.pop_back();
        blocks_[id] = Block{ptr, size};
        blockFlags_[id] = flags;
    } else {
        if (blocks_.size() >= static_cast<size_t>(UINT32_MAX)) {
            throw TrapError("memory trap: handle table exhausted");
        }
        id = static_cast<HandleId>(blocks_.size());
        blocks_.push_back(Block{ptr, size});
        blockFlags_.push_back(flags);
    }

    ++liveBlocks_;
    liveBytes_ += size;
    ++totalAllocs_;
    totalBytesAllocated_ += size;
    if (liveBlocks_ > peakLiveBlocks_) peakLiveBlocks_ = liveBlocks_;
    if (liveBytes_ > peakLiveBytes_) peakLiveBytes_ = liveBytes_;
    return id;
}

HandleId MemoryStore::attachExternalReadOnly(const uint8_t* data, uint32_t size) {
    return attachExternal(const_cast<uint8_t*>(data), size, true);
}

void MemoryStore::detachExternal(HandleId id) {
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

    liveBytes_ -= blk.size;
    --liveBlocks_;
    ++totalFrees_;
    blk.data = nullptr;
    blk.size = 0;
    blockFlags_[id] = 0;
    freeList_.push_back(id);
}

bool MemoryStore::isExternal(HandleId id) const noexcept {
    return isLive(id) && (blockFlags_[id] & kFlagExternal) != 0;
}

bool MemoryStore::isReadOnly(HandleId id) const noexcept {
    return isLive(id) && (blockFlags_[id] & kFlagReadOnly) != 0;
}

void MemoryStore::readBytes(HandleId id, uint32_t off, void* dst, uint32_t len) const {
    const uint8_t* ptr = checkedReadPtr(id, off, len);
    if (len > 0) {
        std::memcpy(dst, ptr, len);
    }
}

void MemoryStore::writeBytes(HandleId id, uint32_t off, const void* src, uint32_t len) {
    uint8_t* ptr = checkedWritePtr(id, off, len);
    if (len > 0) {
        std::memcpy(ptr, src, len);
    }
}

void MemoryStore::copy(HandleId dst, uint32_t dstOff, HandleId src, uint32_t srcOff, uint32_t len) {
    uint8_t*       dstPtr = checkedWritePtr(dst, dstOff, len);
    const uint8_t* srcPtr = checkedReadPtr(src, srcOff, len);
    if (len > 0) {
        std::memmove(dstPtr, srcPtr, len);
    }
}

void MemoryStore::fill(HandleId dst, uint32_t dstOff, uint8_t val, uint32_t len) {
    uint8_t* dstPtr = checkedWritePtr(dst, dstOff, len);
    if (len > 0) {
        std::memset(dstPtr, val, len);
    }
}

int32_t MemoryStore::cmp(HandleId a, uint32_t aOff, HandleId b, uint32_t bOff, uint32_t len) const {
    const uint8_t* aPtr = checkedReadPtr(a, aOff, len);
    const uint8_t* bPtr = checkedReadPtr(b, bOff, len);
    if (len == 0) {
        return 0;
    }
    int r = std::memcmp(aPtr, bPtr, len);
    return r < 0 ? -1 : (r > 0 ? 1 : 0);
}

} // namespace optrich
