#include "optrich/minify.hpp"
#include "optrich/runtime.hpp"
#include "optrich/wasm_binary.hpp"

#include <cstdlib>
#include <fstream>
#include <iostream>
#include <limits>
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

static void testZeroCopyCrossModulePipeline() {
    const char* producerWat = R"(
    (module
      ;; Allocates an array of n i32s: [10, 20, 30, ...] and returns (handle, offset, count)
      (func (export "make_seq") (param $n i32) (result handle i32 i32)
        (local $h handle)
        (local $i i32)
        (local.set $h (mem.alloc (i32.mul (local.get $n) (i32.const 4))))
        (loop $fill
          (if (i32.lt_s (local.get $i) (local.get $n))
            (then
              (mem.write_i32 (local.get $h) (i32.mul (local.get $i) (i32.const 4))
                (i32.mul (i32.add (local.get $i) (i32.const 1)) (i32.const 10)))
              (local.set $i (i32.add (local.get $i) (i32.const 1)))
              (br $fill))))
        (local.get $h)
        (i32.const 0)
        (local.get $n))
    )
    )";

    const char* transformWat = R"(
    (module
      ;; Doubles elements in-place on a caller-owned slice (zero-copy!)
      (func (export "scale_in_place") (param $h handle) (param $off i32) (param $count i32) (param $factor i32)
        (local $i i32)
        (local $pos i32)
        (loop $lp
          (if (i32.lt_s (local.get $i) (local.get $count))
            (then
              (local.set $pos (i32.add (local.get $off) (i32.mul (local.get $i) (i32.const 4))))
              (mem.write_i32 (local.get $h) (local.get $pos)
                (i32.mul (mem.read_i32 (local.get $h) (local.get $pos)) (local.get $factor)))
              (local.set $i (i32.add (local.get $i) (i32.const 1)))
              (br $lp)))))
    )
    )";

    const char* consumerWat = R"(
    (module
      (import "producer" "make_seq" (func $make_seq (param i32) (result handle i32 i32)))
      (import "transform" "scale_in_place" (func $scale (param handle i32 i32 i32)))

      (func (export "run") (param $n i32) (result i32)
        (local $h handle)
        (local $off i32)
        (local $cnt i32)
        (local $i i32)
        (local $sum i32)

        (call $make_seq (local.get $n))
        (local.set $cnt) (local.set $off) (local.set $h)

        ;; Scale in place by 3 in another module
        (call $scale (local.get $h) (local.get $off) (local.get $cnt) (i32.const 3))

        ;; Sum in consumer
        (loop $acc
          (if (i32.lt_s (local.get $i) (local.get $cnt))
            (then
              (local.set $sum
                (i32.add (local.get $sum)
                  (mem.read_i32 (local.get $h)
                    (i32.add (local.get $off) (i32.mul (local.get $i) (i32.const 4))))))
              (local.set $i (i32.add (local.get $i) (i32.const 1)))
              (br $acc))))

        (mem.free (local.get $h))
        (local.get $sum))
    )
    )";

    Runtime rt;
    rt.instantiateWat("producer", producerWat);
    rt.instantiateWat("transform", transformWat);
    rt.instantiateWat("consumer", consumerWat);

    // [10, 20, 30, 40, 50] * 3 = [30, 60, 90, 120, 150] => sum = 450
    auto res = rt.invoke("consumer", "run", {TypedValue::i32(5)});
    EXPECT_EQ(res[0].val.i32, 450);
    EXPECT_EQ(rt.memory().liveBlockCount(), 0u);
}

