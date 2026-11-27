#include "optrich/compiler.hpp"
#include "optrich/runtime.hpp"
#include "optrich/wasm32_decoder.hpp"
#include "optrich/wasm32_transpiler.hpp"

#include <cstdlib>
#include <fstream>
#include <iostream>
#include <sstream>
#include <string>
#include <utility>
#include <vector>

using namespace optrich;

static std::vector<uint8_t> readBinaryFile(const std::string& path) {
    std::ifstream in(path, std::ios::binary);
    if (!in) {
        throw std::runtime_error("cannot open file '" + path + "'");
    }
    in.seekg(0, std::ios::end);
    std::streamoff sz = in.tellg();
    in.seekg(0, std::ios::beg);
    std::vector<uint8_t> buf(static_cast<size_t>(sz));
    if (sz > 0) {
        in.read(reinterpret_cast<char*>(buf.data()), sz);
    }
    return buf;
}

static LinkedInstance& instantiateAuto(Runtime& rt, const std::string& name, const std::string& path) {
    auto bytes = readBinaryFile(path);
    if (isWasmBinary(bytes.data(), bytes.size())) {
        return rt.instantiateWasm(name, bytes);
    }
    std::string text(reinterpret_cast<const char*>(bytes.data()), bytes.size());
    return rt.instantiateWat(name, text);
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
        << "Usage: optrich [options] <file.wat|file.wasm> [export_name [args...]]\n"
        << "Options:\n"
        << "  --link <name>=<file>        Link a .wat or .wasm dependency before main (repeatable)\n"
        << "  --transpile-wasm <file.wasm> --emit-wat\n"
        << "                              Transpile a binary .wasm module and print Optrich WAT\n"
        << "  --mem-stats                 Print MemoryStore live block/byte stats after execution\n";
}

int main(int argc, char** argv) {
    std::vector<std::pair<std::string, std::string>> linkedMods;
    bool showMemStats = false;
    std::string transpilePath;
    bool emitWat = false;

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
        } else if (a == "--transpile-wasm") {
            if (argi + 1 >= argc) {
                printUsage();
                return 1;
            }
            transpilePath = argv[++argi];
            ++argi;
        } else if (a == "--emit-wat") {
            emitWat = true;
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

    try {
        if (!transpilePath.empty()) {
            auto bytes = readBinaryFile(transpilePath);
            if (emitWat) {
                std::cout << transpileWasm32ToWat(bytes);
            } else {
                // Validate decode + transpile
                CompiledModule cm = transpileWasm32(bytes);
                std::cout << "Transpiled '" << transpilePath << "': "
                          << cm.funcs.size() << " funcs, "
                          << cm.globals.size() << " globals, "
                          << cm.dataSegments.size() << " data segments\n";
            }
            return 0;
        }

        if (argi >= argc) {
            printUsage();
            return 1;
        }

        std::string mainPath   = argv[argi++];
        std::string exportName = (argi < argc) ? argv[argi++] : "main";

        Runtime rt;
        rt.registerDefaultHostFuncs(std::cout);

        for (const auto& [name, path] : linkedMods) {
            instantiateAuto(rt, name, path);
        }

        LinkedInstance& mainInst = instantiateAuto(rt, "__main__", mainPath);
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
