#include "optrich/llvm2wat.hpp"
#include "optrich/llvm_parser.hpp"
#include "optrich/runtime.hpp"
#include "optrich/wasm_binary.hpp"

#include <chrono>
#include <filesystem>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <sstream>
#include <string>
#include <vector>

namespace fs = std::filesystem;
using namespace optrich;

static std::string readText(const fs::path& p) {
    std::ifstream in(p);
    if (!in) throw std::runtime_error("cannot open " + p.string());
    std::ostringstream ss;
    ss << in.rdbuf();
    return ss.str();
}

static double timeMs(int iters, auto&& fn) {
    // Warmup
    fn();
    auto t0 = std::chrono::steady_clock::now();
    for (int i = 0; i < iters; ++i) {
        fn();
    }
    auto t1 = std::chrono::steady_clock::now();
    return std::chrono::duration<double, std::milli>(t1 - t0).count();
}

static void benchSingle(const char* label,
                        const fs::path& watPath,
                        const char* fnName,
                        const std::vector<TypedValue>& args,
                        int iters) {
    std::ostringstream sink;
    Runtime rtWat;
    rtWat.registerHostFuncs(sink);

    auto& iWat = rtWat.instantiateWat("__main__", readText(watPath));

    double msWat = timeMs(iters, [&]() {
        sink.str("");
        iWat.invoke(fnName, args);
    });
    std::cout << std::left << std::setw(34) << label
              << " llvm2wat=" << std::right << std::setw(7) << std::fixed << std::setprecision(2) << msWat << " ms\n";
}

static void benchMulti(const char* label,
                       const fs::path& dir,
                       int iters) {
    std::ostringstream sink;
    Runtime rtWat;
    rtWat.registerHostFuncs(sink);

    auto resolveWat = [&](std::string_view modName) -> CompiledModule {
        return compileWat(readText(dir / (std::string(modName) + ".wat")));
    };

    auto& iWat = rtWat.instantiateWithResolver(
        "__main__", compileWat(readText(dir / "main.wat")), resolveWat);

    double msWat = timeMs(iters, [&]() {
        sink.str("");
        iWat.invoke("main");
    });
    std::cout << std::left << std::setw(34) << label
              << " llvm2wat=" << std::right << std::setw(7) << std::fixed << std::setprecision(2) << msWat << " ms\n";
}

static void compareSingle(const char* label,
                          const fs::path& llPath,
                          const char* fnName,
                          const std::vector<TypedValue>& args,
                          int iters) {
    std::string ir = readText(llPath);
    auto runMode = [&](bool packed, bool jit, size_t& wasmBytes) -> double {
        Llvm2WatOptions opts;
        opts.packedPtr = packed;
        std::string wat = compileLlvmIrTextToWat(ir, opts);
        auto bin = encodeWatToWasm(wat);
        wasmBytes = bin.size();

        std::ostringstream sink;
        Runtime rt;
        rt.setJitEnabled(jit);
        rt.registerHostFuncs(sink, packed);
        auto& inst = rt.instantiate("__main__", compileWasmBinary(bin));
        return timeMs(iters, [&]() {
            sink.str("");
            inst.invoke(fnName, args);
        });
    };

    size_t szPair = 0, szPacked = 0;
    double iPair   = runMode(false, false, szPair);
    double iPacked = runMode(true,  false, szPacked);
    double jPair   = runMode(false, true,  szPair);
    double jPacked = runMode(true,  true,  szPacked);

    std::cout << std::left << std::setw(30) << label
              << " | interp: " << std::right << std::setw(6) << std::fixed << std::setprecision(1) << iPair
              << " -> " << std::setw(6) << iPacked << " ms (" << std::setprecision(2) << (iPair / iPacked) << "x)"
              << " | jit: " << std::setw(6) << std::setprecision(1) << jPair
              << " -> " << std::setw(6) << jPacked << " ms (" << std::setprecision(2) << (jPair / jPacked) << "x)"
              << " | wasm: " << std::setw(5) << szPair << " -> " << std::setw(5) << szPacked << " B\n";
}

