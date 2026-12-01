#include "segmem/compiler.hpp"
#include "segmem/llvm2wat.hpp"
#include "segmem/llvm_parser.hpp"
#include "segmem/minify.hpp"
#include "segmem/runtime.hpp"
#include "segmem/wasm_binary.hpp"

#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <sstream>
#include <string>
#include <utility>
#include <vector>

using namespace segmem;
namespace fs = std::filesystem;

static std::string readRawFile(const fs::path& path) {
    std::ifstream in(path, std::ios::binary);
    if (!in) {
        throw std::runtime_error("cannot open file '" + path.string() + "'");
    }
    std::ostringstream ss;
    ss << in.rdbuf();
    return ss.str();
}

static CompiledModule compileAuto(const fs::path& path,
                                  const std::string& name,
                                  Llvm2WatOptions& llvmOpts) {
    std::string raw = readRawFile(path);
    if (isWasmBinary(raw)) {
        std::vector<uint8_t> bytes(raw.begin(), raw.end());
        return compileWasmBinary(bytes);
    }
    if (path.extension() == ".ll" || path.extension() == ".bc" || isLlvmBitcode(raw)) {
        LlvmModule mod = parseLlvmIr(raw);
        if (!name.empty() && name != "__main__") {
            registerModuleExports(mod, name, llvmOpts.importMap);
        }
        Llvm2WatOptions modOpts = llvmOpts;
        modOpts.moduleName = (name == "__main__") ? path.stem().string() : name;
        return compileLlvmToModule(mod, modOpts);
    }
    return compileWat(raw);
}

static void printTypedValue(const TypedValue& tv) {
    switch (tv.type) {
        case ValType::I32:     std::cout << tv.val.i32; break;
        case ValType::I64:     std::cout << tv.val.i64; break;
        case ValType::F32:     std::cout << tv.val.f32; break;
        case ValType::F64:     std::cout << tv.val.f64; break;
        case ValType::Ptr:     std::cout << "ptr(" << tv.val.u32 << ")"; break;
        case ValType::FuncRef: std::cout << "funcref(" << tv.val.funcref << ")"; break;
    }
}

static void printUsage() {
    std::cerr
        << "Usage: segmem [options] <file.wat|file.wasm|file.ll> [export_name [args...]]\n"
        << "Options:\n"
        << "  -L <dir>                  Add directory to search for imported modules (repeatable;\n"
        << "                            the entrypoint's parent directory is always searched)\n"
        << "  --link <name>=<file>      Explicitly link a dependency module before entrypoint (repeatable)\n"
        << "  --mem-mode=<mode>         Memory backend: vaddr (default), packed, or mmap\n"
        << "  --no-rust-alloc           Disable automatic registration of built-in `rust_alloc` module\n"
        << "  --jit                     Enable native baseline JIT backend (AArch64)\n"
        << "  --mem-stats               Print MemoryStore live block/byte stats after execution\n";
}

