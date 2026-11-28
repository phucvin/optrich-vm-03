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

      ;; Multi-value return modeling a C pointer (handle, i32 offset)
      (func $make_ptr (export "make_ptr") (param $size i32) (param $off i32) (result handle i32)
        (local $h handle)
        (local.set $h (mem.alloc (local.get $size)))
        (local.get $h)
        (local.get $off))

      (func (export "use_multi_value") (result i32)
        (local $h handle)
        (local $off i32)
        ;; Multi-value call pushes (handle, i32); pop offset first, then handle
        (call $make_ptr (i32.const 32) (i32.const 12))
        (local.set $off)
        (local.set $h)
        (mem.write_i32 (local.get $h) (local.get $off) (i32.const 777))
        (local.set $off (mem.read_i32 (local.get $h) (local.get $off)))
        (mem.free (local.get $h))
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

    auto ptr = inst.invoke("make_ptr", {TypedValue::i32(64), TypedValue::i32(16)});
    EXPECT_EQ(ptr.size(), 2u);
    EXPECT_EQ(ptr[0].type, ValType::Handle);
    EXPECT_EQ(ptr[1].type, ValType::I32);
    EXPECT_TRUE(ptr[0].val.handle != kNullHandle);
    EXPECT_EQ(ptr[1].val.i32, 16);
    mem.free(ptr[0].val.handle);

    EXPECT_EQ(inst.invoke("use_multi_value")[0].val.i32, 777);
    EXPECT_EQ(mem.liveBlockCount(), 0u);
}

