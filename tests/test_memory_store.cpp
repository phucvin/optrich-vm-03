#include "segmem/memory_store.hpp"

#include <cassert>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <iostream>
#include <limits>
#include <string>
#include <vector>

using namespace segmem;

static int gPassed = 0;

#define EXPECT_TRUE(cond)                                                          \
    do {                                                                           \
        if (!(cond)) {                                                             \
            std::cerr << "FAIL " << __FILE__ << ":" << __LINE__                    \
                      << " expected true: " #cond "\n";                            \
            std::exit(1);                                                          \
        }                                                                          \
    } while (0)

#define EXPECT_EQ(a, b)                                                            \
    do {                                                                           \
        auto _va = (a);                                                            \
        auto _vb = (b);                                                            \
        if (!(_va == _vb)) {                                                       \
            std::cerr << "FAIL " << __FILE__ << ":" << __LINE__                    \
                      << " expected " #a " == " #b "\n";                           \
            std::exit(1);                                                          \
        }                                                                          \
    } while (0)

#define EXPECT_TRAP(expr)                                                          \
    do {                                                                           \
        bool _trapped = false;                                                     \
        try {                                                                      \
            (void)(expr);                                                          \
        } catch (const TrapError&) {                                               \
            _trapped = true;                                                       \
        }                                                                          \
        if (!_trapped) {                                                           \
            std::cerr << "FAIL " << __FILE__ << ":" << __LINE__                    \
                      << " expected TrapError for: " #expr "\n";                   \
            std::exit(1);                                                          \
        }                                                                          \
    } while (0)

#define RUN_TEST(fn)                                                               \
    do {                                                                           \
        fn();                                                                      \
        ++gPassed;                                                                 \
    } while (0)

static void testAllocZeroInitAndTypedRW() {
    MemoryStore mem;
    EXPECT_EQ(mem.liveBlockCount(), 0u);
    EXPECT_EQ(mem.liveBytes(), 0u);

    HandleId h = mem.alloc(64);
    EXPECT_TRUE(h != kNullHandle);
    EXPECT_EQ(mem.byteLen(h), 64u);
    EXPECT_EQ(mem.liveBlockCount(), 1u);
    EXPECT_EQ(mem.liveBytes(), 64u);

    // Zero-initialized
    for (uint32_t i = 0; i < 64; ++i) {
        EXPECT_EQ(mem.readU8(h, i), 0u);
    }

    // All typed loads/stores including unaligned offsets
    mem.writeU8(h, 0, 0xFF);
    EXPECT_EQ(mem.readU8(h, 0), 0xFFu);
    EXPECT_EQ(mem.readI8(h, 0), int8_t(-1));

    mem.writeU16(h, 1, 0xBEEF); // unaligned
    EXPECT_EQ(mem.readU16(h, 1), 0xBEEFu);
    EXPECT_EQ(mem.readI16(h, 1), static_cast<int16_t>(0xBEEF));

    mem.writeI32(h, 3, -123456789); // unaligned
    EXPECT_EQ(mem.readI32(h, 3), -123456789);

    mem.writeI64(h, 7, -0x0123456789ABCDEFL); // unaligned
    EXPECT_EQ(mem.readI64(h, 7), -0x0123456789ABCDEFL);

    mem.writeF32(h, 16, 3.25f);
    EXPECT_EQ(mem.readF32(h, 16), 3.25f);

    mem.writeF64(h, 24, -12345.6789);
    EXPECT_EQ(mem.readF64(h, 24), -12345.6789);

    mem.writeHandle(h, 32, 42);
    EXPECT_EQ(mem.readHandle(h, 32), 42u);

    mem.writeFunc(h, 36, 99);
    EXPECT_EQ(mem.readFunc(h, 36), 99u);

    // Raw bytes
    const char msg[] = "segmem-vm-01";
    mem.writeBytes(h, 40, msg, sizeof(msg));
    char out[sizeof(msg)] = {};
    mem.readBytes(h, 40, out, sizeof(msg));
    EXPECT_EQ(std::memcmp(msg, out, sizeof(msg)), 0);

    mem.free(h);
    EXPECT_EQ(mem.liveBlockCount(), 0u);
    EXPECT_EQ(mem.liveBytes(), 0u);
}

