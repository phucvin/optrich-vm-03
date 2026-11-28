#pragma once

#include "optrich/types.hpp"

#include <cstdint>
#include <cstring>
#include <memory>
#include <vector>

namespace optrich {

struct Block {
    uint8_t* data = nullptr; // nullptr when freed
    uint32_t size = 0;       // 0 when freed
};

static_assert(sizeof(Block) == 16, "Block descriptor should be 16 bytes on 64-bit");

struct MemoryStats {
    size_t   liveBlocks          = 0;
    size_t   liveBytes           = 0;
    uint64_t totalAllocs         = 0;
    uint64_t totalFrees          = 0;
    uint64_t totalBytesAllocated = 0;
    size_t   peakLiveBlocks      = 0;
    size_t   peakLiveBytes       = 0;
};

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
    HandleId allocFrame(uint32_t size);
    void     freeFrame(HandleId id);
    HandleId realloc(HandleId id, uint32_t newSize);
    uint32_t byteLen(HandleId id) const;
    bool     isLive(HandleId id) const noexcept;

    // Host-owned zero-copy external buffers (never freed by guest or MemoryStore destructor)
    HandleId attachExternal(uint8_t* data, uint32_t size, bool readOnly = false);
    HandleId attachExternalReadOnly(const uint8_t* data, uint32_t size);
    void     detachExternal(HandleId id);
    bool     isExternal(HandleId id) const noexcept;
    bool     isReadOnly(HandleId id) const noexcept;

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

    // Low-level table accessors for the VM hot loop and baseline JIT inline bounds-check fast path.
    const Block*   blocksData() const noexcept     { return blocks_.data(); }
    uint32_t       blocksCount() const noexcept    { return static_cast<uint32_t>(blocks_.size()); }
    const uint8_t* blockFlagsData() const noexcept { return blockFlags_.data(); }
    static constexpr uint8_t kReadOnlyFlagBit = 2; // bit index of kFlagReadOnly

    // Fast cached-table typed loads/stores for the VM hot loop (2 hot-path branches for reads,
    // 2 + read-only flag for writes; single cold trap helper preserves exact trap messages).
    template <typename T>
    T readPodFast(const Block* blocks, uint32_t blockCount, HandleId id, uint32_t off) const {
        if (id >= blockCount) [[unlikely]] {
            trapInvalidHandle(id);
        }
        const Block& blk = blocks[id];
        if (static_cast<uint64_t>(off) + sizeof(T) > blk.size) [[unlikely]] {
            trapReadAccess(id, off, static_cast<uint32_t>(sizeof(T)));
        }
        T out;
        std::memcpy(&out, blk.data + off, sizeof(T));
        return out;
    }

    template <typename T>
    void writePodFast(const Block* blocks, const uint8_t* blockFlags, uint32_t blockCount,
                      HandleId id, uint32_t off, T val) const {
        if (id >= blockCount) [[unlikely]] {
            trapInvalidHandle(id);
        }
        const Block& blk = blocks[id];
        if (static_cast<uint64_t>(off) + sizeof(T) > blk.size ||
            (blockFlags[id] & kFlagReadOnly) != 0) [[unlikely]] {
            trapWriteAccess(id, off, static_cast<uint32_t>(sizeof(T)));
        }
        std::memcpy(blk.data + off, &val, sizeof(T));
    }

    // Fast inline checked accessors (used by zero-length bulk ops and JIT slow-path traps)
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

    uint8_t* checkedWritePtr(HandleId id, uint32_t off, uint32_t len) {
        if (id == kNullHandle || id >= blocks_.size()) [[unlikely]] {
            trapInvalidHandle(id);
        }
        Block& blk = blocks_[id];
        if (blk.data == nullptr) [[unlikely]] {
            trapFreedHandle(id);
        }
        if (blockFlags_[id] & kFlagReadOnly) [[unlikely]] {
            trapReadOnlyHandle(id);
        }
        if (off > blk.size || len > blk.size - off) [[unlikely]] {
            trapOutOfBounds(id, off, len, blk.size);
        }
        return blk.data + off;
    }

private:
    static constexpr uint8_t kFlagFrame    = 1u << 0;
    static constexpr uint8_t kFlagExternal = 1u << 1;
    static constexpr uint8_t kFlagReadOnly = 1u << 2;

    template <typename T>
    T readPod(HandleId id, uint32_t off) const {
        return readPodFast<T>(blocks_.data(), static_cast<uint32_t>(blocks_.size()), id, off);
    }

    template <typename T>
    void writePod(HandleId id, uint32_t off, T val) {
        writePodFast<T>(blocks_.data(), blockFlags_.data(), static_cast<uint32_t>(blocks_.size()), id, off, val);
    }

    [[noreturn]] void trapReadAccess(HandleId id, uint32_t off, uint32_t len) const;
    [[noreturn]] void trapWriteAccess(HandleId id, uint32_t off, uint32_t len) const;
    [[noreturn]] static void trapInvalidHandle(HandleId id);
    [[noreturn]] static void trapFreedHandle(HandleId id);
    [[noreturn]] static void trapOutOfBounds(HandleId id, uint32_t off, uint32_t len, uint32_t size);
    [[noreturn]] static void trapReadOnlyHandle(HandleId id);

    static constexpr uint32_t kSmallBlockMax       = 256u;
    static constexpr size_t   kSmallPoolLimit      = 64u;
    static constexpr uint32_t kFrameArenaBytes     = 1024u * 1024u;
    static constexpr uint32_t kFrameArenaMaxSingle = 64u * 1024u;

    struct FrameEntry {
        HandleId id      = kNullHandle;
        uint32_t prevTop = 0;
        bool     freed   = false;
    };

    void releaseFrameEntry(HandleId id);

    std::vector<Block>         blocks_;
    std::vector<uint8_t>       blockFlags_;
    std::vector<HandleId>      freeList_;
    std::vector<uint8_t*>      smallPool_;
    std::unique_ptr<uint8_t[]> frameArena_;
    uint32_t                   frameArenaTop_ = 0;
    std::vector<FrameEntry>    frameStack_;
    uint32_t                   maxBlockSize_;
    size_t                     liveBlocks_          = 0;
    size_t                     liveBytes_           = 0;
    uint64_t                   totalAllocs_         = 0;
    uint64_t                   totalFrees_          = 0;
    uint64_t                   totalBytesAllocated_ = 0;
    size_t                     peakLiveBlocks_      = 0;
    size_t                     peakLiveBytes_       = 0;
};

} // namespace optrich