static void testCrossModuleCallRefAndModuleIsolation() {
    // Module A has its own mutable global $bias and static (data ...),
    // and passes a funcref callback + struct handle to Module B.
    const char* modAWat = R"(
    (module
      (type $cb (func (param i32) (result i32)))
      (import "runner" "apply_twice" (func $apply_twice (param handle i32) (result i32)))

      (global $bias (mut i32) (i32.const 100))
      (data $tag "MODA")

      (func $add_bias (type $cb) (param $x i32) (result i32)
        ;; Accesses Module A's own global and data segment even when called via call_ref from Module B!
        (global.set $bias (i32.add (global.get $bias) (i32.const 1)))
        (i32.add (local.get $x)
          (i32.add (global.get $bias)
                   (mem.read_u8 (mem.data $tag) (i32.const 0))))) ;; 'M' = 77

      (func (export "run") (result i32)
        (local $ctx handle)
        (local $res i32)
        ;; Store funcref inside a shared flat block and pass to runner module
        (local.set $ctx (mem.alloc (i32.const 4)))
        (mem.write_func (local.get $ctx) (i32.const 0) (ref.func $add_bias))
        (local.set $res (call $apply_twice (local.get $ctx) (i32.const 10)))
        (mem.free (local.get $ctx))
        (local.get $res))

      (func (export "get_bias") (result i32)
        (global.get $bias))
    )
    )";

    const char* runnerWat = R"(
    (module
      (type $cb (func (param i32) (result i32)))
      (global $bias (mut i32) (i32.const 9999)) ;; Different module's global with same name

      (func (export "apply_twice") (param $ctx handle) (param $x i32) (result i32)
        (local $fn funcref)
        (local.set $fn (mem.read_func (local.get $ctx) (i32.const 0)))
        (call_ref (type $cb)
          (call_ref (type $cb) (local.get $x) (local.get $fn))
          (local.get $fn)))
    )
    )";

    Runtime rt;
    rt.instantiateWat("runner", runnerWat);
    rt.instantiateWat("modA", modAWat);

    // Call 1: bias becomes 101, returns 10 + 101 + 77 = 188
    // Call 2: bias becomes 102, returns 188 + 102 + 77 = 367
    EXPECT_EQ(rt.invoke("modA", "run")[0].val.i32, 367);
    EXPECT_EQ(rt.invoke("modA", "get_bias")[0].val.i32, 102);
}

static void testCrossModuleReallocAndHostFuncRef() {
    const char* vecWat = R"(
    (module
      ;; Dynamic i32 array: header block { data_h: handle (0), len: i32 (4), cap: i32 (8) }
      (func (export "vec_new") (result handle)
        (local $v handle)
        (local.set $v (mem.alloc (i32.const 12)))
        (mem.write_handle (local.get $v) (i32.const 0) (mem.alloc (i32.const 8))) ;; cap = 2
        (mem.write_i32    (local.get $v) (i32.const 4) (i32.const 0))
        (mem.write_i32    (local.get $v) (i32.const 8) (i32.const 2))
        (local.get $v))

      (func (export "vec_push") (param $v handle) (param $val i32)
        (local $data handle)
        (local $len i32)
        (local $cap i32)
        (local.set $data (mem.read_handle (local.get $v) (i32.const 0)))
        (local.set $len  (mem.read_i32    (local.get $v) (i32.const 4)))
        (local.set $cap  (mem.read_i32    (local.get $v) (i32.const 8)))
        (if (i32.eq (local.get $len) (local.get $cap))
          (then
            (local.set $cap (i32.mul (local.get $cap) (i32.const 2)))
            (local.set $data (mem.realloc (local.get $data) (i32.mul (local.get $cap) (i32.const 4))))
            (mem.write_handle (local.get $v) (i32.const 0) (local.get $data))
            (mem.write_i32    (local.get $v) (i32.const 8) (local.get $cap))))
        (mem.write_i32 (local.get $data) (i32.mul (local.get $len) (i32.const 4)) (local.get $val))
        (mem.write_i32 (local.get $v) (i32.const 4) (i32.add (local.get $len) (i32.const 1))))

      (func (export "vec_free") (param $v handle)
        (mem.free (mem.read_handle (local.get $v) (i32.const 0)))
        (mem.free (local.get $v)))
    )
    )";

    const char* appWat = R"(
    (module
      (import "vec" "vec_new"  (func $vec_new  (result handle)))
      (import "vec" "vec_push" (func $vec_push (param handle i32)))
      (import "vec" "vec_free" (func $vec_free (param handle)))

      (func (export "main") (result i32)
        (local $v handle)
        (local $data handle)
        (local $i i32)
        (local $sum i32)
        (local.set $v (call $vec_new))
        ;; Push 1..10 (triggers multiple mem.reallocs in vec module)
        (loop $push
          (if (i32.lt_s (local.get $i) (i32.const 10))
            (then
              (call $vec_push (local.get $v) (i32.add (local.get $i) (i32.const 1)))
              (local.set $i (i32.add (local.get $i) (i32.const 1)))
              (br $push))))
        ;; Read directly from vec's backing buffer in app module (zero-copy!)
        (local.set $data (mem.read_handle (local.get $v) (i32.const 0)))
        (local.set $i (i32.const 0))
        (loop $acc
          (if (i32.lt_s (local.get $i) (i32.const 10))
            (then
              (local.set $sum (i32.add (local.get $sum)
                (mem.read_i32 (local.get $data) (i32.mul (local.get $i) (i32.const 4)))))
              (local.set $i (i32.add (local.get $i) (i32.const 1)))
              (br $acc))))
        (call $vec_free (local.get $v))
        (local.get $sum))
    )
    )";

    Runtime rt;
    rt.instantiateWat("vec", vecWat);
    rt.instantiateWat("app", appWat);

    EXPECT_EQ(rt.invoke("app", "main")[0].val.i32, 55);
    EXPECT_EQ(rt.memory().liveBlockCount(), 0u);
}

