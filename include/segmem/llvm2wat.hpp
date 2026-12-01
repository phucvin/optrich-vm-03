#pragma once

#include "segmem/bytecode.hpp"
#include "segmem/compiler.hpp"
#include "segmem/llvm_ir.hpp"

#include <cstdint>
#include <string>
#include <string_view>
#include <unordered_map>
#include <vector>

namespace segmem {

struct Llvm2WatOptions {
    // Optional name of the module currently being compiled (used to avoid self-imports).
    std::string moduleName;
    // Maps external symbol name (without '@') -> SegMem import module name.
    std::unordered_map<std::string, std::string> importMap;
    std::string defaultImportModule = "host";
    // Statelessly shorten all symbols longer than maxSymbolLen to "<leaf>~<hash>".
    bool shortenSymbols = true;
    uint32_t maxSymbolLen = 8;
    uint32_t symbolHashLen = 3;
    // Run native C++ Binaryen (wasm-opt) optimization bridge (src/binaryen_opt.cpp).
    bool optimizeWithBinaryen = true;
    std::string binaryenOptLevel = "-O3";
    // Mark locally defined Rust `core` / `alloc` monomorphizations as internal so they
    // are not accidentally exported as part of a user module's public ABI.
    bool internalizeStd = true;
    // Rewrite Rust `alloc::raw_vec::RawVec*` growth helpers (both local and external)
    // to imports from the shared `rust_alloc` runtime module.
    bool sharedRustRuntime = true;
    // Phase 6: Demand-driven generic specialization cache directory. When non-empty,
    // cross-crate Rust v0 monomorphizations above `monoMinInsts` are extracted into
    // `<monoCacheDir>/mono_<crate>_<hash>.wasm` on cache miss and imported instead.
    std::string monoCacheDir;
    uint32_t monoMinInsts = 20;
    // Phase 7: Emit a diagnostic warning to stderr for any remaining locally defined
    // `core`/`alloc`/`std` function after shared-runtime rewriting.
    bool warnLocalStd = false;
    // Phase 7/8: Automatically route external `core`/`alloc`/`std` declares to
    // subsystem runtime shards (e.g. `rust_core_fmt`, `rust_alloc_string`, `rust_std_io`).
    bool routeStdShards = true;
};

// Lowers a parsed LlvmModule to SegMem VM 01 WAT source text.
std::string compileLlvmToWat(const LlvmModule& mod, const Llvm2WatOptions& opts = {});

// Convenience wrapper: parses textual LLVM IR and lowers it to WAT.
std::string compileLlvmIrTextToWat(std::string_view irText, const Llvm2WatOptions& opts = {});

// Lowers a parsed LlvmModule to SegMem Wasm binary format (.wasm with 0xF0 opcodes).
std::vector<uint8_t> compileLlvmToWasm(const LlvmModule& mod, const Llvm2WatOptions& opts = {});
std::vector<uint8_t> compileLlvmIrTextToWasm(std::string_view irText, const Llvm2WatOptions& opts = {});

// Direct pipeline: lowers LLVM IR -> SegMem Wasm binary -> CompiledModule.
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

// Phase 7: Shards all non-internal `core`/`alloc`/`std` definitions in `mod` into
// subsystem `.wasm` files inside `outDir` (e.g. `rust_core_fmt.wasm`, `rust_alloc_string.wasm`).
// Returns the sorted list of emitted shard module names.
std::vector<std::string> shardStdLlvmToDir(const LlvmModule& mod,
                                           const std::string& outDir,
                                           const Llvm2WatOptions& opts = {});

} // namespace segmem
