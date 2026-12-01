#include "segmem/runtime.hpp"
#include "segmem/wasm_binary.hpp"

#include <chrono>
#include <filesystem>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <sstream>
#include <string>
#include <vector>

namespace fs = std::filesystem;
using namespace segmem;

static std::string readText(const fs::path& p) {
    std::ifstream in(p);
    if (!in) throw std::runtime_error("cannot open " + p.string());
    std::ostringstream ss;
    ss << in.rdbuf();
    return ss.str();
}

static double timeMs(int iters, auto&& fn) {
    fn(); // warmup
    auto t0 = std::chrono::steady_clock::now();
    for (int i = 0; i < iters; ++i) {
        fn();
    }
    auto t1 = std::chrono::steady_clock::now();
    return std::chrono::duration<double, std::milli>(t1 - t0).count();
}

static MemoryMode gMemMode = MemoryMode::SoftVAddr;

static void benchSingle(const char* label,
                        const fs::path& watPath,
                        const char* fnName,
                        const std::vector<TypedValue>& args,
                        int iters) {
    std::string wat = readText(watPath);
    auto wasmBin = encodeWatToWasm(wat);

    auto run = [&](bool jit) -> double {
        std::ostringstream sink;
        Runtime rt(gMemMode);
        rt.setJitEnabled(jit);
        rt.registerHostFuncs(sink);
        auto& inst = rt.instantiate("__main__", compileWasmBinary(wasmBin));
        return timeMs(iters, [&]() {
            sink.str("");
            inst.invoke(fnName, args);
        });
    };

    double msInterp = run(false);
    double msJit    = run(true);
    std::cout << std::left << std::setw(32) << label
              << " interp=" << std::right << std::setw(7) << std::fixed << std::setprecision(2) << msInterp << " ms"
              << "   jit=" << std::setw(7) << msJit << " ms"
              << "   wasm=" << std::setw(6) << wasmBin.size() << " B\n";
}

static void benchMulti(const char* label,
                       const fs::path& dir,
                       int iters) {
    std::unordered_map<std::string, std::vector<uint8_t>> bins;
    size_t totalWasm = 0;
    for (const auto& entry : fs::directory_iterator(dir)) {
        if (entry.path().extension() == ".wat") {
            auto bin = encodeWatToWasm(readText(entry.path()));
            totalWasm += bin.size();
            bins[entry.path().stem().string()] = std::move(bin);
        }
    }

    auto run = [&](bool jit) -> double {
        std::ostringstream sink;
        Runtime rt(gMemMode);
        rt.setJitEnabled(jit);
        rt.registerHostFuncs(sink);
        auto resolve = [&](std::string_view modName) -> CompiledModule {
            return compileWasmBinary(bins.at(std::string(modName)));
        };
        auto& inst = rt.instantiateWithResolver(
            "__main__", compileWasmBinary(bins.at("main")), resolve);
        return timeMs(iters, [&]() {
            sink.str("");
            inst.invoke("main");
        });
    };

    double msInterp = run(false);
    double msJit    = run(true);
    std::cout << std::left << std::setw(32) << label
              << " interp=" << std::right << std::setw(7) << std::fixed << std::setprecision(2) << msInterp << " ms"
              << "   jit=" << std::setw(7) << msJit << " ms"
              << "   wasm=" << std::setw(6) << totalWasm << " B\n";
}

int main(int argc, char** argv) {
    for (int i = 1; i < argc; ++i) {
        std::string a = argv[i];
        if (a.rfind("--mem-mode=", 0) == 0) {
            gMemMode = parseMemoryMode(a.substr(11));
        } else if (a == "--mem-mode" && i + 1 < argc) {
            gMemMode = parseMemoryMode(argv[++i]);
        }
    }
    std::cout << "=== SegMem VM 01: llvm2wat (.wasm) Benchmarks [mem-mode="
              << memoryModeName(gMemMode) << "] ===\n";
    fs::path root = "examples/llvm_rust";

    benchSingle("01 fib(40) x 50k",
                root / "01_scalars_cfg_and_phi.wat",
                "fib", {TypedValue::i32(40)}, 50000);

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

    benchMulti("16 reactive signals x 5k",
               root / "16_reactive_signals", 5000);

    return 0;
}