int main(int argc, char** argv) {
    std::vector<std::pair<std::string, std::string>> linkedMods;
    std::vector<fs::path> searchDirs;
    bool showMemStats      = false;
    bool enableJit         = false;
    bool autoLoadRustAlloc = true;
    MemoryMode memMode     = MemoryMode::SoftVAddr;

    int argi = 1;
    while (argi < argc) {
        std::string a = argv[argi];
        if (a == "--link") {
            if (argi + 1 >= argc) {
                printUsage();
                return 1;
            }
            std::string spec = argv[++argi];
            size_t eq = spec.find('=');
            if (eq == std::string::npos || eq == 0 || eq + 1 >= spec.size()) {
                std::cerr << "Error: --link expects <name>=<file>, got '" << spec << "'\n";
                return 1;
            }
            linkedMods.emplace_back(spec.substr(0, eq), spec.substr(eq + 1));
            ++argi;
        } else if (a == "-L") {
            if (argi + 1 >= argc) {
                printUsage();
                return 1;
            }
            searchDirs.emplace_back(argv[++argi]);
            ++argi;
        } else if (a.rfind("--mem-mode=", 0) == 0) {
            try {
                memMode = parseMemoryMode(a.substr(11));
            } catch (const std::exception& e) {
                std::cerr << "Error: " << e.what() << "\n";
                return 1;
            }
            ++argi;
        } else if (a == "--mem-mode") {
            if (argi + 1 >= argc) {
                printUsage();
                return 1;
            }
            try {
                memMode = parseMemoryMode(argv[++argi]);
            } catch (const std::exception& e) {
                std::cerr << "Error: " << e.what() << "\n";
                return 1;
            }
            ++argi;
        } else if (a == "--no-rust-alloc") {
            autoLoadRustAlloc = false;
            ++argi;
        } else if (a == "--jit") {
            enableJit = true;
            ++argi;
        } else if (a == "--mem-stats") {
            showMemStats = true;
            ++argi;
        } else if (a == "-h" || a == "--help") {
            printUsage();
            return 0;
        } else {
            break;
        }
    }

    if (argi >= argc) {
        printUsage();
        return 1;
    }

    fs::path mainPath      = argv[argi++];
    std::string exportName = (argi < argc) ? argv[argi++] : "main";

    // Always search the entrypoint's directory first for sibling modules.
    fs::path mainDir = mainPath.has_parent_path() ? mainPath.parent_path() : fs::path(".");
    searchDirs.insert(searchDirs.begin(), mainDir);

    // Preferred extension order: match entrypoint extension first, then fall back.
    std::vector<std::string> exts;
    std::string mainExt = mainPath.extension().string();
    if (mainExt == ".bc") {
        exts = {".bc", ".ll", ".wasm", ".wat"};
    } else if (mainExt == ".ll") {
        exts = {".ll", ".bc", ".wasm", ".wat"};
    } else if (mainExt == ".wat") {
        exts = {".wat", ".wasm", ".ll", ".bc"};
    } else {
        exts = {".wasm", ".wat", ".ll", ".bc"};
    }

    try {
        Runtime rt(memMode);
        rt.setJitEnabled(enableJit);
        rt.setAutoLoadRustAlloc(autoLoadRustAlloc);
        rt.registerHostFuncs(std::cout);
        rt.registerStdPalFuncs(std::cout, std::cerr);

        Llvm2WatOptions llvmOpts;
        bool indexedLlvmDirs = false;
        auto ensureLlvmExportsIndexed = [&]() {
            if (indexedLlvmDirs) return;
            indexedLlvmDirs = true;
            for (const auto& dir : searchDirs) {
                registerDirectoryLlvmExports(dir.string(), llvmOpts.importMap, "main");
            }
        };

        auto resolveModule = [&](std::string_view depName) -> CompiledModule {
            for (const auto& dir : searchDirs) {
                for (const auto& ext : exts) {
                    fs::path candidate = dir / (std::string(depName) + ext);
                    if (fs::is_regular_file(candidate)) {
                        if (ext == ".ll" || ext == ".bc") ensureLlvmExportsIndexed();
                        return compileAuto(candidate, std::string(depName), llvmOpts);
                    }
                }
            }
            throw TrapError("linker error: cannot find module '" + std::string(depName) +
                            "' in search paths");
        };

        for (const auto& [name, path] : linkedMods) {
            fs::path p(path);
            if (p.extension() == ".ll" || p.extension() == ".bc") ensureLlvmExportsIndexed();
            rt.instantiateWithResolver(name, compileAuto(p, name, llvmOpts), resolveModule);
        }

        if (mainExt == ".ll" || mainExt == ".bc") ensureLlvmExportsIndexed();
        LinkedInstance& mainInst = rt.instantiateWithResolver(
            "__main__", compileAuto(mainPath, "__main__", llvmOpts), resolveModule);
        const CompiledModule& mod = mainInst.module();

        auto it = mod.exportedFuncs.find(exportName);
        if (it == mod.exportedFuncs.end()) {
            std::string shortened = shortenIdentifier(exportName);
            if (shortened != exportName) {
                it = mod.exportedFuncs.find(shortened);
            }
        }
        if (it == mod.exportedFuncs.end()) {
            std::cerr << "Error: exported function '" << exportName << "' not found\n";
            return 1;
        }

        const FuncType& sig = mod.funcSig(it->second);
        std::vector<TypedValue> args;
        for (size_t i = 0; i < sig.params.size(); ++i) {
            if (argi + static_cast<int>(i) >= argc) {
                std::cerr << "Error: missing argument " << i << " (" << valTypeName(sig.params[i]) << ")\n";
                return 1;
            }
            const char* raw = argv[argi + static_cast<int>(i)];
            switch (sig.params[i]) {
                case ValType::I32:
                    args.push_back(TypedValue::i32(static_cast<int32_t>(std::strtoll(raw, nullptr, 0))));
                    break;
                case ValType::I64:
                    args.push_back(TypedValue::i64(static_cast<int64_t>(std::strtoll(raw, nullptr, 0))));
                    break;
                case ValType::F32:
                    args.push_back(TypedValue::f32(std::strtof(raw, nullptr)));
                    break;
                case ValType::F64:
                    args.push_back(TypedValue::f64(std::strtod(raw, nullptr)));
                    break;
                case ValType::Ptr:
                    args.push_back(TypedValue::ptr(static_cast<uint64_t>(std::strtoull(raw, nullptr, 0))));
                    break;
                case ValType::FuncRef:
                    args.push_back(TypedValue::funcref(static_cast<FuncRef>(std::strtoul(raw, nullptr, 0))));
                    break;
            }
        }

        auto results = mainInst.invoke(exportName, args);
        for (size_t i = 0; i < results.size(); ++i) {
            if (i > 0) std::cout << " ";
            printTypedValue(results[i]);
        }
        if (!results.empty()) std::cout << "\n";

        if (showMemStats) {
            MemoryStats st = rt.memory().stats();
            std::cout << "[mem] live_blocks=" << st.liveBlocks
                      << " live_bytes=" << st.liveBytes
                      << " total_allocs=" << st.totalAllocs
                      << " total_frees=" << st.totalFrees
                      << " peak_blocks=" << st.peakLiveBlocks
                      << " peak_bytes=" << st.peakLiveBytes
                      << " total_bytes=" << st.totalBytesAllocated << "\n";
        }
        return 0;
    } catch (const CompileError& e) {
        std::cerr << "CompileError: " << e.what() << "\n";
        return 2;
    } catch (const TrapError& e) {
        std::cerr << "TrapError: " << e.what() << "\n";
        return 3;
    } catch (const std::exception& e) {
        std::cerr << "Error: " << e.what() << "\n";
        return 1;
    }
}
