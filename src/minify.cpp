#include "optrich/minify.hpp"
#include "optrich/types.hpp"

#include <algorithm>
#include <cctype>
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

namespace {

uint64_t hashSymbol64(std::string_view s) {
    // FNV-1a 64-bit followed by SplitMix64 finalizer for strong bit avalanche.
    uint64_t h = 14695981039346656037ULL;
    for (unsigned char c : s) {
        h ^= c;
        h *= 1099511628211ULL;
    }
    h ^= h >> 30;
    h *= 0xbf58476d1ce4e5b9ULL;
    h ^= h >> 27;
    h *= 0x94d049bb133111ebULL;
    h ^= h >> 31;
    return h;
}

std::string encodeHashBase62(uint64_t h, uint32_t hashLen) {
    constexpr uint64_t kBase = 62;
    std::string out(hashLen, '0');
    for (uint32_t i = hashLen; i > 0; --i) {
        out[i - 1] = kRestChars[h % kBase];
        h /= kBase;
    }
    return out;
}

bool isBase62Char(char c) {
    return (c >= '0' && c <= '9') || (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z');
}

bool isIdentChar(char c) {
    return isBase62Char(c) || c == '_';
}

bool isRustLegacyHashSeg(std::string_view seg) {
    if (seg.size() != 17 || seg[0] != 'h') return false;
    for (size_t i = 1; i < seg.size(); ++i) {
        char c = seg[i];
        bool hex = (c >= '0' && c <= '9') || (c >= 'a' && c <= 'f');
        if (!hex) return false;
    }
    return true;
}

bool isPreservedShortenModule(const std::string& modName, const ShortenOptions& opts) {
    if (!opts.shortenModuleNames) return true;
    if (!opts.entryModule.empty() && modName == opts.entryModule) return true;
    return opts.preserveModules.count(modName) > 0;
}

bool isPreservedShortenExport(const std::string& modName,
                              const std::string& expName,
                              const ShortenOptions& opts) {
    if (!opts.shortenSymbolNames) return true;
    if (opts.mangledOnly && !isMangledSymbol(expName)) return true;
    if (!opts.entryModule.empty() && modName != opts.entryModule) return false;
    return opts.preserveExports.count(expName) > 0;
}

} // namespace

bool isMangledSymbol(std::string_view name) {
    return name.starts_with("_R") || name.starts_with("_Z");
}

std::string extractSymbolLeaf(std::string_view name) {
    if (name.starts_with("_R")) {
        // Rust v0 mangling: scan length-prefixed identifiers, distinguishing crate roots (Cs..._)
        // from item/method identifiers.
        std::string lastRegular;
        std::string lastCrate;
        size_t i = 2;
        while (i < name.size()) {
            // Skip Rust v0 crate root disambiguator: Cs<base62>_<len><ident>
            if (i + 1 < name.size() && name[i] == 'C' && name[i + 1] == 's') {
                size_t j = i + 2;
                while (j < name.size() && isBase62Char(name[j])) ++j;
                if (j < name.size() && name[j] == '_') {
                    ++j;
                    size_t dStart = j;
                    while (j < name.size() && std::isdigit(static_cast<unsigned char>(name[j]))) ++j;
                    if (j > dStart) {
                        size_t len = 0;
                        for (size_t k = dStart; k < j; ++k) len = len * 10 + (name[k] - '0');
                        if (len > 0 && j + len <= name.size()) {
                            lastCrate = std::string(name.substr(j, len));
                            i = j + len;
                            continue;
                        }
                    }
                }
            }
            // Skip Rust v0 disambiguator/backref tags: s<base62>_ or B<base62>_
            if ((name[i] == 's' || name[i] == 'B') && i + 1 < name.size()) {
                size_t j = i + 1;
                while (j < name.size() && isBase62Char(name[j])) ++j;
                if (j < name.size() && name[j] == '_') {
                    i = j + 1;
                    continue;
                }
            }
            // Length-prefixed identifier: <digits><ident> (skip optional 'u' punycode marker)
            if (std::isdigit(static_cast<unsigned char>(name[i])) && name[i] != '0') {
                size_t j = i;
                size_t len = 0;
                while (j < name.size() && std::isdigit(static_cast<unsigned char>(name[j]))) {
                    len = len * 10 + (name[j] - '0');
                    ++j;
                }
                if (j < name.size() && name[j] == 'u' && j + 1 < name.size() && name[j + 1] == '_') {
                    j += 2;
                }
                if (len > 0 && j + len <= name.size()) {
                    std::string_view seg = name.substr(j, len);
                    bool valid = !seg.empty() && (std::isalpha(static_cast<unsigned char>(seg[0])) || seg[0] == '_');
                    if (valid) {
                        lastRegular = std::string(seg);
                        i = j + len;
                        continue;
                    }
                }
            }
            ++i;
        }
        if (!lastRegular.empty()) return lastRegular;
        if (!lastCrate.empty()) return lastCrate;
    } else if (name.starts_with("_Z")) {
        // Itanium C++ / Rust legacy mangling: scan <digits><ident> segments
        std::string lastRegular;
        size_t i = 2;
        while (i < name.size()) {
            if (std::isdigit(static_cast<unsigned char>(name[i])) && name[i] != '0') {
                size_t j = i;
                size_t len = 0;
                while (j < name.size() && std::isdigit(static_cast<unsigned char>(name[j]))) {
                    len = len * 10 + (name[j] - '0');
                    ++j;
                }
                if (len > 0 && j + len <= name.size()) {
                    std::string_view seg = name.substr(j, len);
                    if (!isRustLegacyHashSeg(seg)) {
                        lastRegular = std::string(seg);
                    }
                    i = j + len;
                    continue;
                }
            }
            ++i;
        }
        if (!lastRegular.empty()) return lastRegular;
    }

    // Fallback for plain / qualified names: take last component after "::" or "."
    size_t pos = name.rfind("::");
    if (pos != std::string_view::npos) {
        name = name.substr(pos + 2);
    } else if ((pos = name.rfind('.')) != std::string_view::npos) {
        name = name.substr(pos + 1);
    }
    while (!name.empty() && name.front() == '_') {
        name.remove_prefix(1);
    }
    return std::string(name);
}

std::string shortenIdentifier(std::string_view name, uint32_t maxLen, uint32_t hashLen) {
    if (name.size() <= maxLen && name.find('~') == std::string_view::npos) {
        return std::string(name);
    }
    if (hashLen == 0) hashLen = 1;
    if (maxLen < hashLen + 1) maxLen = hashLen + 1;

    uint32_t maxLeaf = maxLen - hashLen - 1;
    std::string rawLeaf = extractSymbolLeaf(name);
    std::string leaf;
    leaf.reserve(maxLeaf);
    for (char c : rawLeaf) {
        if (leaf.size() >= maxLeaf) break;
        if (isIdentChar(c)) {
            leaf.push_back(c);
        }
    }
    while (leaf.size() > 1 && leaf.back() == '_') {
        leaf.pop_back();
    }

    std::string hashStr = encodeHashBase62(hashSymbol64(name), hashLen);
    return leaf + "~" + hashStr;
}

void shortenWatModule(WatModule& mod,
                      const std::string& modName,
                      const ShortenOptions& opts) {
    std::unordered_map<std::string, std::string> seenExports;
    for (auto& ex : mod.exports) {
        if (isPreservedShortenExport(modName, ex.name, opts)) {
            seenExports.emplace(ex.name, ex.name);
            continue;
        }
        std::string orig = ex.name;
        std::string shortened = shortenIdentifier(orig, opts.maxLen, opts.hashLen);
        auto [it, inserted] = seenExports.emplace(shortened, orig);
        if (!inserted && it->second != orig) {
            throw CompileError("shortenWatModule collision in module '" + modName + "': '" +
                               it->second + "' and '" + orig + "' both map to '" + shortened + "'");
        }
        ex.name = std::move(shortened);
    }

    for (auto& imp : mod.imports) {
        if (opts.preserveModules.count(imp.module) > 0) {
            continue; // External / host import: keep module and field intact
        }
        std::string origMod = imp.module;
        if (!isPreservedShortenModule(origMod, opts)) {
            imp.module = shortenIdentifier(origMod, opts.maxLen, opts.hashLen);
        }
        if (!isPreservedShortenExport(origMod, imp.field, opts)) {
            imp.field = shortenIdentifier(imp.field, opts.maxLen, opts.hashLen);
        }
    }
}

void shortenCompiledModule(CompiledModule& mod,
                           const std::string& modName,
                           const ShortenOptions& opts) {
    std::unordered_map<std::string, std::string> seenExports;

    std::unordered_map<std::string, uint32_t> newFuncs;
    for (const auto& [k, v] : mod.exportedFuncs) {
        std::string shortened = isPreservedShortenExport(modName, k, opts)
                                    ? k
                                    : shortenIdentifier(k, opts.maxLen, opts.hashLen);
        auto [it, inserted] = seenExports.emplace(shortened, k);
        if (!inserted && it->second != k) {
            throw CompileError("shortenCompiledModule collision in module '" + modName + "': '" +
                               it->second + "' and '" + k + "' both map to '" + shortened + "'");
        }
        newFuncs[std::move(shortened)] = v;
    }
    mod.exportedFuncs = std::move(newFuncs);

    std::unordered_map<std::string, uint32_t> newGlobals;
    for (const auto& [k, v] : mod.exportedGlobals) {
        std::string shortened = isPreservedShortenExport(modName, k, opts)
                                    ? k
                                    : shortenIdentifier(k, opts.maxLen, opts.hashLen);
        auto [it, inserted] = seenExports.emplace(shortened, k);
        if (!inserted && it->second != k) {
            throw CompileError("shortenCompiledModule collision in module '" + modName + "': '" +
                               it->second + "' and '" + k + "' both map to '" + shortened + "'");
        }
        newGlobals[std::move(shortened)] = v;
    }
    mod.exportedGlobals = std::move(newGlobals);

    for (auto& imp : mod.imports) {
        if (opts.preserveModules.count(imp.module) > 0) {
            continue;
        }
        std::string origMod = imp.module;
        if (!isPreservedShortenModule(origMod, opts)) {
            imp.module = shortenIdentifier(origMod, opts.maxLen, opts.hashLen);
        }
        if (!isPreservedShortenExport(origMod, imp.field, opts)) {
            imp.field = shortenIdentifier(imp.field, opts.maxLen, opts.hashLen);
        }
    }
}

} // namespace optrich