static void testZeroSizeAlloc() {
    MemoryStore mem;
    HandleId h = mem.alloc(0);
    EXPECT_TRUE(h != kNullHandle);
    EXPECT_TRUE(mem.isLive(h));
    EXPECT_EQ(mem.byteLen(h), 0u);

    // Any non-zero read/write traps
    EXPECT_TRAP(mem.readU8(h, 0));
    EXPECT_TRAP(mem.writeU8(h, 0, 1));
    EXPECT_TRAP(mem.readI32(h, 0));

    // Zero-length bulk ops at offset 0 are valid on live 0-byte block
    mem.fill(h, 0, 0xAA, 0);
    mem.copy(h, 0, h, 0, 0);
    EXPECT_EQ(mem.cmp(h, 0, h, 0, 0), 0);

    // Zero-length at offset > 0 traps
    EXPECT_TRAP(mem.fill(h, 1, 0, 0));

    // Can grow via realloc
    HandleId h2 = mem.realloc(h, 8);
    EXPECT_EQ(h2, h);
    EXPECT_EQ(mem.byteLen(h), 8u);
    EXPECT_EQ(mem.readI64(h, 0), 0);

    mem.free(h);
}

static void testBoundsChecksAndIntegerOverflow() {
    MemoryStore mem;
    HandleId h = mem.alloc(16);

    // Exact upper boundary succeeds
    mem.writeU8(h, 15, 0x77);
    EXPECT_EQ(mem.readU8(h, 15), 0x77u);
    mem.writeI32(h, 12, 0x11223344);
    EXPECT_EQ(mem.readI32(h, 12), 0x11223344);
    mem.writeI64(h, 8, 0x0102030405060708LL);
    EXPECT_EQ(mem.readI64(h, 8), 0x0102030405060708LL);

    // 1 byte past boundary traps
    EXPECT_TRAP(mem.readU8(h, 16));
    EXPECT_TRAP(mem.writeU8(h, 16, 1));
    EXPECT_TRAP(mem.readU16(h, 15));
    EXPECT_TRAP(mem.readI32(h, 13));
    EXPECT_TRAP(mem.readI64(h, 9));
    EXPECT_TRAP(mem.writeI64(h, 9, 0));

    // Integer-overflow offset checks (off + width wraps uint32_t)
    const uint32_t umax = std::numeric_limits<uint32_t>::max();
    EXPECT_TRAP(mem.readU8(h, umax));
    EXPECT_TRAP(mem.readI32(h, umax));
    EXPECT_TRAP(mem.readI32(h, umax - 2));
    EXPECT_TRAP(mem.readI64(h, umax - 4));
    EXPECT_TRAP(mem.writeI64(h, umax - 4, 0));

    // Bulk ops overflow checks
    EXPECT_TRAP(mem.fill(h, 8, 0, umax));
    EXPECT_TRAP(mem.fill(h, umax - 2, 0, 8));
    EXPECT_TRAP(mem.copy(h, 0, h, umax - 2, 8));
    EXPECT_TRAP(mem.copy(h, umax - 2, h, 0, 8));
    EXPECT_TRAP(mem.cmp(h, 0, h, 8, umax));
    EXPECT_TRAP(mem.cmp(h, 8, h, 0, 9));

    mem.free(h);
}

static void testNullAndForgedHandles() {
    MemoryStore mem;
    HandleId live = mem.alloc(16);

    const HandleId badIds[] = {
        kNullHandle,
        live + 0x100000u,
        999999u,
        std::numeric_limits<uint32_t>::max()
    };

    for (HandleId bad : badIds) {
        EXPECT_TRUE(!mem.isLive(bad));
        EXPECT_TRAP(mem.byteLen(bad));
        EXPECT_TRAP(mem.free(bad));
        EXPECT_TRAP(mem.realloc(bad, 16));
        EXPECT_TRAP(mem.readU8(bad, 0));
        EXPECT_TRAP(mem.writeU8(bad, 0, 1));
        EXPECT_TRAP(mem.readI32(bad, 0));
        EXPECT_TRAP(mem.writeI32(bad, 0, 1));
        EXPECT_TRAP(mem.fill(bad, 0, 0, 0));
        EXPECT_TRAP(mem.copy(bad, 0, live, 0, 0));
        EXPECT_TRAP(mem.copy(live, 0, bad, 0, 0));
        EXPECT_TRAP(mem.cmp(bad, 0, live, 0, 0));
        EXPECT_TRAP(mem.cmp(live, 0, bad, 0, 0));
    }

    mem.free(live);
}