static void testDataSegmentsGlobalsAndStart() {
    const char* wat = R"(
    (module
      (data $greeting "hello\00world")
      (global $counter (export "counter") (mut i32) (i32.const 10))
      (global $g_str handle (mem.data $greeting))

      (func $init
        (global.set $counter (i32.add (global.get $counter) (i32.const 5))))
      (start $init)

      (func (export "greeting_len") (result i32)
        (mem.len (global.get $g_str)))

      (func (export "greeting_byte") (param $i i32) (result i32)
        (mem.read_u8 (mem.data $greeting) (local.get $i)))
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
        (local $a handle)
        (local $b handle)
        (local $ok i32)
        (local.set $a (mem.alloc (i32.const 32)))
        (local.set $b (mem.alloc (i32.const 32)))

        (mem.write_u8  (local.get $a) (i32.const 0) (i32.const 250))
        (mem.write_u16 (local.get $a) (i32.const 2) (i32.const 65000))
        (mem.write_i32 (local.get $a) (i32.const 4) (i32.const -42))
        (mem.write_i64 (local.get $a) (i32.const 8) (i64.const 1234567890123))
        (mem.write_f32 (local.get $a) (i32.const 16) (f32.const 1.5))
        (mem.write_f64 (local.get $a) (i32.const 24) (f64.const 9.25))

        ;; Copy a -> b and compare
        (mem.copy (local.get $b) (i32.const 0) (local.get $a) (i32.const 0) (i32.const 32))
        (local.set $ok (i32.eqz (mem.cmp (local.get $a) (i32.const 0) (local.get $b) (i32.const 0) (i32.const 32))))

        ;; Verify signed/unsigned reads
        (if (i32.ne (mem.read_i8 (local.get $b) (i32.const 0)) (i32.const -6))
          (then (local.set $ok (i32.const 0))))
        (if (i32.ne (mem.read_i32 (local.get $b) (i32.const 4)) (i32.const -42))
          (then (local.set $ok (i32.const 0))))

        ;; Realloc growth & fill
        (local.set $a (mem.realloc (local.get $a) (i32.const 64)))
        (if (i32.ne (mem.len (local.get $a)) (i32.const 64))
          (then (local.set $ok (i32.const 0))))
        (mem.fill (local.get $a) (i32.const 32) (i32.const 7) (i32.const 16))
        (if (i32.ne (mem.read_u8 (local.get $a) (i32.const 40)) (i32.const 7))
          (then (local.set $ok (i32.const 0))))

        ;; Null & equality checks
        (if (i32.eqz (mem.is_null (handle.null)))
          (then (local.set $ok (i32.const 0))))
        (if (mem.eq (local.get $a) (local.get $b))
          (then (local.set $ok (i32.const 0))))
        (if (i32.eqz (mem.eq (local.get $a) (local.get $a)))
          (then (local.set $ok (i32.const 0))))

        (mem.free (local.get $a))
        (mem.free (local.get $b))
        (local.get $ok))

      (func (export "trap_uaf") (result i32)
        (local $h handle)
        (local.set $h (mem.alloc (i32.const 8)))
        (mem.free (local.get $h))
        (mem.read_i32 (local.get $h) (i32.const 0)))

      (func (export "trap_double_free")
        (local $h handle)
        (local.set $h (mem.alloc (i32.const 8)))
        (mem.free (local.get $h))
        (mem.free (local.get $h)))

      (func (export "trap_oob") (result i32)
        (local $h handle)
        (local.set $h (mem.alloc (i32.const 4)))
        (mem.read_i32 (local.get $h) (i32.const 4)))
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

      ;; C struct Node { int32_t val; Node* next (handle, i32); int (*fn)(int, int); }
      ;; Layout: 0: val (4B), 4: next_h (4B), 8: next_off (4B), 12: fn (4B) => 16 bytes
      (func (export "c_struct_demo") (result i32)
        (local $n1 handle)
        (local $n2 handle)
        (local $clone handle)
        (local $next_h handle)
        (local $fn funcref)

        (local.set $n2 (mem.alloc (i32.const 16)))
        (mem.write_i32    (local.get $n2) (i32.const 0)  (i32.const 20))
        (mem.write_handle (local.get $n2) (i32.const 4)  (handle.null))
        (mem.write_i32    (local.get $n2) (i32.const 8)  (i32.const 0))
        (mem.write_func   (local.get $n2) (i32.const 12) (ref.func $mul))

        (local.set $n1 (mem.alloc (i32.const 16)))
        (mem.write_i32    (local.get $n1) (i32.const 0)  (i32.const 5))
        (mem.write_handle (local.get $n1) (i32.const 4)  (local.get $n2))
        (mem.write_i32    (local.get $n1) (i32.const 8)  (i32.const 0))
        (mem.write_func   (local.get $n1) (i32.const 12) (ref.func $add))

        ;; memcpy struct n1 -> clone (preserves handle + funcref raw bytes!)
        (local.set $clone (mem.alloc (i32.const 16)))
        (mem.copy (local.get $clone) (i32.const 0) (local.get $n1) (i32.const 0) (i32.const 16))

        ;; Follow pointer & invoke both callbacks via call_ref:
        ;; add(clone->val, clone->next->val) => 5 + 20 = 25
        ;; mul(25, 2) => 50
        (local.set $next_h (mem.read_handle (local.get $clone) (i32.const 4)))
        (local.set $fn     (mem.read_func   (local.get $clone) (i32.const 12)))
        (call_ref (type $binop)
          (call_ref (type $binop)
            (mem.read_i32 (local.get $clone) (i32.const 0))
            (mem.read_i32 (local.get $next_h) (i32.const 0))
            (local.get $fn))
          (i32.const 2)
          (mem.read_func (local.get $next_h) (i32.const 12)))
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
      (import "env" "sum_buf" (func $sum_buf (param handle i32) (result i32)))

      (func (export "run") (result i32)
        (local $h handle)
        (local $res i32)
        (local.set $h (mem.alloc (i32.const 12)))
        (mem.write_i32 (local.get $h) (i32.const 0) (i32.const 10))
        (mem.write_i32 (local.get $h) (i32.const 4) (i32.const 20))
        (mem.write_i32 (local.get $h) (i32.const 8) (i32.const 30))
        (local.set $res (call $sum_buf (local.get $h) (i32.const 3)))
        (mem.free (local.get $h))
        (local.get $res))
    )
    )";

    CompiledModule mod = compileWat(wat);
    ImportMap imports;
    imports.add("env", "sum_buf", [](MemoryStore& mem, const std::vector<TypedValue>& args) {
        HandleId h = args[0].val.handle;
        int32_t count = args[1].val.i32;
        int32_t sum = 0;
        for (int32_t i = 0; i < count; ++i) {
            sum += mem.readI32(h, static_cast<uint32_t>(i * 4));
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
        (local $buf handle)
        (local $i i32)
        (local $off i32)
        (local $sum i32)
        (local.set $buf (mem.alloc (i32.mul (local.get $n) (i32.const 4))))

        ;; Fill buf[i] = i + 1
        (loop $fill
          (if (i32.lt_s (local.get $i) (local.get $n))
            (then
              (mem.write_i32 (local.get $buf) (local.get $off) (i32.add (local.get $i) (i32.const 1)))
              (local.set $i (i32.add (local.get $i) (i32.const 1)))
              (local.set $off (i32.add (local.get $off) (i32.const 4)))
              (br $fill))))

        ;; Sum buf[i] using pointer offset loop
        (local.set $i (i32.const 0))
        (local.set $off (i32.const 0))
        (loop $acc
          (if (i32.lt_s (local.get $i) (local.get $n))
            (then
              (local.set $sum (i32.add (local.get $sum) (mem.read_i32 (local.get $buf) (local.get $off))))
              (local.set $i (i32.add (local.get $i) (i32.const 1)))
              (local.set $off (i32.add (local.get $off) (i32.const 4)))
              (br $acc))))

        (mem.free (local.get $buf))
        (local.get $sum))
    )
    )";

    CompiledModule optMod   = compileWat(wat, CompileOptions{true});
    CompiledModule unoptMod = compileWat(wat, CompileOptions{false});

    // Verify peephole emitted superinstructions
    bool hasInc = false, hasLtS = false, hasMemRead = false;
    for (const Instr& ins : optMod.funcs[0].code) {
        if (ins.op == Op::LocalIncI32)      hasInc = true;
        if (ins.op == Op::LocalGetLocalLtS || ins.op == Op::JumpIfLocalGeLocalS) hasLtS = true;
        if (ins.op == Op::LocalMemReadI32)  hasMemRead = true;
    }
    EXPECT_TRUE(hasInc);
    EXPECT_TRUE(hasLtS);
    EXPECT_TRUE(hasMemRead);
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

    // Type mismatch: passing i32 as handle to mem.read_i32
    EXPECT_COMPILE_ERROR(R"(
      (module (func (result i32) (mem.read_i32 (i32.const 1) (i32.const 0))))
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
          (select (i32.const 1) (handle.null) (i32.const 1))))
    )");
}

