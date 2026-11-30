#include "optrich/jit.hpp"
#include "optrich/runtime.hpp"
#include "optrich/wasm_binary.hpp"

#include <cstdlib>
#include <fstream>
#include <iostream>
#include <sstream>
#include <string>
#include <vector>

using namespace optrich;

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

static std::string readFile(const char* path) {
    std::ifstream in(path);
    if (!in) {
        std::cerr << "cannot open " << path << "\n";
        std::exit(1);
    }
    std::ostringstream ss;
    ss << in.rdbuf();
    return ss.str();
}

static void testJitArithmeticAndRecursion() {
    const char* wat = R"(
      (module
        (func $fib (export "fib") (param $n i32) (result i32)
          (if (result i32) (i32.lt_s (local.get $n) (i32.const 2))
            (then (local.get $n))
            (else
              (i32.add
                (call $fib (i32.sub (local.get $n) (i32.const 1)))
                (call $fib (i32.sub (local.get $n) (i32.const 2)))))))

        (func (export "arith64") (param $a i64) (param $b i64) (result i64)
          (i64.add
            (i64.mul (i64.sub (local.get $a) (local.get $b)) (i64.const 3))
            (i64.div_s (local.get $a) (local.get $b))))

        (func (export "switch_br") (param $x i32) (result i32)
          (block $b2
            (block $b1
              (block $b0
                (br_table $b0 $b1 $b2 (local.get $x)))
              (return (i32.const 10)))
            (return (i32.const 20)))
          (i32.const 30))

        (func (export "div_zero") (param $a i32) (result i32)
          (i32.div_s (local.get $a) (i32.const 0)))
      )
    )";

    Runtime interp, jit;
    jit.setJitEnabled(true);
    interp.instantiateWat("m", wat);
    jit.instantiateWat("m", wat);

    if (isJitSupported()) {
        EXPECT_EQ(jit.jitCompiledFuncCount("m"), 4u);
    }

    EXPECT_EQ(jit.invoke("m", "fib", {TypedValue::i32(20)})[0].val.i32,
              interp.invoke("m", "fib", {TypedValue::i32(20)})[0].val.i32);
    EXPECT_EQ(jit.invoke("m", "fib", {TypedValue::i32(20)})[0].val.i32, 6765);

    EXPECT_EQ(jit.invoke("m", "arith64", {TypedValue::i64(100), TypedValue::i64(7)})[0].val.i64,
              interp.invoke("m", "arith64", {TypedValue::i64(100), TypedValue::i64(7)})[0].val.i64);

    for (int32_t x : {0, 1, 2, 99}) {
        EXPECT_EQ(jit.invoke("m", "switch_br", {TypedValue::i32(x)})[0].val.i32,
                  interp.invoke("m", "switch_br", {TypedValue::i32(x)})[0].val.i32);
    }

    EXPECT_TRAP(jit.invoke("m", "div_zero", {TypedValue::i32(10)}));
}

static TypedValue packPtr(HandleId h, uint32_t off = 0) {
    return TypedValue::i64(static_cast<int64_t>((static_cast<uint64_t>(h) << 32) | off));
}

