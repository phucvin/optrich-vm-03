#include "optrich/llvm2wat.hpp"
#include "optrich/llvm_parser.hpp"
#include "optrich/runtime.hpp"

#include <algorithm>
#include <cassert>
#include <filesystem>
#include <fstream>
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

static void formatTypedValue(std::ostream& out, const TypedValue& tv) {
    switch (tv.type) {
        case ValType::I32:     out << tv.val.i32; break;
        case ValType::I64:     out << tv.val.i64; break;
        case ValType::F32:     out << tv.val.f32; break;
        case ValType::F64:     out << tv.val.f64; break;
        case ValType::Handle:  out << "handle(" << tv.val.handle << ")"; break;
        case ValType::FuncRef: out << "funcref(" << tv.val.funcref << ")"; break;
    }
}

static int g_failures = 0;

// Normalizes runtime-assigned handle IDs (h=N -> h#<order>) and baseline live_blocks
// (live_blocks=N -> live_blocks+<delta from first>) so we strictly verify:
//   - exact values and strings on every trace line
//   - exact same-handle identity across modules (h#1 == h#1) and exact off/len
//   - exact zero-leak delta (after - before == 0) independent of frame alloca count
static std::string normalizeGolden(const std::string& text) {
    std::istringstream in(text);
    std::ostringstream out;
    std::string line;
    std::unordered_map<std::string, int> handleMap;
    int nextHandle = 1;
    bool hasBaseBlocks = false;
    long baseBlocks = 0;

    while (std::getline(in, line)) {
        // Normalize "h=<digits> "
        size_t hp = line.find("h=");
        if (hp != std::string::npos) {
            size_t end = hp + 2;
            while (end < line.size() && std::isdigit(static_cast<unsigned char>(line[end]))) ++end;
            if (end > hp + 2) {
                std::string rawId = line.substr(hp + 2, end - (hp + 2));
                auto [it, inserted] = handleMap.emplace(rawId, nextHandle);
                if (inserted) ++nextHandle;
                line.replace(hp + 2, end - (hp + 2), "#" + std::to_string(it->second));
            }
        }
        // Normalize "live_blocks=<digits>"
        size_t lb = line.find("live_blocks=");
        if (lb != std::string::npos) {
            size_t end = lb + 12;
            while (end < line.size() && std::isdigit(static_cast<unsigned char>(line[end]))) ++end;
            if (end > lb + 12) {
                long val = std::stol(line.substr(lb + 12, end - (lb + 12)));
                if (!hasBaseBlocks) {
                    hasBaseBlocks = true;
                    baseBlocks = val;
                }
                line.replace(lb + 12, end - (lb + 12), "base+" + std::to_string(val - baseBlocks));
            }
        }
        out << line << "\n";
    }
    return out.str();
}

static void runSingleLl(const fs::path& llPath) {
    std::string fname = llPath.filename().string();
    std::string stem = fname.substr(0, fname.size() - 3); // strip ".ll"
    fs::path expPath = llPath.parent_path() / (stem + ".expected.txt");
    if (!fs::exists(expPath)) return;

    std::string expected = readText(expPath);
    std::string wat = compileLlvmIrTextToWat(readText(llPath));

    std::ostringstream out;
    Runtime rt;
    rt.registerDefaultHostFuncs(out);
    rt.registerTraceHostFuncs(out);

    auto& inst = rt.instantiateWat("__main__", wat);
    auto res = inst.invoke("main");
    out << "return:";
    for (const auto& tv : res) {
        out << " ";
        formatTypedValue(out, tv);
    }
    out << "\n";

    std::string actual = out.str();
    if (normalizeGolden(actual) != normalizeGolden(expected)) {
        std::cerr << "FAIL llvm2wat " << llPath << ":\n--- expected ---\n" << expected
                  << "--- actual ---\n" << actual;
        ++g_failures;
        return;
    }
    std::cout << "PASS llvm2wat " << llPath.string() << "\n";
}