static void testLinkerNegativeChecks() {
    Runtime rt;
    rt.instantiateWat("lib", R"(
      (module
        (func (export "foo") (param i32) (result i32) (local.get 0)))
    )");

    // Unresolved import traps
    EXPECT_TRAP(rt.instantiateWat("bad1", R"(
      (module
        (import "lib" "missing" (func (param i32) (result i32))))
    )"));

    // Signature mismatch traps
    EXPECT_TRAP(rt.instantiateWat("bad2", R"(
      (module
        (import "lib" "foo" (func (param i64) (result i64))))
    )"));

    // Duplicate module name traps
    EXPECT_TRAP(rt.instantiateWat("lib", R"((module))"));

    // Cross-module call_ref signature mismatch traps
    rt.instantiateWat("caller", R"(
      (module
        (type $wrong (func (param i32 i32) (result i32)))
        (import "lib" "foo" (func $foo (param i32) (result i32)))
        (func (export "bad_call_ref") (result i32)
          (call_ref (type $wrong) (i32.const 1) (i32.const 2) (ref.func $foo))))
    )");
    EXPECT_TRAP(rt.invoke("caller", "bad_call_ref"));
}

static void testImportGraphAndResolver() {
    const char* modC = R"(
      (module
        (func (export "base") (result i32) (i32.const 10)))
    )";
    const char* modB = R"(
      (module
        (import "c" "base" (func $base (result i32)))
        (func (export "mid") (result i32) (i32.add (call $base) (i32.const 20))))
    )";
    const char* modA = R"(
      (module
        (import "b" "mid" (func $mid (result i32)))
        (func (export "top") (result i32) (i32.add (call $mid) (i32.const 12))))
    )";

    // Reverse-order batch instantiation via instantiateGraph
    {
        Runtime rt;
        std::vector<std::pair<std::string, CompiledModule>> batch;
        batch.emplace_back("a", compileWat(modA));
        batch.emplace_back("b", compileWat(modB));
        batch.emplace_back("c", compileWat(modC));
        rt.instantiateGraph(std::move(batch));
        EXPECT_EQ(rt.invoke("a", "top")[0].val.i32, 42);
    }

    // On-demand instantiation via instantiateWithResolver
    {
        Runtime rt;
        auto resolver = [&](std::string_view name) -> CompiledModule {
            if (name == "b") return compileWat(modB);
            if (name == "c") return compileWat(modC);
            throw TrapError("unexpected module: " + std::string(name));
        };
        auto& inst = rt.instantiateWithResolver("a", compileWat(modA), resolver);
        EXPECT_EQ(inst.invoke("top")[0].val.i32, 42);
    }

    // Cyclic dependency detection traps cleanly
    {
        const char* cyc1 = R"(
          (module
            (import "cyc2" "f" (func (result i32)))
            (func (export "f") (result i32) (i32.const 1)))
        )";
        const char* cyc2 = R"(
          (module
            (import "cyc1" "f" (func (result i32)))
            (func (export "f") (result i32) (i32.const 2)))
        )";
        Runtime rt;
        std::vector<std::pair<std::string, CompiledModule>> batch;
        batch.emplace_back("cyc1", compileWat(cyc1));
        batch.emplace_back("cyc2", compileWat(cyc2));
        EXPECT_TRAP(rt.instantiateGraph(std::move(batch)));
    }
}