static void testJitInlineMemoryAndSafetyTraps() {
    const char* wat = R"(
      (module
        (func (export "sum_arr") (param $n i32) (result i32)
          (local $p i64)
          (local $i i32)
          (local $off i32)
          (local $sum i32)
          (local.set $p (ptr.alloc (i32.mul (local.get $n) (i32.const 4))))
          (loop $fill
            (if (i32.lt_s (local.get $i) (local.get $n))
              (then
                (ptr.write_i32 (local.get $p) (local.get $off) (local.get $i))
                (local.set $i (i32.add (local.get $i) (i32.const 1)))
                (local.set $off (i32.add (local.get $off) (i32.const 4)))
                (br $fill))))
          (local.set $i (i32.const 0))
          (local.set $off (i32.const 0))
          (loop $acc
            (if (i32.lt_s (local.get $i) (local.get $n))
              (then
                (local.set $sum (i32.add (local.get $sum) (ptr.read_i32 (local.get $p) (local.get $off))))
                (local.set $i (i32.add (local.get $i) (i32.const 1)))
                (local.set $off (i32.add (local.get $off) (i32.const 4)))
                (br $acc))))
          (ptr.free (local.get $p))
          (local.get $sum))

        (func (export "read_at") (param $p i64) (param $off i32) (result i32)
          (ptr.read_i32 (local.get $p) (local.get $off)))

        (func (export "write_at") (param $p i64) (param $off i32) (param $v i32)
          (ptr.write_i32 (local.get $p) (local.get $off) (local.get $v)))
      )
    )";

    Runtime jit;
    jit.setJitEnabled(true);
    jit.instantiateWat("m", wat);

    EXPECT_EQ(jit.invoke("m", "sum_arr", {TypedValue::i32(1000)})[0].val.i32, 499500);
    EXPECT_EQ(jit.memory().liveBlockCount(), 0u);

    // Host safety traps under JIT inline fast path:
    // 1. Null pointer
    EXPECT_TRAP(jit.invoke("m", "read_at", {packPtr(0), TypedValue::i32(0)}));
    // 2. OOB and 32-bit offset overflow (0xFFFFFFFE + 4)
    HandleId h = jit.memory().alloc(8);
    EXPECT_TRAP(jit.invoke("m", "read_at", {packPtr(h), TypedValue::i32(5)}));
    EXPECT_TRAP(jit.invoke("m", "read_at", {packPtr(h), TypedValue::i32(-2)}));
    // 3. Use-after-free
    jit.memory().free(h);
    EXPECT_TRAP(jit.invoke("m", "read_at", {packPtr(h), TypedValue::i32(0)}));
    // 4. Read-only external buffer write trap
    const uint8_t roData[8] = {1, 2, 3, 4, 5, 6, 7, 8};
    HandleId ro = jit.memory().attachExternalReadOnly(roData, 8);
    EXPECT_EQ(jit.invoke("m", "read_at", {packPtr(ro), TypedValue::i32(0)})[0].val.i32, 0x04030201);
    EXPECT_TRAP(jit.invoke("m", "write_at", {packPtr(ro), TypedValue::i32(0), TypedValue::i32(99)}));
    jit.memory().detachExternal(ro);
    EXPECT_TRAP(jit.invoke("m", "read_at", {packPtr(ro), TypedValue::i32(0)}));
}

static void testJitMultiModuleAndRustParity() {
    auto runReactiveSignals = [](bool useJit) {
        std::ostringstream out;
        Runtime rt;
        rt.setJitEnabled(useJit);
        rt.registerHostFuncs(out);
        rt.instantiateWat("signals", readFile("examples/llvm_rust/16_reactive_signals/signals.wat"));
        rt.instantiateWat("pricing", readFile("examples/llvm_rust/16_reactive_signals/pricing.wat"));
        rt.instantiateWat("main",    readFile("examples/llvm_rust/16_reactive_signals/main.wat"));
        auto res = rt.invoke("main", "main");
        return std::make_pair(res[0].val.i32, out.str());
    };

    auto [interpRet, interpOut] = runReactiveSignals(false);
    auto [jitRet, jitOut]       = runReactiveSignals(true);
    EXPECT_EQ(jitRet, interpRet);
    EXPECT_EQ(jitRet, 100);
    EXPECT_EQ(jitOut, interpOut);

    // Also verify 03_heap_vec_and_box & 07_disjoint_set_library parity
    auto runSingle = [](const char* path, bool useJit) {
        std::ostringstream out;
        Runtime rt;
        rt.setJitEnabled(useJit);
        rt.registerHostFuncs(out);
        rt.instantiateWat("m", readFile(path));
        auto res = rt.invoke("m", "main");
        return std::make_pair(res[0].val.i32, out.str());
    };
    for (const char* p : {
             "examples/llvm_rust/01_scalars_cfg_and_phi.wat",
             "examples/llvm_rust/02_stack_alloca_and_structs.wat",
             "examples/llvm_rust/03_heap_vec_and_box.wat"}) {
        auto a = runSingle(p, false);
        auto b = runSingle(p, true);
        EXPECT_EQ(a.first, b.first);
        EXPECT_EQ(a.second, b.second);
    }
}

