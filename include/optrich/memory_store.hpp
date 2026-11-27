#pragma once

#include "optrich/types.hpp"

#include <cstdint>
#include <cstring>
#include <vector>

namespace optrich {

struct Block {
    uint8_t* data = nullptr; // nullptr when freed
    uint32_t size = 0;       // 0 when freed
};

static_assert(sizeof(Block) == 16, "Block descriptor should be 16 bytes on 64-bit");

class MemoryStore {
public:
    // Default cap per single block (256 MiB) to keep guest OOM traps deterministic.
    static constexpr uint32_t kDefaultMaxBlockSize = 256u * 1024u * 1024u;

    explicit MemoryStore(uint32_t maxBlockSize = kDefaultMaxBlockSize);
    ~MemoryStore();

    MemoryStore(const MemoryStore&) = delete;
    MemoryStore& operator=(const MemoryStore&) = delete;
    MemoryStore(MemoryStore&& other) noexcept;
    MemoryStore& operator=(MemoryStore&& other) noexcept;

    // Lifecycle & queries
    HandleId alloc(uint32_t size);
    void     free(HandleId id);
    HandleId realloc(HandleId id, uint32_t newSize);
    uint32_t byteLen(HandleId id) const;
    bool     isLive(HandleId id) const noexcept;

    // Raw byte access (for host & static data initialization)
    void readBytes(HandleId id, uint32_t off, void* dst, uint32_t len) const;
    void writeBytes(HandleId id, uint32_t off, const void* src, uint32_t len);

    // Typed loads (little-endian, unaligned-safe)
    uint8_t  readU8(HandleId id, uint32_t off) const     { return readPod<uint8_t>(id, off); }
    int8_t   readI8(HandleId id, uint32_t off) const     { return readPod<int8_t>(id, off); }
    uint16_t readU16(HandleId id, uint32_t off) const    { return readPod<uint16_t>(id, off); }
    int16_t  readI16(HandleId id, uint32_t off) const    { return readPod<int16_t>(id, off); }
    int32_t  readI32(HandleId id, uint32_t off) const    { return readPod<int32_t>(id, off); }
    int64_t  readI64(HandleId id, uint32_t off) const    { return readPod<int64_t>(id, off); }
    float    readF32(HandleId id, uint32_t off) const    { return readPod<float>(id, off); }
    double   readF64(HandleId id, uint32_t off) const    { return readPod<double>(id, off); }
    HandleId readHandle(HandleId id, uint32_t off) const { return readPod<HandleId>(id, off); }
    FuncRef  readFunc(HandleId id, uint32_t off) const   { return readPod<FuncRef>(id, off); }

    // Typed stores (little-endian, unaligned-safe)
    void writeU8(HandleId id, uint32_t off, uint8_t v)      { writePod<uint8_t>(id, off, v); }
    void writeU16(HandleId id, uint32_t off, uint16_t v)    { writePod<uint16_t>(id, off, v); }
    void writeI32(HandleId id, uint32_t off, int32_t v)     { writePod<int32_t>(id, off, v); }
    void writeI64(HandleId id, uint32_t off, int64_t v)     { writePod<int64_t>(id, off, v); }
    void writeF32(HandleId id, uint32_t off, float v)       { writePod<float>(id, off, v); }
    void writeF64(HandleId id, uint32_t off, double v)      { writePod<double>(id, off, v); }
    void writeHandle(HandleId id, uint32_t off, HandleId v) { writePod<HandleId>(id, off, v); }
    void writeFunc(HandleId id, uint32_t off, FuncRef v)    { writePod<FuncRef>(id, off, v); }

    // Bulk operations
    void    copy(HandleId dst, uint32_t dstOff, HandleId src, uint32_t srcOff, uint32_t len);
    void    fill(HandleId dst, uint32_t dstOff, uint8_t val, uint32_t len);
    int32_t cmp(HandleId a, uint32_t aOff, HandleId b, uint32_t bOff, uint32_t len) const;

