#include "segmem/minify.hpp"
#include "segmem/runtime.hpp"
#include "segmem/wasm_binary.hpp"

#include <cstdlib>
#include <fstream>
#include <iostream>
#include <limits>
#include <sstream>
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

static void testZeroCopyCrossModulePipeline() {
    const char* producerWat = R"(
    (module
      ;; Allocates an array of n i32s: [10, 20, 30, ...] and returns (ptr, count)
      (func (export "make_seq") (param $n i32) (result ptr i32)
        (local $p ptr)
        (local $i i32)
        (local.set $p (ptr.alloc (i32.mul (local.get $n) (i32.const 4))))
        (loop $fill
          (if (i32.lt_s (local.get $i) (local.get $n))
            (then
              (ptr.write_i32 (local.get $p) (i32.mul (local.get $i) (i32.const 4))
                (i32.mul (i32.add (local.get $i) (i32.const 1)) (i32.const 10)))
              (local.set $i (i32.add (local.get $i) (i32.const 1)))
              (br $fill))))
        (local.get $p)
        (local.get $n))
    )
    )";

    const char* transformWat = R"(
    (module
      ;; Scales elements in-place on a caller-owned slice (zero-copy!)
      (func (export "scale_in_place") (param $p ptr) (param $count i32) (param $factor i32)
        (local $i i32)
        (local $pos i32)
        (loop $lp
          (if (i32.lt_s (local.get $i) (local.get $count))
            (then
              (local.set $pos (i32.mul (local.get $i) (i32.const 4)))
              (ptr.write_i32 (local.get $p) (local.get $pos)
                (i32.mul (ptr.read_i32 (local.get $p) (local.get $pos)) (local.get $factor)))
              (local.set $i (i32.add (local.get $i) (i32.const 1)))
              (br $lp)))))
    )
    )";

    const char* consumerWat = R"(
    (module
      (import "producer" "make_seq" (func $make_seq (param i32) (result ptr i32)))
      (import "transform" "scale_in_place" (func $scale (param ptr i32 i32)))

      (func (export "run") (param $n i32) (result i32)
        (local $p ptr)
        (local $cnt i32)
        (local $i i32)
        (local $sum i32)

        (call $make_seq (local.get $n))
        (local.set $cnt) (local.set $p)

        ;; Scale in place by 3 in another module
        (call $scale (local.get $p) (local.get $cnt) (i32.const 3))

        ;; Sum in consumer
        (loop $acc
          (if (i32.lt_s (local.get $i) (local.get $cnt))
            (then
              (local.set $sum
                (i32.add (local.get $sum)
                  (ptr.read_i32 (local.get $p) (i32.mul (local.get $i) (i32.const 4)))))
              (local.set $i (i32.add (local.get $i) (i32.const 1)))
              (br $acc))))

        (ptr.free (local.get $p))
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
    // and passes a funcref callback + struct ptr to Module B.
    const char* modAWat = R"(
    (module
      (type $cb (func (param i32) (result i32)))
      (import "runner" "apply_twice" (func $apply_twice (param ptr i32) (result i32)))

      (global $bias (mut i32) (i32.const 100))
      (data $tag "MODA")

      (func $add_bias (type $cb) (param $x i32) (result i32)
        ;; Accesses Module A's own global and data segment even when called via call_ref from Module B!
        (global.set $bias (i32.add (global.get $bias) (i32.const 1)))
        (i32.add (local.get $x)
          (i32.add (global.get $bias)
                   (ptr.read_u8 (ptr.data $tag) (i32.const 0))))) ;; 'M' = 77

      (func (export "run") (result i32)
        (local $ctx ptr)
        (local $res i32)
        ;; Store funcref inside a shared flat block and pass to runner module
        (local.set $ctx (ptr.alloc (i32.const 4)))
        (ptr.write_i32 (local.get $ctx) (i32.const 0) (funcref.to_i32 (ref.func $add_bias)))
        (local.set $res (call $apply_twice (local.get $ctx) (i32.const 10)))
        (ptr.free (local.get $ctx))
        (local.get $res))

      (func (export "get_bias") (result i32)
        (global.get $bias))
    )
    )";

    const char* runnerWat = R"(
    (module
      (type $cb (func (param i32) (result i32)))
      (global $bias (mut i32) (i32.const 9999)) ;; Different module's global with same name

      (func (export "apply_twice") (param $ctx ptr) (param $x i32) (result i32)
        (local $fn funcref)
        (local.set $fn (funcref.from_i32 (ptr.read_i32 (local.get $ctx) (i32.const 0))))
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
      ;; Dynamic i32 array: header block { data: ptr (0), len: i32 (8), cap: i32 (12) }
      (func (export "vec_new") (result ptr)
        (local $v ptr)
        (local.set $v (ptr.alloc (i32.const 16)))
        (ptr.write_ptr (local.get $v) (i32.const 0)  (ptr.alloc (i32.const 8))) ;; cap = 2
        (ptr.write_i32 (local.get $v) (i32.const 8)  (i32.const 0))
        (ptr.write_i32 (local.get $v) (i32.const 12) (i32.const 2))
        (local.get $v))

      (func (export "vec_push") (param $v ptr) (param $val i32)
        (local $data ptr)
        (local $len i32)
        (local $cap i32)
        (local.set $data (ptr.read_ptr (local.get $v) (i32.const 0)))
        (local.set $len  (ptr.read_i32 (local.get $v) (i32.const 8)))
        (local.set $cap  (ptr.read_i32 (local.get $v) (i32.const 12)))
        (if (i32.eq (local.get $len) (local.get $cap))
          (then
            (local.set $cap (i32.mul (local.get $cap) (i32.const 2)))
            (local.set $data (ptr.realloc (local.get $data) (i32.mul (local.get $cap) (i32.const 4))))
            (ptr.write_ptr (local.get $v) (i32.const 0)  (local.get $data))
            (ptr.write_i32 (local.get $v) (i32.const 12) (local.get $cap))))
        (ptr.write_i32 (local.get $data) (i32.mul (local.get $len) (i32.const 4)) (local.get $val))
        (ptr.write_i32 (local.get $v) (i32.const 8) (i32.add (local.get $len) (i32.const 1))))

      (func (export "vec_free") (param $v ptr)
        (ptr.free (ptr.read_ptr (local.get $v) (i32.const 0)))
        (ptr.free (local.get $v)))
    )
    )";

    const char* appWat = R"(
    (module
      (import "vec" "vec_new"  (func $vec_new  (result ptr)))
      (import "vec" "vec_push" (func $vec_push (param ptr i32)))
      (import "vec" "vec_free" (func $vec_free (param ptr)))

      (func (export "main") (result i32)
        (local $v ptr)
        (local $data ptr)
        (local $i i32)
        (local $sum i32)
        (local.set $v (call $vec_new))
        ;; Push 1..10 (triggers multiple ptr.reallocs in vec module)
        (loop $push
          (if (i32.lt_s (local.get $i) (i32.const 10))
            (then
              (call $vec_push (local.get $v) (i32.add (local.get $i) (i32.const 1)))
              (local.set $i (i32.add (local.get $i) (i32.const 1)))
              (br $push))))
        ;; Read directly from vec's backing buffer in app module (zero-copy!)
        (local.set $data (ptr.read_ptr (local.get $v) (i32.const 0)))
        (local.set $i (i32.const 0))
        (loop $acc
          (if (i32.lt_s (local.get $i) (i32.const 10))
            (then
              (local.set $sum (i32.add (local.get $sum)
                (ptr.read_i32 (local.get $data) (i32.mul (local.get $i) (i32.const 4)))))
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

    // Cyclic dependency resolves cleanly via two-phase linking
    {
        const char* cyc1 = R"(
          (module
            (import "cyc2" "f" (func $f2 (result i32)))
            (func (export "f") (result i32) (i32.const 1))
            (func (export "call2") (result i32) (call $f2)))
        )";
        const char* cyc2 = R"(
          (module
            (import "cyc1" "f" (func $f1 (result i32)))
            (func (export "f") (result i32) (i32.const 2))
            (func (export "call1") (result i32) (call $f1)))
        )";
        Runtime rt;
        std::vector<std::pair<std::string, CompiledModule>> batch;
        batch.emplace_back("cyc1", compileWat(cyc1));
        batch.emplace_back("cyc2", compileWat(cyc2));
        rt.instantiateGraph(std::move(batch));
        EXPECT_EQ(rt.invoke("cyc1", "call2")[0].val.i32, 2);
        EXPECT_EQ(rt.invoke("cyc2", "call1")[0].val.i32, 1);
    }
}

static void testUnifiedHostFuncsAndMemStats() {
    const char* wat = R"(
      (module
        (import "host" "print_i32"       (func $print_i32 (param i32)))
        (import "host" "print_str"       (func $print_str (param ptr i32)))
        (import "host" "trace_mem_stats" (func $trace_mem (param ptr i32)))
        (data $msg "hello")
        (data $lbl "after")
        (func (export "run")
          (local $p ptr)
          (call $print_i32 (i32.const 7))
          (call $print_str (ptr.data $msg) (i32.const 5))
          (local.set $p (ptr.alloc (i32.const 64)))
          (ptr.free (local.get $p))
          (call $trace_mem (ptr.data $lbl) (i32.const 5)))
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
        rt.registerHostFuncs(out);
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
    // 1. 32-bit ptr low-bit tagging/untagging roundtrip via ptr.to_i32 / ptr.from_i32
    {
        const char* wat = R"(
            (module
              (func (export "roundtrip") (result i32)
                (local $p ptr)
                (local $tagged i32)
                (local $untagged ptr)
                (local $val i32)
                (local.set $p (ptr.alloc (i32.const 16)))
                (ptr.write_i32 (local.get $p) (i32.const 8) (i32.const 12345))
                ;; low-bit tag & untag (bits 0..1) on 32-bit ptr
                (local.set $tagged (i32.or (ptr.to_i32 (ptr.add (local.get $p) (i32.const 8))) (i32.const 1)))
                (local.set $untagged (ptr.from_i32 (i32.and (local.get $tagged) (i32.const -4))))
                (local.set $val (ptr.read_i32 (local.get $untagged) (i32.const 0)))
                (ptr.free (local.get $p))
                (local.get $val)
              )
            )
        )";
        for (MemoryMode mode : {MemoryMode::Packed32, MemoryMode::SoftVAddr, MemoryMode::MmapTlsf}) {
            Runtime rt(mode);
            auto& inst = rt.instantiateWat("m", wat);
            auto res = inst.invoke("roundtrip");
            EXPECT_EQ(res.size(), 1u);
            EXPECT_EQ(res[0].val.i32, 12345);
            EXPECT_EQ(rt.memory().liveBlockCount(), 0u);
        }
    }

    // 2. Host safety: forged ptr via ptr.from_i32 traps on read and free
    {
        const char* wat = R"(
            (module
              (func (export "bad_read") (result i32)
                (ptr.read_i32 (ptr.from_i32 (i32.const -559087616)) (i32.const 0)))
              (func (export "bad_free")
                (ptr.free (ptr.from_i32 (i32.const -559087616))))
            )
        )";
        for (MemoryMode mode : {MemoryMode::Packed32, MemoryMode::SoftVAddr, MemoryMode::MmapTlsf}) {
            Runtime rt(mode);
            auto& inst = rt.instantiateWat("m", wat);
            bool trappedRead = false;
            try { inst.invoke("bad_read"); } catch (const TrapError&) { trappedRead = true; }
            EXPECT_TRUE(trappedRead);
            bool trappedFree = false;
            try { inst.invoke("bad_free"); } catch (const TrapError&) { trappedFree = true; }
            EXPECT_TRUE(trappedFree);
        }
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

static void testRustAllocRuntime() {
    // 1. Canonical on-disk runtime/rust_alloc.wat matches built-in rustAllocWatSource()
    {
        std::ifstream in("runtime/rust_alloc.wat", std::ios::binary);
        EXPECT_TRUE(static_cast<bool>(in));
        std::ostringstream ss;
        ss << in.rdbuf();
        EXPECT_EQ(ss.str(), std::string(rustAllocWatSource()));
    }

    // 2. Test initial allocation (MIN_NON_ZERO_CAP), doubling growth with data preservation,
    //    grow_amortized large reserve, and finish_grow in both VM and JIT modes.
    const char* userWat = R"(
      (module
        (import "rust_alloc" "raw_vec_grow_one"
          (func $grow_one (param ptr i32)))
        (import "rust_alloc" "raw_vec_grow_amortized"
          (func $grow_amortized (param ptr i32 i32 i32)))
        (import "rust_alloc" "raw_vec_finish_grow"
          (func $finish_grow (param ptr i32 i32) (result ptr)))

        (func (export "test_min_cap") (param $elem_size i32) (result i32)
          (local $rv ptr)
          (local $cap i32)
          (local $buf ptr)
          (local.set $rv (ptr.frame_alloc (i32.const 8)))
          (ptr.write_i32 (local.get $rv) (i32.const 0) (i32.const 0))
          (call $grow_one (local.get $rv) (local.get $elem_size))
          (local.set $cap (ptr.read_i32 (local.get $rv) (i32.const 0)))
          (local.set $buf (ptr.read_ptr (local.get $rv) (i32.const 4)))
          (ptr.free (local.get $buf))
          (ptr.frame_free (local.get $rv))
          (local.get $cap))

        (func (export "test_double_and_preserve") (result i32)
          (local $rv ptr)
          (local $buf ptr)
          (local $i i32)
          (local $sum i32)
          (local.set $rv (ptr.frame_alloc (i32.const 8)))
          (ptr.write_i32 (local.get $rv) (i32.const 0) (i32.const 0))

          ;; 0 -> 4 (elem_size=4)
          (call $grow_one (local.get $rv) (i32.const 4))
          (local.set $buf (ptr.read_ptr (local.get $rv) (i32.const 4)))
          (ptr.write_i32 (local.get $buf) (i32.const 0) (i32.const 10))
          (ptr.write_i32 (local.get $buf) (i32.const 4) (i32.const 20))
          (ptr.write_i32 (local.get $buf) (i32.const 8) (i32.const 30))
          (ptr.write_i32 (local.get $buf) (i32.const 12) (i32.const 40))

          ;; 4 -> 8
          (call $grow_one (local.get $rv) (i32.const 4))
          (local.set $buf (ptr.read_ptr (local.get $rv) (i32.const 4)))
          (ptr.write_i32 (local.get $buf) (i32.const 16) (i32.const 50))

          ;; 8 -> 20 via grow_amortized(len=5, additional=15)
          (call $grow_amortized (local.get $rv) (i32.const 5) (i32.const 15) (i32.const 4))
          (local.set $buf (ptr.read_ptr (local.get $rv) (i32.const 4)))

          ;; Sum preserved elements + new cap (10+20+30+40+50 = 150, cap = 20 -> 150*100 + 20 = 15020)
          (local.set $sum
            (i32.add
              (i32.mul
                (i32.add
                  (i32.add (ptr.read_i32 (local.get $buf) (i32.const 0))
                           (ptr.read_i32 (local.get $buf) (i32.const 4)))
                  (i32.add
                    (i32.add (ptr.read_i32 (local.get $buf) (i32.const 8))
                             (ptr.read_i32 (local.get $buf) (i32.const 12)))
                    (ptr.read_i32 (local.get $buf) (i32.const 16))))
                (i32.const 100))
              (ptr.read_i32 (local.get $rv) (i32.const 0))))
          (ptr.free (local.get $buf))
          (ptr.frame_free (local.get $rv))
          (local.get $sum))

        (func (export "test_overflow") (param $cap i32) (param $elem_size i32)
          (local $rv ptr)
          (local.set $rv (ptr.frame_alloc (i32.const 8)))
          (ptr.write_i32 (local.get $rv) (i32.const 0) (local.get $cap))
          (call $grow_one (local.get $rv) (local.get $elem_size)))

        (func (export "test_amortized_overflow") (param $len i32) (param $add i32) (param $elem_size i32)
          (local $rv ptr)
          (local.set $rv (ptr.frame_alloc (i32.const 8)))
          (ptr.write_i32 (local.get $rv) (i32.const 0) (i32.const 0))
          (call $grow_amortized (local.get $rv) (local.get $len) (local.get $add) (local.get $elem_size)))
      )
    )";

    for (bool jit : {false, true}) {
        Runtime rt;
        rt.setJitEnabled(jit);
        // Auto-registers rust_alloc on demand!
        auto& inst = rt.instantiateWat("user", userWat);
        EXPECT_TRUE(rt.hasInstance("rust_alloc"));

        // MIN_NON_ZERO_CAP: 8 for size 1, 4 for size 2..1024, 1 for size > 1024
        EXPECT_EQ(inst.invoke("test_min_cap", {TypedValue::i32(1)})[0].val.i32, 8);
        EXPECT_EQ(inst.invoke("test_min_cap", {TypedValue::i32(4)})[0].val.i32, 4);
        EXPECT_EQ(inst.invoke("test_min_cap", {TypedValue::i32(1024)})[0].val.i32, 4);
        EXPECT_EQ(inst.invoke("test_min_cap", {TypedValue::i32(2048)})[0].val.i32, 1);

        // Doubling growth + grow_amortized preserves all bytes and frees cleanly
        EXPECT_EQ(inst.invoke("test_double_and_preserve")[0].val.i32, 15020);
        EXPECT_EQ(rt.memory().stats().liveBlocks, 0u);

        // Traps: ZST (elem_size=0), negative elem_size, byte overflow (> i32::MAX), len+add overflow
        EXPECT_TRAP(inst.invoke("test_overflow", {TypedValue::i32(0), TypedValue::i32(0)}));
        EXPECT_TRAP(inst.invoke("test_overflow", {TypedValue::i32(0), TypedValue::i32(-4)}));
        EXPECT_TRAP(inst.invoke("test_overflow", {TypedValue::i32(1 << 29), TypedValue::i32(8)}));
        EXPECT_TRAP(inst.invoke("test_amortized_overflow",
                                {TypedValue::i32(0x7fffffff), TypedValue::i32(1), TypedValue::i32(4)}));
    }

    // 3. OOM trap when exceeding Runtime maxBlockSize
    {
        Runtime rt(1024); // 1 KiB max block size
        auto& inst = rt.instantiateWat("user", userWat);
        EXPECT_TRAP(inst.invoke("test_min_cap", {TypedValue::i32(2048)}));
    }

    // 4. Disabling auto-load traps if rust_alloc is not explicitly registered
    {
        Runtime rt;
        rt.setAutoLoadRustAlloc(false);
        EXPECT_TRAP(rt.instantiateWat("user", userWat));
    }

    // 5. Stateless shortening of both `host` and `rust_alloc` imports resolves and auto-loads cleanly
    {
        const char* mixedWat = R"(
          (module
            (import "host" "print_i32" (func $print_i32 (param i32)))
            (import "rust_alloc" "raw_vec_grow_one" (func $grow_one (param ptr i32)))
            (func (export "main") (result i32)
              (local $rv ptr)
              (local $cap i32)
              (local $buf ptr)
              (local.set $rv (ptr.frame_alloc (i32.const 8)))
              (ptr.write_i32 (local.get $rv) (i32.const 0) (i32.const 0))
              (call $grow_one (local.get $rv) (i32.const 4))
              (local.set $cap (ptr.read_i32 (local.get $rv) (i32.const 0)))
              (local.set $buf (ptr.read_ptr (local.get $rv) (i32.const 4)))
              (call $print_i32 (local.get $cap))
              (ptr.free (local.get $buf))
              (ptr.frame_free (local.get $rv))
              (local.get $cap)))
        )";
        auto wm = parseWatModule(mixedWat);
        ShortenOptions sopts;
        sopts.entryModule = "main";
        shortenWatModule(wm, "main", sopts);

        // Both long host field ("print_i32") and ("rust_alloc", "raw_vec_grow_one") are shortened
        EXPECT_EQ(wm.imports[0].module, "host");
        EXPECT_TRUE(wm.imports[0].field.size() <= 8 && wm.imports[0].field != "print_i32");
        EXPECT_TRUE(wm.imports[1].module.size() <= 8 && wm.imports[1].module != "rust_alloc");
        EXPECT_TRUE(wm.imports[1].field.size() <= 8 && wm.imports[1].field != "raw_vec_grow_one");

        std::ostringstream out;
        Runtime rt;
        rt.registerHostFuncs(out);
        auto& inst = rt.instantiateWasm("main", encodeWatModuleToWasm(wm));
        EXPECT_TRUE(rt.hasInstance("rust_alloc"));
        EXPECT_EQ(inst.invoke("main")[0].val.i32, 4);
        EXPECT_EQ(out.str(), "4\n");
        EXPECT_EQ(rt.memory().stats().liveBlocks, 0u);
    }
}

void testCyclicModuleLinking() {
    // 1. Two-module mutual recursion (even <-> odd) via instantiateWithResolver
    {
        const char* modA = R"(
          (module
            (import "mod_b" "is_odd" (func $is_odd (param i32) (result i32)))
            (func (export "is_even") (param $n i32) (result i32)
              (if (result i32) (i32.eqz (local.get $n))
                (then (i32.const 1))
                (else (call $is_odd (i32.sub (local.get $n) (i32.const 1)))))))
        )";
        const char* modB = R"(
          (module
            (import "mod_a" "is_even" (func $is_even (param i32) (result i32)))
            (func (export "is_odd") (param $n i32) (result i32)
              (if (result i32) (i32.eqz (local.get $n))
                (then (i32.const 0))
                (else (call $is_even (i32.sub (local.get $n) (i32.const 1)))))))
        )";

        Runtime rt;
        auto& instA = rt.instantiateWithResolver(
            "mod_a", compileWat(modA), [&](std::string_view dep) -> CompiledModule {
                if (dep == "mod_b") return compileWat(modB);
                throw TrapError("unexpected dep: " + std::string(dep));
            });

        EXPECT_EQ(instA.invoke("is_even", {TypedValue::i32(10)})[0].val.i32, 1);
        EXPECT_EQ(instA.invoke("is_even", {TypedValue::i32(7)})[0].val.i32, 0);
        EXPECT_EQ(rt.invoke("mod_b", "is_odd", {TypedValue::i32(7)})[0].val.i32, 1);
        EXPECT_EQ(rt.invoke("mod_b", "is_odd", {TypedValue::i32(8)})[0].val.i32, 0);
    }

    // 2. Three-module cycle (A -> B -> C -> A) with cross-cycle (start ...) via instantiateGraph
    {
        const char* modA = R"(
          (module
            (import "b" "step_b" (func $step_b (param i32) (result i32)))
            (global $init_val (export "init_val") (mut i32) (i32.const 0))
            (func $init
              (global.set $init_val (call $step_b (i32.const 5))))
            (start $init)
            (func (export "finish_a") (param $x i32) (result i32)
              (i32.add (local.get $x) (i32.const 100))))
        )";
        const char* modB = R"(
          (module
            (import "c" "step_c" (func $step_c (param i32) (result i32)))
            (func (export "step_b") (param $x i32) (result i32)
              (call $step_c (i32.mul (local.get $x) (i32.const 2)))))
        )";
        const char* modC = R"(
          (module
            (import "a" "finish_a" (func $finish_a (param i32) (result i32)))
            (func (export "step_c") (param $x i32) (result i32)
              (call $finish_a (i32.add (local.get $x) (i32.const 3)))))
        )";

        Runtime rt;
        std::vector<std::pair<std::string, CompiledModule>> graph;
        graph.emplace_back("a", compileWat(modA));
        graph.emplace_back("b", compileWat(modB));
        graph.emplace_back("c", compileWat(modC));
        rt.instantiateGraph(std::move(graph));

        // 5 * 2 = 10 -> +3 = 13 -> +100 = 113
        EXPECT_EQ(rt.instance("a").getGlobal("init_val").val.i32, 113);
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
    RUN_TEST(testRustAllocRuntime);
    RUN_TEST(testCyclicModuleLinking);

    std::cout << "[Phase 3] All " << gPassed << " multi-module Runtime/Linker tests passed!\n";
    return 0;
}
