#include "optrich/runtime.hpp"
#include "optrich/wasm_binary.hpp"

#include <chrono>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <string>
#include <vector>

using namespace optrich;

static std::vector<uint8_t> readBin(const std::string& p) {
    std::ifstream in(p, std::ios::binary);
    if (!in) throw std::runtime_error("cannot open " + p);
    return std::vector<uint8_t>((std::istreambuf_iterator<char>(in)),
                                 std::istreambuf_iterator<char>());
}

struct BenchCase {
    const char* name;
    const char* fn;
    int32_t arg;
    int itersInterp;
    int itersJit;
};

static double runOne(const std::vector<uint8_t>& wasm,
                     const char* fn,
                     int32_t arg,
                     int iters,
                     bool jit,
                     int32_t& outRes,
                     size_t& outLeaked) {
    Runtime rt;
    rt.setJitEnabled(jit);
    auto& inst = rt.instantiateWasm("bench", wasm);
    std::vector<TypedValue> args = {TypedValue::i32(arg)};

    size_t blocksBefore = rt.memory().stats().liveBlocks;
    // Warmup
    auto r0 = inst.invoke(fn, args);
    outRes = r0[0].val.i32;

    auto t0 = std::chrono::steady_clock::now();
    for (int i = 0; i < iters; ++i) {
        auto r = inst.invoke(fn, args);
        outRes = r[0].val.i32;
    }
    auto t1 = std::chrono::steady_clock::now();
    size_t blocksAfter = rt.memory().stats().liveBlocks;
    outLeaked = (blocksAfter > blocksBefore) ? (blocksAfter - blocksBefore) : 0;
    return std::chrono::duration<double, std::milli>(t1 - t0).count();
}

int main(int argc, char** argv) {
    std::string dir = (argc > 1) ? argv[1] : "build/bench_lang_out";
    auto wasmC  = readBin(dir + "/bench_c.wasm");
    auto wasmRs = readBin(dir + "/bench_rs.wasm");

    std::vector<BenchCase> cases = {
        {"collatz(5000)",   "bench_collatz",  5000,  20, 100},
        {"sieve(10000)",    "bench_sieve",    10000, 50, 200},
        {"vec_sort(1000)",  "bench_vec_sort", 1000,  50, 200},
        {"tree(depth=10)",  "bench_tree",     10,    50, 200},
    };

    for (bool jit : {false, true}) {
        std::cout << "\n=== " << (jit ? "AArch64 Baseline JIT" : "Interpreter") << " (ms, lower is better) ===\n";
        std::cout << std::left << std::setw(18) << "Benchmark"
                  << std::right << std::setw(10) << "C"
                  << std::setw(10) << "Rust"
                  << std::setw(12) << "Result"
                  << std::setw(8)  << "Leaks" << "\n";
        for (const auto& c : cases) {
            int iters = jit ? c.itersJit : c.itersInterp;
            int32_t rc = 0, rrs = 0;
            size_t lc = 0, lrs = 0;
            double mc  = runOne(wasmC,  c.fn, c.arg, iters, jit, rc,  lc);
            double mrs = runOne(wasmRs, c.fn, c.arg, iters, jit, rrs, lrs);
            if (rc != rrs) {
                std::cerr << "MISMATCH on " << c.name << ": C=" << rc
                          << " Rust=" << rrs << "\n";
                return 1;
            }
            std::cout << std::left << std::setw(18) << c.name
                      << std::right << std::fixed << std::setprecision(2)
                      << std::setw(10) << mc
                      << std::setw(10) << mrs
                      << std::setw(12) << rc
                      << std::setw(8)  << (lc + lrs) << "\n";
        }
    }
    return 0;
}
