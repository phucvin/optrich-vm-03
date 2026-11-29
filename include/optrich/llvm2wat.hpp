#pragma once

#include "optrich/bytecode.hpp"
#include "optrich/compiler.hpp"
#include "optrich/llvm_ir.hpp"

#include <cstdint>
#include <string>
#include <string_view>
#include <unordered_map>
#include <vector>

namespace optrich {

struct Llvm2WatOptions {
    // Optional name of the module currently being compiled (used to avoid self-imports).
    std::string moduleName;
    // Maps external symbol name (without '@') -> Optrich import module name.
    std::unordered_map<std::string, std::string> importMap;
    std::string defaultImportModule = "host";
    // Statelessly shorten all symbols longer than maxSymbolLen to "<leaf>~<hash>".
    bool shortenSymbols = true;
    uint32_t maxSymbolLen = 8;
    uint32_t symbolHashLen = 3;
    // Run Binaryen (wasm-opt) optimization bridge via scripts/opt_wat_binaryen.py.
    bool optimizeWithBinaryen = true;
    std::string binaryenOptLevel = "-O3";
    // Experimental: lower LLVM `ptr` to a single packed i64 ((handle << 32) | off)
    // using `ptr.*` opcodes instead of a 2-slot `(handle, i32)` pair.
    bool packedPtr = false;
};

// Lowers a parsed LlvmModule to Optrich VM 03 WAT source text.
std::string compileLlvmToWat(const LlvmModule& mod, const Llvm2WatOptions& opts = {});

// Convenience wrapper: parses textual LLVM IR and lowers it to WAT.
std::string compileLlvmIrTextToWat(std::string_view irText, const Llvm2WatOptions& opts = {});

// Lowers a parsed LlvmModule to Optrich Wasm binary format (.wasm with 0xF0 opcodes).
std::vector<uint8_t> compileLlvmToWasm(const LlvmModule& mod, const Llvm2WatOptions& opts = {});
std::vector<uint8_t> compileLlvmIrTextToWasm(std::string_view irText, const Llvm2WatOptions& opts = {});

// Direct pipeline: lowers LLVM IR -> Optrich Wasm binary -> CompiledModule.
CompiledModule compileLlvmToModule(const LlvmModule& mod,
                                   const Llvm2WatOptions& opts = {},
                                   CompileOptions compileOpts = {});
CompiledModule compileLlvmIrTextToModule(std::string_view irText,
                                         const Llvm2WatOptions& opts = {},
                                         CompileOptions compileOpts = {});

// Scans an LLVM IR module and registers all non-internal defined function names
// into importMap under `moduleName`.
void registerModuleExports(const LlvmModule& mod,
                           const std::string& moduleName,
                           std::unordered_map<std::string, std::string>& importMap);

// Scans all `*.ll` files in `dirPath` (in deterministic sorted order) and registers
// their exported symbols into `importMap` under each file's stem name.
void registerDirectoryLlvmExports(const std::string& dirPath,
                                  std::unordered_map<std::string, std::string>& importMap,
                                  std::string_view excludeStem = {});

} // namespace optrich