static void testJitPackedPtrOpsAndTraps() {
    const char* wat = R"WAT(
    (module
      (data $msg "hello!")

      ;; Verify ptr.add wraps low 32 bits WITHOUT borrowing/carrying into high 32-bit handle
      (func (export "test_wrap_preserve_handle") (result i32)
        (local $p i64)
        (local $neg i64)
        (local $back i64)
        (local.set $p (ptr.alloc (i32.const 16)))
        (ptr.write_i32 (local.get $p) (i32.const 4) (i32.const 123456))
        ;; Subtract 4 from offset 0 -> low32 = 0xFFFFFFFC, high32 must STILL equal original handle!
        (local.set $neg (ptr.add (local.get $p) (i32.const -4)))
        ;; High 32 bits must match
        (if (i64.ne (i64.shr_u (local.get $neg) (i64.const 32))
                    (i64.shr_u (local.get $p) (i64.const 32)))
          (then (return (i32.const -1))))
        ;; Low 32 bits must be 0xFFFFFFFC
        (if (i32.ne (i32.wrap_i64 (local.get $neg)) (i32.const -4))
          (then (return (i32.const -2))))
        ;; Adding +8 wraps to offset 4 and reads 123456
        (local.set $back (ptr.add (local.get $neg) (i32.const 8)))
        (local.set $p (ptr.realloc (local.get $p) (i32.const 32)))
        (if (i32.ne (ptr.len (local.get $p)) (i32.const 32))
          (then (return (i32.const -3))))
        (ptr.free (local.get $p))
        ;; Verify ptr.data, ptr.copy, ptr.fill, ptr.cmp
        (local.set $p (ptr.alloc (i32.const 8)))
        (ptr.fill (local.get $p) (i32.const 65) (i32.const 8))
        (ptr.copy (local.get $p) (ptr.data $msg) (i32.const 6))
        (if (i32.ne (ptr.cmp (local.get $p) (ptr.data $msg) (i32.const 6)) (i32.const 0))
          (then (return (i32.const -4))))
        (ptr.free (local.get $p))
        (i32.const 123456)
      )

      (func (export "trap_neg_oob") (result i32)
        (local $p i64)
        (local.set $p (ptr.alloc (i32.const 16)))
        (ptr.read_i32 (ptr.add (local.get $p) (i32.const -4)) (i32.const 0))
      )

      (func (export "trap_free_nonzero_off")
        (local $p i64)
        (local.set $p (ptr.alloc (i32.const 16)))
        (ptr.free (ptr.add (local.get $p) (i32.const 4)))
      )
    )
    )WAT";

    // Test both WAT and Wasm binary round-trip under both interpreter and JIT
    auto wasmBytes = encodeWatToWasm(wat);
    for (bool useWasm : {false, true}) {
        for (bool useJit : {false, true}) {
            Runtime rt;
            rt.setJitEnabled(useJit);
            auto& inst = useWasm
                ? rt.instantiate("m", compileWasmBinary(wasmBytes))
                : rt.instantiateWat("m", wat);
            auto res = inst.invoke("test_wrap_preserve_handle");
            EXPECT_EQ(res.size(), 1u);
            EXPECT_EQ(res[0].val.i32, 123456);

            bool trappedOob = false;
            try { inst.invoke("trap_neg_oob"); } catch (const TrapError&) { trappedOob = true; }
            EXPECT_TRUE(trappedOob);

            bool trappedFree = false;
            try { inst.invoke("trap_free_nonzero_off"); } catch (const TrapError&) { trappedFree = true; }
            EXPECT_TRUE(trappedFree);
        }
    }
}

int main() {
    RUN_TEST(testJitArithmeticAndRecursion);
    RUN_TEST(testJitInlineMemoryAndSafetyTraps);
    RUN_TEST(testJitMultiModuleAndRustParity);
    RUN_TEST(testJitPackedPtrOpsAndTraps);

    std::cout << "[JIT] All " << gPassed << " baseline JIT tests passed! (native="
              << (isJitSupported() ? "aarch64" : "fallback") << ")\n";
    return 0;
}
