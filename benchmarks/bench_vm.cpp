#include "optrich/jit.hpp"
#include "optrich/runtime.hpp"

#include <chrono>
#include <iomanip>
#include <iostream>
#include <string>

using namespace optrich;

static double timeMs(auto&& fn, int64_t& outRes) {
    auto t0 = std::chrono::steady_clock::now();
    outRes = fn();
    auto t1 = std::chrono::steady_clock::now();
    return std::chrono::duration<double, std::milli>(t1 - t0).count();
}

static void runCompare(const char* name, auto&& runInterp, auto&& runJit) {
    int64_t rInterp = 0, rJit = 0;
    double msInterp = timeMs(runInterp, rInterp);
    double msJit    = timeMs(runJit, rJit);
    if (rInterp != rJit) {
        std::cerr << "MISMATCH in " << name << ": interp=" << rInterp << " jit=" << rJit << "\n";
        std::exit(1);
    }
    double speedup = msInterp / msJit;
    std::cout << std::left << std::setw(32) << name
              << " interp=" << std::right << std::setw(7) << std::fixed << std::setprecision(2) << msInterp << " ms"
              << "   jit=" << std::setw(7) << msJit << " ms"
              << "   speedup=" << std::setprecision(2) << speedup << "x"
              << "   res=" << rJit << "\n";
}

int main() {
    std::cout << "=== Optrich VM 03 Benchmarks (Interpreter vs Baseline JIT ["
              << (isJitSupported() ? "aarch64" : "fallback") << "]) ===\n";

    // 1. Tight i32 array sum loop (exercises inline bounds-checked mem.read_i32/write_i32)
    {
        const char* wat = R"(
        (module
          (func (export "sum_arr") (param $n i32) (result i32)
            (local $buf handle)
            (local $i i32)
            (local $off i32)
            (local $sum i32)
            (local.set $buf (mem.alloc (i32.mul (local.get $n) (i32.const 4))))
            (loop $fill
              (if (i32.lt_s (local.get $i) (local.get $n))
                (then
                  (mem.write_i32 (local.get $buf) (local.get $off) (local.get $i))
                  (local.set $i (i32.add (local.get $i) (i32.const 1)))
                  (local.set $off (i32.add (local.get $off) (i32.const 4)))
                  (br $fill))))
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
        Runtime rtI, rtJ;
        rtJ.setJitEnabled(true);
        rtI.instantiateWat("bench", wat);
        rtJ.instantiateWat("bench", wat);
        runCompare("flat array fill+sum (2M i32)",
                   [&]() { return rtI.invoke("bench", "sum_arr", {TypedValue::i32(2000000)})[0].val.i32; },
                   [&]() { return rtJ.invoke("bench", "sum_arr", {TypedValue::i32(2000000)})[0].val.i32; });
    }

    // 2. Recursive fib(32) (exercises native CallLocal)
    {
        const char* wat = R"(
        (module
          (func $fib (export "fib") (param $n i32) (result i32)
            (if (result i32) (i32.lt_s (local.get $n) (i32.const 2))
              (then (local.get $n))
              (else
                (i32.add
                  (call $fib (i32.sub (local.get $n) (i32.const 1)))
                  (call $fib (i32.sub (local.get $n) (i32.const 2)))))))
        )
        )";
        Runtime rtI, rtJ;
        rtJ.setJitEnabled(true);
        rtI.instantiateWat("fib", wat);
        rtJ.instantiateWat("fib", wat);
        runCompare("recursive fib(32)",
                   [&]() { return rtI.invoke("fib", "fib", {TypedValue::i32(32)})[0].val.i32; },
                   [&]() { return rtJ.invoke("fib", "fib", {TypedValue::i32(32)})[0].val.i32; });
    }

    // 3. Cross-module zero-copy slice scan (1M calls across module boundary)
    {
        const char* libWat = R"(
        (module
          (func (export "read_at") (param $h handle) (param $off i32) (result i32)
            (mem.read_i32 (local.get $h) (local.get $off)))
        )
        )";
        const char* appWat = R"(
        (module
          (import "lib" "read_at" (func $read_at (param handle i32) (result i32)))
          (func (export "run") (param $iters i32) (result i32)
            (local $h handle)
            (local $i i32)
            (local $sum i32)
            (local.set $h (mem.alloc (i32.const 16)))
            (mem.write_i32 (local.get $h) (i32.const 4) (i32.const 7))
            (loop $lp
              (if (i32.lt_s (local.get $i) (local.get $iters))
                (then
                  (local.set $sum (i32.add (local.get $sum) (call $read_at (local.get $h) (i32.const 4))))
                  (local.set $i (i32.add (local.get $i) (i32.const 1)))
                  (br $lp))))
            (mem.free (local.get $h))
            (local.get $sum))
        )
        )";
        Runtime rtI, rtJ;
        rtJ.setJitEnabled(true);
        rtI.instantiateWat("lib", libWat);
        rtI.instantiateWat("app", appWat);
        rtJ.instantiateWat("lib", libWat);
        rtJ.instantiateWat("app", appWat);
        runCompare("cross-module calls (1M iters)",
                   [&]() { return rtI.invoke("app", "run", {TypedValue::i32(1000000)})[0].val.i32; },
                   [&]() { return rtJ.invoke("app", "run", {TypedValue::i32(1000000)})[0].val.i32; });
    }

    return 0;
}