static void testDoubleFreeUseAfterFreeAndRecycling() {
    MemoryStore mem;
    HandleId a = mem.alloc(32);
    HandleId b = mem.alloc(32);
    mem.writeI32(a, 0, 111);
    mem.writeI32(b, 0, 222);

    mem.free(a);
    EXPECT_TRUE(!mem.isLive(a));

    // Double-free traps
    EXPECT_TRAP(mem.free(a));

    // Use-after-free traps on every operation (including 0-length bulk ops)
    EXPECT_TRAP(mem.byteLen(a));
    EXPECT_TRAP(mem.realloc(a, 16));
    EXPECT_TRAP(mem.readU8(a, 0));
    EXPECT_TRAP(mem.writeU8(a, 0, 1));
    EXPECT_TRAP(mem.readI32(a, 0));
    EXPECT_TRAP(mem.fill(a, 0, 0, 0));
    EXPECT_TRAP(mem.copy(a, 0, b, 0, 0));
    EXPECT_TRAP(mem.copy(b, 0, a, 0, 0));
    EXPECT_TRAP(mem.cmp(a, 0, b, 0, 0));

    // ID recycling: next alloc reuses freed ID `a` with fresh zeroed memory
    HandleId c = mem.alloc(16);
    EXPECT_EQ(c, a);
    EXPECT_EQ(mem.byteLen(c), 16u);
    EXPECT_EQ(mem.readI32(c, 0), 0);
    // Out of bounds for new smaller size still traps (host-safe under ABA)
    EXPECT_TRAP(mem.readI32(c, 16));

    mem.free(c);
    mem.free(b);
    EXPECT_EQ(mem.liveBlockCount(), 0u);
    EXPECT_EQ(mem.liveBytes(), 0u);
}

static void testReallocPreservationAndGrowth() {
    MemoryStore mem;
    HandleId h = mem.alloc(16);
    for (uint32_t i = 0; i < 16; ++i) {
        mem.writeU8(h, i, static_cast<uint8_t>(i + 1));
    }

    // Grow: preserves existing bytes, zero-fills tail, preserves HandleId
    HandleId h2 = mem.realloc(h, 64);
    EXPECT_EQ(h2, h);
    EXPECT_EQ(mem.byteLen(h), 64u);
    EXPECT_EQ(mem.liveBytes(), 64u);
    for (uint32_t i = 0; i < 16; ++i) {
        EXPECT_EQ(mem.readU8(h, i), static_cast<uint8_t>(i + 1));
    }
    for (uint32_t i = 16; i < 64; ++i) {
        EXPECT_EQ(mem.readU8(h, i), 0u);
    }

    // Shrink: preserves prefix, old tail traps
    mem.realloc(h, 8);
    EXPECT_EQ(mem.byteLen(h), 8u);
    EXPECT_EQ(mem.liveBytes(), 8u);
    for (uint32_t i = 0; i < 8; ++i) {
        EXPECT_EQ(mem.readU8(h, i), static_cast<uint8_t>(i + 1));
    }
    EXPECT_TRAP(mem.readU8(h, 8));

    // Realloc to 0 keeps handle live with size 0
    mem.realloc(h, 0);
    EXPECT_TRUE(mem.isLive(h));
    EXPECT_EQ(mem.byteLen(h), 0u);
    EXPECT_TRAP(mem.readU8(h, 0));

    // Grow back from 0
    mem.realloc(h, 12);
    EXPECT_EQ(mem.byteLen(h), 12u);
    for (uint32_t i = 0; i < 12; ++i) {
        EXPECT_EQ(mem.readU8(h, i), 0u);
    }

    // Exceeding maxBlockSize traps without corrupting existing block
    MemoryStore limited(64);
    HandleId lh = limited.alloc(16);
    limited.writeI32(lh, 0, 0x12345678);
    EXPECT_TRAP(limited.alloc(65));
    EXPECT_TRAP(limited.realloc(lh, 65));
    EXPECT_EQ(limited.byteLen(lh), 16u);
    EXPECT_EQ(limited.readI32(lh, 0), 0x12345678);
}

