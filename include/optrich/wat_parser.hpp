#pragma once

#include "optrich/sexpr.hpp"
#include "optrich/types.hpp"

#include <cstdint>
#include <optional>
#include <string>
#include <string_view>
#include <unordered_map>
#include <vector>

namespace optrich {

struct WatTypeDef {
    std::string name;
    FuncType sig;
};

struct WatImport {
    std::string module;
    std::string field;
    std::string name;
    FuncType sig;
    uint32_t typeIdx = 0;
};

struct WatGlobalImport {
    std::string module;
    std::string field;
    std::string name;
    ValType type = ValType::I32;
    bool isMutable = false;
};

struct WatGlobal {
    std::string name;
    ValType type = ValType::I32;
    bool isMutable = false;
    std::vector<SExpr> initExpr;
};

struct WatData {
    std::string name;
    std::vector<uint8_t> bytes;
};

struct WatLocal {
    std::string name;
    ValType type = ValType::I32;
};

struct WatFunc {
    std::string name;
    FuncType sig;
    uint32_t typeIdx = 0;
    std::vector<std::string> paramNames;
    std::vector<WatLocal> locals;
    std::vector<SExpr> body;
};

struct WatExport {
    enum class Kind : uint8_t { Func, Global };
    Kind kind = Kind::Func;
    std::string name;
    std::string target; // "$name" or numeric index
};

struct WatModule {
    std::vector<WatTypeDef>      types;
    std::vector<WatImport>       imports;
    std::vector<WatGlobalImport> globalImports;
    std::vector<WatFunc>         funcs;
    std::vector<WatGlobal>       globals;
    std::vector<WatData>         dataSegments;
    std::vector<WatExport>       exports;
    std::optional<std::string>   startFunc;

    // Name -> index maps (func/global indices include imports first, then defined)
    std::unordered_map<std::string, uint32_t> typeNames;
    std::unordered_map<std::string, uint32_t> funcNames;
    std::unordered_map<std::string, uint32_t> globalNames;
    std::unordered_map<std::string, uint32_t> dataNames;

    uint32_t totalFuncCount() const noexcept {
        return static_cast<uint32_t>(imports.size() + funcs.size());
    }
    uint32_t totalGlobalCount() const noexcept {
        return static_cast<uint32_t>(globalImports.size() + globals.size());
    }
    ValType globalType(uint32_t globalIdx) const {
        if (globalIdx < globalImports.size()) return globalImports[globalIdx].type;
        return globals[globalIdx - globalImports.size()].type;
    }
    bool globalMutable(uint32_t globalIdx) const {
        if (globalIdx < globalImports.size()) return globalImports[globalIdx].isMutable;
        return globals[globalIdx - globalImports.size()].isMutable;
    }
    const FuncType& funcSig(uint32_t funcIdx) const {
        if (funcIdx < imports.size()) return imports[funcIdx].sig;
        return funcs[funcIdx - imports.size()].sig;
    }
    uint32_t funcTypeIdx(uint32_t funcIdx) const {
        if (funcIdx < imports.size()) return imports[funcIdx].typeIdx;
        return funcs[funcIdx - imports.size()].typeIdx;
    }
};

ValType parseValType(std::string_view s, uint32_t line = 0);

// Parse a WAT module from source text. Throws CompileError on error.
WatModule parseWatModule(std::string_view src);

} // namespace optrich