static void testMemReadWritePtr() {
    const char* wat = R"(
    (module
      (func (export "roundtrip") (result i32)
        (local $box handle)
        (local $target handle)
        (local $rh handle)
        (local $roff i32)
        (local $raw_off i32)
        (local $raw_h handle)
        (local $val i32)

        (local.set $box (mem.alloc (i32.const 16)))
        (local.set $target (mem.alloc (i32.const 16)))
        (mem.write_i32 (local.get $target) (i32.const 8) (i32.const 4242))

        ;; Write 8-byte pointer (target, 8) at box+4
        (mem.write_ptr (local.get $box) (i32.const 4) (local.get $target) (i32.const 8))

        ;; Verify layout parity: +0 is offset:i32, +4 is handle:u32
        (local.set $raw_off (mem.read_i32 (local.get $box) (i32.const 4)))
        (local.set $raw_h   (mem.read_handle (local.get $box) (i32.const 8)))
        (if (i32.ne (local.get $raw_off) (i32.const 8)) (then (unreachable)))
        (if (i32.eqz (mem.eq (local.get $raw_h) (local.get $target))) (then (unreachable)))

        ;; Read back with mem.read_ptr (fuses to LocalMemReadPtrImm when peephole enabled)
        (mem.read_ptr (local.get $box) (i32.const 4))
        (local.set $roff)
        (local.set $rh)
        (local.set $val (mem.read_i32 (local.get $rh) (local.get $roff)))

        (mem.free (local.get $target))
        (mem.free (local.get $box))
        (local.get $val))

      (func (export "oob_read") (result i32)
        (local $h handle)
        (local.set $h (mem.alloc (i32.const 8)))
        (mem.read_ptr (local.get $h) (i32.const 4))
        (drop)
        (drop)
        (i32.const 0))

      (func (export "oob_write")
        (local $h handle)
        (local.set $h (mem.alloc (i32.const 8)))
        (mem.write_ptr (local.get $h) (i32.const 4) (local.get $h) (i32.const 0)))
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
    RUN_TEST(testMemReadWritePtr);

    std::cout << "[Phase 2] All " << gPassed << " WAT/Compiler/VM tests passed!\n";
    return 0;
}
