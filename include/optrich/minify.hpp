#pragma once

#include "optrich/bytecode.hpp"
#include "optrich/wat_parser.hpp"

#include <cstdint>
#include <string>
#include <unordered_map>
#include <unordered_set>
#include <utility>
#include <vector>

namespace optrich {

struct MinifyOptions {
    // Module names that must never be renamed (e.g. host namespace, entry module).
    std::unordered_set<std::string> preserveModules = {"host"};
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

} // namespace optrich
