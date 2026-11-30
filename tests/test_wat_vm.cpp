#include "optrich/compiler.hpp"
#include "optrich/vm.hpp"
#include "optrich/wasm_binary.hpp"

#include <cmath>
#include <cstdint>
#include <cstdlib>
#include <iostream>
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

#define EXPECT_COMPILE_ERROR(watSrc)                                               \
    do {                                                                           \
        bool _failed = false;                                                      \
        try {                                                                      \
            (void)compileWat(watSrc);                                              \
        } catch (const CompileError&) {                                            \
            _failed = true;                                                        \
        }                                                                          \
        if (!_failed) {                                                            \
            std::cerr << "FAIL " << __FILE__ << ":" << __LINE__                    \
                      << " expected CompileError\n";                               \
            std::exit(1);                                                          \
        }                                                                          \
    } while (0)

#define RUN_TEST(fn)                                                               \
    do {                                                                           \
        fn();                                                                      \
        ++gPassed;                                                                 \
    } while (0)

static void testArithmeticAndNumericTypes() {
    const char* wat = R"(
    (module
      ;; line comment
      (; nested (; block ;) comment ;)
      (func (export "arith_i32") (param $a i32) (param $b i32) (result i32)
        (i32.add (i32.mul (local.get $a) (local.get $b))
                 (i32.sub (local.get $a) (local.get $b))))

      (func (export "arith_i64") (param $a i64) (param $b i64) (result i64)
        local.get $a
        local.get $b
        i64.mul
        i64.const 10000000000
        i64.add)

      (func (export "arith_f64") (param $x f64) (param $y f64) (result f64)
        (f64.sqrt (f64.add (f64.mul (local.get $x) (local.get $x))
                           (f64.mul (local.get $y) (local.get $y)))))

      (func (export "conv") (param $x i32) (result i32)
        (i32.trunc_f64_s (f64.add (f64.convert_i32_s (local.get $x)) (f64.const 2.9))))

      (func (export "div_s") (param $a i32) (param $b i32) (result i32)
        (i32.div_s (local.get $a) (local.get $b)))

      (func (export "rem_s") (param $a i32) (param $b i32) (result i32)
        (i32.rem_s (local.get $a) (local.get $b)))
    )
    )";

    CompiledModule mod = compileWat(wat);
    MemoryStore mem;
    ModuleInstance inst(mem, mod);

    auto r1 = inst.invoke("arith_i32", {TypedValue::i32(7), TypedValue::i32(3)});
    EXPECT_EQ(r1.size(), 1u);
    EXPECT_EQ(r1[0].val.i32, 25); // 21 + 4

    auto r2 = inst.invoke("arith_i64", {TypedValue::i64(100000), TypedValue::i64(200000)});
    EXPECT_EQ(r2[0].val.i64, 30000000000LL);

    auto r3 = inst.invoke("arith_f64", {TypedValue::f64(3.0), TypedValue::f64(4.0)});
    EXPECT_EQ(r3[0].val.f64, 5.0);

    auto r4 = inst.invoke("conv", {TypedValue::i32(10)});
    EXPECT_EQ(r4[0].val.i32, 12);

    // Wasm div/rem traps & edge cases
    EXPECT_TRAP(inst.invoke("div_s", {TypedValue::i32(10), TypedValue::i32(0)}));
    EXPECT_TRAP(inst.invoke("div_s", {TypedValue::i32(INT32_MIN), TypedValue::i32(-1)}));
    auto r5 = inst.invoke("rem_s", {TypedValue::i32(INT32_MIN), TypedValue::i32(-1)});
    EXPECT_EQ(r5[0].val.i32, 0);
}