static void testUnifiedHostFuncsAndMemStats() {
    const char* wat = R"(
      (module
        (import "host" "print_i32"       (func $print_i32 (param i32)))
        (import "host" "print_str"       (func $print_str (param handle i32 i32)))
        (import "host" "trace_mem_stats" (func $trace_mem (param handle i32 i32)))
        (data $msg "hello")
        (data $lbl "after")
        (func (export "run")
          (local $h handle)
          (call $print_i32 (i32.const 7))
          (call $print_str (mem.data $msg) (i32.const 0) (i32.const 5))
          (local.set $h (mem.alloc (i32.const 64)))
          (mem.free (local.get $h))
          (call $trace_mem (mem.data $lbl) (i32.const 0) (i32.const 5)))
      )
    )";

    std::ostringstream out;
    Runtime rt;
    rt.registerHostFuncs(out);
    auto& inst = rt.instantiateWat("m", wat);
    inst.invoke("run");

    // 2 data segments (5 + 5 = 10 bytes) + 1 alloc/free (64 bytes)
    std::string expected =
        "7\n"
        "hello\n"
        "after: live_blocks=2 live_bytes=10 total_allocs=3 total_frees=1 peak_blocks=3 peak_bytes=74 total_bytes=74\n";
    EXPECT_EQ(out.str(), expected);
}