    // Diagnostics
    size_t liveBlockCount() const noexcept { return liveBlocks_; }
    size_t liveBytes() const noexcept      { return liveBytes_; }
    size_t tableSize() const noexcept      { return blocks_.size(); }
    uint32_t maxBlockSize() const noexcept { return maxBlockSize_; }

    // 64-bit effective-address typed loads/stores (non-wrapping: uint64_t(addr) + offset)
    template <typename T>
    T readPodAt(HandleId id, uint64_t ea) const {
        const uint8_t* ptr = checkedReadPtr64(id, ea, static_cast<uint32_t>(sizeof(T)));
        T out;
        std::memcpy(&out, ptr, sizeof(T));
        return out;
    }

    template <typename T>
    void writePodAt(HandleId id, uint64_t ea, T val) {
        uint8_t* ptr = checkedWritePtr64(id, ea, static_cast<uint32_t>(sizeof(T)));
        std::memcpy(ptr, &val, sizeof(T));
    }

    // Fast inline checked accessors for the VM hot loop
    const Block& checkedBlock(HandleId id) const {
        if (id == kNullHandle || id >= blocks_.size()) [[unlikely]] {
            trapInvalidHandle(id);
        }
        const Block& blk = blocks_[id];
        if (blk.data == nullptr) [[unlikely]] {
            trapFreedHandle(id);
        }
        return blk;
    }

    const uint8_t* checkedReadPtr(HandleId id, uint32_t off, uint32_t len) const {
        const Block& blk = checkedBlock(id);
        if (off > blk.size || len > blk.size - off) [[unlikely]] {
            trapOutOfBounds(id, off, len, blk.size);
        }
        return blk.data + off;
    }

    const uint8_t* checkedReadPtr64(HandleId id, uint64_t ea, uint32_t len) const {
        const Block& blk = checkedBlock(id);
        if (ea > blk.size || len > blk.size - ea) [[unlikely]] {
            trapOutOfBounds(id, static_cast<uint32_t>(ea), len, blk.size);
        }
        return blk.data + ea;
    }

    uint8_t* checkedWritePtr(HandleId id, uint32_t off, uint32_t len) {
        if (id == kNullHandle || id >= blocks_.size()) [[unlikely]] {
            trapInvalidHandle(id);
        }
        Block& blk = blocks_[id];
        if (blk.data == nullptr) [[unlikely]] {
            trapFreedHandle(id);
        }
        if (off > blk.size || len > blk.size - off) [[unlikely]] {
            trapOutOfBounds(id, off, len, blk.size);
        }
        return blk.data + off;
    }

    uint8_t* checkedWritePtr64(HandleId id, uint64_t ea, uint32_t len) {
        if (id == kNullHandle || id >= blocks_.size()) [[unlikely]] {
            trapInvalidHandle(id);
        }
        Block& blk = blocks_[id];
        if (blk.data == nullptr) [[unlikely]] {
            trapFreedHandle(id);
        }
        if (ea > blk.size || len > blk.size - ea) [[unlikely]] {
            trapOutOfBounds(id, static_cast<uint32_t>(ea), len, blk.size);
        }
        return blk.data + ea;
    }

private:
    template <typename T>
    T readPod(HandleId id, uint32_t off) const {
        const uint8_t* ptr = checkedReadPtr(id, off, static_cast<uint32_t>(sizeof(T)));
        T out;
        std::memcpy(&out, ptr, sizeof(T));
        return out;
    }

    template <typename T>
    void writePod(HandleId id, uint32_t off, T val) {
        uint8_t* ptr = checkedWritePtr(id, off, static_cast<uint32_t>(sizeof(T)));
        std::memcpy(ptr, &val, sizeof(T));
    }

    [[noreturn]] static void trapInvalidHandle(HandleId id);
    [[noreturn]] static void trapFreedHandle(HandleId id);
    [[noreturn]] static void trapOutOfBounds(HandleId id, uint32_t off, uint32_t len, uint32_t size);

    std::vector<Block>    blocks_;
    std::vector<HandleId> freeList_;
    uint32_t              maxBlockSize_;
    size_t                liveBlocks_ = 0;
    size_t                liveBytes_  = 0;
};

} // namespace optrich
