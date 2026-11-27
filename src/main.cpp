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

int main(int argc, char** argv) {
    if (argc < 2) {
        std::cerr << "Usage: optrich <file.wat> [export_name [args...]]\n";
        return 1;
    }

    std::ifstream in(argv[1]);
    if (!in) {
        std::cerr << "Error: cannot open file '" << argv[1] << "'\n";
        return 1;
    }
    std::ostringstream ss;
    ss << in.rdbuf();

    try {
        CompiledModule mod = compileWat(ss.str());
        MemoryStore mem;
        ModuleInstance inst(mem, mod);

        std::string exportName = (argc >= 3) ? argv[2] : "main";
        auto it = mod.exportedFuncs.find(exportName);
        if (it == mod.exportedFuncs.end()) {
            std::cerr << "Error: exported function '" << exportName << "' not found\n";
            return 1;
        }

        const FuncType& sig = mod.funcSig(it->second);
        std::vector<TypedValue> args;
        for (size_t i = 0; i < sig.params.size(); ++i) {
            if (static_cast<int>(3 + i) >= argc) {
                std::cerr << "Error: missing argument " << i << " (" << valTypeName(sig.params[i]) << ")\n";
                return 1;
            }
            const char* raw = argv[3 + i];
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
        return 0;
    } catch (const CompileError& e) {
        std::cerr << "CompileError: " << e.what() << "\n";
        return 2;
    } catch (const TrapError& e) {
        std::cerr << "TrapError: " << e.what() << "\n";
        return 3;
    }
}
