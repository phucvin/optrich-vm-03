#pragma once

#include "optrich/llvm_ir.hpp"

#include <string>
#include <string_view>
#include <unordered_map>

namespace optrich {

struct Llvm2WatOptions {
    // Maps external symbol name (without '@') -> Optrich import module name.
    std::unordered_map<std::string, std::string> importMap;
    std::string defaultImportModule = "env";
};

// Lowers a parsed LlvmModule to Optrich VM 03 WAT source text.
std::string compileLlvmToWat(const LlvmModule& mod, const Llvm2WatOptions& opts = {});

// Convenience wrapper: parses textual LLVM IR and lowers it to WAT.
std::string compileLlvmIrTextToWat(std::string_view irText, const Llvm2WatOptions& opts = {});

// Scans an LLVM IR module and registers all non-internal defined function names
// into importMap under `moduleName`.
void registerModuleExports(const LlvmModule& mod,
                           const std::string& moduleName,
                           std::unordered_map<std::string, std::string>& importMap);

} // namespace optrich