static void runMultiLl(const fs::path& dir) {
    fs::path modListPath = dir / "modules.txt";
    fs::path expPath = dir / "expected.txt";
    if (!fs::exists(modListPath) || !fs::exists(expPath)) return;

    std::string expected = readText(expPath);
    std::ostringstream out;
    Runtime rt;
    rt.registerDefaultHostFuncs(out);
    rt.registerTraceHostFuncs(out);

    // Parse modules.txt (reuse module names and map <mod>.guessed.wat -> <mod>.ll)
    struct ModEntry {
        std::string name;
        fs::path llPath;
        LlvmModule mod;
    };
    std::vector<ModEntry> deps;
    Llvm2WatOptions opts;

    std::ifstream in(modListPath);
    std::string line;
    while (std::getline(in, line)) {
        if (line.empty() || line[0] == '#') continue;
        size_t eq = line.find('=');
        if (eq == std::string::npos) throw std::runtime_error("bad modules.txt line: " + line);
        std::string modName = line.substr(0, eq);
        std::string watFile = line.substr(eq + 1);
        std::string llFile = watFile;
        const std::string suffix = ".guessed.wat";
        if (llFile.ends_with(suffix)) {
            llFile = llFile.substr(0, llFile.size() - suffix.size()) + ".ll";
        }
        fs::path llPath = dir / llFile;
        LlvmModule parsed = parseLlvmIr(readText(llPath));
        registerModuleExports(parsed, modName, opts.importMap);
        deps.push_back(ModEntry{modName, llPath, std::move(parsed)});
    }

    // Compile and instantiate each dependency in link order
    for (const auto& dep : deps) {
        std::string wat = compileLlvmToWat(dep.mod, opts);
        rt.instantiateWat(dep.name, wat);
    }

    // Compile and run main.ll
    std::string mainWat = compileLlvmIrTextToWat(readText(dir / "main.ll"), opts);
    auto& mainInst = rt.instantiateWat("__main__", mainWat);
    auto res = mainInst.invoke("main");
    out << "return:";
    for (const auto& tv : res) {
        out << " ";
        formatTypedValue(out, tv);
    }
    out << "\n";

    std::string actual = out.str();
    if (normalizeGolden(actual) != normalizeGolden(expected)) {
        std::cerr << "FAIL llvm2wat " << dir << ":\n--- expected ---\n" << expected
                  << "--- actual ---\n" << actual;
        ++g_failures;
        return;
    }
    std::cout << "PASS llvm2wat " << dir.string() << "\n";
}

static void runTrapSuite(const fs::path& dir) {
    fs::path trapsLl = dir / "traps.ll";
    if (!fs::exists(trapsLl)) return;

    std::string wat = compileLlvmIrTextToWat(readText(trapsLl));

    struct TrapCase {
        const char* fnName;
        const char* expFile;
    };
    const TrapCase cases[] = {
        {"trap_oob",            "01_oob_slice.trap.expected.txt"},
        {"trap_forged_handle",  "02_forged_handle.trap.expected.txt"},
        {"trap_forged_funcref", "03_forged_funcref.trap.expected.txt"},
        {"trap_double_free",    "04_double_free.trap.expected.txt"},
    };

    for (const auto& tc : cases) {
        std::string expected = readText(dir / tc.expFile);
        Runtime rt;
        std::ostringstream out;
        rt.registerDefaultHostFuncs(out);
        rt.registerTraceHostFuncs(out);

        auto& inst = rt.instantiateWat("__traps__", wat);
        bool trapped = false;
        std::string trapMsg;
        try {
            inst.invoke(tc.fnName);
        } catch (const TrapError& e) {
            trapped = true;
            trapMsg = std::string("TrapError: ") + e.what() + "\n";
        }
        if (!trapped) {
            std::cerr << "FAIL llvm2wat " << tc.fnName << ": expected TrapError\n";
            ++g_failures;
            continue;
        }
        if (trapMsg != expected) {
            std::cerr << "FAIL llvm2wat " << tc.fnName << ":\n--- expected ---\n" << expected
                      << "--- actual ---\n" << trapMsg;
            ++g_failures;
            continue;
        }
        std::cout << "PASS llvm2wat " << (dir / tc.expFile).string() << " (trap)\n";
    }
}

int main() {
    fs::path root = "examples/llvm_rust";
    if (!fs::exists(root)) {
        std::cerr << "Missing examples/llvm_rust directory\n";
        return 1;
    }

    std::vector<fs::path> entries;
    for (const auto& e : fs::directory_iterator(root)) {
        entries.push_back(e.path());
    }
    std::sort(entries.begin(), entries.end());

    for (const auto& p : entries) {
        if (fs::is_regular_file(p) && p.filename().string().ends_with(".ll")) {
            runSingleLl(p);
        } else if (fs::is_directory(p)) {
            if (fs::exists(p / "modules.txt")) {
                runMultiLl(p);
            } else if (fs::exists(p / "traps.ll")) {
                runTrapSuite(p);
            }
        }
    }
    return g_failures == 0 ? 0 : 1;
}