static void testControlFlowRecursionAndMultiValue() {
    const char* wat = R"(
    (module
      ;; Recursive Fibonacci
      (func $fib (export "fib") (param $n i32) (result i32)
        (if (result i32) (i32.le_s (local.get $n) (i32.const 1))
          (then (local.get $n))
          (else
            (i32.add
              (call $fib (i32.sub (local.get $n) (i32.const 1)))
              (call $fib (i32.sub (local.get $n) (i32.const 2)))))))

      ;; br_table switch
      (func (export "switch_test") (param $x i32) (result i32)
        (block $d
          (block $b2
            (block $b1
              (block $b0
                (br_table $b0 $b1 $b2 $d (local.get $x))
              )
              (return (i32.const 10))
            )
            (return (i32.const 20))
          )
          (return (i32.const 30))
        )
        (i32.const 99)
      )

      ;; Multi-value return modeling a fat slice (ptr, len)
      (func $make_slice (export "make_slice") (param $size i32) (param $off i32) (result ptr i32)
        (local $p ptr)
        (local.set $p (ptr.alloc (local.get $size)))
        (local.get $p)
        (local.get $off))

      (func (export "use_multi_value") (result i32)
        (local $p ptr)
        (local $off i32)
        ;; Multi-value call pushes (ptr, i32); pop offset first, then ptr
        (call $make_slice (i32.const 32) (i32.const 12))
        (local.set $off)
        (local.set $p)
        (ptr.write_i32 (local.get $p) (local.get $off) (i32.const 777))
        (local.set $off (ptr.read_i32 (local.get $p) (local.get $off)))
        (ptr.free (local.get $p))
        (local.get $off))
    )
    )";

    CompiledModule mod = compileWat(wat);
    MemoryStore mem;
    ModuleInstance inst(mem, mod);

    EXPECT_EQ(inst.invoke("fib", {TypedValue::i32(10)})[0].val.i32, 55);
    EXPECT_EQ(inst.invoke("switch_test", {TypedValue::i32(0)})[0].val.i32, 10);
    EXPECT_EQ(inst.invoke("switch_test", {TypedValue::i32(1)})[0].val.i32, 20);
    EXPECT_EQ(inst.invoke("switch_test", {TypedValue::i32(2)})[0].val.i32, 30);
    EXPECT_EQ(inst.invoke("switch_test", {TypedValue::i32(9)})[0].val.i32, 99);

    auto ptr = inst.invoke("make_slice", {TypedValue::i32(64), TypedValue::i32(16)});
    EXPECT_EQ(ptr.size(), 2u);
    EXPECT_EQ(ptr[0].type, ValType::Ptr);
    EXPECT_EQ(ptr[1].type, ValType::I32);
    HandleId h = static_cast<HandleId>(ptr[0].val.u64 >> 32);
    EXPECT_TRUE(h != kNullHandle);
    EXPECT_EQ(ptr[1].val.i32, 16);
    mem.free(h);

    EXPECT_EQ(inst.invoke("use_multi_value")[0].val.i32, 777);
    EXPECT_EQ(mem.liveBlockCount(), 0u);
}

static void testDataSegmentsGlobalsAndStart() {
    const char* wat = R"(
    (module
      (data $greeting "hello\00world")
      (global $counter (export "counter") (mut i32) (i32.const 10))
      (global $g_str ptr (ptr.data $greeting))

      (func $init
        (global.set $counter (i32.add (global.get $counter) (i32.const 5))))
      (start $init)

      (func (export "greeting_len") (result i32)
        (ptr.len (global.get $g_str)))

      (func (export "greeting_byte") (param $i i32) (result i32)
        (ptr.read_u8 (ptr.data $greeting) (local.get $i)))
    )
    )";

    CompiledModule mod = compileWat(wat);
    MemoryStore mem;
    ModuleInstance inst(mem, mod);

    EXPECT_EQ(inst.getGlobal("counter").val.i32, 15);
    EXPECT_EQ(inst.invoke("greeting_len")[0].val.i32, 11);
    EXPECT_EQ(inst.invoke("greeting_byte", {TypedValue::i32(0)})[0].val.i32, 'h');
    EXPECT_EQ(inst.invoke("greeting_byte", {TypedValue::i32(5)})[0].val.i32, 0);
    EXPECT_EQ(inst.invoke("greeting_byte", {TypedValue::i32(6)})[0].val.i32, 'w');
}