static void testCollisionSafeMinification() {
    // 1. Collision safety when a module already exports "a" and "main"
    {
        const char* libWat = R"(
          (module
            (func (export "a") (result i32) (i32.const 10))
            (func (export "very_long_mangled_rust_symbol_name_1") (result i32) (i32.const 32)))
        )";
        const char* mainWat = R"(
          (module
            (import "long_library_module" "a" (func $f1 (result i32)))
            (import "long_library_module" "very_long_mangled_rust_symbol_name_1" (func $f2 (result i32)))
            (func (export "main") (result i32)
              (i32.add (call $f1) (call $f2))))
        )";

        std::vector<std::pair<std::string, WatModule>> graph;
        graph.emplace_back("long_library_module", parseWatModule(libWat));
        graph.emplace_back("main", parseWatModule(mainWat));

        MinifyOptions opts;
        opts.entryModule = "main";
        opts.preserveExports = {"main", "a"};
        auto map = minifyWatGraph(graph, opts);

        EXPECT_EQ(map.moduleNames.at("main"), "main");
        EXPECT_TRUE(map.moduleNames.at("long_library_module") != "long_library_module");
        // Verify minified wasm graph links and executes identically
        Runtime rt;
        std::vector<std::pair<std::string, CompiledModule>> compiled;
        for (const auto& [name, wm] : graph) {
            auto wasm = encodeWatModuleToWasm(wm);
            compiled.emplace_back(name, compileWasmBinary(wasm));
        }
        rt.instantiateGraph(std::move(compiled));
        EXPECT_EQ(rt.invoke("main", "main")[0].val.i32, 42);
    }

    // 2. Real-world size reduction & execution parity on 16_reactive_signals
    {
        auto readWat = [](const char* path) {
            std::ifstream in(path);
            std::ostringstream ss;
            ss << in.rdbuf();
            return ss.str();
        };

        std::vector<std::pair<std::string, WatModule>> origGraph;
        origGraph.emplace_back("signals", parseWatModule(readWat("examples/llvm_rust/16_reactive_signals/signals.wat")));
        origGraph.emplace_back("pricing", parseWatModule(readWat("examples/llvm_rust/16_reactive_signals/pricing.wat")));
        origGraph.emplace_back("main",    parseWatModule(readWat("examples/llvm_rust/16_reactive_signals/main.wat")));

        size_t origBytes = 0;
        for (const auto& [_, wm] : origGraph) {
            origBytes += encodeWatModuleToWasm(wm).size();
        }

        MinifyOptions opts;
        opts.entryModule = "main";
        auto map = minifyWatGraph(origGraph, opts);

        size_t minBytes = 0;
        std::vector<std::pair<std::string, CompiledModule>> minCompiled;
        for (const auto& [name, wm] : origGraph) {
            auto wasm = encodeWatModuleToWasm(wm);
            minBytes += wasm.size();
            minCompiled.emplace_back(name, compileWasmBinary(wasm));
        }
        EXPECT_TRUE(minBytes < origBytes);

        std::ostringstream out;
        Runtime rt;
        rt.registerHostFuncs(out, true);
        rt.instantiateGraph(std::move(minCompiled));
        auto res = rt.invoke("main", "main");
        EXPECT_EQ(res[0].val.i32, 100);
        EXPECT_TRUE(out.str().find("effect_runs: 3\n") != std::string::npos);
        EXPECT_TRUE(out.str().find("step2.bonus: 60\n") != std::string::npos);
    }

    // 3. Universal stateless leaf+hash shortening (maxLen=8, hashLen=3) + transparent Runtime fallback
    {
        EXPECT_EQ(extractSymbolLeaf("_RNvCs9fI7AFi5XNT_7signals10exit_scope"), "exit_scope");
        EXPECT_EQ(extractSymbolLeaf("_RNvMCshRt2DG9pIpg_7pricingNtB2_12PricingModel3new"), "new");
        EXPECT_EQ(extractSymbolLeaf("_RNvMs7_NtCsk3r1bwIROfw_5alloc7raw_vecINtB5_6RawVecmE8grow_oneCs9fI7AFi5XNT_7signals"), "grow_one");

        std::string s1 = shortenIdentifier("_RNvCs9fI7AFi5XNT_7signals15alloc_memo_slot");
        std::string s2 = shortenIdentifier("_RNvCs9fI7AFi5XNT_7signals12alloc_signal");
        std::string sPlain = shortenIdentifier("plain_unmangled_helper");
        EXPECT_TRUE(s1.size() <= 8);
        EXPECT_TRUE(s2.size() <= 8);
        EXPECT_TRUE(sPlain.size() <= 8);
        EXPECT_TRUE(s1.starts_with("allo~"));
        EXPECT_TRUE(s2.starts_with("allo~"));
        EXPECT_TRUE(s1 != s2);
        EXPECT_EQ(shortenIdentifier("signals"), "signals");

        // Shorten dep module (all symbols > 8 chars shortened), leave app module unshortened
        // (simulating hand-written WAT + host invoke by full name!).
        const char* depWatSrc = R"(
          (module
            (func (export "_RNvCs9fI7AFi5XNT_7signals15alloc_memo_slot") (result i32) (i32.const 30))
            (func (export "plain_unmangled_helper") (result i32) (i32.const 12)))
        )";
        const char* appWatSrc = R"(
          (module
            (import "signals" "_RNvCs9fI7AFi5XNT_7signals15alloc_memo_slot" (func $f1 (result i32)))
            (import "signals" "plain_unmangled_helper" (func $f2 (result i32)))
            (func (export "compute_total_sum") (result i32)
              (i32.add (call $f1) (call $f2))))
        )";

        ShortenOptions sopts; // defaults: maxLen=8, hashLen=3
        sopts.entryModule = "main";

        auto depWat = parseWatModule(depWatSrc);
        auto appWat = parseWatModule(appWatSrc);
        size_t origBytes = encodeWatModuleToWasm(depWat).size() + encodeWatModuleToWasm(appWat).size();

        shortenWatModule(depWat, "signals", sopts);
        shortenWatModule(appWat, "main", sopts);

        auto depWasm = encodeWatModuleToWasm(depWat);
        auto appWasm = encodeWatModuleToWasm(appWat);
        EXPECT_TRUE(depWasm.size() + appWasm.size() < origBytes);

        // Both mangled and plain > 8-char exports shortened to <= 8 chars
        EXPECT_EQ(depWat.exports[0].name, s1);
        EXPECT_EQ(depWat.exports[1].name, sPlain);
        EXPECT_TRUE(appWat.exports[0].name.size() <= 8);

        Runtime rt;
        std::vector<std::pair<std::string, CompiledModule>> compiled;
        compiled.emplace_back("signals", compileWasmBinary(depWasm));
        compiled.emplace_back("main",    compileWasmBinary(appWasm));
        rt.instantiateGraph(std::move(compiled));
        // Transparent fallback: host can still invoke by full unshortened name!
        EXPECT_EQ(rt.invoke("main", "compute_total_sum")[0].val.i32, 42);
        // And hand-written WAT importing full name links against shortened dep module!
        const char* handWat = R"(
          (module
            (import "signals" "plain_unmangled_helper" (func $h (result i32)))
            (func (export "go") (result i32) (call $h)))
        )";
        rt.instantiateWat("hand", handWat);
        EXPECT_EQ(rt.invoke("hand", "go")[0].val.i32, 12);
    }
}