static void testBulkCopyFillCmp() {
    MemoryStore mem;
    HandleId a = mem.alloc(16);
    HandleId b = mem.alloc(16);

    mem.fill(a, 0, 0x41, 16); // "AAAAAAAAAAAAAAAA"
    mem.fill(b, 0, 0x41, 16);
    EXPECT_EQ(mem.cmp(a, 0, b, 0, 16), 0);

    mem.writeU8(b, 10, 0x42);
    EXPECT_EQ(mem.cmp(a, 0, b, 0, 16), -1);
    EXPECT_EQ(mem.cmp(b, 0, a, 0, 16), 1);
    EXPECT_EQ(mem.cmp(a, 0, b, 0, 10), 0);

    // Overlapping forward and backward copy (memmove semantics)
    HandleId s = mem.alloc(10);
    const char init[] = "0123456789";
    mem.writeBytes(s, 0, init, 10);

    // Shift right by 2: "0101234567"
    mem.copy(s, 2, s, 0, 8);
    char buf[11] = {};
    mem.readBytes(s, 0, buf, 10);
    EXPECT_EQ(std::string(buf, 10), "0101234567");

    // Shift left by 2: "0123456767"
    mem.copy(s, 0, s, 2, 8);
    mem.readBytes(s, 0, buf, 10);
    EXPECT_EQ(std::string(buf, 10), "0123456767");

    // Cross-block copy
    mem.copy(a, 4, s, 0, 6);
    mem.readBytes(a, 4, buf, 6);
    EXPECT_EQ(std::string(buf, 6), "012345");
}

static void testFrameArenaLifoAndSafety() {
    MemoryStore mem;
    EXPECT_EQ(mem.frameArenaUsed(), 0u);

    // LIFO alloc/free reclaims arena back to 0
    HandleId f1 = mem.allocFrame(24);
    HandleId f2 = mem.allocFrame(40);
    EXPECT_TRUE(mem.frameArenaUsed() >= 64u);
    mem.writeI32(f1, 0, 12345);
    mem.writeI32(f2, 36, 67890);
    EXPECT_EQ(mem.readI32(f1, 0), 12345);
    EXPECT_EQ(mem.readI32(f2, 36), 67890);
    EXPECT_TRAP(mem.readI32(f2, 40)); // OOB on arena frame

    mem.freeFrame(f2);
    EXPECT_TRAP(mem.readI32(f2, 0));  // UAF on arena frame
    EXPECT_TRAP(mem.freeFrame(f2));   // Double-free on arena frame
    EXPECT_EQ(mem.readI32(f1, 0), 12345);

    mem.freeFrame(f1);
    EXPECT_EQ(mem.frameArenaUsed(), 0u);
    EXPECT_EQ(mem.liveBlockCount(), 0u);

    // Out-of-order free still reclaims once enclosing frame frees
    HandleId a = mem.allocFrame(32);
    HandleId b = mem.allocFrame(32);
    mem.freeFrame(a);
    EXPECT_TRAP(mem.readI32(a, 0));
    mem.freeFrame(b);
    EXPECT_EQ(mem.frameArenaUsed(), 0u);

    // Realloc on a frame handle promotes to heap/pool and releases arena slot
    HandleId r = mem.allocFrame(16);
    mem.writeI32(r, 0, 4242);
    r = mem.realloc(r, 64);
    EXPECT_EQ(mem.frameArenaUsed(), 0u);
    EXPECT_EQ(mem.byteLen(r), 64u);
    EXPECT_EQ(mem.readI32(r, 0), 4242);
    EXPECT_EQ(mem.readI32(r, 60), 0);
    mem.free(r);
    EXPECT_EQ(mem.liveBlockCount(), 0u);

    // Oversized frame falls back cleanly to heap
    HandleId big = mem.allocFrame(128u * 1024u);
    EXPECT_EQ(mem.frameArenaUsed(), 0u);
    EXPECT_EQ(mem.byteLen(big), 128u * 1024u);
    mem.freeFrame(big);
    EXPECT_EQ(mem.liveBlockCount(), 0u);
}

