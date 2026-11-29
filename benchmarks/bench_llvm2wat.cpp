#include "optrich/runtime.hpp"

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
    rtWat.registerHostFuncs(sink, true);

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
    rtWat.registerHostFuncs(sink, true);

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

int main() {
    std::cout << "=== Optrich VM 03: llvm2wat (.wat) Benchmarks ===\n";
    fs::path root = "examples/llvm_rust";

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
