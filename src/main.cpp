#include "optrich/compiler.hpp"
#include "optrich/vm.hpp"

#include <cstdlib>
#include <fstream>
#include <iostream>
#include <sstream>
#include <string>
#include <vector>

using namespace optrich;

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

static ImportMap makeDefaultHostImports() {
    ImportMap imports;
    imports.add("env", "print_i32", [](MemoryStore&, const std::vector<TypedValue>& args) {
        std::cout << args[0].val.i32 << "\n";
        return std::vector<TypedValue>{};
    });
    imports.add("env", "print_i64", [](MemoryStore&, const std::vector<TypedValue>& args) {
        std::cout << args[0].val.i64 << "\n";
        return std::vector<TypedValue>{};
    });
    imports.add("env", "print_f64", [](MemoryStore&, const std::vector<TypedValue>& args) {
        std::cout << args[0].val.f64 << "\n";
        return std::vector<TypedValue>{};
    });
    imports.add("env", "print_str", [](MemoryStore& mem, const std::vector<TypedValue>& args) {
        HandleId h = args[0].val.handle;
        uint32_t off = args[1].val.u32;
        uint32_t len = args[2].val.u32;
        std::string s(len, '\0');
        if (len > 0) {
            mem.readBytes(h, off, s.data(), len);
        }
        std::cout << s << "\n";
        return std::vector<TypedValue>{};
    });
    return imports;
}

static void printUsage() {
    std::cerr << "Usage: optrich [--mem-stats] <file.wat> [export_name [args...]]\n";
}

int main(int argc, char** argv) {
    bool showMemStats = false;
    int argi = 1;
    while (argi < argc) {
        std::string a = argv[argi];
        if (a == "--mem-stats") {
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

    std::string filePath = argv[argi++];
    std::string exportName = (argi < argc) ? argv[argi++] : "main";

    std::ifstream in(filePath);
    if (!in) {
        std::cerr << "Error: cannot open file '" << filePath << "'\n";
        return 1;
    }
    std::ostringstream ss;
    ss << in.rdbuf();

    try {
        CompiledModule mod = compileWat(ss.str());
        MemoryStore mem;
        ImportMap imports = makeDefaultHostImports();
        ModuleInstance inst(mem, mod, imports);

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

        auto results = inst.invoke(exportName, args);
        for (size_t i = 0; i < results.size(); ++i) {
            if (i > 0) std::cout << " ";
            printTypedValue(results[i]);
        }
        if (!results.empty()) std::cout << "\n";

        if (showMemStats) {
            std::cout << "[mem] live_blocks=" << mem.liveBlockCount()
                      << " live_bytes=" << mem.liveBytes() << "\n";
        }
        return 0;
    } catch (const CompileError& e) {
        std::cerr << "CompileError: " << e.what() << "\n";
        return 2;
    } catch (const TrapError& e) {
        std::cerr << "TrapError: " << e.what() << "\n";
        return 3;
    }
}