static void testCumulativeMemoryStats() {
    MemoryStore mem;
    MemoryStats st = mem.stats();
    EXPECT_EQ(st.liveBlocks, 0u);
    EXPECT_EQ(st.liveBytes, 0u);
    EXPECT_EQ(st.totalAllocs, 0u);
    EXPECT_EQ(st.totalFrees, 0u);
    EXPECT_EQ(st.totalBytesAllocated, 0u);
    EXPECT_EQ(st.peakLiveBlocks, 0u);
    EXPECT_EQ(st.peakLiveBytes, 0u);

    HandleId a = mem.alloc(100);
    HandleId b = mem.allocFrame(40);
    st = mem.stats();
    EXPECT_EQ(st.liveBlocks, 2u);
    EXPECT_EQ(st.liveBytes, 140u);
    EXPECT_EQ(st.totalAllocs, 2u);
    EXPECT_EQ(st.totalFrees, 0u);
    EXPECT_EQ(st.totalBytesAllocated, 140u);
    EXPECT_EQ(st.peakLiveBlocks, 2u);
    EXPECT_EQ(st.peakLiveBytes, 140u);

    // Growing realloc increases liveBytes, peakLiveBytes, and totalBytesAllocated
    a = mem.realloc(a, 300);
    st = mem.stats();
    EXPECT_EQ(st.liveBlocks, 2u);
    EXPECT_EQ(st.liveBytes, 340u);
    EXPECT_EQ(st.totalAllocs, 2u);
    EXPECT_EQ(st.totalBytesAllocated, 340u);
    EXPECT_EQ(st.peakLiveBytes, 340u);

    // Shrinking realloc decreases liveBytes without changing peak or totalBytesAllocated
    a = mem.realloc(a, 50);
    st = mem.stats();
    EXPECT_EQ(st.liveBytes, 90u);
    EXPECT_EQ(st.peakLiveBytes, 340u);
    EXPECT_EQ(st.totalBytesAllocated, 340u);

    mem.freeFrame(b);
    mem.free(a);
    st = mem.stats();
    EXPECT_EQ(st.liveBlocks, 0u);
    EXPECT_EQ(st.liveBytes, 0u);
    EXPECT_EQ(st.totalAllocs, 2u);
    EXPECT_EQ(st.totalFrees, 2u);
    EXPECT_EQ(st.peakLiveBlocks, 2u);
    EXPECT_EQ(st.peakLiveBytes, 340u);
    EXPECT_EQ(st.totalBytesAllocated, 340u);
}

static void testExternalSharedBuffersAndRevocation() {
    std::vector<uint8_t> hostRw = {10, 20, 30, 40, 50, 60, 70, 80};
    const std::vector<uint8_t> hostRo = {1, 2, 3, 4};

    {
        MemoryStore mem;
        HandleId rw = mem.attachExternal(hostRw.data(), static_cast<uint32_t>(hostRw.size()), false);
        HandleId ro = mem.attachExternalReadOnly(hostRo.data(), static_cast<uint32_t>(hostRo.size()));

        EXPECT_TRUE(mem.isLive(rw));
        EXPECT_TRUE(mem.isExternal(rw));
        EXPECT_TRUE(!mem.isReadOnly(rw));
        EXPECT_TRUE(mem.isExternal(ro));
        EXPECT_TRUE(mem.isReadOnly(ro));
        EXPECT_EQ(mem.byteLen(rw), 8u);
        EXPECT_EQ(mem.byteLen(ro), 4u);

        // Zero-copy read and write reflect directly in host buffer
        EXPECT_EQ(mem.readU8(rw, 2), 30u);
        mem.writeU8(rw, 2, 99);
        EXPECT_EQ(hostRw[2], 99u);
        hostRw[5] = 77;
        EXPECT_EQ(mem.readU8(rw, 5), 77u);

        // Read-only buffer allows reads and cmp, traps all writes
        EXPECT_EQ(mem.readU8(ro, 3), 4u);
        EXPECT_TRAP(mem.writeU8(ro, 0, 42));
        EXPECT_TRAP(mem.writeI32(ro, 0, 42));
        EXPECT_TRAP(mem.fill(ro, 0, 0, 4));
        EXPECT_TRAP(mem.copy(ro, 0, rw, 0, 4));
        // Reading FROM ro into rw succeeds
        mem.copy(rw, 0, ro, 0, 4);
        EXPECT_EQ(hostRw[0], 1u);
        EXPECT_EQ(hostRw[3], 4u);

        // Bounds checks still enforced
        EXPECT_TRAP(mem.readU8(rw, 8));
        EXPECT_TRAP(mem.readU8(ro, 4));

        // Guest free / realloc must trap on host-owned buffers
        EXPECT_TRAP(mem.free(rw));
        EXPECT_TRAP(mem.free(ro));
        EXPECT_TRAP(mem.realloc(rw, 16));
        EXPECT_TRAP(mem.realloc(ro, 8));
        EXPECT_TRUE(mem.isLive(rw));
        EXPECT_TRUE(mem.isLive(ro));

        // Detach revokes access cleanly without freeing host memory
        mem.detachExternal(rw);
        EXPECT_TRUE(!mem.isLive(rw));
        EXPECT_TRUE(!mem.isExternal(rw));
        EXPECT_TRAP(mem.readU8(rw, 0));
        EXPECT_TRAP(mem.writeU8(rw, 0, 1));
        EXPECT_TRAP(mem.detachExternal(rw));

        // Detaching a regular heap handle must trap
        HandleId heap = mem.alloc(16);
        EXPECT_TRAP(mem.detachExternal(heap));
        mem.free(heap);

        // Zero-length external buffer with nullptr works
        HandleId empty = mem.attachExternalReadOnly(nullptr, 0);
        EXPECT_EQ(mem.byteLen(empty), 0u);
        EXPECT_TRAP(mem.readU8(empty, 0));
        mem.detachExternal(empty);

        // Leave `ro` attached when MemoryStore destructs — must not std::free hostRo
    }

    // Host buffers remain valid and intact after MemoryStore destruction
    EXPECT_EQ(hostRo[3], 4u);
    EXPECT_EQ(hostRw[5], 77u);
}