static void testMemOpcodesAndTraps() {
    const char* wat = R"(
    (module
      (func (export "mem_roundtrip") (result i32)
        (local $a ptr)
        (local $b ptr)
        (local $ok i32)
        (local.set $a (ptr.alloc (i32.const 32)))
        (local.set $b (ptr.alloc (i32.const 32)))

        (ptr.write_u8  (local.get $a) (i32.const 0) (i32.const 250))
        (ptr.write_u16 (local.get $a) (i32.const 2) (i32.const 65000))
        (ptr.write_i32 (local.get $a) (i32.const 4) (i32.const -42))
        (ptr.write_i64 (local.get $a) (i32.const 8) (i64.const 1234567890123))
        (ptr.write_f32 (local.get $a) (i32.const 16) (f32.const 1.5))
        (ptr.write_f64 (local.get $a) (i32.const 24) (f64.const 9.25))

        ;; Copy a -> b and compare
        (ptr.copy (local.get $b) (local.get $a) (i32.const 32))
        (local.set $ok (i32.eqz (ptr.cmp (local.get $a) (local.get $b) (i32.const 32))))

        ;; Verify signed/unsigned reads
        (if (i32.ne (ptr.read_i8 (local.get $b) (i32.const 0)) (i32.const -6))
          (then (local.set $ok (i32.const 0))))
        (if (i32.ne (ptr.read_i32 (local.get $b) (i32.const 4)) (i32.const -42))
          (then (local.set $ok (i32.const 0))))

        ;; Realloc growth & fill
        (local.set $a (ptr.realloc (local.get $a) (i32.const 64)))
        (if (i32.ne (ptr.len (local.get $a)) (i32.const 64))
          (then (local.set $ok (i32.const 0))))
        (ptr.fill (ptr.add (local.get $a) (i32.const 32)) (i32.const 7) (i32.const 16))
        (if (i32.ne (ptr.read_u8 (local.get $a) (i32.const 40)) (i32.const 7))
          (then (local.set $ok (i32.const 0))))

        ;; Null & equality checks
        (if (i32.eqz (ptr.is_null (ptr.null)))
          (then (local.set $ok (i32.const 0))))
        (if (ptr.eq (local.get $a) (local.get $b))
          (then (local.set $ok (i32.const 0))))
        (if (i32.eqz (ptr.eq (local.get $a) (local.get $a)))
          (then (local.set $ok (i32.const 0))))

        (ptr.free (local.get $a))
        (ptr.free (local.get $b))
        (local.get $ok))

      (func (export "trap_uaf") (result i32)
        (local $p ptr)
        (local.set $p (ptr.alloc (i32.const 8)))
        (ptr.free (local.get $p))
        (ptr.read_i32 (local.get $p) (i32.const 0)))

      (func (export "trap_double_free")
        (local $p ptr)
        (local.set $p (ptr.alloc (i32.const 8)))
        (ptr.free (local.get $p))
        (ptr.free (local.get $p)))

      (func (export "trap_oob") (result i32)
        (local $p ptr)
        (local.set $p (ptr.alloc (i32.const 4)))
        (ptr.read_i32 (local.get $p) (i32.const 4)))
    )
    )";

    CompiledModule mod = compileWat(wat);
    MemoryStore mem;
    ModuleInstance inst(mem, mod);

    EXPECT_EQ(inst.invoke("mem_roundtrip")[0].val.i32, 1);
    EXPECT_EQ(mem.liveBlockCount(), 0u);
    EXPECT_TRAP(inst.invoke("trap_uaf"));
    EXPECT_TRAP(inst.invoke("trap_double_free"));
    EXPECT_TRAP(inst.invoke("trap_oob"));
}

