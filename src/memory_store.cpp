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
}

MemoryStore::~MemoryStore() {
    for (Block& b : blocks_) {
        std::free(b.data);
        b.data = nullptr;
        b.size = 0;
    }
    for (uint8_t* p : smallPool_) {
        std::free(p);
    }
    smallPool_.clear();
}

MemoryStore::MemoryStore(MemoryStore&& other) noexcept
    : blocks_(std::move(other.blocks_)),
      freeList_(std::move(other.freeList_)),
      smallPool_(std::move(other.smallPool_)),
      maxBlockSize_(other.maxBlockSize_),
      liveBlocks_(other.liveBlocks_),
      liveBytes_(other.liveBytes_) {
    other.blocks_.clear();
    other.blocks_.push_back(Block{nullptr, 0});
    other.freeList_.clear();
    other.smallPool_.clear();
    other.liveBlocks_ = 0;
    other.liveBytes_  = 0;
}

MemoryStore& MemoryStore::operator=(MemoryStore&& other) noexcept {
    if (this != &other) {
        for (Block& b : blocks_) {
            std::free(b.data);
        }
        for (uint8_t* p : smallPool_) {
            std::free(p);
        }
        blocks_       = std::move(other.blocks_);
        freeList_     = std::move(other.freeList_);
        smallPool_    = std::move(other.smallPool_);
        maxBlockSize_ = other.maxBlockSize_;
        liveBlocks_   = other.liveBlocks_;
        liveBytes_    = other.liveBytes_;

        other.blocks_.clear();
        other.blocks_.push_back(Block{nullptr, 0});
        other.freeList_.clear();
        other.smallPool_.clear();
        other.liveBlocks_ = 0;
        other.liveBytes_  = 0;
    }
    return *this;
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
    } else {
        if (blocks_.size() >= static_cast<size_t>(UINT32_MAX)) {
            std::free(ptr);
            throw TrapError("memory trap: handle table exhausted");
        }
        id = static_cast<HandleId>(blocks_.size());
        blocks_.push_back(Block{ptr, size});
    }

    ++liveBlocks_;
    liveBytes_ += size;
    return id;
}

void MemoryStore::free(HandleId id) {
    if (id == kNullHandle || id >= blocks_.size()) {
        trapInvalidHandle(id);
    }
    Block& blk = blocks_[id];
    if (blk.data == nullptr) {
        throw TrapError("memory trap: double-free on handle " + std::to_string(id));
    }

    if (blk.size <= kSmallBlockMax && smallPool_.size() < kSmallPoolLimit) {
        smallPool_.push_back(blk.data);
    } else {
        std::free(blk.data);
    }
    liveBytes_ -= blk.size;
    --liveBlocks_;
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
    if (newSize > maxBlockSize_) {
        throw TrapError("memory trap: realloc size " + std::to_string(newSize) +
                        " exceeds max block size " + std::to_string(maxBlockSize_));
    }

    const uint32_t oldSize = blk.size;
    uint8_t* newPtr = blk.data;
    if (oldSize <= kSmallBlockMax && newSize <= kSmallBlockMax) {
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