static void testAllMemoryModes() {
    for (MemoryMode mode : {MemoryMode::Packed32, MemoryMode::SoftVAddr, MemoryMode::MmapTlsf}) {
        MemoryStore mem(mode);
        EXPECT_EQ(mem.mode(), mode);

        // Alloc, typed RW, ptrAdd, realloc, copy/fill/cmp, free
        PtrVal a = mem.alloc(64);
        PtrVal b = mem.alloc(64);
        EXPECT_TRUE(a != kNullPtr);
        EXPECT_TRUE(b != kNullPtr);
        EXPECT_TRUE(mem.isLive(a));
        EXPECT_EQ(mem.byteLen(a), 64u);

        mem.writeI32(a, 0, 111);
        mem.writeI64(mem.ptrAdd(a, 8), 0, 0x0102030405060708LL);
        EXPECT_EQ(mem.readI32(a, 0), 111);
        EXPECT_EQ(mem.readI64(a, 8), 0x0102030405060708LL);

        mem.copy(b, 0, a, 0, 16);
        EXPECT_EQ(mem.cmp(a, 0, b, 0, 16), 0);

        a = mem.realloc(a, 256);
        EXPECT_EQ(mem.byteLen(a), 256u);
        EXPECT_EQ(mem.readI32(a, 0), 111);
        EXPECT_EQ(mem.readI64(a, 8), 0x0102030405060708LL);
        EXPECT_EQ(mem.readU8(a, 200), 0u); // zero-initialized growth

        // Uniform zero-copy allocShared works across all 3 modes (including MmapTlsf)
        SharedBuffer sb = mem.allocShared(32);
        EXPECT_TRUE(sb.ptr != kNullPtr && sb.data != nullptr);
        sb.data[0] = 0x5A;
        EXPECT_EQ(mem.readU8(sb.ptr, 0), 0x5Au);
        mem.writeU8(sb.ptr, 1, 0xA5);
        EXPECT_EQ(sb.data[1], 0xA5u);

        // Immutable static data traps on write in all 3 modes (including PROT_READ in MmapTlsf)
        const uint8_t roBytes[8] = {10, 20, 30, 40, 50, 60, 70, 80};
        PtrVal ro = mem.allocReadOnlyData(roBytes, 8);
        EXPECT_EQ(mem.readU8(ro, 3), 40u);
        EXPECT_TRAP(mem.writeU8(ro, 0, 99));

        // Null / funcref-range dereference traps in all 3 modes (guard page 0 in MmapTlsf)
        EXPECT_TRAP(mem.readI32(kNullPtr, 0));
        EXPECT_TRAP(mem.readI32(16u, 0));

        // Double-free traps in all 3 modes
        mem.free(sb.ptr);
        EXPECT_TRAP(mem.free(sb.ptr));
        mem.free(a);
        mem.free(b);
    }
}

int main() {
    RUN_TEST(testAllocZeroInitAndTypedRW);
    RUN_TEST(testZeroSizeAlloc);
    RUN_TEST(testBoundsChecksAndIntegerOverflow);
    RUN_TEST(testNullAndForgedHandles);
    RUN_TEST(testDoubleFreeUseAfterFreeAndRecycling);
    RUN_TEST(testReallocPreservationAndGrowth);
    RUN_TEST(testBulkCopyFillCmp);
    RUN_TEST(testFrameArenaLifoAndSafety);
    RUN_TEST(testCumulativeMemoryStats);
    RUN_TEST(testExternalSharedBuffersAndRevocation);
    RUN_TEST(testAllMemoryModes);

    std::cout << "[Phase 1] All " << gPassed << " MemoryStore host-safety tests passed!\n";
    return 0;
}