static void testFuncRefCallRefAndCStructPattern() {
    const char* wat = R"(
    (module
      (type $binop (func (param i32 i32) (result i32)))
      (type $unop  (func (param i32) (result i32)))

      (func $add (type $binop) (param $a i32) (param $b i32) (result i32)
        (i32.add (local.get $a) (local.get $b)))

      (func $mul (type $binop) (param $a i32) (param $b i32) (result i32)
        (i32.mul (local.get $a) (local.get $b)))

      ;; C struct Node { int32_t val; Node* next (ptr); int (*fn)(int, int); }
      ;; Layout: 0: val (4B), 4: next (8B), 12: fn (4B) => 16 bytes
      (func (export "c_struct_demo") (result i32)
        (local $n1 ptr)
        (local $n2 ptr)
        (local $clone ptr)
        (local $next ptr)
        (local $fn funcref)

        (local.set $n2 (ptr.alloc (i32.const 16)))
        (ptr.write_i32 (local.get $n2) (i32.const 0)  (i32.const 20))
        (ptr.write_ptr (local.get $n2) (i32.const 4)  (ptr.null))
        (ptr.write_i32 (local.get $n2) (i32.const 12) (funcref.to_i32 (ref.func $mul)))

        (local.set $n1 (ptr.alloc (i32.const 16)))
        (ptr.write_i32 (local.get $n1) (i32.const 0)  (i32.const 5))
        (ptr.write_ptr (local.get $n1) (i32.const 4)  (local.get $n2))
        (ptr.write_i32 (local.get $n1) (i32.const 12) (funcref.to_i32 (ref.func $add)))

        ;; memcpy struct n1 -> clone (preserves packed ptr + funcref raw bytes!)
        (local.set $clone (ptr.alloc (i32.const 16)))
        (ptr.copy (local.get $clone) (local.get $n1) (i32.const 16))

        ;; Follow pointer & invoke both callbacks via call_ref:
        ;; add(clone->val, clone->next->val) => 5 + 20 = 25
        ;; mul(25, 2) => 50
        (local.set $next (ptr.read_ptr (local.get $clone) (i32.const 4)))
        (local.set $fn   (funcref.from_i32 (ptr.read_i32 (local.get $clone) (i32.const 12))))
        (call_ref (type $binop)
          (call_ref (type $binop)
            (ptr.read_i32 (local.get $clone) (i32.const 0))
            (ptr.read_i32 (local.get $next) (i32.const 0))
            (local.get $fn))
          (i32.const 2)
          (funcref.from_i32 (ptr.read_i32 (local.get $next) (i32.const 12))))
      )

      (func (export "call_null_ref") (result i32)
        (call_ref (type $binop) (i32.const 1) (i32.const 2) (ref.null func)))

      (func (export "call_bad_sig") (result i32)
        (call_ref (type $unop) (i32.const 1) (ref.func $add)))
    )
    )";

    CompiledModule mod = compileWat(wat);
    MemoryStore mem;
    ModuleInstance inst(mem, mod);

    EXPECT_EQ(inst.invoke("c_struct_demo")[0].val.i32, 50);
    EXPECT_TRAP(inst.invoke("call_null_ref"));
    EXPECT_TRAP(inst.invoke("call_bad_sig"));
}

static void testHostImports() {
    const char* wat = R"(
    (module
      (import "env" "sum_buf" (func $sum_buf (param ptr i32) (result i32)))

      (func (export "run") (result i32)
        (local $p ptr)
        (local $res i32)
        (local.set $p (ptr.alloc (i32.const 12)))
        (ptr.write_i32 (local.get $p) (i32.const 0) (i32.const 10))
        (ptr.write_i32 (local.get $p) (i32.const 4) (i32.const 20))
        (ptr.write_i32 (local.get $p) (i32.const 8) (i32.const 30))
        (local.set $res (call $sum_buf (local.get $p) (i32.const 3)))
        (ptr.free (local.get $p))
        (local.get $res))
    )
    )";

    CompiledModule mod = compileWat(wat);
    ImportMap imports;
    imports.add("env", "sum_buf", [](MemoryStore& mem, const std::vector<TypedValue>& args) {
        HandleId h = static_cast<HandleId>(args[0].val.u64 >> 32);
        uint32_t baseOff = static_cast<uint32_t>(args[0].val.u64);
        int32_t count = args[1].val.i32;
        int32_t sum = 0;
        for (int32_t i = 0; i < count; ++i) {
            sum += mem.readI32(h, baseOff + static_cast<uint32_t>(i * 4));
        }
        return std::vector<TypedValue>{TypedValue::i32(sum)};
    });

    MemoryStore mem;
    ModuleInstance inst(mem, mod, imports);
    EXPECT_EQ(inst.invoke("run")[0].val.i32, 60);
    EXPECT_EQ(mem.liveBlockCount(), 0u);
}