static void testVmPrimitives() {
    // 1. handle.to_i32 / handle.from_i32 roundtrip + 64-bit ptrtoint/inttoptr packing
    {
        const char* wat = R"(
            (module
              (func (export "roundtrip") (result i32)
                (local $h handle)
                (local $packed i64)
                (local $h2 handle)
                (local $off2 i32)
                (local.set $h (mem.alloc (i32.const 16)))
                (mem.write_i32 (local.get $h) (i32.const 8) (i32.const 12345))
                ;; ptrtoint: (handle << 32) | 8
                (local.set $packed
                  (i64.or
                    (i64.shl (i64.extend_i32_u (handle.to_i32 (local.get $h))) (i64.const 32))
                    (i64.const 8)))
                ;; low-bit tag & untag (bits 0..1)
                (local.set $packed (i64.and (i64.or (local.get $packed) (i64.const 1)) (i64.const -4)))
                ;; inttoptr
                (local.set $h2 (handle.from_i32 (i32.wrap_i64 (i64.shr_u (local.get $packed) (i64.const 32)))))
                (local.set $off2 (i32.wrap_i64 (local.get $packed)))
                (mem.read_i32 (local.get $h2) (local.get $off2))
                (mem.free (local.get $h2))
              )
            )
        )";
        Runtime rt;
        auto& inst = rt.instantiateWat("m", wat);
        auto res = inst.invoke("roundtrip");
        EXPECT_EQ(res.size(), 1u);
        EXPECT_EQ(res[0].val.i32, 12345);
        EXPECT_EQ(rt.memory().liveBlockCount(), 0u);
    }

    // 2. Host safety: forged handle via handle.from_i32 traps on read and free
    {
        const char* wat = R"(
            (module
              (func (export "bad_read") (result i32)
                (mem.read_i32 (handle.from_i32 (i32.const 999)) (i32.const 0)))
              (func (export "bad_free")
                (mem.free (handle.from_i32 (i32.const 999))))
            )
        )";
        Runtime rt;
        auto& inst = rt.instantiateWat("m", wat);
        bool trappedRead = false;
        try { inst.invoke("bad_read"); } catch (const TrapError&) { trappedRead = true; }
        EXPECT_TRUE(trappedRead);
        bool trappedFree = false;
        try { inst.invoke("bad_free"); } catch (const TrapError&) { trappedFree = true; }
        EXPECT_TRUE(trappedFree);
    }

    // 3. funcref.to_i32 / funcref.from_i32 roundtrip + forged/wrong-sig call_ref traps
    {
        const char* wat = R"(
            (module
              (type $unary (func (param i32) (result i32)))
              (type $binary (func (param i32 i32) (result i32)))
              (func $triple (param $x i32) (result i32)
                (i32.mul (local.get $x) (i32.const 3)))
              (func (export "ok") (param $x i32) (result i32)
                (local $id i32)
                (local.set $id (funcref.to_i32 (ref.func $triple)))
                (call_ref (type $unary) (local.get $x) (funcref.from_i32 (local.get $id))))
              (func (export "bad_id") (result i32)
                (call_ref (type $unary) (i32.const 5) (funcref.from_i32 (i32.const 777))))
              (func (export "bad_sig") (result i32)
                (local $id i32)
                (local.set $id (funcref.to_i32 (ref.func $triple)))
                (call_ref (type $binary) (i32.const 5) (i32.const 6) (funcref.from_i32 (local.get $id))))
            )
        )";
        Runtime rt;
        auto& inst = rt.instantiateWat("m", wat);
        auto res = inst.invoke("ok", {TypedValue::i32(14)});
        EXPECT_EQ(res.size(), 1u);
        EXPECT_EQ(res[0].val.i32, 42);

        bool trappedId = false;
        try { inst.invoke("bad_id"); } catch (const TrapError&) { trappedId = true; }
        EXPECT_TRUE(trappedId);

        bool trappedSig = false;
        try { inst.invoke("bad_sig"); } catch (const TrapError&) { trappedSig = true; }
        EXPECT_TRUE(trappedSig);
    }

    // 4. Saturating float-to-int trunc_sat opcodes (NaN -> 0, +inf -> max, -inf -> min/0)
    {
        const char* wat = R"(
            (module
              (func (export "i32s_hi") (result i32) (i32.trunc_sat_f64_s (f64.const 1e20)))
              (func (export "i32s_lo") (result i32) (i32.trunc_sat_f64_s (f64.const -1e20)))
              (func (export "i32s_nan") (result i32) (i32.trunc_sat_f64_s (f64.div (f64.const 0.0) (f64.const 0.0))))
              (func (export "i32u_neg") (result i32) (i32.trunc_sat_f32_u (f32.const -5.5)))
              (func (export "i32u_hi") (result i32) (i32.trunc_sat_f64_u (f64.const 1e20)))
              (func (export "i64s_hi") (result i64) (i64.trunc_sat_f64_s (f64.const 1e30)))
              (func (export "i64s_lo") (result i64) (i64.trunc_sat_f64_s (f64.const -1e30)))
              (func (export "i64u_neg") (result i64) (i64.trunc_sat_f64_u (f64.const -1.0)))
              (func (export "i64u_hi") (result i64) (i64.trunc_sat_f64_u (f64.const 1e30)))
              (func (export "i32s_norm") (result i32) (i32.trunc_sat_f64_s (f64.const -42.9)))
            )
        )";
        Runtime rt;
        auto& inst = rt.instantiateWat("m", wat);
        EXPECT_EQ(inst.invoke("i32s_hi")[0].val.i32, std::numeric_limits<int32_t>::max());
        EXPECT_EQ(inst.invoke("i32s_lo")[0].val.i32, std::numeric_limits<int32_t>::min());
        EXPECT_EQ(inst.invoke("i32s_nan")[0].val.i32, 0);
        EXPECT_EQ(inst.invoke("i32u_neg")[0].val.u32, 0u);
        EXPECT_EQ(inst.invoke("i32u_hi")[0].val.u32, std::numeric_limits<uint32_t>::max());
        EXPECT_EQ(inst.invoke("i64s_hi")[0].val.i64, std::numeric_limits<int64_t>::max());
        EXPECT_EQ(inst.invoke("i64s_lo")[0].val.i64, std::numeric_limits<int64_t>::min());
        EXPECT_EQ(inst.invoke("i64u_neg")[0].val.u64, 0ull);
        EXPECT_EQ(inst.invoke("i64u_hi")[0].val.u64, std::numeric_limits<uint64_t>::max());
        EXPECT_EQ(inst.invoke("i32s_norm")[0].val.i32, -42);
    }
}

int main() {
    RUN_TEST(testZeroCopyCrossModulePipeline);
    RUN_TEST(testCrossModuleCallRefAndModuleIsolation);
    RUN_TEST(testCrossModuleReallocAndHostFuncRef);
    RUN_TEST(testLinkerNegativeChecks);
    RUN_TEST(testImportGraphAndResolver);
    RUN_TEST(testUnifiedHostFuncsAndMemStats);
    RUN_TEST(testCollisionSafeMinification);
    RUN_TEST(testVmPrimitives);

    std::cout << "[Phase 3] All " << gPassed << " multi-module Runtime/Linker tests passed!\n";
    return 0;
}
