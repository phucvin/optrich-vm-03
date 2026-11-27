#include "optrich/runtime.hpp"
#include "optrich/wasm32_transpiler.hpp"

#include <chrono>
#include <iomanip>
#include <iostream>
#include <string>
#include <vector>

using namespace optrich;

static void runBench(const char* name, auto&& fn) {
    auto t0 = std::chrono::steady_clock::now();
    int64_t res = fn();
    auto t1 = std::chrono::steady_clock::now();
    double ms = std::chrono::duration<double, std::milli>(t1 - t0).count();
    std::cout << std::left << std::setw(34) << name
              << " result=" << std::setw(12) << res
              << " time=" << std::fixed << std::setprecision(2) << ms << " ms\n";
}

int main() {
    std::cout << "=== Optrich VM 03 Benchmarks ===\n";

    // 1. Tight i32 array sum loop (exercises peephole LocalIncI32, LocalGetLocalLtS, LocalMemReadI32)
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
        Runtime rt;
        rt.instantiateWat("bench", wat);
        runBench("flat array fill+sum (2M i32)", [&]() {
            return rt.invoke("bench", "sum_arr", {TypedValue::i32(2000000)})[0].val.i32;
        });
    }

    // 2. Recursive fib(32) (exercises CallLocal flat call stack)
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
        Runtime rt;
        rt.instantiateWat("fib", wat);
        runBench("recursive fib(32)", [&]() {
            return rt.invoke("fib", "fib", {TypedValue::i32(32)})[0].val.i32;
        });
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
        Runtime rt;
        rt.instantiateWat("lib", libWat);
        rt.instantiateWat("app", appWat);
        runBench("cross-module calls (1M iters)", [&]() {
            return rt.invoke("app", "run", {TypedValue::i32(1000000)})[0].val.i32;
        });
    }

    // 4. Transpiled wasm32 linear-memory loop: unfused vs fused GlobalMemRead/Write
    {
        // Minimal wasm32 module: sum_mem(n) fills 4*n bytes then sums them via i32.store/i32.load
        auto pushU32 = [](std::vector<uint8_t>& b, uint32_t v) {
            do {
                uint8_t byte = static_cast<uint8_t>(v & 0x7Fu);
                v >>= 7;
                if (v) byte |= 0x80u;
                b.push_back(byte);
            } while (v);
        };
        auto addSec = [&](std::vector<uint8_t>& m, uint8_t id, const std::vector<uint8_t>& s) {
            m.push_back(id);
            pushU32(m, static_cast<uint32_t>(s.size()));
            m.insert(m.end(), s.begin(), s.end());
        };
        std::vector<uint8_t> wasm = {0x00, 0x61, 0x73, 0x6D, 0x01, 0x00, 0x00, 0x00};
        // Type 0: (i32) -> (i32)
        addSec(wasm, 1, {1, 0x60, 1, 0x7F, 1, 0x7F});
        // Func 0: type 0
        addSec(wasm, 3, {1, 0});
        // Memory: 128 pages (8 MiB)
        {
            std::vector<uint8_t> ms = {1, 0};
            pushU32(ms, 128);
            addSec(wasm, 5, ms);
        }
        // Export "sum_mem" -> func 0
        addSec(wasm, 7, {1, 7, 's', 'u', 'm', '_', 'm', 'e', 'm', 0, 0});
        // Code: params: 0=n; locals: 1=i, 2=off, 3=sum
        {
            std::vector<uint8_t> c = {
                1, 3, 0x7F, // 3 i32 locals
                // fill loop
                0x03, 0x40,
                  0x20, 1, 0x20, 0, 0x48, // i < n
                  0x04, 0x40,
                    0x20, 2, 0x20, 1, 0x36, 2, 0, // i32.store(off, i)
                    0x20, 1, 0x41, 1, 0x6A, 0x21, 1, // i += 1
                    0x20, 2, 0x41, 4, 0x6A, 0x21, 2, // off += 4
                    0x0C, 1, // br loop
                  0x0B,
                0x0B,
                0x41, 0, 0x21, 1,
                0x41, 0, 0x21, 2,
                // sum loop
                0x03, 0x40,
                  0x20, 1, 0x20, 0, 0x48,
                  0x04, 0x40,
                    0x20, 3, 0x20, 2, 0x28, 2, 0, 0x6A, 0x21, 3, // sum += i32.load(off)
                    0x20, 1, 0x41, 1, 0x6A, 0x21, 1,
                    0x20, 2, 0x41, 4, 0x6A, 0x21, 2,
                    0x0C, 1,
                  0x0B,
                0x0B,
                0x20, 3, 0x0B
            };
            std::vector<uint8_t> cs;
            pushU32(cs, 1);
            pushU32(cs, static_cast<uint32_t>(c.size()));
            cs.insert(cs.end(), c.begin(), c.end());
            addSec(wasm, 10, cs);
        }

        // Unfused GlobalMem
        {
            Runtime rt;
            TranspileOptions topts;
            topts.enablePeephole = true;
            topts.fuseGlobalMem  = false;
            rt.instantiate("unfused", transpileWasm32(wasm, topts));
            runBench("wasm32 array (1M i32, unfused)", [&]() {
                return rt.invoke("unfused", "sum_mem", {TypedValue::i32(1000000)})[0].val.i32;
            });
        }
        // Fused GlobalMemRead*/GlobalMemWrite*
        {
            Runtime rt;
            TranspileOptions topts;
            topts.enablePeephole = true;
            topts.fuseGlobalMem  = true;
            rt.instantiate("fused", transpileWasm32(wasm, topts));
            runBench("wasm32 array (1M i32, fused)", [&]() {
                return rt.invoke("fused", "sum_mem", {TypedValue::i32(1000000)})[0].val.i32;
            });
        }
    }

    return 0;
}
