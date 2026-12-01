#pragma once

#include "segmem/bytecode.hpp"
#include "segmem/wat_parser.hpp"

#include <cstdint>
#include <string>
#include <unordered_map>
#include <unordered_set>
#include <utility>
#include <vector>

namespace segmem {

struct MinifyOptions {
    // Module names that must never be renamed during whole-graph minification.
    // Note: `"host"` and `"rust_alloc"` are preserved by default because they are
    // external built-in namespaces provided by `Runtime` rather than in-graph modules;
    // assigning arbitrary sequential IDs ("a", "b") to them would break linking unless
    // `rust_alloc` is bundled into the minified graph or `Runtime` receives a `MinifyMap`
    // / fixed compact built-in alias table.
    std::unordered_set<std::string> preserveModules = {"host", "rust_alloc"};
    // Exported function/global names that must never be renamed (e.g. public entrypoints).
    std::unordered_set<std::string> preserveExports = {"main"};
    // If non-empty, `preserveExports` applies specifically to this module (and this module
    // name itself is preserved). If empty, `preserveExports` applies to all modules.
    std::string entryModule;
    bool minifyModuleNames = true;
    bool minifySymbolNames = true;
};

struct MinifyMap {
    // original module name -> minified module name
    std::unordered_map<std::string, std::string> moduleNames;
    // original module name -> (original export name -> minified export name)
    std::unordered_map<std::string, std::unordered_map<std::string, std::string>> symbolNames;
};

// Deterministic base-62 identifier generator: a..z, A..Z, a0..a9, aa..
std::string encodeCompactId(uint32_t index);

// Minifies module names and import/export symbol names across a whole graph of WatModules
// in place, returning the deterministic rename map. Preserves host imports and entrypoints,
// and guarantees zero collisions even when preserved names look like compact IDs.
MinifyMap minifyWatGraph(std::vector<std::pair<std::string, WatModule>>& modules,
                         const MinifyOptions& opts = {});

// Same whole-graph collision-safe minification directly on CompiledModules.
MinifyMap minifyCompiledGraph(std::vector<std::pair<std::string, CompiledModule>>& modules,
                              const MinifyOptions& opts = {});

// Stateless symbol/module shortening for dynamic runtime composition.
// Exporter and importer independently compute "<leaf>~<hash>" (<= maxLen chars)
// with zero build-time coordination.
struct ShortenOptions {
    // Module names to skip during stateless shortening. Empty by default because `Runtime`
    // automatically resolves stateless shortened aliases (for default maxLen=8, hashLen=3)
    // for both `"host"` and built-in `"rust_alloc"` imports.
    std::unordered_set<std::string> preserveModules = {};
    std::unordered_set<std::string> preserveExports = {"main"};
    std::string entryModule;
    uint32_t maxLen = 8;
    uint32_t hashLen = 3;
    bool shortenModuleNames = true;
    bool shortenSymbolNames = true;
};

// Returns true for Rust v0 (_R...) and Itanium C++ / Rust legacy (_Z...) mangled symbols.
bool isMangledSymbol(std::string_view name);

// Extract a human-readable leaf identifier from Rust v0 (_R...), Itanium/legacy (_Z...),
// or plain symbol names.
std::string extractSymbolLeaf(std::string_view name);

// Statelessly shorten a single identifier to <= maxLen chars as "<leaf>~<base62_hash>".
// Identifiers already <= maxLen (and without '~') are returned unchanged.
std::string shortenIdentifier(std::string_view name, uint32_t maxLen = 8, uint32_t hashLen = 3);

// Statelessly shorten exports and non-preserved imports of a single WatModule in place.
// Throws CompileError if two exports within the module collide after shortening.
void shortenWatModule(WatModule& mod,
                      const std::string& modName = "",
                      const ShortenOptions& opts = {});

// Statelessly shorten a single CompiledModule in place.
// Throws CompileError if two exports within the module collide after shortening.
void shortenCompiledModule(CompiledModule& mod,
                           const std::string& modName = "",
                           const ShortenOptions& opts = {});

} // namespace segmem