static void testPeepholeSuperinstructions() {
    const char* wat = R"(
    (module
      (func (export "sum_array") (param $n i32) (result i32)
        (local $buf ptr)
        (local $i i32)
        (local $off i32)
        (local $sum i32)
        (local.set $buf (ptr.alloc (i32.mul (local.get $n) (i32.const 4))))

        ;; Fill buf[i] = i + 1
        (loop $fill
          (if (i32.lt_s (local.get $i) (local.get $n))
            (then
              (ptr.write_i32 (local.get $buf) (local.get $off) (i32.add (local.get $i) (i32.const 1)))
              (local.set $i (i32.add (local.get $i) (i32.const 1)))
              (local.set $off (i32.add (local.get $off) (i32.const 4)))
              (br $fill))))

        ;; Sum buf[i] using pointer offset loop
        (local.set $i (i32.const 0))
        (local.set $off (i32.const 0))
        (loop $acc
          (if (i32.lt_s (local.get $i) (local.get $n))
            (then
              (local.set $sum (i32.add (local.get $sum) (ptr.read_i32 (local.get $buf) (local.get $off))))
              (local.set $i (i32.add (local.get $i) (i32.const 1)))
              (local.set $off (i32.add (local.get $off) (i32.const 4)))
              (br $acc))))

        (ptr.free (local.get $buf))
        (local.get $sum))
    )
    )";

    CompiledModule optMod   = compileWat(wat, CompileOptions{true});
    CompiledModule unoptMod = compileWat(wat, CompileOptions{false});

    // Verify peephole emitted superinstructions
    bool hasInc = false, hasLtS = false, hasPtrRead = false;
    for (const Instr& ins : optMod.funcs[0].code) {
        if (ins.op == Op::LocalIncI32)      hasInc = true;
        if (ins.op == Op::LocalGetLocalLtS || ins.op == Op::JumpIfLocalGeLocalS) hasLtS = true;
        if (ins.op == Op::LocalPtrReadI32)  hasPtrRead = true;
    }
    EXPECT_TRUE(hasInc);
    EXPECT_TRUE(hasLtS);
    EXPECT_TRUE(hasPtrRead);
    EXPECT_TRUE(optMod.funcs[0].code.size() < unoptMod.funcs[0].code.size());

    // Verify identical execution results
    MemoryStore mem1, mem2;
    ModuleInstance i1(mem1, optMod);
    ModuleInstance i2(mem2, unoptMod);
    auto r1 = i1.invoke("sum_array", {TypedValue::i32(100)});
    auto r2 = i2.invoke("sum_array", {TypedValue::i32(100)});
    EXPECT_EQ(r1[0].val.i32, 5050);
    EXPECT_EQ(r2[0].val.i32, 5050);
}

static void testStaticTypeValidatorNegative() {
    // Type mismatch: i32 + i64
    EXPECT_COMPILE_ERROR(R"(
      (module (func (result i32) (i32.add (i32.const 1) (i64.const 2))))
    )");

    // Type mismatch: passing i64 as ptr to ptr.read_i32
    EXPECT_COMPILE_ERROR(R"(
      (module (func (result i32) (ptr.read_i32 (i64.const 1) (i32.const 0))))
    )");

    // Stack underflow
    EXPECT_COMPILE_ERROR(R"(
      (module (func (result i32) (i32.add (i32.const 1))))
    )");

    // Wrong return arity / extra values on stack
    EXPECT_COMPILE_ERROR(R"(
      (module (func (result i32) (i32.const 1) (i32.const 2)))
    )");

    // Mutating immutable global
    EXPECT_COMPILE_ERROR(R"(
      (module
        (global $g i32 (i32.const 1))
        (func (global.set $g (i32.const 2))))
    )");

    // Single-armed if with result type
    EXPECT_COMPILE_ERROR(R"(
      (module
        (func (result i32)
          (if (result i32) (i32.const 1) (then (i32.const 5)))))
    )");

    // select with mismatched operand types
    EXPECT_COMPILE_ERROR(R"(
      (module
        (func (result i32)
          (select (i32.const 1) (ptr.null) (i32.const 1))))
    )");
}

