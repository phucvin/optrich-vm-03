#include "optrich/compiler.hpp"
#include "optrich/llvm2wat.hpp"
#include "optrich/llvm_parser.hpp"
#include "optrich/runtime.hpp"
#include "optrich/wasm_binary.hpp"

#include <cstdlib>
#include <fstream>
#include <iostream>
#include <sstream>
#include <string>
#include <utility>
#include <vector>

using namespace optrich;

static std::string readRawFile(const std::string& path) {
    std::ifstream in(path, std::ios::binary);
    if (!in) {
        throw std::runtime_error("cannot open file '" + path + "'");
    }
    std::ostringstream ss;
    ss << in.rdbuf();
    return ss.str();
}

static LinkedInstance& instantiateAuto(Runtime& rt,
                                       const std::string& name,
                                       const std::string& path,
                                       Llvm2WatOptions& llvmOpts) {
    std::string raw = readRawFile(path);
    if (isWasmBinary(raw)) {
        std::vector<uint8_t> bytes(raw.begin(), raw.end());
        return rt.instantiateWasm(name, bytes);
    }
    if (path.ends_with(".ll")) {
        LlvmModule mod = parseLlvmIr(raw);
        registerModuleExports(mod, name, llvmOpts.importMap);
        return rt.instantiate(name, compileLlvmToModule(mod, llvmOpts));
    }
    return rt.instantiateWat(name, raw);
}

static void printTypedValue(const TypedValue& tv) {
    switch (tv.type) {
        case ValType::I32:     std::cout << tv.val.i32; break;
        case ValType::I64:     std::cout << tv.val.i64; break;
        case ValType::F32:     std::cout << tv.val.f32; break;
        case ValType::F64:     std::cout << tv.val.f64; break;
        case ValType::Handle:  std::cout << "handle(" << tv.val.handle << ")"; break;
        case ValType::FuncRef: std::cout << "funcref(" << tv.val.funcref << ")"; break;
    }
}

static void printUsage() {
    std::cerr
        << "Usage: optrich [options] <file.wat> [export_name [args...]]\n"
        << "Options:\n"
        << "  --link <name>=<file.wat>  Link a dependency module before <file.wat> (repeatable)\n"
        << "  --mem-stats               Print MemoryStore live block/byte stats after execution\n";
}

int main(int argc, char** argv) {
    std::vector<std::pair<std::string, std::string>> linkedMods;
    bool showMemStats = false;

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
                std::cerr << "Error: --link expects <name>=<file.wat>, got '" << spec << "'\n";
                return 1;
            }
            linkedMods.emplace_back(spec.substr(0, eq), spec.substr(eq + 1));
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

    std::string mainPath   = argv[argi++];
    std::string exportName = (argi < argc) ? argv[argi++] : "main";

    try {
        Runtime rt;
        rt.registerDefaultHostFuncs(std::cout);
	rt.registerTraceHostFuncs(std::cout);

        Llvm2WatOptions llvmOpts;
        for (const auto& [name, path] : linkedMods) {
            instantiateAuto(rt, name, path, llvmOpts);
        }

        LinkedInstance& mainInst = instantiateAuto(rt, "__main__", mainPath, llvmOpts);
        const CompiledModule& mod = mainInst.module();

        auto it = mod.exportedFuncs.find(exportName);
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
                case ValType::Handle:
                    args.push_back(TypedValue::handle(static_cast<HandleId>(std::strtoul(raw, nullptr, 0))));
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
            std::cout << "[mem] live_blocks=" << rt.memory().liveBlockCount()
                      << " live_bytes=" << rt.memory().liveBytes() << "\n";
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