static void compareMulti(const char* label,
                         const fs::path& dir,
                         int iters) {
    auto runMode = [&](bool packed, bool jit, size_t& totalWasmBytes) -> double {
        Llvm2WatOptions opts;
        opts.packedPtr = packed;
        std::unordered_map<std::string, std::string> irs;
        for (const auto& entry : fs::directory_iterator(dir)) {
            if (entry.path().extension() == ".ll") {
                std::string stem = entry.path().stem().string();
                std::string ir = readText(entry.path());
                if (stem != "main") {
                    LlvmModule m = parseLlvmIr(ir);
                    registerModuleExports(m, stem, opts.importMap);
                }
                irs[stem] = std::move(ir);
            }
        }
        totalWasmBytes = 0;
        std::unordered_map<std::string, std::vector<uint8_t>> bins;
        for (const auto& [stem, ir] : irs) {
            Llvm2WatOptions mopts = opts;
            mopts.moduleName = (stem == "main") ? "__main__" : stem;
            std::string wat = compileLlvmIrTextToWat(ir, mopts);
            auto bin = encodeWatToWasm(wat);
            totalWasmBytes += bin.size();
            bins[stem] = std::move(bin);
        }

        std::ostringstream sink;
        Runtime rt;
        rt.setJitEnabled(jit);
        rt.registerHostFuncs(sink, packed);
        auto resolver = [&](std::string_view modName) -> CompiledModule {
            return compileWasmBinary(bins.at(std::string(modName)));
        };
        auto& inst = rt.instantiateWithResolver(
            "__main__", compileWasmBinary(bins.at("main")), resolver);
        return timeMs(iters, [&]() {
            sink.str("");
            inst.invoke("main");
        });
    };

    size_t szPair = 0, szPacked = 0;
    double iPair   = runMode(false, false, szPair);
    double iPacked = runMode(true,  false, szPacked);
    double jPair   = runMode(false, true,  szPair);
    double jPacked = runMode(true,  true,  szPacked);

    std::cout << std::left << std::setw(30) << label
              << " | interp: " << std::right << std::setw(6) << std::fixed << std::setprecision(1) << iPair
              << " -> " << std::setw(6) << iPacked << " ms (" << std::setprecision(2) << (iPair / iPacked) << "x)"
              << " | jit: " << std::setw(6) << std::setprecision(1) << jPair
              << " -> " << std::setw(6) << jPacked << " ms (" << std::setprecision(2) << (jPair / jPacked) << "x)"
              << " | wasm: " << std::setw(5) << szPair << " -> " << std::setw(5) << szPacked << " B\n";
}

int main(int argc, char** argv) {
    bool comparePacked = false;
    for (int i = 1; i < argc; ++i) {
        if (std::string_view(argv[i]) == "--compare-packed") comparePacked = true;
    }
    fs::path root = "examples/llvm_rust";
    if (comparePacked) {
        std::cout << "=== Optrich VM 03: A/B Benchmark — (handle, i32) vs Packed i64 ===\n";
        compareSingle("01 fib(40) x 50k",               root / "01_scalars_cfg_and_phi.ll",      "fib",         {TypedValue::i32(40)}, 50000);
        compareSingle("02 stack_alloca main x 20k",     root / "02_stack_alloca_and_structs.ll", "main",        {}, 20000);
        compareSingle("03 heap_vec_and_box main x 10k", root / "03_heap_vec_and_box.ll",         "main",        {}, 10000);
        compareMulti ("07 DSU multi-mod main x 5k",     root / "07_disjoint_set_library",        5000);
        compareMulti ("13 AST arena eval main x 10k",   root / "13_shared_arena_ast_eval",       10000);
        compareMulti ("14 graph BFS main x 5k",         root / "14_cross_module_graph_bfs",      5000);
        compareMulti ("16 reactive signals x 5k",       root / "16_reactive_signals",            5000);
        return 0;
    }

    std::cout << "=== Optrich VM 03: llvm2wat (.wat) Benchmarks ===\n";

    benchSingle("01 fib(40) x 50k",
                root / "01_scalars_cfg_and_phi.wat",
                "fib", {TypedValue::i32(40)}, 50000);

    benchSingle("01 classify_op(3,100,7) x 200k",
                root / "01_scalars_cfg_and_phi.wat",
                "classify_op", {TypedValue::i32(3), TypedValue::i32(100), TypedValue::i32(7)}, 200000);

    benchSingle("02 stack_alloca main x 20k",
                root / "02_stack_alloca_and_structs.wat",
                "main", {}, 20000);

    benchSingle("03 heap_vec_and_box main x 10k",
                root / "03_heap_vec_and_box.wat",
                "main", {}, 10000);

    benchMulti("07 DSU multi-mod main x 5k",
               root / "07_disjoint_set_library", 5000);

    benchMulti("13 AST arena eval main x 10k",
               root / "13_shared_arena_ast_eval", 10000);

    benchMulti("14 graph BFS main x 5k",
               root / "14_cross_module_graph_bfs", 5000);

    return 0;
}
