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
                        const fs::path& guessedPath,
                        const char* fnName,
                        const std::vector<TypedValue>& args,
                        int iters) {
    std::ostringstream sink;
    Runtime rtWat, rtGuess;
    rtWat.registerDefaultHostFuncs(sink);
    rtWat.registerTraceHostFuncs(sink);
    rtGuess.registerDefaultHostFuncs(sink);
    rtGuess.registerTraceHostFuncs(sink);

    auto& iWat = rtWat.instantiateWat("__main__", readText(watPath));
    auto& iGuess = rtGuess.instantiateWat("__main__", readText(guessedPath));

    double msWat = timeMs(iters, [&]() {
        sink.str("");
        iWat.invoke(fnName, args);
    });
    double msGuess = timeMs(iters, [&]() {
        sink.str("");
        iGuess.invoke(fnName, args);
    });
    double ratio = msWat / msGuess;
    std::cout << std::left << std::setw(34) << label
              << " llvm2wat=" << std::right << std::setw(7) << std::fixed << std::setprecision(2) << msWat << " ms"
              << "   guessed=" << std::setw(7) << msGuess << " ms"
              << "   ratio=" << std::setprecision(2) << ratio << "x\n";
}

static void benchMulti(const char* label,
                       const fs::path& dir,
                       int iters) {
    fs::path modListPath = dir / "modules.txt";
    std::ostringstream sink;
    Runtime rtWat, rtGuess;
    rtWat.registerDefaultHostFuncs(sink);
    rtWat.registerTraceHostFuncs(sink);
    rtGuess.registerDefaultHostFuncs(sink);
    rtGuess.registerTraceHostFuncs(sink);

    std::ifstream in(modListPath);
    std::string line;
    while (std::getline(in, line)) {
        if (line.empty() || line[0] == '#') continue;
        size_t eq = line.find('=');
        std::string modName = line.substr(0, eq);
        std::string guessedFile = line.substr(eq + 1);
        std::string watFile = guessedFile;
        const std::string suffix = ".guessed.wat";
        if (watFile.ends_with(suffix)) {
            watFile = watFile.substr(0, watFile.size() - suffix.size()) + ".wat";
        }
        rtGuess.instantiateWat(modName, readText(dir / guessedFile));
        rtWat.instantiateWat(modName, readText(dir / watFile));
    }
    auto& iGuess = rtGuess.instantiateWat("__main__", readText(dir / "main.guessed.wat"));
    auto& iWat = rtWat.instantiateWat("__main__", readText(dir / "main.wat"));

    double msWat = timeMs(iters, [&]() {
        sink.str("");
        iWat.invoke("main");
    });
    double msGuess = timeMs(iters, [&]() {
        sink.str("");
        iGuess.invoke("main");
    });
    double ratio = msWat / msGuess;
    std::cout << std::left << std::setw(34) << label
              << " llvm2wat=" << std::right << std::setw(7) << std::fixed << std::setprecision(2) << msWat << " ms"
              << "   guessed=" << std::setw(7) << msGuess << " ms"
              << "   ratio=" << std::setprecision(2) << ratio << "x\n";
}

int main() {
    std::cout << "=== Optrich VM 03: llvm2wat (.wat) vs hand-lowered (.guessed.wat) ===\n";
    fs::path root = "examples/llvm_rust";

    benchSingle("01 fib(40) x 50k",
                root / "01_scalars_cfg_and_phi.wat",
                root / "01_scalars_cfg_and_phi.guessed.wat",
                "fib", {TypedValue::i32(40)}, 50000);

    benchSingle("01 classify_op(3,100,7) x 200k",
                root / "01_scalars_cfg_and_phi.wat",
                root / "01_scalars_cfg_and_phi.guessed.wat",
                "classify_op", {TypedValue::i32(3), TypedValue::i32(100), TypedValue::i32(7)}, 200000);

    benchSingle("02 stack_alloca main x 20k",
                root / "02_stack_alloca_and_structs.wat",
                root / "02_stack_alloca_and_structs.guessed.wat",
                "main", {}, 20000);

    benchSingle("03 heap_vec_and_box main x 10k",
                root / "03_heap_vec_and_box.wat",
                root / "03_heap_vec_and_box.guessed.wat",
                "main", {}, 10000);

    benchMulti("07 DSU multi-mod main x 5k",
               root / "07_disjoint_set_library", 5000);

    benchMulti("13 AST arena eval main x 10k",
               root / "13_shared_arena_ast_eval", 10000);

    benchMulti("14 graph BFS main x 5k",
               root / "14_cross_module_graph_bfs", 5000);

    return 0;
}
