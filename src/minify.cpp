#include "optrich/minify.hpp"

#include <algorithm>
#include <string_view>

namespace optrich {

namespace {

constexpr std::string_view kFirstChars =
    "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ";
constexpr std::string_view kRestChars =
    "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ";

std::string nextUniqueId(uint32_t& counter, std::unordered_set<std::string>& used) {
    while (true) {
        std::string cand = encodeCompactId(counter++);
        if (used.insert(cand).second) {
            return cand;
        }
    }
}

bool isPreservedModule(const std::string& modName, const MinifyOptions& opts) {
    if (!opts.minifyModuleNames) return true;
    if (!opts.entryModule.empty() && modName == opts.entryModule) return true;
    return opts.preserveModules.count(modName) > 0;
}

bool isPreservedExport(const std::string& modName,
                       const std::string& expName,
                       const MinifyOptions& opts) {
    if (!opts.minifySymbolNames) return true;
    if (!opts.entryModule.empty() && modName != opts.entryModule) return false;
    return opts.preserveExports.count(expName) > 0;
}

} // namespace

std::string encodeCompactId(uint32_t index) {
    constexpr uint32_t kFirstN = static_cast<uint32_t>(kFirstChars.size()); // 52
    constexpr uint32_t kRestN  = static_cast<uint32_t>(kRestChars.size());  // 62

    if (index < kFirstN) {
        return std::string(1, kFirstChars[index]);
    }
    index -= kFirstN;

    // 2-char, 3-char, ... identifiers: first char from kFirstChars, remaining from kRestChars
    uint32_t restLen = 1;
    uint64_t block   = static_cast<uint64_t>(kFirstN) * kRestN;
    while (index >= block) {
        index -= static_cast<uint32_t>(block);
        ++restLen;
        block *= kRestN;
    }

    std::string tail(restLen, '0');
    for (uint32_t i = restLen; i > 0; --i) {
        tail[i - 1] = kRestChars[index % kRestN];
        index /= kRestN;
    }
    std::string out;
    out.reserve(1 + restLen);
    out.push_back(kFirstChars[index % kFirstN]);
    out += tail;
    return out;
}

MinifyMap minifyWatGraph(std::vector<std::pair<std::string, WatModule>>& modules,
                         const MinifyOptions& opts) {
    MinifyMap result;

    // 1. Collect all module names deterministically and reserve preserved names
    std::vector<std::string> origModNames;
    origModNames.reserve(modules.size());
    std::unordered_set<std::string> usedModNames = opts.preserveModules;
    if (!opts.entryModule.empty()) usedModNames.insert(opts.entryModule);

    for (const auto& [name, mod] : modules) {
        origModNames.push_back(name);
        if (isPreservedModule(name, opts)) {
            usedModNames.insert(name);
        }
        // Also reserve external (non-graph) import module names to avoid colliding with them
        for (const auto& imp : mod.imports) {
            if (opts.preserveModules.count(imp.module)) {
                usedModNames.insert(imp.module);
            }
        }
    }

    std::vector<std::string> sortedMods = origModNames;
    std::sort(sortedMods.begin(), sortedMods.end());

    uint32_t modCounter = 0;
    for (const auto& m : sortedMods) {
        if (isPreservedModule(m, opts)) {
            result.moduleNames[m] = m;
        } else {
            result.moduleNames[m] = nextUniqueId(modCounter, usedModNames);
        }
    }

    // 2. For each module, build collision-free export rename table
    for (size_t idx = 0; idx < modules.size(); ++idx) {
        const std::string& origMod = origModNames[idx];
        const WatModule& mod       = modules[idx].second;

        std::unordered_set<std::string> usedSyms;
        std::vector<std::string> expNames;
        expNames.reserve(mod.exports.size());
        for (const auto& ex : mod.exports) {
            expNames.push_back(ex.name);
            if (isPreservedExport(origMod, ex.name, opts)) {
                usedSyms.insert(ex.name);
            }
        }
        std::sort(expNames.begin(), expNames.end());
        expNames.erase(std::unique(expNames.begin(), expNames.end()), expNames.end());

        auto& symMap = result.symbolNames[origMod];
        uint32_t symCounter = 0;
        for (const auto& e : expNames) {
            if (isPreservedExport(origMod, e, opts)) {
                symMap[e] = e;
            } else {
                symMap[e] = nextUniqueId(symCounter, usedSyms);
            }
        }
    }

    // 3. Rewrite module names, exports, and in-graph imports
    for (size_t idx = 0; idx < modules.size(); ++idx) {
        const std::string& origMod = origModNames[idx];
        modules[idx].first         = result.moduleNames.at(origMod);
        WatModule& mod             = modules[idx].second;

        const auto& ownSymMap = result.symbolNames.at(origMod);
        for (auto& ex : mod.exports) {
            if (auto it = ownSymMap.find(ex.name); it != ownSymMap.end()) {
                ex.name = it->second;
            }
        }

        for (auto& imp : mod.imports) {
            auto modIt = result.moduleNames.find(imp.module);
            if (modIt == result.moduleNames.end()) {
                continue; // External / host import: keep intact
            }
            const std::string origTargetMod = imp.module;
            imp.module = modIt->second;
            if (auto sModIt = result.symbolNames.find(origTargetMod);
                sModIt != result.symbolNames.end()) {
                if (auto sIt = sModIt->second.find(imp.field); sIt != sModIt->second.end()) {
                    imp.field = sIt->second;
                }
            }
        }
    }

    return result;
}

MinifyMap minifyCompiledGraph(std::vector<std::pair<std::string, CompiledModule>>& modules,
                              const MinifyOptions& opts) {
    MinifyMap result;

    std::vector<std::string> origModNames;
    origModNames.reserve(modules.size());
    std::unordered_set<std::string> usedModNames = opts.preserveModules;
    if (!opts.entryModule.empty()) usedModNames.insert(opts.entryModule);

    for (const auto& [name, mod] : modules) {
        origModNames.push_back(name);
        if (isPreservedModule(name, opts)) {
            usedModNames.insert(name);
        }
    }

    std::vector<std::string> sortedMods = origModNames;
    std::sort(sortedMods.begin(), sortedMods.end());

    uint32_t modCounter = 0;
    for (const auto& m : sortedMods) {
        if (isPreservedModule(m, opts)) {
            result.moduleNames[m] = m;
        } else {
            result.moduleNames[m] = nextUniqueId(modCounter, usedModNames);
        }
    }

    for (size_t idx = 0; idx < modules.size(); ++idx) {
        const std::string& origMod  = origModNames[idx];
        const CompiledModule& mod   = modules[idx].second;

        std::unordered_set<std::string> usedSyms;
        std::vector<std::string> expNames;
        for (const auto& [k, _] : mod.exportedFuncs) {
            expNames.push_back(k);
            if (isPreservedExport(origMod, k, opts)) usedSyms.insert(k);
        }
        for (const auto& [k, _] : mod.exportedGlobals) {
            expNames.push_back(k);
            if (isPreservedExport(origMod, k, opts)) usedSyms.insert(k);
        }
        std::sort(expNames.begin(), expNames.end());
        expNames.erase(std::unique(expNames.begin(), expNames.end()), expNames.end());

        auto& symMap = result.symbolNames[origMod];
        uint32_t symCounter = 0;
        for (const auto& e : expNames) {
            if (isPreservedExport(origMod, e, opts)) {
                symMap[e] = e;
            } else {
                symMap[e] = nextUniqueId(symCounter, usedSyms);
            }
        }
    }

    for (size_t idx = 0; idx < modules.size(); ++idx) {
        const std::string& origMod = origModNames[idx];
        modules[idx].first         = result.moduleNames.at(origMod);
        CompiledModule& mod        = modules[idx].second;
        const auto& ownSymMap      = result.symbolNames.at(origMod);

        std::unordered_map<std::string, uint32_t> newFuncs;
        for (const auto& [k, v] : mod.exportedFuncs) {
            auto it = ownSymMap.find(k);
            newFuncs[(it != ownSymMap.end()) ? it->second : k] = v;
        }
        mod.exportedFuncs = std::move(newFuncs);

        std::unordered_map<std::string, uint32_t> newGlobals;
        for (const auto& [k, v] : mod.exportedGlobals) {
            auto it = ownSymMap.find(k);
            newGlobals[(it != ownSymMap.end()) ? it->second : k] = v;
        }
        mod.exportedGlobals = std::move(newGlobals);

        for (auto& imp : mod.imports) {
            auto modIt = result.moduleNames.find(imp.module);
            if (modIt == result.moduleNames.end()) continue;
            const std::string origTargetMod = imp.module;
            imp.module = modIt->second;
            if (auto sModIt = result.symbolNames.find(origTargetMod);
                sModIt != result.symbolNames.end()) {
                if (auto sIt = sModIt->second.find(imp.field); sIt != sModIt->second.end()) {
                    imp.field = sIt->second;
                }
            }
        }
    }

    return result;
}

} // namespace optrich