static void testPtrReadWriteRoundtrip() {
    const char* wat = R"(
    (module
      (func (export "roundtrip") (result i32)
        (local $box ptr)
        (local $target ptr)
        (local $rp ptr)
        (local $raw_off i32)
        (local $raw_h i32)
        (local $val i32)

        (local.set $box (ptr.alloc (i32.const 16)))
        (local.set $target (ptr.alloc (i32.const 16)))
        (ptr.write_i32 (local.get $target) (i32.const 8) (i32.const 4242))

        ;; Write 8-byte packed pointer (target + 8) at box+4
        (ptr.write_ptr (local.get $box) (i32.const 4) (ptr.add (local.get $target) (i32.const 8)))

        ;; Verify layout parity: +0 is offset:u32, +4 is handle:u32
        (local.set $raw_off (ptr.read_i32 (local.get $box) (i32.const 4)))
        (local.set $raw_h   (ptr.read_i32 (local.get $box) (i32.const 8)))
        (if (i32.ne (local.get $raw_off) (i32.const 8)) (then (unreachable)))
        (if (i32.ne (local.get $raw_h) (i32.wrap_i64 (i64.shr_u (ptr.to_i64 (local.get $target)) (i64.const 32))))
          (then (unreachable)))

        ;; Read back with ptr.read_ptr (fuses to LocalPtrReadI64Imm when peephole enabled)
        (local.set $rp (ptr.read_ptr (local.get $box) (i32.const 4)))
        (local.set $val (ptr.read_i32 (local.get $rp) (i32.const 0)))

        (ptr.free (local.get $target))
        (ptr.free (local.get $box))
        (local.get $val))

      (func (export "oob_read") (result ptr)
        (local $p ptr)
        (local.set $p (ptr.alloc (i32.const 8)))
        (ptr.read_ptr (local.get $p) (i32.const 4)))

      (func (export "oob_write")
        (local $p ptr)
        (local.set $p (ptr.alloc (i32.const 8)))
        (ptr.write_ptr (local.get $p) (i32.const 4) (local.get $p)))
    )
    )";

    auto verify = [](const CompiledModule& mod) {
        MemoryStore mem;
        ModuleInstance inst(mem, mod);
        EXPECT_EQ(inst.invoke("roundtrip")[0].val.i32, 4242);
        EXPECT_EQ(mem.liveBlockCount(), 0u);
        EXPECT_TRAP(inst.invoke("oob_read"));
        EXPECT_TRAP(inst.invoke("oob_write"));
    };

    verify(compileWat(wat, CompileOptions{true}));
    verify(compileWat(wat, CompileOptions{false}));
    std::vector<uint8_t> wasm = encodeWatToWasm(wat);
    verify(compileWasmBinary(wasm, CompileOptions{true}));
}

int main() {
    RUN_TEST(testArithmeticAndNumericTypes);
    RUN_TEST(testControlFlowRecursionAndMultiValue);
    RUN_TEST(testDataSegmentsGlobalsAndStart);
    RUN_TEST(testMemOpcodesAndTraps);
    RUN_TEST(testFuncRefCallRefAndCStructPattern);
    RUN_TEST(testHostImports);
    RUN_TEST(testPeepholeSuperinstructions);
    RUN_TEST(testStaticTypeValidatorNegative);
    RUN_TEST(testPtrReadWriteRoundtrip);

    std::cout << "[Phase 2] All " << gPassed << " WAT/Compiler/VM tests passed!\n";
    return 0;
}
