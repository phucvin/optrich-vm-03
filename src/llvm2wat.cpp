#include "segmem/binaryen_opt.hpp"
#include "segmem/llvm2wat.hpp"
#include "segmem/llvm_parser.hpp"
#include "segmem/minify.hpp"
#include "segmem/types.hpp"
#include "segmem/wasm_binary.hpp"

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <iomanip>
#include <sstream>
#include <unordered_map>
#include <unordered_set>

namespace segmem {

void registerModuleExports(const LlvmModule& mod,
                           const std::string& moduleName,
                           std::unordered_map<std::string, std::string>& importMap) {
    for (const auto& fn : mod.functions) {
        if (!fn.isDecl && !fn.isInternal) {
            importMap[fn.name] = moduleName;
        }
    }
    for (const auto& al : mod.aliases) {
        if (!al.isInternal) {
            importMap[al.name] = moduleName;
        }
    }
}

void registerDirectoryLlvmExports(const std::string& dirPath,
                                  std::unordered_map<std::string, std::string>& importMap,
                                  std::string_view excludeStem) {
    namespace fs = std::filesystem;
    fs::path dir(dirPath);
    if (!fs::exists(dir) || !fs::is_directory(dir)) return;

    std::vector<fs::path> llFiles;
    for (const auto& entry : fs::directory_iterator(dir)) {
        if (!entry.is_regular_file()) continue;
        auto ext = entry.path().extension();
        if (ext == ".ll" || ext == ".bc") {
            llFiles.push_back(entry.path());
        }
    }
    std::sort(llFiles.begin(), llFiles.end());

    for (const auto& p : llFiles) {
        std::string stem = p.stem().string();
        if (!excludeStem.empty() && stem == excludeStem) continue;
        std::ifstream in(p, std::ios::binary);
        if (!in) continue;
        std::ostringstream ss;
        ss << in.rdbuf();
        LlvmModule mod = parseLlvmIr(ss.str());
        registerModuleExports(mod, stem, importMap);
    }
}

namespace {

std::string sanitizeId(std::string_view s) {
    std::string out;
    out.reserve(s.size());
    for (char c : s) {
        unsigned char uc = static_cast<unsigned char>(c);
        if (std::isalnum(uc) || c == '_' || c == '.' || c == '-') {
            out.push_back(c);
        } else {
            out.push_back('_');
        }
    }
    return out;
}

bool isAnonymousGlobalName(std::string_view name) {
    if (name.starts_with("alloc_")) {
        std::string_view rest = name.substr(6);
        if (rest.size() >= 8) {
            bool allHex = true;
            for (char c : rest) {
                if (!std::isxdigit(static_cast<unsigned char>(c))) {
                    allHex = false;
                    break;
                }
            }
            if (allHex) return true;
        }
    }
    if (name == ".str" || name.starts_with(".str.") ||
        name.starts_with("str.") ||
        name.starts_with("anon.") || name.starts_with("anon_") ||
        name.starts_with("__const.")) {
        return true;
    }
    return false;
}

// Extract a readable suffix from a length-prefixed mangled identifier (Rust v0 / Itanium C++).
bool parseLenPrefixedTail(std::string_view s, std::string& out) {
    // Strip optional trailing ".<digits>" LLVM uniquifier
    size_t end = s.size();
    size_t dot = s.rfind('.');
    if (dot != std::string_view::npos && dot + 1 < s.size()) {
        bool allDig = true;
        for (size_t i = dot + 1; i < s.size(); ++i) {
            if (!std::isdigit(static_cast<unsigned char>(s[i]))) {
                allDig = false;
                break;
            }
        }
        if (allDig) end = dot;
    }
    s = s.substr(0, end);

    // Try matching <len>[_]<ident> ending exactly at `s.size()`
    for (size_t i = s.size(); i > 0; --i) {
        if (!std::isdigit(static_cast<unsigned char>(s[i - 1]))) continue;
        // Find start of digit run
        size_t dStart = i - 1;
        while (dStart > 0 && std::isdigit(static_cast<unsigned char>(s[dStart - 1]))) {
            --dStart;
        }
        if (s[dStart] == '0') {
            i = dStart + 1;
            continue;
        }
        size_t len = 0;
        bool overflow = false;
        for (size_t k = dStart; k < i; ++k) {
            len = len * 10 + static_cast<size_t>(s[k] - '0');
            if (len > s.size()) {
                overflow = true;
                break;
            }
        }
        if (!overflow && len > 0) {
            size_t identStart = i;
            // Rust v0 inserts '_' before identifiers starting with digit or '_'
            if (identStart < s.size() && s[identStart] == '_' && identStart + 1 + len == s.size()) {
                ++identStart;
            }
            if (identStart + len == s.size()) {
                std::string_view ident = s.substr(identStart, len);
                bool valid = true;
                for (char c : ident) {
                    unsigned char uc = static_cast<unsigned char>(c);
                    if (!std::isalnum(uc) && c != '_') {
                        valid = false;
                        break;
                    }
                }
                if (valid) {
                    out = std::string(ident);
                    return true;
                }
            }
        }
        i = dStart + 1;
    }
    return false;
}

std::string trySlugFromBytes(const std::vector<uint8_t>& bytes) {
    if (bytes.empty()) return {};
    size_t len = bytes.size();
    // Strip a single trailing NUL terminator (C strings)
    if (bytes[len - 1] == 0) {
        --len;
    }
    if (len == 0) return {};

    // Require all bytes to be printable ASCII or common whitespace
    for (size_t i = 0; i < len; ++i) {
        uint8_t b = bytes[i];
        if (!((b >= 0x20 && b <= 0x7e) || b == '\t' || b == '\n' || b == '\r')) {
            return {};
        }
    }

    constexpr size_t kMaxSlugLen = 24;
    std::string slug;
    slug.reserve(std::min(len, kMaxSlugLen));
    bool lastUnderscore = false;
    for (size_t i = 0; i < len && slug.size() < kMaxSlugLen; ++i) {
        unsigned char b = bytes[i];
        if (std::isalnum(b)) {
            slug.push_back(static_cast<char>(b));
            lastUnderscore = false;
        } else if (!slug.empty() && !lastUnderscore) {
            slug.push_back('_');
            lastUnderscore = true;
        }
    }
    while (!slug.empty() && slug.back() == '_') {
        slug.pop_back();
    }
    return slug;
}

std::string makeSemanticDataBaseName(std::string_view llvmName,
                                     const std::vector<uint8_t>& bytes,
                                     uint32_t& anonCounter) {
    // 1. C++ Itanium vtable: _ZTV<len><TypeName>
    if (llvmName.starts_with("_ZTV")) {
        std::string cls;
        if (parseLenPrefixedTail(llvmName.substr(4), cls)) {
            return "$vtable_" + cls;
        }
    }

    // 2. Rust vtable: vtable.<N>
    if (llvmName.starts_with("vtable.")) {
        return "$vtable_" + sanitizeId(llvmName.substr(7));
    }

    // 3. Anonymous constants (rustc alloc_<hash>, clang .str*, anon.*, __const.*)
    if (isAnonymousGlobalName(llvmName)) {
        std::string slug = trySlugFromBytes(bytes);
        if (!slug.empty()) {
            return "$str_" + slug;
        }
        return "$data_" + std::to_string(anonCounter++);
    }

    // 4. Rust v0 mangled statics (_R...) or C++ function-local statics (_ZZ...E...)
    if (llvmName.starts_with("_R")) {
        std::string ident;
        if (parseLenPrefixedTail(llvmName, ident)) {
            return "$g_" + ident;
        }
    }
    if (llvmName.starts_with("_ZZ")) {
        size_t ePos = llvmName.rfind('E');
        if (ePos != std::string_view::npos && ePos + 1 < llvmName.size()) {
            std::string ident;
            if (parseLenPrefixedTail(llvmName.substr(ePos + 1), ident)) {
                return "$g_" + ident;
            }
        }
    }

    // 5. Already-clean user/LLVM global name
    return "$g_" + sanitizeId(llvmName);
}

void replaceAllInPlace(std::string& text, std::string_view from, std::string_view to) {
    if (from.empty() || from == to) return;
    size_t pos = 0;
    while ((pos = text.find(from, pos)) != std::string::npos) {
        text.replace(pos, from.size(), to);
        pos += to.size();
    }
}

bool parseI32Const(std::string_view expr, int32_t& out) {
    if (!expr.starts_with("(i32.const ") || !expr.ends_with(")")) return false;
    std::string_view num = expr.substr(11, expr.size() - 12);
    if (num.empty()) return false;
    char* end = nullptr;
    std::string tmp(num);
    long long v = std::strtoll(tmp.c_str(), &end, 10);
    if (!end || *end != '\0') return false;
    out = static_cast<int32_t>(v);
    return true;
}

bool parseI64Const(std::string_view expr, int64_t& out) {
    if (!expr.starts_with("(i64.const ") || !expr.ends_with(")")) return false;
    std::string_view num = expr.substr(11, expr.size() - 12);
    if (num.empty()) return false;
    char* end = nullptr;
    std::string tmp(num);
    long long v = std::strtoll(tmp.c_str(), &end, 10);
    if (!end || *end != '\0') return false;
    out = static_cast<int64_t>(v);
    return true;
}

bool isCheapAtomExpr(std::string_view expr) {
    if (expr.size() < 2 || expr.front() != '(' || expr.back() != ')') return false;
    if (expr.find('(', 1) != std::string_view::npos) return false;
    return expr.starts_with("(local.get ") ||
           expr.starts_with("(i32.const ") ||
           expr.starts_with("(i64.const ") ||
           expr.starts_with("(f32.const ") ||
           expr.starts_with("(f64.const ") ||
           expr.starts_with("(ptr.data ") ||
           expr == "(ptr.null)";
}

bool splitPtrAdd(std::string_view expr, std::string& baseOut, std::string& offOut) {
    static constexpr std::string_view kPrefix = "(ptr.add ";
    if (!expr.starts_with(kPrefix) || expr.back() != ')') return false;
    size_t i = kPrefix.size();
    auto readSub = [&]() -> std::string_view {
        while (i < expr.size() && expr[i] == ' ') ++i;
        size_t start = i;
        if (i < expr.size() && expr[i] == '(') {
            int depth = 0;
            while (i < expr.size()) {
                if (expr[i] == '(') ++depth;
                else if (expr[i] == ')') {
                    --depth;
                    if (depth == 0) { ++i; break; }
                }
                ++i;
            }
        } else {
            while (i < expr.size() && expr[i] != ' ' && expr[i] != ')') ++i;
        }
        return expr.substr(start, i - start);
    };
    auto b = readSub();
    auto o = readSub();
    if (b.empty() || o.empty()) return false;
    while (i < expr.size() && expr[i] == ' ') ++i;
    if (i != expr.size() - 1) return false;
    baseOut = std::string(b);
    offOut = std::string(o);
    return true;
}

std::string foldWrapI64(const std::string& expr) {
    int64_t v = 0;
    if (parseI64Const(expr, v)) {
        return "(i32.const " + std::to_string(static_cast<int32_t>(v)) + ")";
    }
    return "(i32.wrap_i64 " + expr + ")";
}

std::string foldAddI32(const std::string& lhs, const std::string& rhs) {
    int32_t a = 0, b = 0;
    bool lhsC = parseI32Const(lhs, a);
    bool rhsC = parseI32Const(rhs, b);
    if (lhsC && a == 0) return rhs;
    if (rhsC && b == 0) return lhs;
    if (lhsC && rhsC) {
        return "(i32.const " + std::to_string(static_cast<int32_t>(static_cast<uint32_t>(a) + static_cast<uint32_t>(b))) + ")";
    }
    // Fold (i32.add X (i32.const A)) + (i32.const B) -> (i32.add X (i32.const A+B))
    if (rhsC && lhs.starts_with("(i32.add ") && lhs.ends_with("))")) {
        size_t pos = lhs.rfind(" (i32.const ");
        if (pos != std::string::npos) {
            std::string innerConst = lhs.substr(pos + 1, lhs.size() - pos - 2);
            int32_t prev = 0;
            if (parseI32Const(innerConst, prev)) {
                std::string base = lhs.substr(9, pos - 9);
                int32_t sum = static_cast<int32_t>(static_cast<uint32_t>(prev) + static_cast<uint32_t>(b));
                if (sum == 0) return base;
                return "(i32.add " + base + " (i32.const " + std::to_string(sum) + "))";
            }
        }
    }
    return "(i32.add " + lhs + " " + rhs + ")";
}

std::string foldAddI32Delta(const std::string& expr, int32_t delta) {
    if (delta == 0) return expr;
    return foldAddI32(expr, "(i32.const " + std::to_string(delta) + ")");
}

void replaceAll(std::string& s, const std::string& from, const std::string& to) {
    if (from.empty()) return;
    size_t pos = 0;
    while ((pos = s.find(from, pos)) != std::string::npos) {
        s.replace(pos, from.size(), to);
        pos += to.size();
    }
}

std::string formatWatBytes(const std::vector<uint8_t>& bytes) {
    std::string out;
    out.reserve(bytes.size() * 2 + 2);
    out.push_back('"');
    static const char kHex[] = "0123456789abcdef";
    for (uint8_t b : bytes) {
        if (b >= 0x20 && b <= 0x7E && b != '"' && b != '\\') {
            out.push_back(static_cast<char>(b));
        } else {
            out.push_back('\\');
            out.push_back(kHex[(b >> 4) & 0xF]);
            out.push_back(kHex[b & 0xF]);
        }
    }
    out.push_back('"');
    return out;
}

std::string formatDouble(double d) {
    if (std::isnan(d)) return "nan";
    if (std::isinf(d)) return d < 0 ? "-inf" : "inf";
    std::ostringstream ss;
    ss << std::setprecision(17) << d;
    std::string s = ss.str();
    if (s.find('.') == std::string::npos && s.find('e') == std::string::npos &&
        s.find('E') == std::string::npos) {
        s += ".0";
    }
    return s;
}

bool isBuiltinAllocator(std::string_view name) {
    if (name == "malloc" || name == "calloc" || name == "realloc" || name == "free" ||
        name == "posix_memalign" ||
        name == "memcmp" || name == "segmem_alloc" || name == "segmem_free" ||
        name == "_Znwm" || name == "_Znam" ||
        name == "_ZdlPv" || name == "_ZdlPvm" || name == "_ZdaPv" || name == "_ZdaPvm") {
        return true;
    }
    if (name.find("___rust_alloc_zeroed") != std::string_view::npos ||
        name.find("___rust_alloc") != std::string_view::npos ||
        name.find("___rust_realloc") != std::string_view::npos ||
        name.find("___rust_dealloc") != std::string_view::npos ||
        name.find("___rust_no_alloc_shim") != std::string_view::npos) {
        return true;
    }
    return false;
}

bool isPanicHelper(std::string_view name) {
    return name.find("9panicking") != std::string_view::npos ||
           name.find("16slice_index_fail") != std::string_view::npos ||
           name.find("18handle_alloc_error") != std::string_view::npos ||
           name.find("12handle_error") != std::string_view::npos ||
           name.find("panic_on_ord_violation") != std::string_view::npos ||
           name.find("panic_already_borrowed") != std::string_view::npos ||
           name.find("panic_already_mutably_borrowed") != std::string_view::npos ||
           name.find("13assert_failed") != std::string_view::npos ||
           name.find("13unwrap_failed") != std::string_view::npos;
}

bool isIgnoredDecl(std::string_view name) {
    return name.starts_with("llvm.") || name == "rust_eh_personality" ||
           isBuiltinAllocator(name) || isPanicHelper(name);
}

// Returns true if `name` is a Rust v0 mangled symbol whose defining crate (first `Cs<hash>_`
// crate root in the path) is `core` (`4core`) or `alloc` (`5alloc`).
struct RustV0SymbolInfo {
    bool valid = false;
    std::string definingCrate;
    std::string topSubmodule;
    std::string canonicalSymbol;
    bool hasClosure = false;
};

static bool isBase62Char(char c) {
    return (c >= '0' && c <= '9') || (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z');
}

// Parse a Rust v0 mangled symbol (`_R...`) to extract its defining crate,
// top-level submodule (for std/core/alloc sharding), canonical symbol (with any
// trailing instantiating-crate suffix stripped), and whether it contains a closure.
static RustV0SymbolInfo parseRustV0Symbol(std::string_view name) {
    RustV0SymbolInfo info;
    if (!name.starts_with("_R")) return info;

    // 1. Find the first crate root `Cs<base62>_<len><ident>` -> definingCrate
    size_t firstCrateEnd = std::string_view::npos;
    for (size_t i = 2; i + 4 < name.size(); ++i) {
        if (name[i] == 'C' && name[i + 1] == 's') {
            size_t j = i + 2;
            while (j < name.size() && isBase62Char(name[j])) ++j;
            if (j > i + 2 && j < name.size() && name[j] == '_') {
                size_t k = j + 1;
                size_t len = 0;
                size_t dstart = k;
                while (k < name.size() && name[k] >= '0' && name[k] <= '9') {
                    len = len * 10 + static_cast<size_t>(name[k] - '0');
                    ++k;
                }
                if (k > dstart && len > 0 && k + len <= name.size()) {
                    info.valid = true;
                    info.definingCrate = std::string(name.substr(k, len));
                    firstCrateEnd = k + len;
                    break;
                }
            }
        }
    }
    if (!info.valid) return info;

    // Extract top-level submodule immediately following the defining crate root
    if (firstCrateEnd < name.size() && name[firstCrateEnd] >= '1' && name[firstCrateEnd] <= '9') {
        size_t k = firstCrateEnd;
        size_t len = 0;
        while (k < name.size() && name[k] >= '0' && name[k] <= '9') {
            len = len * 10 + static_cast<size_t>(name[k] - '0');
            ++k;
        }
        if (len > 0 && k + len <= name.size()) {
            info.topSubmodule = std::string(name.substr(k, len));
        }
    }

    // 2. Detect anonymous closures / coroutines (`NC` followed by a path tag)
    for (size_t i = 2; i + 2 < name.size(); ++i) {
        if (name[i] == 'N' && name[i + 1] == 'C') {
            char next = name[i + 2];
            if (next == 'N' || next == 'C' || next == 'M' || next == 'X' ||
                next == 'Y' || next == 'I' || next == 'B' || next == 's' || next == 'v') {
                info.hasClosure = true;
                break;
            }
        }
    }

    // 3. Strip trailing instantiating-crate suffix (`Cs<base62>_<len><crate>` or `B<base62>_`)
    std::string_view canon = name;
    // Case A: trailing `Cs<base62>_<len><ident>` where `<len>` matches remaining bytes exactly
    size_t lastCs = canon.rfind("Cs");
    if (lastCs != std::string_view::npos && lastCs >= firstCrateEnd) {
        size_t j = lastCs + 2;
        while (j < canon.size() && isBase62Char(canon[j])) ++j;
        if (j > lastCs + 2 && j < canon.size() && canon[j] == '_') {
            size_t k = j + 1;
            size_t len = 0;
            size_t dstart = k;
            while (k < canon.size() && canon[k] >= '0' && canon[k] <= '9') {
                len = len * 10 + static_cast<size_t>(canon[k] - '0');
                ++k;
            }
            if (k > dstart && len > 0 && k + len == canon.size()) {
                canon = canon.substr(0, lastCs);
            }
        }
    }
    // Case B: trailing backref `B<base62>_`
    if (canon == name && canon.size() > 4 && canon.back() == '_') {
        size_t bpos = canon.rfind('B', canon.size() - 2);
        if (bpos != std::string_view::npos && bpos >= firstCrateEnd) {
            bool allB62 = (bpos + 1 < canon.size() - 1);
            for (size_t k = bpos + 1; k + 1 < canon.size(); ++k) {
                if (!isBase62Char(canon[k])) { allB62 = false; break; }
            }
            if (allB62) {
                canon = canon.substr(0, bpos);
            }
        }
    }
    info.canonicalSymbol = std::string(canon);
    return info;
}

static std::string makeMonoModuleName(const std::string& definingCrate,
                                      const std::string& canonicalSym) {
    uint64_t h = 14695981039346656037ULL;
    for (unsigned char c : canonicalSym) {
        h ^= c;
        h *= 1099511628211ULL;
    }
    h ^= h >> 30;
    h *= 0xbf58476d1ce4e5b9ULL;
    h ^= h >> 27;
    h *= 0x94d049bb133111ebULL;
    h ^= h >> 31;
    static constexpr char kB62[] = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ";
    std::string hstr;
    for (int i = 0; i < 8; ++i) {
        hstr.push_back(kB62[h % 62]);
        h /= 62;
    }
    std::string crateSan;
    for (char c : definingCrate) {
        if (std::isalnum(static_cast<unsigned char>(c)) || c == '_') crateSan.push_back(c);
    }
    if (crateSan.empty()) crateSan = "crate";
    return "mono_" + crateSan + "_" + hstr;
}

// Phase 7/8: Map a Rust v0 `core`/`alloc`/`std` symbol to its subsystem shard module name.
static std::string stdShardModuleForSymbol(std::string_view name) {
    auto info = parseRustV0Symbol(name);
    if (!info.valid) return {};
    if (info.definingCrate != "core" && info.definingCrate != "alloc" && info.definingCrate != "std") {
        return {};
    }
    std::string sub = info.topSubmodule;
    if (info.definingCrate == "core") {
        if (sub == "fmt" || sub == "str" || sub == "num" || sub == "unicode" ||
            sub == "char" || sub == "mem" || sub == "slice" || sub == "io" || sub == "net") {
            return "rust_core_" + sub;
        }
        return "rust_core_misc";
    }
    if (info.definingCrate == "alloc") {
        if (sub == "string" || sub == "str" || sub == "ffi" || sub == "fmt" ||
            sub == "wtf8" || sub == "io" || sub == "boxed" || sub == "vec" ||
            sub == "collections" || sub == "rc" || sub == "sync") {
            return "rust_alloc_" + sub;
        }
        return "rust_alloc_misc";
    }
    // std
    if (sub == "io" || sub == "fmt" || sub == "sys" || sub == "sync" ||
        sub == "panicking" || sub == "rt" || sub == "thread" || sub == "time" ||
        sub == "collections" || sub == "hash" || sub == "env" || sub == "fs" ||
        sub == "path" || sub == "ffi" || sub == "net" || sub == "os") {
        return "rust_std_" + sub;
    }
    return "rust_std_misc";
}

bool isRustStdDefiningCrate(std::string_view name) {
    auto info = parseRustV0Symbol(name);
    return info.valid &&
           (info.definingCrate == "core" ||
            info.definingCrate == "alloc" ||
            info.definingCrate == "std");
}

bool isRawVecSymbol(std::string_view name) {
    return isRustStdDefiningCrate(name) &&
           name.find("_5alloc7raw_vec") != std::string_view::npos;
}

bool isRawVecGrowOne(std::string_view name) {
    return isRawVecSymbol(name) &&
           name.find("8grow_one") != std::string_view::npos;
}

bool isRawVecGrowAmortized(std::string_view name) {
    return isRawVecSymbol(name) &&
           name.find("14grow_amortized") != std::string_view::npos;
}

bool isRawVecFinishGrow(std::string_view name) {
    return isRawVecSymbol(name) &&
           name.find("11finish_grow") != std::string_view::npos;
}

std::optional<int64_t> constIntValue(const LlvmValue& v) {
    if (!v.isLocal && v.constant && v.constant->kind == LlvmConst::Kind::Int) {
        return v.constant->intVal;
    }
    return std::nullopt;
}

struct WatSig {
    std::vector<std::string> params;
    std::vector<std::string> results;

    bool operator==(const WatSig& o) const {
        return params == o.params && results == o.results;
    }
};

struct GlobalReloc {
    std::string globalName;
    uint32_t byteOffset = 0;
    bool isFunc = false;
    std::string targetName;
    int32_t addend = 0;
};

class Llvm2WatCompiler {
public:
    Llvm2WatCompiler(const LlvmModule& mod, const Llvm2WatOptions& opts)
        : mod_(mod), opts_(opts) {
        for (const auto& g : mod_.globals) globalSet_.insert(g.name);
        for (const auto& a : mod_.aliases) aliasMap_[a.name] = a.target;
        for (const auto& f : mod_.functions) {
            funcMap_[f.name] = &f;
            if (!f.isDecl) definedFuncSet_.insert(f.name);
        }
    }

    std::string resolveAlias(const std::string& name) const {
        std::string cur = name;
        for (int depth = 0; depth < 16; ++depth) {
            auto it = aliasMap_.find(cur);
            if (it == aliasMap_.end()) break;
            cur = it->second;
        }
        return cur;
    }

    bool shouldInternalize(const LlvmFunction& fn) const {
        return fn.isInternal ||
               (opts_.internalizeStd && isRustStdDefiningCrate(fn.name));
    }

    // Extract constant element size (in bytes) from a locally defined RawVec helper.
    std::optional<int64_t> extractRawVecElemSize(const LlvmFunction& fn, int depth = 0) const {
        if (depth > 4) return std::nullopt;

        if (isRawVecFinishGrow(fn.name)) {
            if (fn.params.size() < 3) return std::nullopt;
            const std::string& capParam = fn.params[2].name;
            for (const auto& blk : fn.blocks) {
                for (const auto& inst : blk.insts) {
                    if (inst.op == LlvmOp::Shl && inst.operands.size() == 2 &&
                        inst.operands[0].isLocal && inst.operands[0].localName == capParam) {
                        if (auto k = constIntValue(inst.operands[1]); k && *k >= 0 && *k < 62) {
                            return int64_t(1) << *k;
                        }
                    }
                    if (inst.op == LlvmOp::Mul && inst.operands.size() == 2) {
                        if (inst.operands[0].isLocal && inst.operands[0].localName == capParam) {
                            if (auto c = constIntValue(inst.operands[1]); c && *c > 0) return *c;
                        }
                        if (inst.operands[1].isLocal && inst.operands[1].localName == capParam) {
                            if (auto c = constIntValue(inst.operands[0]); c && *c > 0) return *c;
                        }
                    }
                    if (inst.op == LlvmOp::Call && !inst.callee.isLocal && inst.callee.constant &&
                        inst.callee.constant->kind == LlvmConst::Kind::GlobalRef) {
                        const std::string& cname = inst.callee.constant->strVal;
                        if (cname.starts_with("llvm.umul.with.overflow.") && inst.callArgs.size() == 2) {
                            if (inst.callArgs[0].isLocal && inst.callArgs[0].localName == capParam) {
                                if (auto c = constIntValue(inst.callArgs[1]); c && *c > 0) return *c;
                            }
                            if (inst.callArgs[1].isLocal && inst.callArgs[1].localName == capParam) {
                                if (auto c = constIntValue(inst.callArgs[0]); c && *c > 0) return *c;
                            }
                        }
                        if ((cname.find("___rust_alloc") != std::string::npos &&
                             !inst.callArgs.empty() && inst.callArgs[0].isLocal &&
                             inst.callArgs[0].localName == capParam) ||
                            (cname.find("___rust_realloc") != std::string::npos &&
                             inst.callArgs.size() >= 4 && inst.callArgs[3].isLocal &&
                             inst.callArgs[3].localName == capParam)) {
                            return int64_t(1);
                        }
                    }
                }
            }
            return std::nullopt;
        }

        for (const auto& blk : fn.blocks) {
            for (const auto& inst : blk.insts) {
                if (inst.op != LlvmOp::Call) continue;
                if (inst.callee.isLocal || !inst.callee.constant ||
                    inst.callee.constant->kind != LlvmConst::Kind::GlobalRef) continue;
                std::string cname = resolveAlias(inst.callee.constant->strVal);

                if (isRawVecGrowAmortized(cname)) {
                    if (inst.callArgs.size() == 4) {
                        if (auto c = constIntValue(inst.callArgs[3]); c && *c > 0) return *c;
                    } else if (inst.callArgs.size() == 5) {
                        if (auto c = constIntValue(inst.callArgs[4]); c && *c > 0) return *c;
                    } else if (inst.callArgs.size() == 3) {
                        // Dead-arg-eliminated 3-param grow_amortized(self, len, elem_size)
                        // when elem_size is NOT constant in the callee body.
                        auto it = funcMap_.find(cname);
                        if (it != funcMap_.end() && !it->second->isDecl) {
                            if (auto sz = extractRawVecElemSize(*it->second, depth + 1)) return sz;
                            if (auto c = constIntValue(inst.callArgs[2]); c && *c > 0) return *c;
                        }
                    }
                    if (auto it = funcMap_.find(cname); it != funcMap_.end() && !it->second->isDecl) {
                        if (auto sz = extractRawVecElemSize(*it->second, depth + 1)) return sz;
                    }
                } else if (isRawVecFinishGrow(cname)) {
                    if (inst.callArgs.size() >= 5) {
                        if (auto c = constIntValue(inst.callArgs[4]); c && *c > 0) return *c;
                    } else if (inst.callArgs.size() == 4) {
                        auto it = funcMap_.find(cname);
                        if (it != funcMap_.end() && !it->second->isDecl) {
                            if (auto sz = extractRawVecElemSize(*it->second, depth + 1)) return sz;
                            if (auto c = constIntValue(inst.callArgs[3]); c && *c > 0) return *c;
                        }
                    }
                    if (auto it = funcMap_.find(cname); it != funcMap_.end() && !it->second->isDecl) {
                        if (auto sz = extractRawVecElemSize(*it->second, depth + 1)) return sz;
                    }
                }
            }
        }
        return std::nullopt;
    }

    std::string compile() {
        // 0. If shared Rust runtime is enabled, discover local RawVec slow-path definitions
        //    so their call sites can be rewritten to `rust_alloc` imports and dead local
        //    bodies can be skipped before lowering and Binaryen optimization.
        if (opts_.sharedRustRuntime) {
            for (const auto& fn : mod_.functions) {
                if (fn.isDecl) continue;
                if (isRawVecGrowOne(fn.name) && fn.params.size() == 1) {
                    if (auto sz = extractRawVecElemSize(fn)) {
                        rawVecGrowOneElemSize_[fn.name] = *sz;
                        if (shouldInternalize(fn)) {
                            skippedRawVecDefs_.insert(fn.name);
                        }
                    }
                } else if (isRawVecGrowAmortized(fn.name)) {
                    auto sz = extractRawVecElemSize(fn);
                    if (sz) rawVecAmortizedElemSize_[fn.name] = *sz;
                    if (shouldInternalize(fn) && (fn.params.size() >= 3 || sz.has_value())) {
                        skippedRawVecDefs_.insert(fn.name);
                    }
                } else if (isRawVecFinishGrow(fn.name)) {
                    auto sz = extractRawVecElemSize(fn);
                    if (sz) rawVecFinishGrowElemSize_[fn.name] = *sz;
                    if (shouldInternalize(fn) && (fn.params.size() >= 4 || sz.has_value())) {
                        skippedRawVecDefs_.insert(fn.name);
                    }
                }
            }
        }

        // 0b. Phase 6: Demand-driven generic specialization extraction (--mono-cache-dir)
        if (!opts_.monoCacheDir.empty()) {
            std::filesystem::create_directories(opts_.monoCacheDir);
            for (const auto& fn : mod_.functions) {
                if (fn.isDecl) continue;
                if (skippedRawVecDefs_.count(fn.name)) continue;

                auto v0 = parseRustV0Symbol(fn.name);
                if (!v0.valid || v0.hasClosure) continue;
                if (!opts_.moduleName.empty() && v0.definingCrate == opts_.moduleName) continue;

                // Count IR instructions across all basic blocks
                uint32_t instCount = 0;
                bool dependsOnPrivateInternal = false;
                for (const auto& blk : fn.blocks) {
                    instCount += static_cast<uint32_t>(blk.insts.size());
                    for (const auto& inst : blk.insts) {
                        if (inst.op == LlvmOp::Call && !inst.callee.isLocal && inst.callee.constant &&
                            inst.callee.constant->kind == LlvmConst::Kind::GlobalRef) {
                            std::string cname = resolveAlias(inst.callee.constant->strVal);
                            if (cname == fn.name) continue;
                            if (cname.starts_with("llvm.") || isIgnoredDecl(cname) ||
                                isRawVecSymbol(cname) ||
                                cname.find("___rust_alloc") != std::string::npos ||
                                cname.find("___rust_realloc") != std::string::npos ||
                                cname.find("___rust_dealloc") != std::string::npos ||
                                cname == "memcmp" || cname == "malloc" || cname == "free" ||
                                cname == "realloc" || cname == "calloc") {
                                continue;
                            }
                            auto it = funcMap_.find(cname);
                            if (it != funcMap_.end() && !it->second->isDecl && shouldInternalize(*it->second)) {
                                dependsOnPrivateInternal = true;
                            }
                        }
                    }
                }
                if (instCount < opts_.monoMinInsts || dependsOnPrivateInternal) continue;

                std::string monoMod = makeMonoModuleName(v0.definingCrate, v0.canonicalSymbol);
                monoImports_[fn.name] = {monoMod, v0.canonicalSymbol};
                skippedMonoDefs_.insert(fn.name);

                std::filesystem::path cachePath = std::filesystem::path(opts_.monoCacheDir) / (monoMod + ".wasm");
                if (!std::filesystem::exists(cachePath)) {
                    // Cache miss: build standalone minimal LlvmModule for this specialization
                    LlvmModule subMod;
                    subMod.namedTypes = mod_.namedTypes;
                    subMod.globals = mod_.globals;
                    subMod.aliases = mod_.aliases;
                    for (const auto& other : mod_.functions) {
                        if (other.name == fn.name) {
                            LlvmFunction extracted = fn;
                            extracted.name = v0.canonicalSymbol;
                            extracted.isInternal = false;
                            // Rewrite self-recursive calls to canonicalSymbol
                            for (auto& blk : extracted.blocks) {
                                for (auto& inst : blk.insts) {
                                    if (inst.op == LlvmOp::Call && !inst.callee.isLocal &&
                                        inst.callee.constant &&
                                        inst.callee.constant->kind == LlvmConst::Kind::GlobalRef &&
                                        inst.callee.constant->strVal == fn.name) {
                                        auto nc = std::make_shared<LlvmConst>(*inst.callee.constant);
                                        nc->strVal = v0.canonicalSymbol;
                                        inst.callee.constant = std::move(nc);
                                    }
                                }
                            }
                            subMod.functions.push_back(std::move(extracted));
                        } else {
                            LlvmFunction decl = other;
                            decl.isDecl = true;
                            decl.blocks.clear();
                            subMod.functions.push_back(std::move(decl));
                        }
                    }

                    Llvm2WatOptions subOpts = opts_;
                    subOpts.monoCacheDir.clear();
                    subOpts.moduleName = monoMod;
                    subOpts.internalizeStd = false; // must export extracted canonicalSymbol!
                    if (!opts_.moduleName.empty()) {
                        for (const auto& other : mod_.functions) {
                            if (other.name != fn.name && !other.isDecl && !shouldInternalize(other)) {
                                subOpts.importMap[other.name] = opts_.moduleName;
                            }
                        }
                    }

                    auto wasmBytes = compileLlvmToWasm(subMod, subOpts);
                    std::filesystem::path tmpPath = cachePath;
                    tmpPath += ".tmp";
                    {
                        std::ofstream out(tmpPath, std::ios::binary);
                        if (!out) {
                            throw CompileError("llvm2wat: cannot write mono cache file: " + cachePath.string());
                        }
                        out.write(reinterpret_cast<const char*>(wasmBytes.data()),
                                  static_cast<std::streamsize>(wasmBytes.size()));
                    }
                    std::filesystem::rename(tmpPath, cachePath);
                }
            }
        }

        // 1. Lower all defined functions first so we know all referenced globals,
        //    imports, host trace funcs, and indirect call_ref type signatures.
        std::vector<std::string> funcBodies;
        for (const auto& fn : mod_.functions) {
            if (fn.isDecl) continue;
            if (skippedRawVecDefs_.count(fn.name)) continue;
            if (skippedMonoDefs_.count(fn.name)) continue;
            std::string fb = compileFunction(fn);
            if (opts_.warnLocalStd && isRustStdDefiningCrate(fn.name)) {
                size_t lines = static_cast<size_t>(std::count(fb.begin(), fb.end(), '\n'));
                std::fprintf(stderr, "[warn-local-std] %s: local std/core/alloc fn '%s' (%zu WAT lines)\n",
                             opts_.moduleName.empty() ? "<module>" : opts_.moduleName.c_str(),
                             fn.name.c_str(), lines);
            }
            funcBodies.push_back(std::move(fb));
        }

        // 2. Transitive reachability of globals (skip dead panic-location strings)
        //    and serialize in original mod_.globals declaration order for determinism.
        std::unordered_map<std::string, const LlvmGlobal*> globalByName;
        for (const auto& g : mod_.globals) {
            if (!g.isExternDecl) globalByName[g.name] = &g;
        }
        std::vector<std::string> worklist(referencedGlobals_.begin(), referencedGlobals_.end());
        std::unordered_set<std::string> liveGlobals(referencedGlobals_.begin(), referencedGlobals_.end());
        while (!worklist.empty()) {
            std::string gname = std::move(worklist.back());
            worklist.pop_back();
            auto it = globalByName.find(gname);
            if (it == globalByName.end()) continue;
            // Discover any globals/functions referenced by this global's initializer
            std::vector<uint8_t> tmpBytes;
            size_t beforeRelocs = relocs_.size();
            serializeConst(it->second->name, *it->second->type, it->second->init.get(), tmpBytes);
            for (size_t i = beforeRelocs; i < relocs_.size(); ++i) {
                const auto& r = relocs_[i];
                if (r.isFunc) {
                    markFuncReferenced(r.targetName);
                } else if (!liveGlobals.count(r.targetName)) {
                    liveGlobals.insert(r.targetName);
                    worklist.push_back(r.targetName);
                }
            }
            relocs_.resize(beforeRelocs);
        }
        for (const auto& g : mod_.globals) {
            if (liveGlobals.count(g.name)) {
                serializeGlobal(g);
            }
        }

        // Assign clean semantic WAT names to all live data segments in deterministic
        // declaration order, then rewrite placeholders emitted in function bodies.
        uint32_t anonDataCounter = 0;
        for (const auto& d : dataSegments_) {
            assignDataWatName(d.first, d.second, anonDataCounter);
        }
        if (!rawDataPlaceholders_.empty()) {
            for (auto& fb : funcBodies) {
                for (const auto& [llvmName, placeholder] : rawDataPlaceholders_) {
                    replaceAllInPlace(fb, placeholder, watDataId(llvmName));
                }
            }
        }

        // 3. Assemble final WAT module
        std::ostringstream out;
        out << "(module\n";

        // 3a. Type declarations (for call_ref)
        for (size_t i = 0; i < callRefTypes_.size(); ++i) {
            out << "  (type $__sig_" << i << " (func";
            if (!callRefTypes_[i].params.empty()) {
                out << " (param";
                for (const auto& p : callRefTypes_[i].params) out << " " << p;
                out << ")";
            }
            if (!callRefTypes_[i].results.empty()) {
                out << " (result";
                for (const auto& r : callRefTypes_[i].results) out << " " << r;
                out << ")";
            }
            out << "))\n";
        }

        // 3b. External function imports (including host/env imports via wasm-import-module)
        std::string rustAllocMod = formatSymbol("rust_alloc");
        if (needRustAllocGrowOne_) {
            out << "  (import \"" << rustAllocMod << "\" \"" << formatSymbol("raw_vec_grow_one")
                << "\" (func $__rust_alloc_grow_one (param ptr i32)))\n";
        }
        if (needRustAllocGrowAmortized_) {
            out << "  (import \"" << rustAllocMod << "\" \"" << formatSymbol("raw_vec_grow_amortized")
                << "\" (func $__rust_alloc_grow_amortized (param ptr i32 i32 i32)))\n";
        }
        if (needRustAllocFinishGrow_) {
            out << "  (import \"" << rustAllocMod << "\" \"" << formatSymbol("raw_vec_finish_grow")
                << "\" (func $__rust_alloc_finish_grow (param ptr i32 i32) (result ptr)))\n";
        }
        if (needStdPalFillRandom_) {
            out << "  (import \"std_pal\" \"" << formatSymbol("fill_random")
                << "\" (func $__std_pal_fill_random (param ptr i32) (result i32)))\n";
        }
        for (const auto& fn : mod_.functions) {
            bool isMonoImp = skippedMonoDefs_.count(fn.name) > 0;
            if (!fn.isDecl && !isMonoImp) continue;
            if (isIgnoredDecl(fn.name)) continue;
            if (!referencedDecls_.count(fn.name)) continue;

            std::string impMod = opts_.defaultImportModule;
            std::string impField;
            if (isMonoImp) {
                const auto& mi = monoImports_.at(fn.name);
                impMod = mi.first;
                impField = formatSymbol(mi.second);
            } else {
                if (!fn.importModule.empty()) {
                    impMod = fn.importModule;
                } else if (auto it = opts_.importMap.find(fn.name); it != opts_.importMap.end()) {
                    impMod = it->second;
                } else if (opts_.routeStdShards) {
                    std::string shard = stdShardModuleForSymbol(fn.name);
                    if (!shard.empty()) impMod = shard;
                }
                impField = formatSymbol(fn.importName.empty() ? fn.name : fn.importName);
            }

            out << "  (import \"" << impMod << "\" \"" << impField << "\" (func " << watFuncId(fn.name);
            WatSig sig = lowerFuncSig(fn);
            if (!sig.params.empty()) {
                out << " (param";
                for (const auto& p : sig.params) out << " " << p;
                out << ")";
            }
            if (!sig.results.empty()) {
                out << " (result";
                for (const auto& r : sig.results) out << " " << r;
                out << ")";
            }
            out << "))\n";
        }

        // 3d. Data segments
        for (const auto& d : dataSegments_) {
            out << "  (data " << watDataId(d.first) << " " << formatWatBytes(d.second) << ")\n";
        }

        // 3e. Static relocation init function
        if (!relocs_.empty()) {
            out << "  (func $__segmem_init\n";
            for (const auto& r : relocs_) {
                if (r.isFunc) {
                    out << "    (ptr.write_i32 (ptr.data " << watDataId(r.globalName)
                        << ") (i32.const " << r.byteOffset
                        << ") (funcref.to_i32 (ref.func "
                        << watFuncId(r.targetName) << ")))\n";
                } else {
                    std::string tgt = "(ptr.data " + watDataId(r.targetName) + ")";
                    if (r.addend != 0) {
                        tgt = "(ptr.add " + tgt + " (i32.const " + std::to_string(r.addend) + "))";
                    }
                    out << "    (ptr.write_ptr (ptr.data " << watDataId(r.globalName)
                        << ") (i32.const " << r.byteOffset << ") " << tgt << ")\n";
                }
            }
            out << "  )\n";
            out << "  (start $__segmem_init)\n";
        }

        // 3e2. On-demand 128-bit unsigned div/rem helper
        if (needUdivRem128_) {
            out << "  (func $__segmem_udivrem128 (param $n_lo i64) (param $n_hi i64) (param $d_lo i64) (param $d_hi i64) (result i64 i64 i64 i64)\n"
                << "    (local $q_lo i64) (local $q_hi i64) (local $r_lo i64) (local $r_hi i64) (local $i i32) (local $bit i64)\n"
                << "    (if (i32.and (i64.eqz (local.get $d_lo)) (i64.eqz (local.get $d_hi))) (then (unreachable)))\n"
                << "    (local.set $i (i32.const 128))\n"
                << "    (block $done\n"
                << "      (loop $loop\n"
                << "        (br_if $done (i32.eqz (local.get $i)))\n"
                << "        (local.set $i (i32.sub (local.get $i) (i32.const 1)))\n"
                << "        (local.set $bit (i64.shr_u (local.get $n_hi) (i64.const 63)))\n"
                << "        (local.set $n_hi (i64.or (i64.shl (local.get $n_hi) (i64.const 1)) (i64.shr_u (local.get $n_lo) (i64.const 63))))\n"
                << "        (local.set $n_lo (i64.shl (local.get $n_lo) (i64.const 1)))\n"
                << "        (local.set $r_hi (i64.or (i64.shl (local.get $r_hi) (i64.const 1)) (i64.shr_u (local.get $r_lo) (i64.const 63))))\n"
                << "        (local.set $r_lo (i64.or (i64.shl (local.get $r_lo) (i64.const 1)) (local.get $bit)))\n"
                << "        (local.set $q_hi (i64.or (i64.shl (local.get $q_hi) (i64.const 1)) (i64.shr_u (local.get $q_lo) (i64.const 63))))\n"
                << "        (local.set $q_lo (i64.shl (local.get $q_lo) (i64.const 1)))\n"
                << "        (if (i32.or (i64.gt_u (local.get $r_hi) (local.get $d_hi))\n"
                << "                    (i32.and (i64.eq (local.get $r_hi) (local.get $d_hi))\n"
                << "                             (i64.ge_u (local.get $r_lo) (local.get $d_lo))))\n"
                << "          (then\n"
                << "            (local.set $r_hi (i64.sub (i64.sub (local.get $r_hi) (local.get $d_hi))\n"
                << "                                      (i64.extend_i32_u (i64.lt_u (local.get $r_lo) (local.get $d_lo)))))\n"
                << "            (local.set $r_lo (i64.sub (local.get $r_lo) (local.get $d_lo)))\n"
                << "            (local.set $q_lo (i64.or (local.get $q_lo) (i64.const 1)))))\n"
                << "        (br $loop)))\n"
                << "    (local.get $q_lo) (local.get $q_hi) (local.get $r_lo) (local.get $r_hi)\n"
                << "  )\n";
        }

        // 3f. Defined functions
        for (const auto& fb : funcBodies) {
            out << fb;
        }

        // 3g. Exported function aliases
        for (const auto& al : mod_.aliases) {
            if (al.isInternal) continue;
            std::string target = resolveAlias(al.name);
            if (definedFuncSet_.count(target)) {
                out << "  (export \"" << registerExport(al.name) << "\" (func " << watFuncId(target) << "))\n";
            }
        }

        out << ")\n";
        return out.str();
    }

private:
    // -----------------------------------------------------------------------
    // Type flattening
    // -----------------------------------------------------------------------
    std::vector<std::string> flattenType(const LlvmType& ty) const {
        const LlvmType& t = mod_.resolveType(ty);
        switch (t.kind) {
            case LlvmType::Kind::Void:
            case LlvmType::Kind::Metadata:
            case LlvmType::Kind::Func:
                return {};
            case LlvmType::Kind::Int:
                if (t.intBits <= 32) return {"i32"};
                if (t.intBits <= 64) return {"i64"};
                return {"i64", "i64"}; // i128
            case LlvmType::Kind::Float:
                return {"f32"};
            case LlvmType::Kind::Double:
                return {"f64"};
            case LlvmType::Kind::Ptr:
                return {"ptr"};
            case LlvmType::Kind::Array:
            case LlvmType::Kind::Vector: {
                auto elemSlots = flattenType(*t.elem);
                std::vector<std::string> out;
                out.reserve(elemSlots.size() * t.arrayLen);
                for (uint64_t i = 0; i < t.arrayLen; ++i) {
                    out.insert(out.end(), elemSlots.begin(), elemSlots.end());
                }
                return out;
            }
            case LlvmType::Kind::Struct: {
                std::vector<std::string> out;
                for (const auto& f : t.fields) {
                    auto fs = flattenType(*f);
                    out.insert(out.end(), fs.begin(), fs.end());
                }
                return out;
            }
            case LlvmType::Kind::Named:
                return {};
        }
        return {};
    }

    WatSig lowerFuncSig(const LlvmFunction& fn) const {
        WatSig sig;
        for (const auto& p : fn.params) {
            auto ps = flattenType(*p.type);
            sig.params.insert(sig.params.end(), ps.begin(), ps.end());
        }
        sig.results = flattenType(*fn.retType);
        return sig;
    }

    uint32_t internCallRefType(const WatSig& sig) {
        for (uint32_t i = 0; i < callRefTypes_.size(); ++i) {
            if (callRefTypes_[i] == sig) return i;
        }
        uint32_t id = static_cast<uint32_t>(callRefTypes_.size());
        callRefTypes_.push_back(sig);
        return id;
    }

    void markFuncReferenced(const std::string& name) {
        if ((!definedFuncSet_.count(name) || skippedMonoDefs_.count(name)) && !isIgnoredDecl(name)) {
            referencedDecls_.insert(name);
        }
    }

    // -----------------------------------------------------------------------
    // Constant GEP offset calculation & Global Serialization
    // -----------------------------------------------------------------------
    int32_t computeConstGepOffset(const LlvmType& baseTy, const std::vector<LlvmConstPtr>& indices) const {
        int32_t total = 0;
        const LlvmType* curTy = &mod_.resolveType(baseTy);
        for (size_t i = 0; i < indices.size(); ++i) {
            int64_t idx = indices[i]->intVal;
            if (i == 0) {
                total += static_cast<int32_t>(idx * static_cast<int64_t>(mod_.typeSize(*curTy)));
            } else if (curTy->kind == LlvmType::Kind::Struct) {
                total += static_cast<int32_t>(mod_.structFieldOffset(*curTy, static_cast<uint32_t>(idx)));
                curTy = &mod_.resolveType(*curTy->fields[static_cast<size_t>(idx)]);
            } else if (curTy->kind == LlvmType::Kind::Array) {
                curTy = &mod_.resolveType(*curTy->elem);
                total += static_cast<int32_t>(idx * static_cast<int64_t>(mod_.typeSize(*curTy)));
            } else {
                total += static_cast<int32_t>(idx * static_cast<int64_t>(mod_.typeSize(*curTy)));
            }
        }
        return total;
    }

    bool resolveConstPtrTarget(const LlvmConst& c, std::string& targetName, bool& isFunc, int32_t& addend) const {
        if (c.kind == LlvmConst::Kind::GlobalRef) {
            targetName = resolveAlias(c.strVal);
            isFunc = (funcMap_.count(targetName) > 0 && globalSet_.count(targetName) == 0);
            addend = 0;
            return true;
        }
        if (c.kind == LlvmConst::Kind::ConstGep) {
            if (!resolveConstPtrTarget(*c.gepBase, targetName, isFunc, addend)) return false;
            addend += computeConstGepOffset(*c.gepBaseType, c.gepIndices);
            return true;
        }
        if (c.kind == LlvmConst::Kind::ConstBitCast) {
            return resolveConstPtrTarget(*c.inner, targetName, isFunc, addend);
        }
        return false;
    }

    void serializeConst(const std::string& globalName,
                        const LlvmType& ty,
                        const LlvmConst* c,
                        std::vector<uint8_t>& out) {
        const LlvmType& t = mod_.resolveType(ty);
        uint32_t sz = mod_.typeSize(t);
        if (!c || c->kind == LlvmConst::Kind::ZeroInit ||
            c->kind == LlvmConst::Kind::Null || c->kind == LlvmConst::Kind::Undef) {
            out.insert(out.end(), sz, 0);
            return;
        }

        if (c->kind == LlvmConst::Kind::StringBytes) {
            for (char ch : c->strVal) out.push_back(static_cast<uint8_t>(ch));
            while (out.size() < sz && c->strVal.size() < sz) {
                out.push_back(0);
                break;
            }
            if (c->strVal.size() < sz) {
                out.insert(out.end(), sz - c->strVal.size(), 0);
            }
            return;
        }

        if (c->kind == LlvmConst::Kind::Int) {
            uint64_t lo = static_cast<uint64_t>(c->intVal);
            uint64_t hi = static_cast<uint64_t>(c->intValHi);
            for (uint32_t i = 0; i < sz; ++i) {
                uint64_t word = (i < 8) ? lo : hi;
                out.push_back(static_cast<uint8_t>((word >> ((i % 8) * 8)) & 0xFF));
            }
            return;
        }

        if (c->kind == LlvmConst::Kind::Float) {
            if (t.kind == LlvmType::Kind::Float) {
                float f = static_cast<float>(c->floatVal);
                uint8_t buf[4];
                std::memcpy(buf, &f, 4);
                out.insert(out.end(), buf, buf + 4);
            } else {
                double d = c->floatVal;
                uint8_t buf[8];
                std::memcpy(buf, &d, 8);
                out.insert(out.end(), buf, buf + 8);
            }
            return;
        }

        if (t.kind == LlvmType::Kind::Ptr) {
            std::string target;
            bool isFunc = false;
            int32_t addend = 0;
            if (resolveConstPtrTarget(*c, target, isFunc, addend)) {
                relocs_.push_back(GlobalReloc{globalName, static_cast<uint32_t>(out.size()), isFunc, target, addend});
                out.insert(out.end(), 4, 0);
                return;
            }
            if (c->kind == LlvmConst::Kind::ConstIntToPtr) {
                uint32_t v = static_cast<uint32_t>(c->inner->intVal);
                for (int i = 0; i < 4; ++i) out.push_back(static_cast<uint8_t>((v >> (i * 8)) & 0xFF));
                return;
            }
            out.insert(out.end(), 4, 0);
            return;
        }

        if (c->kind == LlvmConst::Kind::Aggregate) {
            if (t.kind == LlvmType::Kind::Array || t.kind == LlvmType::Kind::Vector) {
                for (const auto& el : c->elems) {
                    serializeConst(globalName, *t.elem, el.get(), out);
                }
                return;
            }
            if (t.kind == LlvmType::Kind::Struct) {
                size_t startOff = out.size();
                for (size_t i = 0; i < t.fields.size() && i < c->elems.size(); ++i) {
                    uint32_t foff = mod_.structFieldOffset(t, static_cast<uint32_t>(i));
                    while (out.size() < startOff + foff) out.push_back(0);
                    serializeConst(globalName, *t.fields[i], c->elems[i].get(), out);
                }
                while (out.size() < startOff + sz) out.push_back(0);
                return;
            }
        }

        out.insert(out.end(), sz, 0);
    }

    void serializeGlobal(const LlvmGlobal& g) {
        std::vector<uint8_t> bytes;
        serializeConst(g.name, *g.type, g.init.get(), bytes);
        if (bytes.empty()) bytes.push_back(0); // ensure non-empty data segment
        dataSegments_.emplace_back(g.name, std::move(bytes));
    }

    // -----------------------------------------------------------------------
    // Function Compilation
    // -----------------------------------------------------------------------
    struct FuncCtx {
        const LlvmFunction& fn;
        explicit FuncCtx(const LlvmFunction& f) : fn(f) {}
        // Map LLVM local name -> vector of WAT local names (1 for scalar, 2 for ptr, N for agg)
        std::unordered_map<std::string, std::vector<std::string>> valLocals;
        // Inlined/aliased SSA values -> vector of WAT expressions
        std::unordered_map<std::string, std::vector<std::string>> inlineExprs;
        // PHI WAT local names (mutated on incoming edges, so not safe for cross-block aliasing)
        std::unordered_set<std::string> phiWatLocals;
        // Use-count analysis for safe single-use inlining & DCE
        std::unordered_map<std::string, uint32_t> useCount;
        std::unordered_map<std::string, uint32_t> phiUseCount;
        std::unordered_map<std::string, int32_t> singleUseBlock;
        // All declared WAT locals (excluding params): (name, watType)
        std::vector<std::pair<std::string, std::string>> localDecls;
        std::unordered_set<std::string> declaredNames;

        // Static alloca frame packing
        uint32_t frameSize = 0;
        std::unordered_map<std::string, uint32_t> allocaOffsets;

        // Basic block label -> index
        std::unordered_map<std::string, uint32_t> blockIndex;

        // Structured CFG (Stackifier) state; when active, Br/Switch emit structured branches
        bool structuredCfg = false;
        std::vector<int32_t> rpoPos;      // blockIndex -> RPO position (-1 if unreachable)
        uint32_t curRpoPos = 0;           // RPO position of block currently being emitted
        std::unordered_set<uint32_t> brTableSwitchBlocks; // block indices using br_table

        // Temp local counter
        uint32_t tmpCounter = 0;

        bool canAliasCrossBlock(const std::string& expr) const {
            if (!isCheapAtomExpr(expr)) return false;
            if (expr.starts_with("(local.get ")) {
                std::string lname = expr.substr(11, expr.size() - 12);
                if (phiWatLocals.count(lname)) return false;
            }
            return true;
        }

        bool canInlineSingleUse(const std::string& res, uint32_t curBlock) const {
            auto uit = useCount.find(res);
            if (uit == useCount.end() || uit->second != 1) return false;
            auto pit = phiUseCount.find(res);
            if (pit != phiUseCount.end() && pit->second > 0) return false;
            auto bit = singleUseBlock.find(res);
            return bit != singleUseBlock.end() && bit->second == static_cast<int32_t>(curBlock);
        }

        uint32_t getUseCount(const std::string& res) const {
            auto it = useCount.find(res);
            return it == useCount.end() ? 0 : it->second;
        }

        void emitPureScalar(const std::string& res,
                            const std::string& expr,
                            uint32_t curBlock,
                            std::ostringstream& body,
                            const std::string& ind) {
            if (getUseCount(res) == 0) return;
            if (canAliasCrossBlock(expr) || canInlineSingleUse(res, curBlock)) {
                inlineExprs[res] = {expr};
                return;
            }
            body << ind << "(local.set " << valLocals.at(res)[0] << " " << expr << ")\n";
        }

        std::string allocTemp(const std::string& watType) {
            std::string name = "$__t" + std::to_string(tmpCounter++);
            localDecls.emplace_back(name, watType);
            declaredNames.insert(name);
            return name;
        }

        std::vector<std::string> ensureValueLocals(const std::string& llvmName,
                                                   const std::vector<std::string>& slots,
                                                   bool isParam = false) {
            auto it = valLocals.find(llvmName);
            if (it != valLocals.end()) return it->second;
            std::vector<std::string> names;
            std::string base = "$v_" + sanitizeId(llvmName);
            if (slots.size() == 1) {
                std::string nm = base;
                if (declaredNames.count(nm)) nm += "_" + std::to_string(tmpCounter++);
                declaredNames.insert(nm);
                if (!isParam) localDecls.emplace_back(nm, slots[0]);
                names.push_back(nm);
            } else {
                for (size_t i = 0; i < slots.size(); ++i) {
                    std::string nm = base + "_" + std::to_string(i);
                    if (declaredNames.count(nm)) nm += "_" + std::to_string(tmpCounter++);
                    declaredNames.insert(nm);
                    if (!isParam) localDecls.emplace_back(nm, slots[i]);
                    names.push_back(nm);
                }
            }
            valLocals[llvmName] = names;
            return names;
        }
    };

    // Emit WAT expression(s) for each flattened slot of an LlvmValue
    std::vector<std::string> evalValue(FuncCtx& ctx, const LlvmValue& val) {
        if (val.isLocal) {
            auto iit = ctx.inlineExprs.find(val.localName);
            if (iit != ctx.inlineExprs.end()) {
                return iit->second;
            }
            auto it = ctx.valLocals.find(val.localName);
            if (it == ctx.valLocals.end()) {
                throw CompileError("llvm2wat: undefined local '%" + val.localName +
                                   "' in @" + ctx.fn.name);
            }
            std::vector<std::string> exprs;
            for (const auto& nm : it->second) {
                exprs.push_back("(local.get " + nm + ")");
            }
            return exprs;
        }
        return evalConst(*val.type, val.constant.get());
    }

    std::vector<std::string> evalConst(const LlvmType& ty, const LlvmConst* c) {
        const LlvmType& t = mod_.resolveType(ty);
        if (!c || c->kind == LlvmConst::Kind::ZeroInit ||
            c->kind == LlvmConst::Kind::Null || c->kind == LlvmConst::Kind::Undef) {
            std::vector<std::string> out;
            for (const auto& s : flattenType(t)) {
                if (s == "i32") out.push_back("(i32.const 0)");
                else if (s == "i64") out.push_back("(i64.const 0)");
                else if (s == "f32") out.push_back("(f32.const 0.0)");
                else if (s == "f64") out.push_back("(f64.const 0.0)");
                else if (s == "ptr") out.push_back("(ptr.null)");
                else out.push_back("(i32.const 0)");
            }
            return out;
        }

        if (c->kind == LlvmConst::Kind::Int) {
            if (t.kind == LlvmType::Kind::Int && t.intBits <= 32) {
                int32_t v = static_cast<int32_t>(c->intVal);
                return {"(i32.const " + std::to_string(v) + ")"};
            }
            if (t.kind == LlvmType::Kind::Int && t.intBits > 64) {
                return {"(i64.const " + std::to_string(c->intVal) + ")",
                        "(i64.const " + std::to_string(c->intValHi) + ")"};
            }
            return {"(i64.const " + std::to_string(c->intVal) + ")"};
        }

        if (c->kind == LlvmConst::Kind::Float) {
            if (t.kind == LlvmType::Kind::Float) {
                return {"(f32.const " + formatDouble(c->floatVal) + ")"};
            }
            return {"(f64.const " + formatDouble(c->floatVal) + ")"};
        }

        if (t.kind == LlvmType::Kind::Ptr) {
            std::string target;
            bool isFunc = false;
            int32_t addend = 0;
            if (resolveConstPtrTarget(*c, target, isFunc, addend)) {
                if (isFunc) {
                    markFuncReferenced(target);
                    return {"(ptr.from_i32 (funcref.to_i32 (ref.func " + watFuncId(target) + ")))"};
                } else {
                    referencedGlobals_.insert(target);
                    std::string base = "(ptr.data " + rawDataPlaceholder(target) + ")";
                    if (addend == 0) return {base};
                    return {"(ptr.add " + base + " (i32.const " + std::to_string(addend) + "))"};
                }
            }
            if (c->kind == LlvmConst::Kind::ConstIntToPtr) {
                return {"(ptr.from_i32 (i32.const " + std::to_string(static_cast<int32_t>(c->inner->intVal)) + "))"};
            }
            return {"(ptr.null)"};
        }

        if (c->kind == LlvmConst::Kind::ConstPtrToInt) {
            auto p = evalConst(*LlvmType::makePtr(), c->inner.get());
            std::string packed = "(ptr.to_i32 " + p[0] + ")";
            if (t.kind == LlvmType::Kind::Int && t.intBits > 32) {
                return {"(i64.extend_i32_u " + packed + ")"};
            }
            return {packed};
        }

        if (c->kind == LlvmConst::Kind::Aggregate) {
            std::vector<std::string> out;
            if (t.kind == LlvmType::Kind::Array || t.kind == LlvmType::Kind::Vector) {
                for (const auto& el : c->elems) {
                    auto es = evalConst(*t.elem, el.get());
                    out.insert(out.end(), es.begin(), es.end());
                }
            } else if (t.kind == LlvmType::Kind::Struct) {
                for (size_t i = 0; i < t.fields.size() && i < c->elems.size(); ++i) {
                    auto es = evalConst(*t.fields[i], c->elems[i].get());
                    out.insert(out.end(), es.begin(), es.end());
                }
            }
            return out;
        }

        return evalConst(ty, nullptr);
    }

    // Sub-32-bit sign/zero extension helpers
    std::string maskUnsigned(const LlvmType& ty, const std::string& expr) const {
        const LlvmType& t = mod_.resolveType(ty);
        if (t.kind != LlvmType::Kind::Int || t.intBits >= 32) return expr;
        uint32_t mask = (1u << t.intBits) - 1u;
        int32_t cv = 0;
        if (parseI32Const(expr, cv)) {
            return "(i32.const " + std::to_string(static_cast<int32_t>(static_cast<uint32_t>(cv) & mask)) + ")";
        }
        return "(i32.and " + expr + " (i32.const " + std::to_string(mask) + "))";
    }

    std::string extendSigned(const LlvmType& ty, const std::string& expr) const {
        const LlvmType& t = mod_.resolveType(ty);
        if (t.kind != LlvmType::Kind::Int || t.intBits >= 32) return expr;
        int32_t cv = 0;
        if (parseI32Const(expr, cv)) {
            uint32_t sh = 32 - t.intBits;
            int32_t se = static_cast<int32_t>(static_cast<uint32_t>(cv) << sh) >> sh;
            return "(i32.const " + std::to_string(se) + ")";
        }
        if (t.intBits == 8) return "(i32.extend8_s " + expr + ")";
        if (t.intBits == 16) return "(i32.extend16_s " + expr + ")";
        if (t.intBits == 1) return "(i32.sub (i32.const 0) (i32.and " + expr + " (i32.const 1)))";
        uint32_t sh = 32 - t.intBits;
        return "(i32.shr_s (i32.shl " + expr + " (i32.const " + std::to_string(sh) +
               ")) (i32.const " + std::to_string(sh) + "))";
    }

    // Emit typed load of `ty` from `(hExpr, offExpr + byteDelta)` into `dstLocals` starting at `slotIdx`
    void emitLoad(const LlvmType& ty,
                  const std::string& hExpr,
                  const std::string& offExpr,
                  uint32_t byteDelta,
                  const std::vector<std::string>& dstLocals,
                  size_t& slotIdx,
                  std::ostringstream& body,
                  const std::string& ind) const {
        const LlvmType& t = mod_.resolveType(ty);
        auto addr = [&](uint32_t d) -> std::string {
            return foldAddI32Delta(offExpr, static_cast<int32_t>(d));
        };

        switch (t.kind) {
            case LlvmType::Kind::Int: {
                if (t.intBits > 64) {
                    body << ind << "(local.set " << dstLocals[slotIdx++] << " (ptr.read_i64 "
                         << hExpr << " " << addr(byteDelta) << "))\n";
                    body << ind << "(local.set " << dstLocals[slotIdx++] << " (ptr.read_i64 "
                         << hExpr << " " << addr(byteDelta + 8) << "))\n";
                    return;
                }
                std::string op;
                if (t.intBits <= 8) op = "ptr.read_u8";
                else if (t.intBits <= 16) op = "ptr.read_u16";
                else if (t.intBits <= 32) op = "ptr.read_i32";
                else op = "ptr.read_i64";
                std::string rd = "(" + op + " " + hExpr + " " + addr(byteDelta) + ")";
                if (t.intBits == 1) rd = "(i32.and " + rd + " (i32.const 1))";
                body << ind << "(local.set " << dstLocals[slotIdx++] << " " << rd << ")\n";
                return;
            }
            case LlvmType::Kind::Float:
                body << ind << "(local.set " << dstLocals[slotIdx++] << " (ptr.read_f32 "
                     << hExpr << " " << addr(byteDelta) << "))\n";
                return;
            case LlvmType::Kind::Double:
                body << ind << "(local.set " << dstLocals[slotIdx++] << " (ptr.read_f64 "
                     << hExpr << " " << addr(byteDelta) << "))\n";
                return;
            case LlvmType::Kind::Ptr:
                body << ind << "(local.set " << dstLocals[slotIdx++] << " (ptr.read_ptr "
                     << hExpr << " " << addr(byteDelta) << "))\n";
                return;
            case LlvmType::Kind::Array:
            case LlvmType::Kind::Vector: {
                uint32_t esz = mod_.typeSize(*t.elem);
                for (uint64_t i = 0; i < t.arrayLen; ++i) {
                    emitLoad(*t.elem, hExpr, offExpr, byteDelta + static_cast<uint32_t>(i) * esz,
                             dstLocals, slotIdx, body, ind);
                }
                return;
            }
            case LlvmType::Kind::Struct: {
                for (uint32_t i = 0; i < t.fields.size(); ++i) {
                    uint32_t foff = mod_.structFieldOffset(t, i);
                    emitLoad(*t.fields[i], hExpr, offExpr, byteDelta + foff,
                             dstLocals, slotIdx, body, ind);
                }
                return;
            }
            default:
                return;
        }
    }

    // Emit typed store of `valExprs` (starting at `slotIdx`) to `(hExpr, offExpr + byteDelta)`
    void emitStore(const LlvmType& ty,
                   const std::vector<std::string>& valExprs,
                   size_t& slotIdx,
                   const std::string& hExpr,
                   const std::string& offExpr,
                   uint32_t byteDelta,
                   std::ostringstream& body,
                   const std::string& ind) const {
        const LlvmType& t = mod_.resolveType(ty);
        auto addr = [&](uint32_t d) -> std::string {
            return foldAddI32Delta(offExpr, static_cast<int32_t>(d));
        };

        switch (t.kind) {
            case LlvmType::Kind::Int: {
                if (t.intBits > 64) {
                    body << ind << "(ptr.write_i64 " << hExpr << " " << addr(byteDelta) << " "
                         << valExprs[slotIdx++] << ")\n";
                    body << ind << "(ptr.write_i64 " << hExpr << " " << addr(byteDelta + 8) << " "
                         << valExprs[slotIdx++] << ")\n";
                    return;
                }
                std::string op;
                if (t.intBits <= 8) op = "ptr.write_u8";
                else if (t.intBits <= 16) op = "ptr.write_u16";
                else if (t.intBits <= 32) op = "ptr.write_i32";
                else op = "ptr.write_i64";
                body << ind << "(" << op << " " << hExpr << " " << addr(byteDelta) << " "
                     << valExprs[slotIdx++] << ")\n";
                return;
            }
            case LlvmType::Kind::Float:
                body << ind << "(ptr.write_f32 " << hExpr << " " << addr(byteDelta) << " "
                     << valExprs[slotIdx++] << ")\n";
                return;
            case LlvmType::Kind::Double:
                body << ind << "(ptr.write_f64 " << hExpr << " " << addr(byteDelta) << " "
                     << valExprs[slotIdx++] << ")\n";
                return;
            case LlvmType::Kind::Ptr:
                body << ind << "(ptr.write_ptr " << hExpr << " " << addr(byteDelta) << " "
                     << valExprs[slotIdx++] << ")\n";
                return;
            case LlvmType::Kind::Array:
            case LlvmType::Kind::Vector: {
                uint32_t esz = mod_.typeSize(*t.elem);
                for (uint64_t i = 0; i < t.arrayLen; ++i) {
                    emitStore(*t.elem, valExprs, slotIdx, hExpr, offExpr,
                              byteDelta + static_cast<uint32_t>(i) * esz, body, ind);
                }
                return;
            }
            case LlvmType::Kind::Struct: {
                for (uint32_t i = 0; i < t.fields.size(); ++i) {
                    uint32_t foff = mod_.structFieldOffset(t, i);
                    emitStore(*t.fields[i], valExprs, slotIdx, hExpr, offExpr,
                              byteDelta + foff, body, ind);
                }
                return;
            }
            default:
                return;
        }
    }

    // Compute flat slot start & count for extractvalue/insertvalue
    std::pair<size_t, size_t> aggregateSlotRange(const LlvmType& aggTy,
                                                 const std::vector<uint32_t>& indices) const {
        size_t offset = 0;
        const LlvmType* cur = &mod_.resolveType(aggTy);
        for (uint32_t idx : indices) {
            if (cur->kind == LlvmType::Kind::Struct) {
                for (uint32_t i = 0; i < idx; ++i) {
                    offset += flattenType(*cur->fields[i]).size();
                }
                cur = &mod_.resolveType(*cur->fields[idx]);
            } else if (cur->kind == LlvmType::Kind::Array) {
                offset += static_cast<size_t>(idx) * flattenType(*cur->elem).size();
                cur = &mod_.resolveType(*cur->elem);
            }
        }
        return {offset, flattenType(*cur).size()};
    }

    bool hasPhiCopies(const FuncCtx& ctx,
                      const std::string& predLabel,
                      const std::string& succLabel) const {
        auto it = ctx.blockIndex.find(succLabel);
        if (it == ctx.blockIndex.end()) return false;
        const LlvmBasicBlock& succ = ctx.fn.blocks[it->second];
        for (const auto& inst : succ.insts) {
            if (inst.op != LlvmOp::Phi) break;
            for (const auto& [val, lbl] : inst.phiIncoming) {
                if (lbl == predLabel) return true;
            }
        }
        return false;
    }

    std::string structuredTargetLabel(const FuncCtx& ctx, const std::string& targetLabel) const {
        int32_t tPos = ctx.rpoPos[ctx.blockIndex.at(targetLabel)];
        if (tPos <= static_cast<int32_t>(ctx.curRpoPos)) {
            return "$__loop_" + std::to_string(tPos);
        }
        return "$__blk_" + std::to_string(tPos);
    }

    void emitStructuredJump(FuncCtx& ctx,
                            const std::string& predLabel,
                            const std::string& targetLabel,
                            bool allowFallthrough,
                            std::ostringstream& body,
                            const std::string& ind) {
        emitPhiCopies(ctx, predLabel, targetLabel, body, ind);
        int32_t tPos = ctx.rpoPos[ctx.blockIndex.at(targetLabel)];
        if (allowFallthrough && tPos == static_cast<int32_t>(ctx.curRpoPos) + 1) {
            return; // natural fallthrough
        }
        body << ind << "(br " << structuredTargetLabel(ctx, targetLabel) << ")\n";
    }

    bool canUseBrTable(const FuncCtx& ctx,
                       const LlvmBasicBlock& bb,
                       const LlvmInst& inst) const {
        const LlvmType& swTy = mod_.resolveType(*inst.operands[0].type);
        if (swTy.intBits > 32) return false;
        if (inst.switchCases.size() < 2) return false;
        if (hasPhiCopies(ctx, bb.label, inst.trueLabel)) return false;
        std::unordered_set<int64_t> seen;
        for (const auto& [caseVal, target] : inst.switchCases) {
            if (caseVal < 0 || caseVal > 63) return false;
            if (!seen.insert(caseVal).second) return false;
            if (hasPhiCopies(ctx, bb.label, target)) return false;
        }
        return true;
    }

    // Emit parallel PHI copies along edge `predLabel -> succBlock`
    void emitPhiCopies(FuncCtx& ctx,
                       const std::string& predLabel,
                       const std::string& succLabel,
                       std::ostringstream& body,
                       const std::string& ind) {
        auto it = ctx.blockIndex.find(succLabel);
        if (it == ctx.blockIndex.end()) return;
        const LlvmBasicBlock& succ = ctx.fn.blocks[it->second];

        struct CopyItem {
            std::string dst;
            std::string srcExpr;
            std::string watType;
        };
        std::vector<CopyItem> copies;
        for (const auto& inst : succ.insts) {
            if (inst.op != LlvmOp::Phi) break;
            for (const auto& [val, lbl] : inst.phiIncoming) {
                if (lbl == predLabel) {
                    auto dsts = ctx.valLocals.at(inst.result);
                    auto srcs = evalValue(ctx, val);
                    auto slotTypes = flattenType(*inst.resultType);
                    for (size_t i = 0; i < dsts.size(); ++i) {
                        if (srcs[i] == "(local.get " + dsts[i] + ")") continue;
                        copies.push_back({dsts[i], srcs[i], slotTypes[i]});
                    }
                    break;
                }
            }
        }

        if (copies.size() <= 1) {
            for (const auto& c : copies) {
                body << ind << "(local.set " << c.dst << " " << c.srcExpr << ")\n";
            }
            return;
        }

        // Topological parallel-copy emission: only allocate a temp to break actual cycles
        std::vector<bool> emitted(copies.size(), false);
        size_t remaining = copies.size();
        auto isUsedInRemaining = [&](const std::string& dstName) {
            std::string needle = "(local.get " + dstName + ")";
            for (size_t j = 0; j < copies.size(); ++j) {
                if (!emitted[j] && copies[j].srcExpr.find(needle) != std::string::npos) {
                    return true;
                }
            }
            return false;
        };

        while (remaining > 0) {
            bool progress = false;
            for (size_t i = 0; i < copies.size(); ++i) {
                if (emitted[i]) continue;
                if (!isUsedInRemaining(copies[i].dst)) {
                    body << ind << "(local.set " << copies[i].dst << " " << copies[i].srcExpr << ")\n";
                    emitted[i] = true;
                    --remaining;
                    progress = true;
                }
            }
            if (!progress) {
                // Break a cycle by saving one un-emitted destination to a temp
                size_t k = 0;
                while (emitted[k]) ++k;
                std::string tmp = ctx.allocTemp(copies[k].watType);
                body << ind << "(local.set " << tmp << " (local.get " << copies[k].dst << "))\n";
                std::string oldNeedle = "(local.get " + copies[k].dst + ")";
                std::string newNeedle = "(local.get " + tmp + ")";
                for (size_t j = 0; j < copies.size(); ++j) {
                    if (!emitted[j]) {
                        replaceAll(copies[j].srcExpr, oldNeedle, newNeedle);
                    }
                }
            }
        }
    }

    // -----------------------------------------------------------------------
    // Call / Intrinsic Lowering
    // -----------------------------------------------------------------------
    void emitCall(FuncCtx& ctx,
                  const LlvmInst& inst,
                  std::ostringstream& body,
                  const std::string& ind) {
        // 0. Empty inline asm barriers (e.g. compiler fence / black_box)
        if (!inst.callee.isLocal && inst.callee.constant &&
            inst.callee.constant->kind == LlvmConst::Kind::InlineAsm) {
            if (inst.callee.constant->strVal.empty()) {
                return;
            }
            throw CompileError("unsupported non-empty inline asm: '" + inst.callee.constant->strVal + "'");
        }

        bool isDirect = (!inst.callee.isLocal && inst.callee.constant &&
                         inst.callee.constant->kind == LlvmConst::Kind::GlobalRef);
        std::string directName = isDirect ? resolveAlias(inst.callee.constant->strVal) : "";

        // 1. No-op intrinsics
        if (isDirect && (directName.starts_with("llvm.assume") ||
                         directName.starts_with("llvm.lifetime.") ||
                         directName.starts_with("llvm.experimental.noalias") ||
                         directName.starts_with("llvm.dbg.") ||
                         directName.find("___rust_no_alloc_shim") != std::string::npos)) {
            return;
        }

        // 2. Traps & panic helpers
        if (isDirect && (directName == "llvm.trap" || directName == "llvm.ubsantrap" ||
                         isPanicHelper(directName))) {
            body << ind << "(unreachable)\n";
            return;
        }

        auto toI32Arg = [&](const LlvmValue& arg) -> std::string {
            std::string e = evalValue(ctx, arg)[0];
            if (arg.type && arg.type->kind == LlvmType::Kind::Int && arg.type->intBits > 32) {
                return foldWrapI64(e);
            }
            return e;
        };

        // 2b. Shared Rust runtime (`rust_alloc`) RawVec slow-path rewrites
        if (isDirect && opts_.sharedRustRuntime && isRawVecSymbol(directName)) {
            if (isRawVecGrowOne(directName)) {
                auto itSz = rawVecGrowOneElemSize_.find(directName);
                if (itSz != rawVecGrowOneElemSize_.end() && inst.callArgs.size() == 1) {
                    needRustAllocGrowOne_ = true;
                    auto self = evalValue(ctx, inst.callArgs[0])[0];
                    body << ind << "(call $__rust_alloc_grow_one " << self
                         << " (i32.const " << itSz->second << "))\n";
                    return;
                }
                // External/generic RawVecInner::grow_one(self, align, elem_size) or (self, elem_size)
                if (inst.callArgs.size() == 3 || inst.callArgs.size() == 2) {
                    needRustAllocGrowOne_ = true;
                    auto self = evalValue(ctx, inst.callArgs[0])[0];
                    auto elemSize = toI32Arg(inst.callArgs.back());
                    body << ind << "(call $__rust_alloc_grow_one " << self << " " << elemSize << ")\n";
                    if (!inst.result.empty()) {
                        auto dst = ctx.valLocals.at(inst.result);
                        auto dstTys = flattenType(*inst.resultType);
                        if (dst.size() >= 1) {
                            body << ind << "(local.set " << dst[0] << " (" << dstTys[0] << ".const -1))\n";
                        }
                        if (dst.size() >= 2) {
                            body << ind << "(local.set " << dst[1] << " (" << dstTys[1] << ".const 0))\n";
                        }
                    }
                    return;
                }
            }
            if (isRawVecGrowAmortized(directName)) {
                std::string selfExpr, lenExpr, addExpr, szExpr;
                bool matched = false;
                if (inst.callArgs.size() == 5) {
                    // (self, len, additional, align, elem_size)
                    selfExpr = evalValue(ctx, inst.callArgs[0])[0];
                    lenExpr  = toI32Arg(inst.callArgs[1]);
                    addExpr  = toI32Arg(inst.callArgs[2]);
                    szExpr   = toI32Arg(inst.callArgs[4]);
                    matched  = true;
                } else if (inst.callArgs.size() == 4) {
                    // (self, len, align, elem_size) with additional == 1 specialized
                    selfExpr = evalValue(ctx, inst.callArgs[0])[0];
                    lenExpr  = toI32Arg(inst.callArgs[1]);
                    addExpr  = "(i32.const 1)";
                    szExpr   = toI32Arg(inst.callArgs[3]);
                    matched  = true;
                } else if (inst.callArgs.size() == 3 || inst.callArgs.size() == 2) {
                    if (auto itSz = rawVecAmortizedElemSize_.find(directName);
                        itSz != rawVecAmortizedElemSize_.end()) {
                        selfExpr = evalValue(ctx, inst.callArgs[0])[0];
                        lenExpr  = toI32Arg(inst.callArgs[1]);
                        addExpr  = (inst.callArgs.size() == 3)
                                       ? toI32Arg(inst.callArgs[2])
                                       : "(i32.const 1)";
                        szExpr   = "(i32.const " + std::to_string(itSz->second) + ")";
                        matched  = true;
                    } else if (inst.callArgs.size() == 3) {
                        // Dead-arg-eliminated 3-param (self, len, elem_size) with additional == 1
                        selfExpr = evalValue(ctx, inst.callArgs[0])[0];
                        lenExpr  = toI32Arg(inst.callArgs[1]);
                        addExpr  = "(i32.const 1)";
                        szExpr   = toI32Arg(inst.callArgs[2]);
                        matched  = true;
                    }
                }
                if (matched) {
                    needRustAllocGrowAmortized_ = true;
                    body << ind << "(call $__rust_alloc_grow_amortized " << selfExpr << " "
                         << lenExpr << " " << addExpr << " " << szExpr << ")\n";
                    if (!inst.result.empty()) {
                        auto dst = ctx.valLocals.at(inst.result);
                        auto dstTys = flattenType(*inst.resultType);
                        if (dst.size() >= 1) {
                            body << ind << "(local.set " << dst[0] << " (" << dstTys[0] << ".const -1))\n";
                        }
                        if (dst.size() >= 2) {
                            body << ind << "(local.set " << dst[1] << " (" << dstTys[1] << ".const 0))\n";
                        }
                    }
                    return;
                }
            }
            if (isRawVecFinishGrow(directName)) {
                std::string sretExpr, selfExpr, capExpr, szExpr;
                bool matched = false;
                if (inst.callArgs.size() == 5) {
                    // (sret, self, cap, align, elem_size)
                    sretExpr = evalValue(ctx, inst.callArgs[0])[0];
                    selfExpr = evalValue(ctx, inst.callArgs[1])[0];
                    capExpr  = toI32Arg(inst.callArgs[2]);
                    szExpr   = toI32Arg(inst.callArgs[4]);
                    matched  = true;
                } else if (inst.callArgs.size() == 4) {
                    // Dead-arg-eliminated (sret, self, cap, elem_size)
                    sretExpr = evalValue(ctx, inst.callArgs[0])[0];
                    selfExpr = evalValue(ctx, inst.callArgs[1])[0];
                    capExpr  = toI32Arg(inst.callArgs[2]);
                    szExpr   = toI32Arg(inst.callArgs[3]);
                    matched  = true;
                } else if (inst.callArgs.size() == 3) {
                    if (auto itSz = rawVecFinishGrowElemSize_.find(directName);
                        itSz != rawVecFinishGrowElemSize_.end()) {
                        sretExpr = evalValue(ctx, inst.callArgs[0])[0];
                        selfExpr = evalValue(ctx, inst.callArgs[1])[0];
                        capExpr  = toI32Arg(inst.callArgs[2]);
                        szExpr   = "(i32.const " + std::to_string(itSz->second) + ")";
                        matched  = true;
                    }
                }
                if (matched) {
                    needRustAllocFinishGrow_ = true;
                    std::string tmpPtr = ctx.allocTemp("ptr");
                    body << ind << "(local.set " << tmpPtr << " (call $__rust_alloc_finish_grow "
                         << selfExpr << " " << capExpr << " " << szExpr << "))\n";
                    body << ind << "(ptr.write_i32 " << sretExpr << " (i32.const 0) (i32.const 0))\n";
                    body << ind << "(ptr.write_ptr " << sretExpr << " (i32.const 4) (local.get " << tmpPtr << "))\n";
                    body << ind << "(ptr.write_i32 " << sretExpr << " (i32.const 8) (i32.mul "
                         << capExpr << " " << szExpr << "))\n";
                    return;
                }
            }
        }

        // 2c. Phase 8: Rust std PAL shims (`hashmap_random_keys`, `hashbrown::Fallibility`)
        if (isDirect && directName.find("19hashmap_random_keys") != std::string::npos &&
            inst.callArgs.size() == 1) {
            needStdPalFillRandom_ = true;
            auto sret = evalValue(ctx, inst.callArgs[0])[0];
            body << ind << "(drop (call $__std_pal_fill_random " << sret << " (i32.const 16)))\n";
            return;
        }
        if (isDirect && directName.find("9hashbrown") != std::string::npos &&
            directName.find("11Fallibility") != std::string::npos &&
            (directName.find("9alloc_err") != std::string::npos ||
             directName.find("17capacity_overflow") != std::string::npos)) {
            // Infallible (arg0 == 0) traps; Fallible (arg0 != 0) returns error tuple
            auto fallible = evalValue(ctx, inst.callArgs[0])[0];
            body << ind << "(if (i32.eqz " << fallible << ") (then (unreachable)))\n";
            if (!inst.result.empty()) {
                auto dst = ctx.valLocals.at(inst.result);
                auto dstTys = flattenType(*inst.resultType);
                for (size_t i = 0; i < dst.size(); ++i) {
                    body << ind << "(local.set " << dst[i] << " (" << dstTys[i] << ".const 0))\n";
                }
            }
            return;
        }

        // 3. Builtin allocators & memory ops
        if (isDirect && (directName.find("___rust_alloc_zeroed") != std::string::npos ||
                         directName.find("___rust_alloc") != std::string::npos ||
                         directName == "segmem_alloc" || directName == "malloc" ||
                         directName == "_Znwm" || directName == "_Znam" ||
                         directName == "_Znwj" || directName == "_Znaj")) {
            auto sz = toI32Arg(inst.callArgs[0]);
            auto dst = ctx.valLocals.at(inst.result);
            body << ind << "(local.set " << dst[0] << " (ptr.alloc " << sz << "))\n";
            return;
        }
        if (isDirect && directName == "posix_memalign") {
            auto memptr = evalValue(ctx, inst.callArgs[0]);
            auto sz = toI32Arg(inst.callArgs[2]);
            body << ind << "(ptr.write_ptr " << memptr[0] << " (i32.const 0) (ptr.alloc "
                 << sz << "))\n";
            if (!inst.result.empty()) {
                auto dst = ctx.valLocals.at(inst.result);
                body << ind << "(local.set " << dst[0] << " (i32.const 0))\n";
            }
            return;
        }
        if (isDirect && directName == "calloc") {
            auto cnt = toI32Arg(inst.callArgs[0]);
            auto sz  = toI32Arg(inst.callArgs[1]);
            auto dst = ctx.valLocals.at(inst.result);
            body << ind << "(local.set " << dst[0] << " (ptr.alloc (i32.mul "
                 << cnt << " " << sz << ")))\n";
            return;
        }
        if (isDirect && (directName.find("___rust_realloc") != std::string::npos ||
                         directName == "realloc")) {
            auto p = evalValue(ctx, inst.callArgs[0]);
            // __rust_realloc(ptr, old_size, align, new_size) vs realloc(ptr, new_size)
            bool isRustRealloc = directName.find("___rust_realloc") != std::string::npos;
            size_t newSzIdx = (inst.callArgs.size() >= 4) ? 3 : 1;
            auto newSz = toI32Arg(inst.callArgs[newSzIdx]);
            auto dst = ctx.valLocals.at(inst.result);
            bool arg0NonNull = isRustRealloc ||
                (!inst.callArgNonNull.empty() && inst.callArgNonNull[0]);
            if (arg0NonNull) {
                body << ind << "(local.set " << dst[0] << " (ptr.realloc " << p[0]
                     << " " << newSz << "))\n";
            } else {
                body << ind << "(if (ptr.is_null " << p[0] << ")\n";
                body << ind << "  (then (local.set " << dst[0] << " (ptr.alloc " << newSz << ")))\n";
                body << ind << "  (else (local.set " << dst[0] << " (ptr.realloc " << p[0]
                     << " " << newSz << "))))\n";
            }
            return;
        }
        if (isDirect && (directName.find("___rust_dealloc") != std::string::npos ||
                         directName == "segmem_free" || directName == "free" ||
                         directName == "_ZdlPv" || directName == "_ZdlPvm" ||
                         directName == "_ZdaPv" || directName == "_ZdaPvm")) {
            auto p = evalValue(ctx, inst.callArgs[0]);
            bool arg0NonNull = directName == "segmem_free" ||
                directName.find("___rust_dealloc") != std::string::npos ||
                (!inst.callArgNonNull.empty() && inst.callArgNonNull[0]);
            if (arg0NonNull) {
                body << ind << "(ptr.free " << p[0] << ")\n";
            } else {
                body << ind << "(if (i32.eqz (ptr.is_null " << p[0] << ")) (then (ptr.free " << p[0] << ")))\n";
            }
            return;
        }
        if (isDirect && directName == "memcmp") {
            auto a = evalValue(ctx, inst.callArgs[0]);
            auto b = evalValue(ctx, inst.callArgs[1]);
            auto n = toI32Arg(inst.callArgs[2]);
            auto dst = ctx.valLocals.at(inst.result);
            body << ind << "(local.set " << dst[0] << " (ptr.cmp " << a[0]
                 << " " << b[0] << " " << n << "))\n";
            return;
        }
        if (isDirect && (directName.starts_with("llvm.memcpy.") || directName.starts_with("llvm.memmove."))) {
            auto dst = evalValue(ctx, inst.callArgs[0]);
            auto src = evalValue(ctx, inst.callArgs[1]);
            auto len = evalValue(ctx, inst.callArgs[2])[0];
            std::string len32 = (inst.callArgs[2].type->intBits > 32) ? foldWrapI64(len) : len;
            auto emitCopyCall = [&](const std::string& l) {
                return "(ptr.copy " + dst[0] + " " + src[0] + " " + l + ")";
            };
            int32_t constLen = 0;
            if (parseI32Const(len32, constLen)) {
                if (constLen != 0) {
                    body << ind << emitCopyCall(len32) << "\n";
                }
            } else if (isCheapAtomExpr(len32)) {
                body << ind << "(if " << len32 << " (then " << emitCopyCall(len32) << "))\n";
            } else {
                std::string tmpLen = ctx.allocTemp("i32");
                body << ind << "(local.set " << tmpLen << " " << len32 << ")\n";
                body << ind << "(if (local.get " << tmpLen << ") (then " << emitCopyCall("(local.get " + tmpLen + ")") << "))\n";
            }
            return;
        }
        if (isDirect && directName.starts_with("llvm.memset.")) {
            auto dst = evalValue(ctx, inst.callArgs[0]);
            auto val = evalValue(ctx, inst.callArgs[1])[0];
            auto len = evalValue(ctx, inst.callArgs[2])[0];
            std::string len32 = (inst.callArgs[2].type->intBits > 32) ? foldWrapI64(len) : len;
            auto emitFillCall = [&](const std::string& l) {
                return "(ptr.fill " + dst[0] + " " + val + " " + l + ")";
            };
            int32_t constLen = 0;
            if (parseI32Const(len32, constLen)) {
                if (constLen != 0) {
                    body << ind << emitFillCall(len32) << "\n";
                }
            } else if (isCheapAtomExpr(len32)) {
                body << ind << "(if " << len32 << " (then " << emitFillCall(len32) << "))\n";
            } else {
                std::string tmpLen = ctx.allocTemp("i32");
                body << ind << "(local.set " << tmpLen << " " << len32 << ")\n";
                body << ind << "(if (local.get " << tmpLen << ") (then " << emitFillCall("(local.get " + tmpLen + ")") << "))\n";
            }
            return;
        }

        // 5. Math & bit intrinsics
        if (isDirect && directName.starts_with("llvm.")) {
            if (emitLlvmMathIntrinsic(ctx, directName, inst, body, ind)) return;
            throw CompileError("llvm2wat: unsupported LLVM intrinsic @" + directName);
        }

        // 6. Normal direct or indirect call
        std::vector<std::string> flatArgs;
        std::vector<std::string> flatArgTypes;
        for (const auto& a : inst.callArgs) {
            auto vals = evalValue(ctx, a);
            auto ts = flattenType(*a.type);
            flatArgs.insert(flatArgs.end(), vals.begin(), vals.end());
            flatArgTypes.insert(flatArgTypes.end(), ts.begin(), ts.end());
        }
        auto retTypes = flattenType(*inst.resultType);

        std::ostringstream callExpr;
        if (isDirect) {
            markFuncReferenced(directName);
            callExpr << "(call " << watFuncId(directName);
            for (const auto& fa : flatArgs) callExpr << " " << fa;
            callExpr << ")";
        } else {
            WatSig sig{flatArgTypes, retTypes};
            uint32_t sigId = internCallRefType(sig);
            auto fnPtr = evalValue(ctx, inst.callee);
            callExpr << "(call_ref (type $__sig_" << sigId << ")";
            for (const auto& fa : flatArgs) callExpr << " " << fa;
            callExpr << " (funcref.from_i32 (ptr.to_i32 " << fnPtr[0] << ")))";
        }

        if (retTypes.empty() || inst.result.empty()) {
            body << ind << callExpr.str() << "\n";
            for (size_t i = 0; i < retTypes.size(); ++i) {
                body << ind << "(drop)\n";
            }
        } else if (retTypes.size() == 1) {
            auto dst = ctx.valLocals.at(inst.result);
            body << ind << "(local.set " << dst[0] << " " << callExpr.str() << ")\n";
        } else {
            // Multi-value return: call pushes [r0, r1, ..., r_{k-1}]; pop in reverse!
            auto dst = ctx.valLocals.at(inst.result);
            body << ind << callExpr.str() << "\n";
            for (size_t i = dst.size(); i-- > 0;) {
                body << ind << "(local.set " << dst[i] << ")\n";
            }
        }
    }

    bool emitLlvmMathIntrinsic(FuncCtx& ctx,
                               const std::string& name,
                               const LlvmInst& inst,
                               std::ostringstream& body,
                               const std::string& ind) {
        auto dst = inst.result.empty() ? std::vector<std::string>{} : ctx.valLocals.at(inst.result);

        // Saturating float-to-int
        if (name == "llvm.fptosi.sat.i32.f64" || name == "llvm.fptoui.sat.i32.f64" ||
            name == "llvm.fptosi.sat.i32.f32" || name == "llvm.fptoui.sat.i32.f32" ||
            name == "llvm.fptosi.sat.i64.f64" || name == "llvm.fptoui.sat.i64.f64" ||
            name == "llvm.fptosi.sat.i64.f32" || name == "llvm.fptoui.sat.i64.f32") {
            bool isSigned = name.find("fptosi") != std::string::npos;
            bool is64 = name.find(".i64.") != std::string::npos;
            bool isF64 = name.ends_with(".f64");
            std::string op = std::string(is64 ? "i64" : "i32") + ".trunc_sat_" +
                             (isF64 ? "f64_" : "f32_") + (isSigned ? "s" : "u");
            auto a0 = evalValue(ctx, inst.callArgs[0])[0];
            body << ind << "(local.set " << dst[0] << " (" << op << " " << a0 << "))\n";
            return true;
        }

        // Three-way integer comparison: llvm.scmp.iR.iT, llvm.ucmp.iR.iT -> -1 / 0 / +1
        if (name.starts_with("llvm.scmp.") || name.starts_with("llvm.ucmp.")) {
            bool isSigned = name.starts_with("llvm.scmp.");
            const LlvmType& opT = mod_.resolveType(*inst.callArgs[0].type);
            const LlvmType& resT = mod_.resolveType(*inst.resultType);
            bool op64 = (opT.intBits > 32);
            bool res64 = (resT.intBits > 32);
            std::string ot = op64 ? "i64" : "i32";
            auto a = evalValue(ctx, inst.callArgs[0])[0];
            auto b = evalValue(ctx, inst.callArgs[1])[0];
            if (!op64 && opT.intBits < 32) {
                a = isSigned ? extendSigned(opT, a) : maskUnsigned(opT, a);
                b = isSigned ? extendSigned(opT, b) : maskUnsigned(opT, b);
            }
            std::string ta = ctx.allocTemp(ot), tb = ctx.allocTemp(ot);
            body << ind << "(local.set " << ta << " " << a << ")\n";
            body << ind << "(local.set " << tb << " " << b << ")\n";
            std::string gt = ot + (isSigned ? ".gt_s" : ".gt_u");
            std::string lt = ot + (isSigned ? ".lt_s" : ".lt_u");
            std::string diff = "(i32.sub (" + gt + " (local.get " + ta + ") (local.get " + tb + ")) ("
                             + lt + " (local.get " + ta + ") (local.get " + tb + ")))";
            if (res64) diff = "(i64.extend_i32_s " + diff + ")";
            body << ind << "(local.set " << dst[0] << " " << diff << ")\n";
            return true;
        }

        // umax / smax / umin / smin
        if (name.starts_with("llvm.umax.") || name.starts_with("llvm.smax.") ||
            name.starts_with("llvm.umin.") || name.starts_with("llvm.smin.")) {
            bool is64 = name.ends_with(".i64");
            std::string t = is64 ? "i64" : "i32";
            std::string cmp;
            if (name.starts_with("llvm.umax.")) cmp = t + ".gt_u";
            else if (name.starts_with("llvm.smax.")) cmp = t + ".gt_s";
            else if (name.starts_with("llvm.umin.")) cmp = t + ".lt_u";
            else cmp = t + ".lt_s";
            auto a = evalValue(ctx, inst.callArgs[0])[0];
            auto b = evalValue(ctx, inst.callArgs[1])[0];
            if (!isCheapAtomExpr(a)) {
                std::string ta = ctx.allocTemp(t);
                body << ind << "(local.set " << ta << " " << a << ")\n";
                a = "(local.get " + ta + ")";
            }
            if (!isCheapAtomExpr(b)) {
                std::string tb = ctx.allocTemp(t);
                body << ind << "(local.set " << tb << " " << b << ")\n";
                b = "(local.get " + tb + ")";
            }
            body << ind << "(local.set " << dst[0] << " (select " << a << " " << b
                 << " (" << cmp << " " << a << " " << b << ")))\n";
            return true;
        }

        // *.with.overflow.{i32,i64} -> { iN, i1 }
        if (name.find(".with.overflow.") != std::string::npos) {
            bool is64 = name.ends_with(".i64");
            std::string t = is64 ? "i64" : "i32";
            auto a = evalValue(ctx, inst.callArgs[0])[0];
            auto b = evalValue(ctx, inst.callArgs[1])[0];
            std::string ta = ctx.allocTemp(t);
            std::string tb = ctx.allocTemp(t);
            body << ind << "(local.set " << ta << " " << a << ")\n";
            body << ind << "(local.set " << tb << " " << b << ")\n";

            if (name.starts_with("llvm.uadd.with.overflow.")) {
                body << ind << "(local.set " << dst[0] << " (" << t << ".add (local.get " << ta << ") (local.get " << tb << ")))\n";
                body << ind << "(local.set " << dst[1] << " (" << t << ".lt_u (local.get " << dst[0] << ") (local.get " << ta << ")))\n";
                return true;
            }
            if (name.starts_with("llvm.usub.with.overflow.")) {
                body << ind << "(local.set " << dst[0] << " (" << t << ".sub (local.get " << ta << ") (local.get " << tb << ")))\n";
                body << ind << "(local.set " << dst[1] << " (" << t << ".lt_u (local.get " << ta << ") (local.get " << tb << ")))\n";
                return true;
            }
            if (name.starts_with("llvm.umul.with.overflow.")) {
                body << ind << "(local.set " << dst[0] << " (" << t << ".mul (local.get " << ta << ") (local.get " << tb << ")))\n";
                // overflow iff ta != 0 && (dst[0] /_u ta) != tb
                body << ind << "(if (" << t << ".eqz (local.get " << ta << "))\n";
                body << ind << "  (then (local.set " << dst[1] << " (i32.const 0)))\n";
                body << ind << "  (else (local.set " << dst[1] << " (" << t << ".ne (" << t
                     << ".div_u (local.get " << dst[0] << ") (local.get " << ta << ")) (local.get " << tb << ")))))\n";
                return true;
            }
            if (name.starts_with("llvm.sadd.with.overflow.")) {
                body << ind << "(local.set " << dst[0] << " (" << t << ".add (local.get " << ta << ") (local.get " << tb << ")))\n";
                // overflow iff ((ta ^ dst) & (tb ^ dst)) < 0
                body << ind << "(local.set " << dst[1] << " (" << t << ".lt_s (" << t << ".and ("
                     << t << ".xor (local.get " << ta << ") (local.get " << dst[0] << ")) ("
                     << t << ".xor (local.get " << tb << ") (local.get " << dst[0] << "))) (" << t << ".const 0)))\n";
                return true;
            }
            if (name.starts_with("llvm.ssub.with.overflow.")) {
                body << ind << "(local.set " << dst[0] << " (" << t << ".sub (local.get " << ta << ") (local.get " << tb << ")))\n";
                body << ind << "(local.set " << dst[1] << " (" << t << ".lt_s (" << t << ".and ("
                     << t << ".xor (local.get " << ta << ") (local.get " << tb << ")) ("
                     << t << ".xor (local.get " << ta << ") (local.get " << dst[0] << "))) (" << t << ".const 0)))\n";
                return true;
            }
            if (name.starts_with("llvm.smul.with.overflow.")) {
                if (!is64) {
                    // Use i64 exact product to detect signed 32-bit overflow cleanly
                    std::string p64 = ctx.allocTemp("i64");
                    body << ind << "(local.set " << p64 << " (i64.mul (i64.extend_i32_s (local.get " << ta
                         << ")) (i64.extend_i32_s (local.get " << tb << "))))\n";
                    body << ind << "(local.set " << dst[0] << " (i32.wrap_i64 (local.get " << p64 << ")))\n";
                    body << ind << "(local.set " << dst[1] << " (i64.ne (local.get " << p64
                         << ") (i64.extend_i32_s (local.get " << dst[0] << "))))\n";
                } else {
                    body << ind << "(local.set " << dst[0] << " (i64.mul (local.get " << ta << ") (local.get " << tb << ")))\n";
                    // overflow iff (ta == INT64_MIN && tb == -1) || (ta != 0 && dst /_s ta != tb)
                    body << ind << "(if (i64.eqz (local.get " << ta << "))\n";
                    body << ind << "  (then (local.set " << dst[1] << " (i32.const 0)))\n";
                    body << ind << "  (else (if (i32.and (i64.eq (local.get " << ta << ") (i64.const -9223372036854775808)) (i64.eq (local.get " << tb << ") (i64.const -1)))\n";
                    body << ind << "    (then (local.set " << dst[1] << " (i32.const 1)))\n";
                    body << ind << "    (else (local.set " << dst[1] << " (i64.ne (i64.div_s (local.get " << dst[0] << ") (local.get " << ta << ")) (local.get " << tb << ")))))))\n";
                }
                return true;
            }
        }

        // Saturating arithmetic: uadd.sat, usub.sat, sadd.sat, ssub.sat
        if (name.starts_with("llvm.uadd.sat.") || name.starts_with("llvm.usub.sat.") ||
            name.starts_with("llvm.sadd.sat.") || name.starts_with("llvm.ssub.sat.")) {
            const LlvmType& rt = mod_.resolveType(*inst.resultType);
            uint32_t bits = rt.intBits;
            bool is64 = (bits > 32);
            std::string t = is64 ? "i64" : "i32";
            auto a = evalValue(ctx, inst.callArgs[0])[0];
            auto b = evalValue(ctx, inst.callArgs[1])[0];
            std::string ta = ctx.allocTemp(t), tb = ctx.allocTemp(t), tr = ctx.allocTemp(t);
            if (!is64 && bits < 32) {
                bool isSigned = name.starts_with("llvm.s");
                a = isSigned ? extendSigned(rt, a) : maskUnsigned(rt, a);
                b = isSigned ? extendSigned(rt, b) : maskUnsigned(rt, b);
            }
            body << ind << "(local.set " << ta << " " << a << ")\n";
            body << ind << "(local.set " << tb << " " << b << ")\n";
            if (name.starts_with("llvm.uadd.sat.")) {
                if (!is64 && bits < 32) {
                    uint32_t maxU = (1u << bits) - 1u;
                    body << ind << "(local.set " << tr << " (i32.add (local.get " << ta << ") (local.get " << tb << ")))\n";
                    body << ind << "(local.set " << dst[0] << " (select (i32.const " << maxU << ") (local.get " << tr
                         << ") (i32.gt_u (local.get " << tr << ") (i32.const " << maxU << "))))\n";
                } else {
                    std::string maxLit = is64 ? "(i64.const -1)" : "(i32.const -1)";
                    body << ind << "(local.set " << tr << " (" << t << ".add (local.get " << ta << ") (local.get " << tb << ")))\n";
                    body << ind << "(local.set " << dst[0] << " (select " << maxLit << " (local.get " << tr
                         << ") (" << t << ".lt_u (local.get " << tr << ") (local.get " << ta << "))))\n";
                }
                return true;
            }
            if (name.starts_with("llvm.usub.sat.")) {
                body << ind << "(local.set " << dst[0] << " (select (" << t << ".sub (local.get " << ta << ") (local.get " << tb
                     << ")) (" << t << ".const 0) (" << t << ".ge_u (local.get " << ta << ") (local.get " << tb << "))))\n";
                return true;
            }
            if (name.starts_with("llvm.sadd.sat.") || name.starts_with("llvm.ssub.sat.")) {
                bool isAdd = name.starts_with("llvm.sadd.sat.");
                std::string op = isAdd ? "add" : "sub";
                if (!is64 && bits < 32) {
                    int32_t minS = -(1 << (bits - 1));
                    int32_t maxS = (1 << (bits - 1)) - 1;
                    body << ind << "(local.set " << tr << " (i32." << op << " (local.get " << ta << ") (local.get " << tb << ")))\n";
                    body << ind << "(local.set " << tr << " (select (i32.const " << maxS << ") (local.get " << tr
                         << ") (i32.gt_s (local.get " << tr << ") (i32.const " << maxS << "))))\n";
                    body << ind << "(local.set " << dst[0] << " (select (i32.const " << minS << ") (local.get " << tr
                         << ") (i32.lt_s (local.get " << tr << ") (i32.const " << minS << "))))\n";
                } else {
                    std::string minLit = is64 ? "(i64.const -9223372036854775808)" : "(i32.const -2147483648)";
                    std::string maxLit = is64 ? "(i64.const 9223372036854775807)"  : "(i32.const 2147483647)";
                    body << ind << "(local.set " << tr << " (" << t << "." << op << " (local.get " << ta << ") (local.get " << tb << ")))\n";
                    std::string ov = isAdd
                        ? "(" + t + ".lt_s (" + t + ".and (" + t + ".xor (local.get " + ta + ") (local.get " + tr + ")) (" + t + ".xor (local.get " + tb + ") (local.get " + tr + "))) (" + t + ".const 0))"
                        : "(" + t + ".lt_s (" + t + ".and (" + t + ".xor (local.get " + ta + ") (local.get " + tb + ")) (" + t + ".xor (local.get " + ta + ") (local.get " + tr + "))) (" + t + ".const 0))";
                    std::string satVal = "(select " + minLit + " " + maxLit + " (" + t + ".lt_s (local.get " + ta + ") (" + t + ".const 0)))";
                    body << ind << "(local.set " << dst[0] << " (select " << satVal << " (local.get " << tr << ") " << ov << "))\n";
                }
                return true;
            }
        }

        // Integer abs: llvm.abs.iN(val, is_int_min_poison)
        if (name.starts_with("llvm.abs.")) {
            const LlvmType& rt = mod_.resolveType(*inst.resultType);
            bool is64 = (rt.intBits > 32);
            std::string t = is64 ? "i64" : "i32";
            auto a = evalValue(ctx, inst.callArgs[0])[0];
            if (!is64 && rt.intBits < 32) a = extendSigned(rt, a);
            std::string ta = ctx.allocTemp(t);
            body << ind << "(local.set " << ta << " " << a << ")\n";
            body << ind << "(local.set " << dst[0] << " (select (" << t << ".sub (" << t << ".const 0) (local.get " << ta
                 << ")) (local.get " << ta << ") (" << t << ".lt_s (local.get " << ta << ") (" << t << ".const 0))))\n";
            return true;
        }

        // Byte-swap: llvm.bswap.{i16,i32,i64,i128}
        if (name.starts_with("llvm.bswap.")) {
            const LlvmType& rt = mod_.resolveType(*inst.resultType);
            auto av = evalValue(ctx, inst.callArgs[0]);
            auto emitBswap64 = [&](const std::string& v, const std::string& outLoc) {
                std::string x = ctx.allocTemp("i64");
                body << ind << "(local.set " << x << " " << v << ")\n";
                body << ind << "(local.set " << x << " (i64.or (i64.shl (i64.and (local.get " << x
                     << ") (i64.const 71777214294589695)) (i64.const 8)) (i64.and (i64.shr_u (local.get " << x
                     << ") (i64.const 8)) (i64.const 71777214294589695))))\n";
                body << ind << "(local.set " << x << " (i64.or (i64.shl (i64.and (local.get " << x
                     << ") (i64.const 281470681808895)) (i64.const 16)) (i64.and (i64.shr_u (local.get " << x
                     << ") (i64.const 16)) (i64.const 281470681808895))))\n";
                body << ind << "(local.set " << outLoc << " (i64.rotl (local.get " << x << ") (i64.const 32)))\n";
            };
            if (rt.intBits == 16) {
                std::string x = ctx.allocTemp("i32");
                body << ind << "(local.set " << x << " " << av[0] << ")\n";
                body << ind << "(local.set " << dst[0] << " (i32.or (i32.shl (i32.and (local.get " << x
                     << ") (i32.const 255)) (i32.const 8)) (i32.and (i32.shr_u (local.get " << x << ") (i32.const 8)) (i32.const 255))))\n";
            } else if (rt.intBits == 32) {
                std::string x = ctx.allocTemp("i32");
                body << ind << "(local.set " << x << " " << av[0] << ")\n";
                body << ind << "(local.set " << x << " (i32.or (i32.shl (i32.and (local.get " << x
                     << ") (i32.const 16711935)) (i32.const 8)) (i32.and (i32.shr_u (local.get " << x << ") (i32.const 8)) (i32.const 16711935))))\n";
                body << ind << "(local.set " << dst[0] << " (i32.rotl (local.get " << x << ") (i32.const 16)))\n";
            } else if (rt.intBits == 64) {
                emitBswap64(av[0], dst[0]);
            } else if (rt.intBits == 128) {
                std::string tlo = ctx.allocTemp("i64"), thi = ctx.allocTemp("i64");
                emitBswap64(av[1], tlo);
                emitBswap64(av[0], thi);
                body << ind << "(local.set " << dst[0] << " (local.get " << tlo << "))\n";
                body << ind << "(local.set " << dst[1] << " (local.get " << thi << "))\n";
            }
            return true;
        }

        // Bit-reverse: llvm.bitreverse.{i8,i16,i32,i64}
        if (name.starts_with("llvm.bitreverse.")) {
            const LlvmType& rt = mod_.resolveType(*inst.resultType);
            bool is64 = (rt.intBits > 32);
            std::string t = is64 ? "i64" : "i32";
            auto a = evalValue(ctx, inst.callArgs[0])[0];
            std::string x = ctx.allocTemp(t), r = ctx.allocTemp(t), i = ctx.allocTemp("i32");
            body << ind << "(local.set " << x << " " << a << ")\n";
            body << ind << "(local.set " << r << " (" << t << ".const 0))\n";
            body << ind << "(local.set " << i << " (i32.const " << rt.intBits << "))\n";
            body << ind << "(block $br_done (loop $br_loop\n";
            body << ind << "  (br_if $br_done (i32.eqz (local.get " << i << ")))\n";
            body << ind << "  (local.set " << i << " (i32.sub (local.get " << i << ") (i32.const 1)))\n";
            body << ind << "  (local.set " << r << " (" << t << ".or (" << t << ".shl (local.get " << r << ") (" << t << ".const 1)) ("
                 << t << ".and (local.get " << x << ") (" << t << ".const 1))))\n";
            body << ind << "  (local.set " << x << " (" << t << ".shr_u (local.get " << x << ") (" << t << ".const 1)))\n";
            body << ind << "  (br $br_loop)))\n";
            body << ind << "(local.set " << dst[0] << " (local.get " << r << "))\n";
            return true;
        }

        // Funnel shifts: llvm.fshl.{i8,i16,i32,i64}, llvm.fshr.{i8,i16,i32,i64}
        if (name.starts_with("llvm.fshl.") || name.starts_with("llvm.fshr.")) {
            const LlvmType& rt = mod_.resolveType(*inst.resultType);
            bool isLeft = name.starts_with("llvm.fshl.");
            uint32_t bits = rt.intBits;
            bool is64 = (bits > 32);
            std::string t = is64 ? "i64" : "i32";
            auto a = evalValue(ctx, inst.callArgs[0])[0];
            auto b = evalValue(ctx, inst.callArgs[1])[0];
            auto s = evalValue(ctx, inst.callArgs[2])[0];
            if (!is64 && bits < 32) {
                a = maskUnsigned(rt, a);
                b = maskUnsigned(rt, b);
            }
            std::string ta = ctx.allocTemp(t), tb = ctx.allocTemp(t), ts = ctx.allocTemp(t);
            body << ind << "(local.set " << ta << " " << a << ")\n";
            body << ind << "(local.set " << tb << " " << b << ")\n";
            body << ind << "(local.set " << ts << " (" << t << ".rem_u " << s << " (" << t << ".const " << bits << ")))\n";
            if (isLeft) {
                body << ind << "(if (" << t << ".eqz (local.get " << ts << "))\n";
                body << ind << "  (then (local.set " << dst[0] << " (local.get " << ta << ")))\n";
                body << ind << "  (else (local.set " << dst[0] << " (" << t << ".or (" << t << ".shl (local.get " << ta << ") (local.get " << ts
                     << ")) (" << t << ".shr_u (local.get " << tb << ") (" << t << ".sub (" << t << ".const " << bits << ") (local.get " << ts << ")))))))\n";
            } else {
                body << ind << "(if (" << t << ".eqz (local.get " << ts << "))\n";
                body << ind << "  (then (local.set " << dst[0] << " (local.get " << tb << ")))\n";
                body << ind << "  (else (local.set " << dst[0] << " (" << t << ".or (" << t << ".shr_u (local.get " << tb << ") (local.get " << ts
                     << ")) (" << t << ".shl (local.get " << ta << ") (" << t << ".sub (" << t << ".const " << bits << ") (local.get " << ts << ")))))))\n";
            }
            if (!is64 && bits < 32) {
                body << ind << "(local.set " << dst[0] << " " << maskUnsigned(rt, "(local.get " + dst[0] + ")") << ")\n";
            }
            return true;
        }

        // Bit counting: ctlz, cttz, ctpop (i8, i16, i32, i64, i128)
        if (name.starts_with("llvm.ctlz.") || name.starts_with("llvm.cttz.") || name.starts_with("llvm.ctpop.")) {
            const LlvmType& rt = mod_.resolveType(*inst.resultType);
            auto av = evalValue(ctx, inst.callArgs[0]);
            if (rt.intBits > 64) {
                std::string alo = ctx.allocTemp("i64"), ahi = ctx.allocTemp("i64");
                body << ind << "(local.set " << alo << " " << av[0] << ")\n";
                body << ind << "(local.set " << ahi << " " << av[1] << ")\n";
                if (name.starts_with("llvm.ctlz.")) {
                    body << ind << "(local.set " << dst[0] << " (select (i64.add (i64.const 64) (i64.clz (local.get " << alo
                         << "))) (i64.clz (local.get " << ahi << ")) (i64.eqz (local.get " << ahi << "))))\n";
                } else if (name.starts_with("llvm.cttz.")) {
                    body << ind << "(local.set " << dst[0] << " (select (i64.add (i64.const 64) (i64.ctz (local.get " << ahi
                         << "))) (i64.ctz (local.get " << alo << ")) (i64.eqz (local.get " << alo << "))))\n";
                } else {
                    body << ind << "(local.set " << dst[0] << " (i64.add (i64.popcnt (local.get " << alo
                         << ")) (i64.popcnt (local.get " << ahi << "))))\n";
                }
                body << ind << "(local.set " << dst[1] << " (i64.const 0))\n";
                return true;
            }
            bool is64 = (rt.intBits > 32);
            std::string t = is64 ? "i64" : "i32";
            std::string op = name.starts_with("llvm.ctlz.") ? "clz" :
                             name.starts_with("llvm.cttz.") ? "ctz" : "popcnt";
            std::string a = av[0];
            if (!is64 && rt.intBits < 32) {
                a = maskUnsigned(rt, a);
                if (op == "clz") {
                    body << ind << "(local.set " << dst[0] << " (i32.sub (i32.clz " << a << ") (i32.const " << (32 - rt.intBits) << ")))\n";
                    return true;
                }
                if (op == "ctz") {
                    body << ind << "(local.set " << dst[0] << " (i32.ctz (i32.or " << a << " (i32.const " << (1u << rt.intBits) << "))))\n";
                    return true;
                }
            }
            body << ind << "(local.set " << dst[0] << " (" << t << "." << op << " " << a << "))\n";
            return true;
        }

        // Float unary & binary intrinsics
        if (name.starts_with("llvm.sqrt.") || name.starts_with("llvm.fabs.") ||
            name.starts_with("llvm.floor.") || name.starts_with("llvm.ceil.") ||
            name.starts_with("llvm.trunc.") || name.starts_with("llvm.rint.") ||
            name.starts_with("llvm.nearbyint.") || name.starts_with("llvm.round.")) {
            bool isF64 = name.ends_with(".f64");
            std::string t = isF64 ? "f64" : "f32";
            std::string op = name.starts_with("llvm.sqrt.") ? "sqrt" :
                             name.starts_with("llvm.fabs.") ? "abs" :
                             name.starts_with("llvm.floor.") ? "floor" :
                             name.starts_with("llvm.ceil.") ? "ceil" :
                             name.starts_with("llvm.trunc.") ? "trunc" : "nearest";
            auto a = evalValue(ctx, inst.callArgs[0])[0];
            body << ind << "(local.set " << dst[0] << " (" << t << "." << op << " " << a << "))\n";
            return true;
        }
        if (name.starts_with("llvm.copysign.") || name.starts_with("llvm.minnum.") ||
            name.starts_with("llvm.maxnum.") || name.starts_with("llvm.minimum.") ||
            name.starts_with("llvm.maximum.")) {
            bool isF64 = name.ends_with(".f64");
            std::string t = isF64 ? "f64" : "f32";
            std::string op = name.starts_with("llvm.copysign.") ? "copysign" :
                             (name.starts_with("llvm.minnum.") || name.starts_with("llvm.minimum.")) ? "min" : "max";
            auto a = evalValue(ctx, inst.callArgs[0])[0];
            auto b = evalValue(ctx, inst.callArgs[1])[0];
            body << ind << "(local.set " << dst[0] << " (" << t << "." << op << " " << a << " " << b << "))\n";
            return true;
        }
        if (name.starts_with("llvm.fma.")) {
            bool isF64 = name.ends_with(".f64");
            std::string t = isF64 ? "f64" : "f32";
            auto a = evalValue(ctx, inst.callArgs[0])[0];
            auto b = evalValue(ctx, inst.callArgs[1])[0];
            auto c = evalValue(ctx, inst.callArgs[2])[0];
            body << ind << "(local.set " << dst[0] << " (" << t << ".add (" << t << ".mul " << a << " " << b << ") " << c << "))\n";
            return true;
        }

        return false;
    }

    // -----------------------------------------------------------------------
    // Single Instruction Lowering
    // -----------------------------------------------------------------------
    void emitInst(FuncCtx& ctx,
                  const LlvmBasicBlock& bb,
                  const LlvmInst& inst,
                  std::ostringstream& body,
                  const std::string& ind) {
        switch (inst.op) {
            case LlvmOp::Phi:
                return; // handled on incoming edges

            case LlvmOp::Alloca: {
                auto it = ctx.allocaOffsets.find(inst.result);
                if (it != ctx.allocaOffsets.end()) {
                    if (it->second == 0) {
                        ctx.inlineExprs[inst.result] = {"(local.get $__frame)"};
                    } else {
                        ctx.inlineExprs[inst.result] = {
                            "(ptr.add (local.get $__frame) (i32.const " + std::to_string(it->second) + "))"
                        };
                    }
                } else {
                    // Dynamic alloca fallback
                    auto dst = ctx.valLocals.at(inst.result);
                    uint32_t esz = mod_.typeSize(*inst.auxType);
                    auto cnt = evalValue(ctx, inst.operands[0])[0];
                    std::string cnt32 = (inst.operands[0].type->intBits > 32) ? foldWrapI64(cnt) : cnt;
                    body << ind << "(local.set " << dst[0] << " (ptr.alloc (i32.mul " << cnt32
                         << " (i32.const " << esz << "))))\n";
                }
                return;
            }

            case LlvmOp::Load: {
                auto ptr = evalValue(ctx, inst.operands[0]);
                auto dst = ctx.valLocals.at(inst.result);
                const LlvmType& resolvedTy = mod_.resolveType(*inst.auxType);
                bool multiSlot = (resolvedTy.kind != LlvmType::Kind::Ptr) &&
                                 (flattenType(resolvedTy).size() > 1);
                std::string phExpr, poffExpr;
                if (!splitPtrAdd(ptr[0], phExpr, poffExpr)) {
                    phExpr = ptr[0];
                    poffExpr = "(i32.const 0)";
                }
                if (multiSlot && !isCheapAtomExpr(phExpr)) {
                    std::string ph = ctx.allocTemp("ptr");
                    body << ind << "(local.set " << ph << " " << phExpr << ")\n";
                    phExpr = "(local.get " + ph + ")";
                }
                if (multiSlot && !isCheapAtomExpr(poffExpr)) {
                    std::string poff = ctx.allocTemp("i32");
                    body << ind << "(local.set " << poff << " " << poffExpr << ")\n";
                    poffExpr = "(local.get " + poff + ")";
                }
                size_t slotIdx = 0;
                emitLoad(*inst.auxType, phExpr, poffExpr, 0, dst, slotIdx, body, ind);
                return;
            }

            case LlvmOp::Store: {
                auto valExprs = evalValue(ctx, inst.operands[0]);
                auto ptr = evalValue(ctx, inst.operands[1]);
                const LlvmType& resolvedTy = mod_.resolveType(*inst.auxType);
                bool multiSlot = (resolvedTy.kind != LlvmType::Kind::Ptr) &&
                                 (flattenType(resolvedTy).size() > 1);
                std::string phExpr, poffExpr;
                if (!splitPtrAdd(ptr[0], phExpr, poffExpr)) {
                    phExpr = ptr[0];
                    poffExpr = "(i32.const 0)";
                }
                if (multiSlot && !isCheapAtomExpr(phExpr)) {
                    std::string ph = ctx.allocTemp("ptr");
                    body << ind << "(local.set " << ph << " " << phExpr << ")\n";
                    phExpr = "(local.get " + ph + ")";
                }
                if (multiSlot && !isCheapAtomExpr(poffExpr)) {
                    std::string poff = ctx.allocTemp("i32");
                    body << ind << "(local.set " << poff << " " << poffExpr << ")\n";
                    poffExpr = "(local.get " + poff + ")";
                }
                size_t slotIdx = 0;
                emitStore(*inst.auxType, valExprs, slotIdx, phExpr, poffExpr, 0, body, ind);
                return;
            }

            case LlvmOp::Fence:
                // Single-threaded SegMem VM: memory fence is a no-op.
                return;

            case LlvmOp::AtomicRMW: {
                // Single-threaded non-atomic read-modify-write:
                //   old = *ptr; *ptr = op(old, val); result = old
                auto ptr = evalValue(ctx, inst.operands[0]);
                auto val = evalValue(ctx, inst.operands[1]);
                std::string phExpr, poffExpr;
                if (!splitPtrAdd(ptr[0], phExpr, poffExpr)) {
                    phExpr = ptr[0];
                    poffExpr = "(i32.const 0)";
                }
                if (!isCheapAtomExpr(phExpr)) {
                    std::string ph = ctx.allocTemp("ptr");
                    body << ind << "(local.set " << ph << " " << phExpr << ")\n";
                    phExpr = "(local.get " + ph + ")";
                }
                if (!isCheapAtomExpr(poffExpr)) {
                    std::string poff = ctx.allocTemp("i32");
                    body << ind << "(local.set " << poff << " " << poffExpr << ")\n";
                    poffExpr = "(local.get " + poff + ")";
                }
                const LlvmType& t = mod_.resolveType(*inst.auxType);
                bool is64 = (t.kind == LlvmType::Kind::Int && t.intBits > 32);
                std::string pfx = is64 ? "i64." : "i32.";
                std::string watTy = is64 ? "i64" : "i32";

                std::vector<std::string> oldLocals;
                if (!inst.result.empty()) {
                    oldLocals = ctx.valLocals.at(inst.result);
                } else {
                    oldLocals = {ctx.allocTemp(watTy)};
                }
                size_t loadSlot = 0;
                emitLoad(*inst.auxType, phExpr, poffExpr, 0, oldLocals, loadSlot, body, ind);
                std::string oldExpr = "(local.get " + oldLocals[0] + ")";
                std::string rhs = val[0];
                std::string newExpr;
                if (inst.pred == "xchg") {
                    newExpr = rhs;
                } else if (inst.pred == "add") {
                    newExpr = "(" + pfx + "add " + oldExpr + " " + rhs + ")";
                } else if (inst.pred == "sub") {
                    newExpr = "(" + pfx + "sub " + oldExpr + " " + rhs + ")";
                } else if (inst.pred == "and") {
                    newExpr = "(" + pfx + "and " + oldExpr + " " + rhs + ")";
                } else if (inst.pred == "or") {
                    newExpr = "(" + pfx + "or " + oldExpr + " " + rhs + ")";
                } else if (inst.pred == "xor") {
                    newExpr = "(" + pfx + "xor " + oldExpr + " " + rhs + ")";
                } else if (inst.pred == "nand") {
                    std::string mask = is64 ? "(i64.const -1)" : "(i32.const -1)";
                    newExpr = "(" + pfx + "xor (" + pfx + "and " + oldExpr + " " + rhs + ") " + mask + ")";
                } else if (inst.pred == "min" || inst.pred == "max" ||
                           inst.pred == "umin" || inst.pred == "umax") {
                    std::string cmpOp = (inst.pred == "min") ? "lt_s" :
                                        (inst.pred == "max") ? "gt_s" :
                                        (inst.pred == "umin") ? "lt_u" : "gt_u";
                    newExpr = "(select " + oldExpr + " " + rhs + " (" + pfx + cmpOp + " " + oldExpr + " " + rhs + "))";
                } else {
                    throw CompileError("unsupported atomicrmw op: " + inst.pred);
                }
                std::vector<std::string> storeVals = {newExpr};
                size_t storeSlot = 0;
                emitStore(*inst.auxType, storeVals, storeSlot, phExpr, poffExpr, 0, body, ind);
                return;
            }

            case LlvmOp::CmpXchg: {
                // Single-threaded non-atomic compare-exchange:
                //   old = *ptr; ok = (old == cmp); if (ok) *ptr = new; result = { old, ok }
                auto ptr = evalValue(ctx, inst.operands[0]);
                auto cmp = evalValue(ctx, inst.operands[1]);
                auto newV = evalValue(ctx, inst.operands[2]);
                std::string phExpr, poffExpr;
                if (!splitPtrAdd(ptr[0], phExpr, poffExpr)) {
                    phExpr = ptr[0];
                    poffExpr = "(i32.const 0)";
                }
                if (!isCheapAtomExpr(phExpr)) {
                    std::string ph = ctx.allocTemp("ptr");
                    body << ind << "(local.set " << ph << " " << phExpr << ")\n";
                    phExpr = "(local.get " + ph + ")";
                }
                if (!isCheapAtomExpr(poffExpr)) {
                    std::string poff = ctx.allocTemp("i32");
                    body << ind << "(local.set " << poff << " " << poffExpr << ")\n";
                    poffExpr = "(local.get " + poff + ")";
                }
                const LlvmType& t = mod_.resolveType(*inst.auxType);
                auto dst = inst.result.empty() ? std::vector<std::string>{} : ctx.valLocals.at(inst.result);
                {
                    bool isPtr = (t.kind == LlvmType::Kind::Ptr);
                    bool is64 = !isPtr && (t.kind == LlvmType::Kind::Int && t.intBits > 32);
                    std::string pfx = isPtr ? "ptr." : (is64 ? "i64." : "i32.");
                    std::string oldLoc = dst.empty() ? ctx.allocTemp(isPtr ? "ptr" : (is64 ? "i64" : "i32")) : dst[0];
                    std::string okLoc = dst.empty() ? ctx.allocTemp("i32") : dst[1];
                    std::vector<std::string> oldLocs = {oldLoc};
                    size_t loadSlot = 0;
                    emitLoad(*inst.auxType, phExpr, poffExpr, 0, oldLocs, loadSlot, body, ind);
                    body << ind << "(local.set " << okLoc << " (" << pfx << "eq (local.get "
                         << oldLoc << ") " << cmp[0] << "))\n";
                    body << ind << "(if (local.get " << okLoc << ") (then\n";
                    size_t storeSlot = 0;
                    emitStore(*inst.auxType, newV, storeSlot, phExpr, poffExpr, 0, body, ind + "  ");
                    body << ind << "))\n";
                }
                return;
            }

            case LlvmOp::GetElementPtr: {
                if (ctx.getUseCount(inst.result) == 0) return;
                uint32_t curBlock = ctx.blockIndex.at(bb.label);
                auto basePtr = evalValue(ctx, inst.operands[0]);
                std::string baseExpr;
                std::string offExpr;
                if (!splitPtrAdd(basePtr[0], baseExpr, offExpr)) {
                    baseExpr = basePtr[0];
                    offExpr = "(i32.const 0)";
                }
                const LlvmType* curTy = &mod_.resolveType(*inst.auxType);

                for (size_t i = 1; i < inst.operands.size(); ++i) {
                    const LlvmValue& idxVal = inst.operands[i];
                    if (i == 1) {
                        uint32_t stride = mod_.typeSize(*curTy);
                        if (stride == 0) continue;
                        if (!idxVal.isLocal && idxVal.constant && idxVal.constant->kind == LlvmConst::Kind::Int) {
                            int32_t delta = static_cast<int32_t>(idxVal.constant->intVal * stride);
                            offExpr = foldAddI32Delta(offExpr, delta);
                        } else {
                            std::string iv = evalValue(ctx, idxVal)[0];
                            if (idxVal.type->intBits > 32) iv = foldWrapI64(iv);
                            std::string term = (stride == 1) ? iv :
                                "(i32.mul " + iv + " (i32.const " + std::to_string(stride) + "))";
                            offExpr = foldAddI32(offExpr, term);
                        }
                    } else if (curTy->kind == LlvmType::Kind::Struct) {
                        uint32_t fieldIdx = static_cast<uint32_t>(idxVal.constant->intVal);
                        uint32_t foff = mod_.structFieldOffset(*curTy, fieldIdx);
                        offExpr = foldAddI32Delta(offExpr, static_cast<int32_t>(foff));
                        curTy = &mod_.resolveType(*curTy->fields[fieldIdx]);
                    } else if (curTy->kind == LlvmType::Kind::Array) {
                        curTy = &mod_.resolveType(*curTy->elem);
                        uint32_t stride = mod_.typeSize(*curTy);
                        if (stride != 0) {
                            if (!idxVal.isLocal && idxVal.constant && idxVal.constant->kind == LlvmConst::Kind::Int) {
                                int32_t delta = static_cast<int32_t>(idxVal.constant->intVal * stride);
                                offExpr = foldAddI32Delta(offExpr, delta);
                            } else {
                                std::string iv = evalValue(ctx, idxVal)[0];
                                if (idxVal.type->intBits > 32) iv = foldWrapI64(iv);
                                std::string term = (stride == 1) ? iv :
                                    "(i32.mul " + iv + " (i32.const " + std::to_string(stride) + "))";
                                offExpr = foldAddI32(offExpr, term);
                            }
                        }
                    }
                }
                int32_t cOff = 0;
                std::string ptrExpr = (parseI32Const(offExpr, cOff) && cOff == 0)
                    ? baseExpr
                    : "(ptr.add " + baseExpr + " " + offExpr + ")";
                if (ctx.canAliasCrossBlock(ptrExpr) || ctx.canInlineSingleUse(inst.result, curBlock)) {
                    ctx.inlineExprs[inst.result] = {ptrExpr};
                    return;
                }
                // Also allow cross-block aliasing of (ptr.add (local.get $__frame) (i32.const K))
                // so subsequent Load/Store in other blocks fold into ptr.read_* $__frame K.
                if (parseI32Const(offExpr, cOff) && baseExpr == "(local.get $__frame)") {
                    ctx.inlineExprs[inst.result] = {ptrExpr};
                    return;
                }
                auto dst = ctx.valLocals.at(inst.result);
                body << ind << "(local.set " << dst[0] << " " << ptrExpr << ")\n";
                return;
            }

            case LlvmOp::Add:
            case LlvmOp::Sub:
            case LlvmOp::Mul:
            case LlvmOp::UDiv:
            case LlvmOp::SDiv:
            case LlvmOp::URem:
            case LlvmOp::SRem:
            case LlvmOp::Shl:
            case LlvmOp::LShr:
            case LlvmOp::AShr:
            case LlvmOp::And:
            case LlvmOp::Or:
            case LlvmOp::Xor: {
                const LlvmType& t = mod_.resolveType(*inst.resultType);
                // Vector scalarization
                if (t.kind == LlvmType::Kind::Vector) {
                    const LlvmType& et = mod_.resolveType(*t.elem);
                    bool is64 = (et.intBits > 32);
                    std::string pfx = is64 ? "i64." : "i32.";
                    auto av = evalValue(ctx, inst.operands[0]);
                    auto bv = evalValue(ctx, inst.operands[1]);
                    auto dst = ctx.valLocals.at(inst.result);
                    for (size_t i = 0; i < dst.size(); ++i) {
                        std::string a = av[i], b = bv[i], op;
                        switch (inst.op) {
                            case LlvmOp::Add:  op = "add"; break;
                            case LlvmOp::Sub:  op = "sub"; break;
                            case LlvmOp::Mul:  op = "mul"; break;
                            case LlvmOp::UDiv: op = "div_u"; a = maskUnsigned(et, a); b = maskUnsigned(et, b); break;
                            case LlvmOp::SDiv: op = "div_s"; a = extendSigned(et, a); b = extendSigned(et, b); break;
                            case LlvmOp::URem: op = "rem_u"; a = maskUnsigned(et, a); b = maskUnsigned(et, b); break;
                            case LlvmOp::SRem: op = "rem_s"; a = extendSigned(et, a); b = extendSigned(et, b); break;
                            case LlvmOp::Shl:  op = "shl"; break;
                            case LlvmOp::LShr: op = "shr_u"; a = maskUnsigned(et, a); b = maskUnsigned(et, b); break;
                            case LlvmOp::AShr: op = "shr_s"; a = extendSigned(et, a); b = maskUnsigned(et, b); break;
                            case LlvmOp::And:  op = "and"; break;
                            case LlvmOp::Or:   op = "or"; break;
                            case LlvmOp::Xor:  op = "xor"; break;
                            default: break;
                        }
                        std::string res = "(" + pfx + op + " " + a + " " + b + ")";
                        if (!is64 && et.intBits == 1) res = maskUnsigned(et, res);
                        body << ind << "(local.set " << dst[i] << " " << res << ")\n";
                    }
                    return;
                }
                // Full i128 lowering (represented as 2 i64 slots: [lo, hi])
                if (t.intBits > 64) {
                    auto av = evalValue(ctx, inst.operands[0]);
                    auto bv = evalValue(ctx, inst.operands[1]);
                    auto dst = ctx.valLocals.at(inst.result);
                    std::string alo = ctx.allocTemp("i64"), ahi = ctx.allocTemp("i64");
                    std::string blo = ctx.allocTemp("i64"), bhi = ctx.allocTemp("i64");
                    body << ind << "(local.set " << alo << " " << av[0] << ")\n";
                    body << ind << "(local.set " << ahi << " " << av[1] << ")\n";
                    body << ind << "(local.set " << blo << " " << bv[0] << ")\n";
                    body << ind << "(local.set " << bhi << " " << bv[1] << ")\n";
                    if (inst.op == LlvmOp::And || inst.op == LlvmOp::Or || inst.op == LlvmOp::Xor) {
                        std::string op = (inst.op == LlvmOp::And) ? "and" : (inst.op == LlvmOp::Or) ? "or" : "xor";
                        body << ind << "(local.set " << dst[0] << " (i64." << op << " (local.get " << alo << ") (local.get " << blo << ")))\n";
                        body << ind << "(local.set " << dst[1] << " (i64." << op << " (local.get " << ahi << ") (local.get " << bhi << ")))\n";
                    } else if (inst.op == LlvmOp::Add) {
                        body << ind << "(local.set " << dst[0] << " (i64.add (local.get " << alo << ") (local.get " << blo << ")))\n";
                        body << ind << "(local.set " << dst[1] << " (i64.add (i64.add (local.get " << ahi << ") (local.get " << bhi
                             << ")) (i64.extend_i32_u (i64.lt_u (local.get " << dst[0] << ") (local.get " << alo << ")))))\n";
                    } else if (inst.op == LlvmOp::Sub) {
                        body << ind << "(local.set " << dst[0] << " (i64.sub (local.get " << alo << ") (local.get " << blo << ")))\n";
                        body << ind << "(local.set " << dst[1] << " (i64.sub (i64.sub (local.get " << ahi << ") (local.get " << bhi
                             << ")) (i64.extend_i32_u (i64.lt_u (local.get " << alo << ") (local.get " << blo << ")))))\n";
                    } else if (inst.op == LlvmOp::Mul) {
                        // 64x64 -> 128 product of (alo, blo) + cross terms (alo*bhi + ahi*blo)
                        std::string a0 = ctx.allocTemp("i64"), a1 = ctx.allocTemp("i64");
                        std::string b0 = ctx.allocTemp("i64"), b1 = ctx.allocTemp("i64");
                        std::string p00 = ctx.allocTemp("i64"), p01 = ctx.allocTemp("i64");
                        std::string p10 = ctx.allocTemp("i64"), p11 = ctx.allocTemp("i64");
                        std::string mid = ctx.allocTemp("i64");
                        body << ind << "(local.set " << a0 << " (i64.and (local.get " << alo << ") (i64.const 4294967295)))\n";
                        body << ind << "(local.set " << a1 << " (i64.shr_u (local.get " << alo << ") (i64.const 32)))\n";
                        body << ind << "(local.set " << b0 << " (i64.and (local.get " << blo << ") (i64.const 4294967295)))\n";
                        body << ind << "(local.set " << b1 << " (i64.shr_u (local.get " << blo << ") (i64.const 32)))\n";
                        body << ind << "(local.set " << p00 << " (i64.mul (local.get " << a0 << ") (local.get " << b0 << ")))\n";
                        body << ind << "(local.set " << p01 << " (i64.mul (local.get " << a0 << ") (local.get " << b1 << ")))\n";
                        body << ind << "(local.set " << p10 << " (i64.mul (local.get " << a1 << ") (local.get " << b0 << ")))\n";
                        body << ind << "(local.set " << p11 << " (i64.mul (local.get " << a1 << ") (local.get " << b1 << ")))\n";
                        body << ind << "(local.set " << mid << " (i64.add (i64.shr_u (local.get " << p00 << ") (i64.const 32)) (i64.and (local.get " << p01 << ") (i64.const 4294967295))))\n";
                        body << ind << "(local.set " << mid << " (i64.add (local.get " << mid << ") (i64.and (local.get " << p10 << ") (i64.const 4294967295))))\n";
                        body << ind << "(local.set " << dst[0] << " (i64.mul (local.get " << alo << ") (local.get " << blo << ")))\n";
                        body << ind << "(local.set " << dst[1] << " (i64.add (i64.add (i64.add (local.get " << p11
                             << ") (i64.shr_u (local.get " << p01 << ") (i64.const 32))) (i64.add (i64.shr_u (local.get " << p10
                             << ") (i64.const 32)) (i64.shr_u (local.get " << mid << ") (i64.const 32)))) (i64.add (i64.mul (local.get "
                             << alo << ") (local.get " << bhi << ")) (i64.mul (local.get " << ahi << ") (local.get " << blo << ")))))\n";
                    } else if (inst.op == LlvmOp::Shl) {
                        std::string sh = ctx.allocTemp("i64");
                        body << ind << "(local.set " << sh << " (i64.and (local.get " << blo << ") (i64.const 127)))\n";
                        body << ind << "(if (i64.eqz (local.get " << sh << "))\n";
                        body << ind << "  (then (local.set " << dst[0] << " (local.get " << alo << ")) (local.set " << dst[1] << " (local.get " << ahi << ")))\n";
                        body << ind << "  (else (if (i64.lt_u (local.get " << sh << ") (i64.const 64))\n";
                        body << ind << "    (then (local.set " << dst[0] << " (i64.shl (local.get " << alo << ") (local.get " << sh << ")))\n";
                        body << ind << "          (local.set " << dst[1] << " (i64.or (i64.shl (local.get " << ahi << ") (local.get " << sh << ")) (i64.shr_u (local.get " << alo << ") (i64.sub (i64.const 64) (local.get " << sh << "))))))\n";
                        body << ind << "    (else (local.set " << dst[0] << " (i64.const 0))\n";
                        body << ind << "          (local.set " << dst[1] << " (i64.shl (local.get " << alo << ") (i64.sub (local.get " << sh << ") (i64.const 64))))))))\n";
                    } else if (inst.op == LlvmOp::LShr) {
                        std::string sh = ctx.allocTemp("i64");
                        body << ind << "(local.set " << sh << " (i64.and (local.get " << blo << ") (i64.const 127)))\n";
                        body << ind << "(if (i64.eqz (local.get " << sh << "))\n";
                        body << ind << "  (then (local.set " << dst[0] << " (local.get " << alo << ")) (local.set " << dst[1] << " (local.get " << ahi << ")))\n";
                        body << ind << "  (else (if (i64.lt_u (local.get " << sh << ") (i64.const 64))\n";
                        body << ind << "    (then (local.set " << dst[0] << " (i64.or (i64.shr_u (local.get " << alo << ") (local.get " << sh << ")) (i64.shl (local.get " << ahi << ") (i64.sub (i64.const 64) (local.get " << sh << ")))))\n";
                        body << ind << "          (local.set " << dst[1] << " (i64.shr_u (local.get " << ahi << ") (local.get " << sh << "))))\n";
                        body << ind << "    (else (local.set " << dst[0] << " (i64.shr_u (local.get " << ahi << ") (i64.sub (local.get " << sh << ") (i64.const 64))))\n";
                        body << ind << "          (local.set " << dst[1] << " (i64.const 0))))))\n";
                    } else if (inst.op == LlvmOp::AShr) {
                        std::string sh = ctx.allocTemp("i64");
                        body << ind << "(local.set " << sh << " (i64.and (local.get " << blo << ") (i64.const 127)))\n";
                        body << ind << "(if (i64.eqz (local.get " << sh << "))\n";
                        body << ind << "  (then (local.set " << dst[0] << " (local.get " << alo << ")) (local.set " << dst[1] << " (local.get " << ahi << ")))\n";
                        body << ind << "  (else (if (i64.lt_u (local.get " << sh << ") (i64.const 64))\n";
                        body << ind << "    (then (local.set " << dst[0] << " (i64.or (i64.shr_u (local.get " << alo << ") (local.get " << sh << ")) (i64.shl (local.get " << ahi << ") (i64.sub (i64.const 64) (local.get " << sh << ")))))\n";
                        body << ind << "          (local.set " << dst[1] << " (i64.shr_s (local.get " << ahi << ") (local.get " << sh << "))))\n";
                        body << ind << "    (else (local.set " << dst[0] << " (i64.shr_s (local.get " << ahi << ") (i64.sub (local.get " << sh << ") (i64.const 64))))\n";
                        body << ind << "          (local.set " << dst[1] << " (i64.shr_s (local.get " << ahi << ") (i64.const 63)))))))\n";
                    } else if (inst.op == LlvmOp::UDiv || inst.op == LlvmOp::URem) {
                        needUdivRem128_ = true;
                        std::string qlo = ctx.allocTemp("i64"), qhi = ctx.allocTemp("i64");
                        std::string rlo = ctx.allocTemp("i64"), rhi = ctx.allocTemp("i64");
                        body << ind << "(call $__segmem_udivrem128 (local.get " << alo << ") (local.get " << ahi
                             << ") (local.get " << blo << ") (local.get " << bhi << "))\n";
                        body << ind << "(local.set " << rhi << ") (local.set " << rlo << ") (local.set " << qhi << ") (local.set " << qlo << ")\n";
                        if (inst.op == LlvmOp::UDiv) {
                            body << ind << "(local.set " << dst[0] << " (local.get " << qlo << "))\n";
                            body << ind << "(local.set " << dst[1] << " (local.get " << qhi << "))\n";
                        } else {
                            body << ind << "(local.set " << dst[0] << " (local.get " << rlo << "))\n";
                            body << ind << "(local.set " << dst[1] << " (local.get " << rhi << "))\n";
                        }
                    } else if (inst.op == LlvmOp::SDiv || inst.op == LlvmOp::SRem) {
                        needUdivRem128_ = true;
                        std::string negA = ctx.allocTemp("i32"), negB = ctx.allocTemp("i32");
                        std::string qlo = ctx.allocTemp("i64"), qhi = ctx.allocTemp("i64");
                        std::string rlo = ctx.allocTemp("i64"), rhi = ctx.allocTemp("i64");
                        body << ind << "(local.set " << negA << " (i64.lt_s (local.get " << ahi << ") (i64.const 0)))\n";
                        body << ind << "(local.set " << negB << " (i64.lt_s (local.get " << bhi << ") (i64.const 0)))\n";
                        body << ind << "(if (local.get " << negA << ") (then\n";
                        body << ind << "  (local.set " << ahi << " (i64.sub (i64.sub (i64.const 0) (local.get " << ahi << ")) (i64.extend_i32_u (i64.ne (local.get " << alo << ") (i64.const 0)))))\n";
                        body << ind << "  (local.set " << alo << " (i64.sub (i64.const 0) (local.get " << alo << ")))))\n";
                        body << ind << "(if (local.get " << negB << ") (then\n";
                        body << ind << "  (local.set " << bhi << " (i64.sub (i64.sub (i64.const 0) (local.get " << bhi << ")) (i64.extend_i32_u (i64.ne (local.get " << blo << ") (i64.const 0)))))\n";
                        body << ind << "  (local.set " << blo << " (i64.sub (i64.const 0) (local.get " << blo << ")))))\n";
                        body << ind << "(call $__segmem_udivrem128 (local.get " << alo << ") (local.get " << ahi
                             << ") (local.get " << blo << ") (local.get " << bhi << "))\n";
                        body << ind << "(local.set " << rhi << ") (local.set " << rlo << ") (local.set " << qhi << ") (local.set " << qlo << ")\n";
                        if (inst.op == LlvmOp::SDiv) {
                            body << ind << "(if (i32.xor (local.get " << negA << ") (local.get " << negB << ")) (then\n";
                            body << ind << "  (local.set " << qhi << " (i64.sub (i64.sub (i64.const 0) (local.get " << qhi << ")) (i64.extend_i32_u (i64.ne (local.get " << qlo << ") (i64.const 0)))))\n";
                            body << ind << "  (local.set " << qlo << " (i64.sub (i64.const 0) (local.get " << qlo << ")))))\n";
                            body << ind << "(local.set " << dst[0] << " (local.get " << qlo << "))\n";
                            body << ind << "(local.set " << dst[1] << " (local.get " << qhi << "))\n";
                        } else {
                            body << ind << "(if (local.get " << negA << ") (then\n";
                            body << ind << "  (local.set " << rhi << " (i64.sub (i64.sub (i64.const 0) (local.get " << rhi << ")) (i64.extend_i32_u (i64.ne (local.get " << rlo << ") (i64.const 0)))))\n";
                            body << ind << "  (local.set " << rlo << " (i64.sub (i64.const 0) (local.get " << rlo << ")))))\n";
                            body << ind << "(local.set " << dst[0] << " (local.get " << rlo << "))\n";
                            body << ind << "(local.set " << dst[1] << " (local.get " << rhi << "))\n";
                        }
                    }
                    return;
                }
                bool is64 = (t.intBits > 32);
                std::string pfx = is64 ? "i64." : "i32.";
                std::string a = evalValue(ctx, inst.operands[0])[0];
                std::string b = evalValue(ctx, inst.operands[1])[0];
                std::string op;
                switch (inst.op) {
                    case LlvmOp::Add:  op = "add"; break;
                    case LlvmOp::Sub:  op = "sub"; break;
                    case LlvmOp::Mul:  op = "mul"; break;
                    case LlvmOp::UDiv: op = "div_u"; a = maskUnsigned(t, a); b = maskUnsigned(t, b); break;
                    case LlvmOp::SDiv: op = "div_s"; a = extendSigned(t, a); b = extendSigned(t, b); break;
                    case LlvmOp::URem: op = "rem_u"; a = maskUnsigned(t, a); b = maskUnsigned(t, b); break;
                    case LlvmOp::SRem: op = "rem_s"; a = extendSigned(t, a); b = extendSigned(t, b); break;
                    case LlvmOp::Shl:  op = "shl"; break;
                    case LlvmOp::LShr: op = "shr_u"; a = maskUnsigned(t, a); b = maskUnsigned(t, b); break;
                    case LlvmOp::AShr: op = "shr_s"; a = extendSigned(t, a); b = maskUnsigned(t, b); break;
                    case LlvmOp::And:  op = "and"; break;
                    case LlvmOp::Or:   op = "or"; break;
                    case LlvmOp::Xor:  op = "xor"; break;
                    default: break;
                }
                std::string res = "(" + pfx + op + " " + a + " " + b + ")";
                if (!is64 && t.intBits == 1) res = maskUnsigned(t, res);
                bool canTrap = (inst.op == LlvmOp::UDiv || inst.op == LlvmOp::SDiv ||
                                inst.op == LlvmOp::URem || inst.op == LlvmOp::SRem);
                if (canTrap) {
                    body << ind << "(local.set " << ctx.valLocals.at(inst.result)[0] << " " << res << ")\n";
                } else {
                    ctx.emitPureScalar(inst.result, res, ctx.blockIndex.at(bb.label), body, ind);
                }
                return;
            }

            case LlvmOp::FAdd:
            case LlvmOp::FSub:
            case LlvmOp::FMul:
            case LlvmOp::FDiv: {
                const LlvmType& rt = mod_.resolveType(*inst.resultType);
                std::string op = (inst.op == LlvmOp::FAdd) ? "add" :
                                 (inst.op == LlvmOp::FSub) ? "sub" :
                                 (inst.op == LlvmOp::FMul) ? "mul" : "div";
                if (rt.kind == LlvmType::Kind::Vector) {
                    bool isF64 = (mod_.resolveType(*rt.elem).kind == LlvmType::Kind::Double);
                    std::string pfx = isF64 ? "f64." : "f32.";
                    auto av = evalValue(ctx, inst.operands[0]);
                    auto bv = evalValue(ctx, inst.operands[1]);
                    auto dst = ctx.valLocals.at(inst.result);
                    for (size_t i = 0; i < dst.size(); ++i) {
                        body << ind << "(local.set " << dst[i] << " (" << pfx << op << " " << av[i] << " " << bv[i] << "))\n";
                    }
                    return;
                }
                bool isF64 = (rt.kind == LlvmType::Kind::Double);
                std::string pfx = isF64 ? "f64." : "f32.";
                auto a = evalValue(ctx, inst.operands[0])[0];
                auto b = evalValue(ctx, inst.operands[1])[0];
                ctx.emitPureScalar(inst.result, "(" + pfx + op + " " + a + " " + b + ")",
                                   ctx.blockIndex.at(bb.label), body, ind);
                return;
            }

            case LlvmOp::FNeg: {
                const LlvmType& rt = mod_.resolveType(*inst.resultType);
                if (rt.kind == LlvmType::Kind::Vector) {
                    bool isF64 = (mod_.resolveType(*rt.elem).kind == LlvmType::Kind::Double);
                    std::string pfx = isF64 ? "f64." : "f32.";
                    auto av = evalValue(ctx, inst.operands[0]);
                    auto dst = ctx.valLocals.at(inst.result);
                    for (size_t i = 0; i < dst.size(); ++i) {
                        body << ind << "(local.set " << dst[i] << " (" << pfx << "neg " << av[i] << "))\n";
                    }
                    return;
                }
                bool isF64 = (rt.kind == LlvmType::Kind::Double);
                std::string pfx = isF64 ? "f64." : "f32.";
                auto a = evalValue(ctx, inst.operands[0])[0];
                ctx.emitPureScalar(inst.result, "(" + pfx + "neg " + a + ")",
                                   ctx.blockIndex.at(bb.label), body, ind);
                return;
            }

            case LlvmOp::ICmp: {
                const LlvmType& t = mod_.resolveType(*inst.operands[0].type);
                uint32_t curBlock = ctx.blockIndex.at(bb.label);
                if (t.kind == LlvmType::Kind::Vector) {
                    const LlvmType& et = mod_.resolveType(*t.elem);
                    auto av = evalValue(ctx, inst.operands[0]);
                    auto bv = evalValue(ctx, inst.operands[1]);
                    auto dst = ctx.valLocals.at(inst.result);
                    bool isSigned = (inst.pred == "slt" || inst.pred == "sle" ||
                                     inst.pred == "sgt" || inst.pred == "sge");
                    std::string op = (inst.pred == "eq")  ? "eq" :
                                     (inst.pred == "ne")  ? "ne" :
                                     (inst.pred == "slt") ? "lt_s" :
                                     (inst.pred == "sle") ? "le_s" :
                                     (inst.pred == "sgt") ? "gt_s" :
                                     (inst.pred == "sge") ? "ge_s" :
                                     (inst.pred == "ult") ? "lt_u" :
                                     (inst.pred == "ule") ? "le_u" :
                                     (inst.pred == "ugt") ? "gt_u" : "ge_u";
                    bool is64 = (et.kind == LlvmType::Kind::Int && et.intBits > 32);
                    std::string pfx = (et.kind == LlvmType::Kind::Ptr) ? "ptr." : (is64 ? "i64." : "i32.");
                    for (size_t i = 0; i < dst.size(); ++i) {
                        std::string a = av[i], b = bv[i];
                        if (et.kind == LlvmType::Kind::Int && !is64 && et.intBits < 32) {
                            a = isSigned ? extendSigned(et, a) : maskUnsigned(et, a);
                            b = isSigned ? extendSigned(et, b) : maskUnsigned(et, b);
                        }
                        body << ind << "(local.set " << dst[i] << " (" << pfx << op << " " << a << " " << b << "))\n";
                    }
                    return;
                }
                if (t.kind == LlvmType::Kind::Int && t.intBits > 64) {
                    auto av = evalValue(ctx, inst.operands[0]);
                    auto bv = evalValue(ctx, inst.operands[1]);
                    std::string alo = ctx.allocTemp("i64"), ahi = ctx.allocTemp("i64");
                    std::string blo = ctx.allocTemp("i64"), bhi = ctx.allocTemp("i64");
                    body << ind << "(local.set " << alo << " " << av[0] << ")\n";
                    body << ind << "(local.set " << ahi << " " << av[1] << ")\n";
                    body << ind << "(local.set " << blo << " " << bv[0] << ")\n";
                    body << ind << "(local.set " << bhi << " " << bv[1] << ")\n";
                    std::string gl = "(local.get " + alo + ")", gh = "(local.get " + ahi + ")";
                    std::string bl = "(local.get " + blo + ")", bh = "(local.get " + bhi + ")";
                    std::string expr;
                    if (inst.pred == "eq") {
                        expr = "(i32.and (i64.eq " + gl + " " + bl + ") (i64.eq " + gh + " " + bh + "))";
                    } else if (inst.pred == "ne") {
                        expr = "(i32.or (i64.ne " + gl + " " + bl + ") (i64.ne " + gh + " " + bh + "))";
                    } else {
                        std::string hiOp = (inst.pred == "slt" || inst.pred == "sle") ? "i64.lt_s" :
                                           (inst.pred == "sgt" || inst.pred == "sge") ? "i64.gt_s" :
                                           (inst.pred == "ult" || inst.pred == "ule") ? "i64.lt_u" : "i64.gt_u";
                        std::string loOp = (inst.pred == "slt" || inst.pred == "ult") ? "i64.lt_u" :
                                           (inst.pred == "sle" || inst.pred == "ule") ? "i64.le_u" :
                                           (inst.pred == "sgt" || inst.pred == "ugt") ? "i64.gt_u" : "i64.ge_u";
                        expr = "(i32.or (" + hiOp + " " + gh + " " + bh + ") (i32.and (i64.eq " + gh + " " + bh + ") (" + loOp + " " + gl + " " + bl + ")))";
                    }
                    ctx.emitPureScalar(inst.result, expr, curBlock, body, ind);
                    return;
                }
                if (t.kind == LlvmType::Kind::Ptr) {
                    auto a = evalValue(ctx, inst.operands[0]);
                    auto b = evalValue(ctx, inst.operands[1]);
                    std::string expr;
                    if (inst.pred == "eq" && b[0] == "(ptr.null)") {
                        expr = "(ptr.is_null " + a[0] + ")";
                    } else if (inst.pred == "ne" && b[0] == "(ptr.null)") {
                        expr = "(i32.eqz (ptr.is_null " + a[0] + "))";
                    } else if (inst.pred == "eq") {
                        expr = "(ptr.eq " + a[0] + " " + b[0] + ")";
                    } else if (inst.pred == "ne") {
                        expr = "(ptr.ne " + a[0] + " " + b[0] + ")";
                    } else {
                        std::string op = (inst.pred == "ult") ? "i32.lt_u" :
                                         (inst.pred == "ule") ? "i32.le_u" :
                                         (inst.pred == "ugt") ? "i32.gt_u" :
                                         (inst.pred == "uge") ? "i32.ge_u" :
                                         (inst.pred == "slt") ? "i32.lt_s" :
                                         (inst.pred == "sle") ? "i32.le_s" :
                                         (inst.pred == "sgt") ? "i32.gt_s" : "i32.ge_s";
                        expr = "(" + op + " (ptr.to_i32 " + a[0] + ") (ptr.to_i32 " + b[0] + "))";
                    }
                    ctx.emitPureScalar(inst.result, expr, curBlock, body, ind);
                    return;
                }

                bool is64 = (t.intBits > 32);
                std::string pfx = is64 ? "i64." : "i32.";
                std::string a = evalValue(ctx, inst.operands[0])[0];
                std::string b = evalValue(ctx, inst.operands[1])[0];
                bool isSigned = (inst.pred == "slt" || inst.pred == "sle" ||
                                 inst.pred == "sgt" || inst.pred == "sge");
                if (!is64 && t.intBits < 32) {
                    a = isSigned ? extendSigned(t, a) : maskUnsigned(t, a);
                    b = isSigned ? extendSigned(t, b) : maskUnsigned(t, b);
                }
                std::string op = (inst.pred == "eq")  ? "eq" :
                                 (inst.pred == "ne")  ? "ne" :
                                 (inst.pred == "slt") ? "lt_s" :
                                 (inst.pred == "sle") ? "le_s" :
                                 (inst.pred == "sgt") ? "gt_s" :
                                 (inst.pred == "sge") ? "ge_s" :
                                 (inst.pred == "ult") ? "lt_u" :
                                 (inst.pred == "ule") ? "le_u" :
                                 (inst.pred == "ugt") ? "gt_u" : "ge_u";
                std::string expr;
                if (inst.pred == "eq" && !is64 && b == "(i32.const 0)") {
                    expr = "(i32.eqz " + a + ")";
                } else if (inst.pred == "eq" && is64 && b == "(i64.const 0)") {
                    expr = "(i64.eqz " + a + ")";
                } else {
                    expr = "(" + pfx + op + " " + a + " " + b + ")";
                }
                ctx.emitPureScalar(inst.result, expr, curBlock, body, ind);
                return;
            }

            case LlvmOp::FCmp: {
                bool isF64 = (inst.operands[0].type->kind == LlvmType::Kind::Double);
                std::string pfx = isF64 ? "f64." : "f32.";
                auto a = evalValue(ctx, inst.operands[0])[0];
                auto b = evalValue(ctx, inst.operands[1])[0];
                std::string op = (inst.pred == "oeq" || inst.pred == "ueq") ? "eq" :
                                 (inst.pred == "one" || inst.pred == "une") ? "ne" :
                                 (inst.pred == "olt" || inst.pred == "ult") ? "lt" :
                                 (inst.pred == "ole" || inst.pred == "ule") ? "le" :
                                 (inst.pred == "ogt" || inst.pred == "ugt") ? "gt" : "ge";
                ctx.emitPureScalar(inst.result, "(" + pfx + op + " " + a + " " + b + ")",
                                   ctx.blockIndex.at(bb.label), body, ind);
                return;
            }

            case LlvmOp::Trunc: {
                const LlvmType& srcT = mod_.resolveType(*inst.operands[0].type);
                const LlvmType& dstT = mod_.resolveType(*inst.resultType);
                if (srcT.kind == LlvmType::Kind::Vector && dstT.kind == LlvmType::Kind::Vector) {
                    const LlvmType& se = mod_.resolveType(*srcT.elem);
                    const LlvmType& de = mod_.resolveType(*dstT.elem);
                    auto sv = evalValue(ctx, inst.operands[0]);
                    auto dst = ctx.valLocals.at(inst.result);
                    for (size_t i = 0; i < dst.size(); ++i) {
                        std::string v = sv[i];
                        if (se.intBits > 32 && de.intBits <= 32) v = foldWrapI64(v);
                        v = maskUnsigned(de, v);
                        body << ind << "(local.set " << dst[i] << " " << v << ")\n";
                    }
                    return;
                }
                std::string v = evalValue(ctx, inst.operands[0])[0];
                if (srcT.intBits > 32 && dstT.intBits <= 32) {
                    v = foldWrapI64(v);
                }
                v = maskUnsigned(dstT, v);
                ctx.emitPureScalar(inst.result, v, ctx.blockIndex.at(bb.label), body, ind);
                return;
            }

            case LlvmOp::ZExt: {
                const LlvmType& srcT = mod_.resolveType(*inst.operands[0].type);
                const LlvmType& dstT = mod_.resolveType(*inst.resultType);
                if (srcT.kind == LlvmType::Kind::Vector && dstT.kind == LlvmType::Kind::Vector) {
                    const LlvmType& se = mod_.resolveType(*srcT.elem);
                    const LlvmType& de = mod_.resolveType(*dstT.elem);
                    auto sv = evalValue(ctx, inst.operands[0]);
                    auto dst = ctx.valLocals.at(inst.result);
                    for (size_t i = 0; i < dst.size(); ++i) {
                        std::string v = maskUnsigned(se, sv[i]);
                        if (se.intBits <= 32 && de.intBits > 32) v = "(i64.extend_i32_u " + v + ")";
                        body << ind << "(local.set " << dst[i] << " " << v << ")\n";
                    }
                    return;
                }
                std::string v = maskUnsigned(srcT, evalValue(ctx, inst.operands[0])[0]);
                if (srcT.intBits <= 32 && dstT.intBits > 32) {
                    v = "(i64.extend_i32_u " + v + ")";
                }
                if (dstT.intBits > 64) {
                    auto dst = ctx.valLocals.at(inst.result);
                    body << ind << "(local.set " << dst[0] << " " << v << ")\n";
                    body << ind << "(local.set " << dst[1] << " (i64.const 0))\n";
                    return;
                }
                ctx.emitPureScalar(inst.result, v, ctx.blockIndex.at(bb.label), body, ind);
                return;
            }

            case LlvmOp::SExt: {
                const LlvmType& srcT = mod_.resolveType(*inst.operands[0].type);
                const LlvmType& dstT = mod_.resolveType(*inst.resultType);
                if (srcT.kind == LlvmType::Kind::Vector && dstT.kind == LlvmType::Kind::Vector) {
                    const LlvmType& se = mod_.resolveType(*srcT.elem);
                    const LlvmType& de = mod_.resolveType(*dstT.elem);
                    auto sv = evalValue(ctx, inst.operands[0]);
                    auto dst = ctx.valLocals.at(inst.result);
                    for (size_t i = 0; i < dst.size(); ++i) {
                        std::string v = extendSigned(se, sv[i]);
                        if (se.intBits <= 32 && de.intBits > 32) v = "(i64.extend_i32_s " + v + ")";
                        body << ind << "(local.set " << dst[i] << " " << v << ")\n";
                    }
                    return;
                }
                std::string v = extendSigned(srcT, evalValue(ctx, inst.operands[0])[0]);
                if (srcT.intBits <= 32 && dstT.intBits > 32) {
                    v = "(i64.extend_i32_s " + v + ")";
                }
                if (dstT.intBits > 64) {
                    auto dst = ctx.valLocals.at(inst.result);
                    body << ind << "(local.set " << dst[0] << " " << v << ")\n";
                    body << ind << "(local.set " << dst[1] << " (i64.shr_s (local.get " << dst[0] << ") (i64.const 63)))\n";
                    return;
                }
                ctx.emitPureScalar(inst.result, v, ctx.blockIndex.at(bb.label), body, ind);
                return;
            }

            case LlvmOp::SIToFP:
            case LlvmOp::UIToFP: {
                const LlvmType& srcT = mod_.resolveType(*inst.operands[0].type);
                bool dstF64 = (inst.resultType->kind == LlvmType::Kind::Double);
                bool src64 = (srcT.intBits > 32);
                bool isSigned = (inst.op == LlvmOp::SIToFP);
                std::string v = evalValue(ctx, inst.operands[0])[0];
                if (!src64) v = isSigned ? extendSigned(srcT, v) : maskUnsigned(srcT, v);
                std::string op = std::string(dstF64 ? "f64" : "f32") + ".convert_" +
                                 (src64 ? "i64_" : "i32_") + (isSigned ? "s" : "u");
                ctx.emitPureScalar(inst.result, "(" + op + " " + v + ")",
                                   ctx.blockIndex.at(bb.label), body, ind);
                return;
            }

            case LlvmOp::FPToSI:
            case LlvmOp::FPToUI: {
                bool srcF64 = (inst.operands[0].type->kind == LlvmType::Kind::Double);
                bool dst64 = (inst.resultType->intBits > 32);
                bool isSigned = (inst.op == LlvmOp::FPToSI);
                std::string v = evalValue(ctx, inst.operands[0])[0];
                std::string op = std::string(dst64 ? "i64" : "i32") + ".trunc_" +
                                 (srcF64 ? "f64_" : "f32_") + (isSigned ? "s" : "u");
                body << ind << "(local.set " << ctx.valLocals.at(inst.result)[0]
                     << " (" << op << " " << v << "))\n";
                return;
            }

            case LlvmOp::FPExt: {
                auto v = evalValue(ctx, inst.operands[0])[0];
                ctx.emitPureScalar(inst.result, "(f64.promote_f32 " + v + ")",
                                   ctx.blockIndex.at(bb.label), body, ind);
                return;
            }

            case LlvmOp::FPTrunc: {
                auto v = evalValue(ctx, inst.operands[0])[0];
                ctx.emitPureScalar(inst.result, "(f32.demote_f64 " + v + ")",
                                   ctx.blockIndex.at(bb.label), body, ind);
                return;
            }

            case LlvmOp::PtrToInt: {
                std::string packed = "(ptr.to_i32 " + evalValue(ctx, inst.operands[0])[0] + ")";
                if (inst.resultType->intBits > 32) {
                    packed = "(i64.extend_i32_u " + packed + ")";
                }
                ctx.emitPureScalar(inst.result, packed, ctx.blockIndex.at(bb.label), body, ind);
                return;
            }

            case LlvmOp::IntToPtr: {
                auto v = evalValue(ctx, inst.operands[0])[0];
                std::string expr = (inst.operands[0].type->intBits > 32)
                    ? "(ptr.from_i32 " + foldWrapI64(v) + ")"
                    : "(ptr.from_i32 " + v + ")";
                ctx.emitPureScalar(inst.result, expr, ctx.blockIndex.at(bb.label), body, ind);
                return;
            }

            case LlvmOp::BitCast: {
                const LlvmType& srcT = mod_.resolveType(*inst.operands[0].type);
                const LlvmType& dstT = mod_.resolveType(*inst.resultType);
                auto src = evalValue(ctx, inst.operands[0]);
                auto dst = ctx.valLocals.at(inst.result);
                if (srcT.kind == LlvmType::Kind::Int && srcT.intBits == 32 && dstT.kind == LlvmType::Kind::Float) {
                    body << ind << "(local.set " << dst[0] << " (f32.reinterpret_i32 " << src[0] << "))\n";
                } else if (srcT.kind == LlvmType::Kind::Float && dstT.kind == LlvmType::Kind::Int && dstT.intBits == 32) {
                    body << ind << "(local.set " << dst[0] << " (i32.reinterpret_f32 " << src[0] << "))\n";
                } else if (srcT.kind == LlvmType::Kind::Int && srcT.intBits == 64 && dstT.kind == LlvmType::Kind::Double) {
                    body << ind << "(local.set " << dst[0] << " (f64.reinterpret_i64 " << src[0] << "))\n";
                } else if (srcT.kind == LlvmType::Kind::Double && dstT.kind == LlvmType::Kind::Int && dstT.intBits == 64) {
                    body << ind << "(local.set " << dst[0] << " (i64.reinterpret_f64 " << src[0] << "))\n";
                } else {
                    for (size_t i = 0; i < dst.size() && i < src.size(); ++i) {
                        body << ind << "(local.set " << dst[i] << " " << src[i] << ")\n";
                    }
                }
                return;
            }

            case LlvmOp::Freeze: {
                auto src = evalValue(ctx, inst.operands[0]);
                auto dst = ctx.valLocals.at(inst.result);
                for (size_t i = 0; i < dst.size(); ++i) {
                    body << ind << "(local.set " << dst[i] << " " << src[i] << ")\n";
                }
                return;
            }

            case LlvmOp::Select: {
                if (ctx.getUseCount(inst.result) == 0) return;
                uint32_t curBlock = ctx.blockIndex.at(bb.label);
                auto conds = evalValue(ctx, inst.operands[0]);
                auto tv = evalValue(ctx, inst.operands[1]);
                auto fv = evalValue(ctx, inst.operands[2]);
                auto dst = ctx.valLocals.at(inst.result);
                if (dst.size() == 1) {
                    std::string expr = "(select " + tv[0] + " " + fv[0] + " " + conds[0] + ")";
                    ctx.emitPureScalar(inst.result, expr, curBlock, body, ind);
                    return;
                }
                if (conds.size() == dst.size()) {
                    // Vector lane-wise select (<N x i1> condition)
                    for (size_t i = 0; i < dst.size(); ++i) {
                        body << ind << "(local.set " << dst[i] << " (select " << tv[i] << " " << fv[i]
                             << " " << conds[i] << "))\n";
                    }
                    return;
                }
                std::string condExpr = conds[0];
                if (!isCheapAtomExpr(condExpr)) {
                    std::string tc = ctx.allocTemp("i32");
                    body << ind << "(local.set " << tc << " " << condExpr << ")\n";
                    condExpr = "(local.get " + tc + ")";
                }
                for (size_t i = 0; i < dst.size(); ++i) {
                    body << ind << "(local.set " << dst[i] << " (select " << tv[i] << " " << fv[i]
                         << " " << condExpr << "))\n";
                }
                return;
            }

            case LlvmOp::ExtractElement: {
                if (ctx.getUseCount(inst.result) == 0) return;
                const LlvmType& vecT = mod_.resolveType(*inst.operands[0].type);
                auto vv = evalValue(ctx, inst.operands[0]);
                auto dst = ctx.valLocals.at(inst.result);
                size_t elemSlots = dst.size();
                if (auto cidx = constIntValue(inst.operands[1]);
                    cidx && *cidx >= 0 && static_cast<uint64_t>(*cidx) < vecT.arrayLen) {
                    size_t start = static_cast<size_t>(*cidx) * elemSlots;
                    for (size_t s = 0; s < elemSlots; ++s) {
                        body << ind << "(local.set " << dst[s] << " " << vv[start + s] << ")\n";
                    }
                    return;
                }
                std::string idxExpr = evalValue(ctx, inst.operands[1])[0];
                if (inst.operands[1].type->intBits > 32) idxExpr = foldWrapI64(idxExpr);
                std::string tidx = ctx.allocTemp("i32");
                body << ind << "(local.set " << tidx << " " << idxExpr << ")\n";
                for (size_t s = 0; s < elemSlots; ++s) {
                    body << ind << "(local.set " << dst[s] << " " << vv[s] << ")\n";
                    for (uint64_t lane = 1; lane < vecT.arrayLen; ++lane) {
                        body << ind << "(local.set " << dst[s] << " (select " << vv[lane * elemSlots + s]
                             << " (local.get " << dst[s] << ") (i32.eq (local.get " << tidx
                             << ") (i32.const " << lane << "))))\n";
                    }
                }
                return;
            }

            case LlvmOp::InsertElement: {
                const LlvmType& vecT = mod_.resolveType(*inst.operands[0].type);
                auto vv = evalValue(ctx, inst.operands[0]);
                auto ev = evalValue(ctx, inst.operands[1]);
                auto dst = ctx.valLocals.at(inst.result);
                size_t elemSlots = ev.size();
                if (auto cidx = constIntValue(inst.operands[2]);
                    cidx && *cidx >= 0 && static_cast<uint64_t>(*cidx) < vecT.arrayLen) {
                    size_t start = static_cast<size_t>(*cidx) * elemSlots;
                    for (size_t i = 0; i < dst.size(); ++i) {
                        if (i >= start && i < start + elemSlots) {
                            body << ind << "(local.set " << dst[i] << " " << ev[i - start] << ")\n";
                        } else {
                            body << ind << "(local.set " << dst[i] << " " << vv[i] << ")\n";
                        }
                    }
                    return;
                }
                std::string idxExpr = evalValue(ctx, inst.operands[2])[0];
                if (inst.operands[2].type->intBits > 32) idxExpr = foldWrapI64(idxExpr);
                std::string tidx = ctx.allocTemp("i32");
                body << ind << "(local.set " << tidx << " " << idxExpr << ")\n";
                for (uint64_t lane = 0; lane < vecT.arrayLen; ++lane) {
                    for (size_t s = 0; s < elemSlots; ++s) {
                        size_t i = lane * elemSlots + s;
                        body << ind << "(local.set " << dst[i] << " (select " << ev[s] << " " << vv[i]
                             << " (i32.eq (local.get " << tidx << ") (i32.const " << lane << "))))\n";
                    }
                }
                return;
            }

            case LlvmOp::ShuffleVector: {
                const LlvmType& v1T = mod_.resolveType(*inst.operands[0].type);
                const LlvmType& outT = mod_.resolveType(*inst.resultType);
                auto v1 = evalValue(ctx, inst.operands[0]);
                auto v2 = evalValue(ctx, inst.operands[1]);
                auto dst = ctx.valLocals.at(inst.result);
                auto elemSlotTypes = flattenType(*outT.elem);
                size_t elemSlots = elemSlotTypes.size();
                uint64_t n1 = v1T.arrayLen;
                for (size_t lane = 0; lane < inst.shuffleMask.size() && lane < outT.arrayLen; ++lane) {
                    int32_t m = inst.shuffleMask[lane];
                    for (size_t s = 0; s < elemSlots; ++s) {
                        std::string val;
                        if (m < 0) {
                            const auto& st = elemSlotTypes[s];
                            val = (st == "i64") ? "(i64.const 0)" :
                                  (st == "f32") ? "(f32.const 0.0)" :
                                  (st == "f64") ? "(f64.const 0.0)" :
                                  (st == "ptr") ? "(ptr.null)" : "(i32.const 0)";
                        } else if (static_cast<uint64_t>(m) < n1) {
                            val = v1[static_cast<size_t>(m) * elemSlots + s];
                        } else {
                            val = v2[(static_cast<size_t>(m) - n1) * elemSlots + s];
                        }
                        body << ind << "(local.set " << dst[lane * elemSlots + s] << " " << val << ")\n";
                    }
                }
                return;
            }

            case LlvmOp::ExtractValue: {
                if (ctx.getUseCount(inst.result) == 0) return;
                auto agg = evalValue(ctx, inst.operands[0]);
                auto [start, count] = aggregateSlotRange(*inst.operands[0].type, inst.aggIndices);
                std::vector<std::string> sliced(agg.begin() + start, agg.begin() + start + count);
                bool allAliasable = true;
                for (const auto& s : sliced) {
                    if (!ctx.canAliasCrossBlock(s)) { allAliasable = false; break; }
                }
                if (allAliasable) {
                    ctx.inlineExprs[inst.result] = std::move(sliced);
                    return;
                }
                auto dst = ctx.valLocals.at(inst.result);
                for (size_t i = 0; i < count; ++i) {
                    body << ind << "(local.set " << dst[i] << " " << sliced[i] << ")\n";
                }
                return;
            }

            case LlvmOp::InsertValue: {
                auto agg = evalValue(ctx, inst.operands[0]);
                auto elem = evalValue(ctx, inst.operands[1]);
                auto dst = ctx.valLocals.at(inst.result);
                auto [start, count] = aggregateSlotRange(*inst.operands[0].type, inst.aggIndices);
                for (size_t i = 0; i < dst.size(); ++i) {
                    if (i >= start && i < start + count) {
                        body << ind << "(local.set " << dst[i] << " " << elem[i - start] << ")\n";
                    } else {
                        body << ind << "(local.set " << dst[i] << " " << agg[i] << ")\n";
                    }
                }
                return;
            }

            case LlvmOp::Call:
                emitCall(ctx, inst, body, ind);
                return;

            case LlvmOp::Ret: {
                if (inst.operands.empty()) {
                    if (ctx.frameSize > 0) {
                        body << ind << "(ptr.frame_free (local.get $__frame))\n";
                    }
                    body << ind << "(return)\n";
                } else {
                    auto vals = evalValue(ctx, inst.operands[0]);
                    if (ctx.frameSize > 0) {
                        auto rtypes = flattenType(*ctx.fn.retType);
                        std::vector<std::string> retExprs;
                        retExprs.reserve(vals.size());
                        for (size_t i = 0; i < vals.size(); ++i) {
                            if (isCheapAtomExpr(vals[i]) && vals[i] != "(local.get $__frame)") {
                                retExprs.push_back(vals[i]);
                            } else {
                                std::string rt = ctx.allocTemp(rtypes[i]);
                                body << ind << "(local.set " << rt << " " << vals[i] << ")\n";
                                retExprs.push_back("(local.get " + rt + ")");
                            }
                        }
                        body << ind << "(ptr.frame_free (local.get $__frame))\n";
                        body << ind << "(return";
                        for (const auto& re : retExprs) body << " " << re;
                        body << ")\n";
                    } else {
                        body << ind << "(return";
                        for (const auto& v : vals) body << " " << v;
                        body << ")\n";
                    }
                }
                return;
            }

            case LlvmOp::Br: {
                if (ctx.structuredCfg) {
                    if (inst.falseLabel.empty()) {
                        emitStructuredJump(ctx, bb.label, inst.trueLabel, true, body, ind);
                    } else {
                        auto cond = evalValue(ctx, inst.operands[0])[0];
                        int32_t tPos = ctx.rpoPos[ctx.blockIndex.at(inst.trueLabel)];
                        int32_t fPos = ctx.rpoPos[ctx.blockIndex.at(inst.falseLabel)];
                        bool tFall = (tPos == static_cast<int32_t>(ctx.curRpoPos) + 1);
                        bool fFall = (fPos == static_cast<int32_t>(ctx.curRpoPos) + 1);
                        bool tPhi = hasPhiCopies(ctx, bb.label, inst.trueLabel);
                        bool fPhi = hasPhiCopies(ctx, bb.label, inst.falseLabel);

                        if (fFall && !fPhi) {
                            if (!tPhi) {
                                body << ind << "(br_if " << structuredTargetLabel(ctx, inst.trueLabel)
                                     << " " << cond << ")\n";
                            } else {
                                body << ind << "(if " << cond << " (then\n";
                                emitStructuredJump(ctx, bb.label, inst.trueLabel, false, body, ind + "  ");
                                body << ind << "))\n";
                            }
                        } else if (tFall && !tPhi) {
                            std::string negCond = "(i32.eqz " + cond + ")";
                            if (!fPhi) {
                                body << ind << "(br_if " << structuredTargetLabel(ctx, inst.falseLabel)
                                     << " " << negCond << ")\n";
                            } else {
                                body << ind << "(if " << negCond << " (then\n";
                                emitStructuredJump(ctx, bb.label, inst.falseLabel, false, body, ind + "  ");
                                body << ind << "))\n";
                            }
                        } else {
                            body << ind << "(if " << cond << "\n";
                            body << ind << "  (then\n";
                            emitStructuredJump(ctx, bb.label, inst.trueLabel, true, body, ind + "    ");
                            body << ind << "  )\n";
                            body << ind << "  (else\n";
                            emitStructuredJump(ctx, bb.label, inst.falseLabel, true, body, ind + "    ");
                            body << ind << "  ))\n";
                        }
                    }
                    return;
                }
                if (inst.falseLabel.empty()) {
                    emitPhiCopies(ctx, bb.label, inst.trueLabel, body, ind);
                    body << ind << "(local.set $__bb (i32.const " << ctx.blockIndex.at(inst.trueLabel) << "))\n";
                    body << ind << "(br $__dispatch)\n";
                } else {
                    auto cond = evalValue(ctx, inst.operands[0])[0];
                    body << ind << "(if " << cond << "\n";
                    body << ind << "  (then\n";
                    emitPhiCopies(ctx, bb.label, inst.trueLabel, body, ind + "    ");
                    body << ind << "    (local.set $__bb (i32.const " << ctx.blockIndex.at(inst.trueLabel) << "))\n";
                    body << ind << "    (br $__dispatch))\n";
                    body << ind << "  (else\n";
                    emitPhiCopies(ctx, bb.label, inst.falseLabel, body, ind + "    ");
                    body << ind << "    (local.set $__bb (i32.const " << ctx.blockIndex.at(inst.falseLabel) << "))\n";
                    body << ind << "    (br $__dispatch)))\n";
                }
                return;
            }

            case LlvmOp::Switch: {
                const LlvmType& swTy = mod_.resolveType(*inst.operands[0].type);
                bool is64 = (swTy.intBits > 32);
                std::string v = evalValue(ctx, inst.operands[0])[0];
                if (!is64) v = maskUnsigned(swTy, v);

                if (ctx.structuredCfg && ctx.brTableSwitchBlocks.count(ctx.blockIndex.at(bb.label))) {
                    int64_t maxCase = 0;
                    for (const auto& [cv, _] : inst.switchCases) {
                        if (cv > maxCase) maxCase = cv;
                    }
                    std::string defLbl = structuredTargetLabel(ctx, inst.trueLabel);
                    std::vector<std::string> table(static_cast<size_t>(maxCase) + 1, defLbl);
                    for (const auto& [cv, target] : inst.switchCases) {
                        table[static_cast<size_t>(cv)] = structuredTargetLabel(ctx, target);
                    }
                    body << ind << "(br_table";
                    for (const auto& lbl : table) body << " " << lbl;
                    body << " " << defLbl << " " << v << ")\n";
                    return;
                }

                std::string tvExpr = v;
                if (!isCheapAtomExpr(v)) {
                    std::string tv = ctx.allocTemp(is64 ? "i64" : "i32");
                    body << ind << "(local.set " << tv << " " << v << ")\n";
                    tvExpr = "(local.get " + tv + ")";
                }
                for (const auto& [caseVal, target] : inst.switchCases) {
                    std::string cmp = is64
                        ? "(i64.eq " + tvExpr + " (i64.const " + std::to_string(caseVal) + "))"
                        : "(i32.eq " + tvExpr + " (i32.const " + std::to_string(static_cast<int32_t>(caseVal)) + "))";
                    body << ind << "(if " << cmp << " (then\n";
                    if (ctx.structuredCfg) {
                        emitStructuredJump(ctx, bb.label, target, false, body, ind + "  ");
                    } else {
                        emitPhiCopies(ctx, bb.label, target, body, ind + "  ");
                        body << ind << "  (local.set $__bb (i32.const " << ctx.blockIndex.at(target) << "))\n";
                        body << ind << "  (br $__dispatch)\n";
                    }
                    body << ind << "))\n";
                }
                if (ctx.structuredCfg) {
                    emitStructuredJump(ctx, bb.label, inst.trueLabel, true, body, ind);
                } else {
                    emitPhiCopies(ctx, bb.label, inst.trueLabel, body, ind);
                    body << ind << "(local.set $__bb (i32.const " << ctx.blockIndex.at(inst.trueLabel) << "))\n";
                    body << ind << "(br $__dispatch)\n";
                }
                return;
            }

            case LlvmOp::Unreachable:
                body << ind << "(unreachable)\n";
                return;

            default:
                throw CompileError("llvm2wat: unhandled instruction op in @" + ctx.fn.name);
        }
    }

    // Attempt to emit a multi-block function using Stackifier structured CFG lowering.
    // Returns false if the CFG is irreducible (caller falls back to $__dispatch).
    bool tryEmitStructuredCfg(FuncCtx& ctx, std::ostringstream& body) {
        const auto& blocks = ctx.fn.blocks;
        size_t N = blocks.size();
        if (N <= 1) return false;

        // 1. Build successor lists
        std::vector<std::vector<uint32_t>> succs(N);
        auto addSucc = [&](size_t u, const std::string& lbl) {
            auto it = ctx.blockIndex.find(lbl);
            if (it == ctx.blockIndex.end()) return;
            uint32_t v = it->second;
            if (std::find(succs[u].begin(), succs[u].end(), v) == succs[u].end()) {
                succs[u].push_back(v);
            }
        };
        for (size_t i = 0; i < N; ++i) {
            if (blocks[i].insts.empty()) continue;
            const auto& term = blocks[i].insts.back();
            if (term.op == LlvmOp::Br) {
                addSucc(i, term.trueLabel);
                if (!term.falseLabel.empty()) addSucc(i, term.falseLabel);
            } else if (term.op == LlvmOp::Switch) {
                addSucc(i, term.trueLabel);
                for (const auto& [_, tgt] : term.switchCases) addSucc(i, tgt);
            }
        }

        // 2. Initial DFS post-order -> RPO of reachable blocks
        std::vector<uint8_t> visited(N, 0);
        std::vector<uint32_t> postOrder;
        auto dfs1 = [&](auto& self, uint32_t u) -> void {
            visited[u] = 1;
            for (uint32_t v : succs[u]) {
                if (!visited[v]) self(self, v);
            }
            postOrder.push_back(u);
        };
        dfs1(dfs1, 0);
        std::vector<uint32_t> order(postOrder.rbegin(), postOrder.rend());
        size_t M = order.size();
        std::vector<int32_t> pos(N, -1);
        for (size_t i = 0; i < M; ++i) pos[order[i]] = static_cast<int32_t>(i);

        // Build predecessor lists on reachable blocks
        std::vector<std::vector<uint32_t>> preds(N);
        for (uint32_t u : order) {
            for (uint32_t v : succs[u]) {
                if (pos[v] >= 0) preds[v].push_back(u);
            }
        }

        // 3. Compute dominators on reachable blocks (indexed by initial RPO pos 0..M-1)
        std::vector<std::vector<uint8_t>> dom(M, std::vector<uint8_t>(M, 1));
        std::fill(dom[0].begin(), dom[0].end(), 0);
        dom[0][0] = 1;
        bool domChanged = true;
        while (domChanged) {
            domChanged = false;
            for (size_t p = 1; p < M; ++p) {
                uint32_t u = order[p];
                std::vector<uint8_t> nd(M, 1);
                for (uint32_t pr : preds[u]) {
                    int32_t pp = pos[pr];
                    for (size_t k = 0; k < M; ++k) nd[k] = nd[k] & dom[pp][k];
                }
                nd[p] = 1;
                if (nd != dom[p]) {
                    dom[p] = std::move(nd);
                    domChanged = true;
                }
            }
        }
        auto dominates = [&](uint32_t a, uint32_t b) -> bool {
            return dom[pos[b]][pos[a]] != 0;
        };

        // 4. Identify back-edges, verify reducibility, and compute natural loops
        std::unordered_map<uint32_t, std::unordered_set<uint32_t>> loopBodies;
        for (uint32_t u : order) {
            for (uint32_t v : succs[u]) {
                if (pos[v] <= pos[u]) {
                    if (!dominates(v, u)) return false; // irreducible CFG -> fallback
                    auto& lbody = loopBodies[v];
                    lbody.insert(v);
                    if (u != v && lbody.insert(u).second) {
                        std::vector<uint32_t> wl = {u};
                        while (!wl.empty()) {
                            uint32_t cur = wl.back();
                            wl.pop_back();
                            for (uint32_t pr : preds[cur]) {
                                if (lbody.insert(pr).second) wl.push_back(pr);
                            }
                        }
                    }
                }
            }
        }

        // 5. Loop-aware RPO so natural loop bodies are contiguous and cold/unreachable
        //    blocks are placed late (allowing hot paths to fall through).
        std::vector<uint32_t> loopDepth(N, 0);
        for (const auto& [hdr, lbody] : loopBodies) {
            for (uint32_t b : lbody) loopDepth[b]++;
        }
        auto isColdBlock = [&](uint32_t b) -> bool {
            return !blocks[b].insts.empty() && blocks[b].insts.back().op == LlvmOp::Unreachable;
        };

        std::fill(visited.begin(), visited.end(), 0);
        postOrder.clear();
        auto inEnclosing = [&](uint32_t b, int32_t encHdr) -> bool {
            return encHdr < 0 || loopBodies[static_cast<uint32_t>(encHdr)].count(b) > 0;
        };
        auto dfs2 = [&](auto& self, uint32_t u, int32_t encHdr) -> void {
            visited[u] = 1;
            if (loopBodies.count(u) && static_cast<int32_t>(u) != encHdr) {
                const auto& myBody = loopBodies[u];
                // Visit all exit targets of this loop (within encHdr) FIRST so they
                // finish earlier in post-order and appear AFTER the entire loop in RPO.
                std::vector<uint32_t> exits;
                std::unordered_set<uint32_t> exitSeen;
                for (uint32_t b : myBody) {
                    for (uint32_t v : succs[b]) {
                        if (!myBody.count(v) && inEnclosing(v, encHdr) && !visited[v] &&
                            exitSeen.insert(v).second) {
                            exits.push_back(v);
                        }
                    }
                }
                std::stable_sort(exits.begin(), exits.end(), [&](uint32_t a, uint32_t b) {
                    bool ca = isColdBlock(a), cb = isColdBlock(b);
                    if (ca != cb) return ca && !cb;
                    return false;
                });
                for (uint32_t ex : exits) {
                    if (!visited[ex]) self(self, ex, encHdr);
                }
                // Now traverse strictly inside this loop body
                std::vector<uint32_t> innerSuccs;
                for (uint32_t v : succs[u]) {
                    if (myBody.count(v) && !visited[v]) innerSuccs.push_back(v);
                }
                std::stable_sort(innerSuccs.begin(), innerSuccs.end(), [&](uint32_t a, uint32_t b) {
                    if (loopDepth[a] != loopDepth[b]) return loopDepth[a] < loopDepth[b];
                    bool ca = isColdBlock(a), cb = isColdBlock(b);
                    if (ca != cb) return ca && !cb;
                    return false;
                });
                for (uint32_t v : innerSuccs) {
                    if (!visited[v]) self(self, v, static_cast<int32_t>(u));
                }
            } else {
                std::vector<uint32_t> sortedSuccs;
                for (uint32_t v : succs[u]) {
                    if (inEnclosing(v, encHdr)) sortedSuccs.push_back(v);
                }
                std::stable_sort(sortedSuccs.begin(), sortedSuccs.end(), [&](uint32_t a, uint32_t b) {
                    if (loopDepth[a] != loopDepth[b]) return loopDepth[a] < loopDepth[b];
                    bool ca = isColdBlock(a), cb = isColdBlock(b);
                    if (ca != cb) return ca && !cb;
                    return false;
                });
                for (uint32_t v : sortedSuccs) {
                    if (!visited[v]) self(self, v, encHdr);
                }
            }
            postOrder.push_back(u);
        };
        dfs2(dfs2, 0, -1);
        order.assign(postOrder.rbegin(), postOrder.rend());
        M = order.size();
        pos.assign(N, -1);
        for (size_t i = 0; i < M; ++i) pos[order[i]] = static_cast<int32_t>(i);

        // Verify back-edges and loop contiguity in final RPO
        std::vector<int32_t> loopEnd(M, -1);
        for (const auto& [hdr, lbody] : loopBodies) {
            int32_t hPos = pos[hdr];
            int32_t maxPos = hPos;
            for (uint32_t b : lbody) {
                if (pos[b] < hPos) return false;
                if (pos[b] > maxPos) maxPos = pos[b];
            }
            for (int32_t p = hPos; p <= maxPos; ++p) {
                if (!lbody.count(order[p])) return false; // non-contiguous loop -> fallback
            }
            loopEnd[hPos] = maxPos;
        }
        for (uint32_t u : order) {
            for (uint32_t v : succs[u]) {
                if (pos[v] <= pos[u] && loopEnd[pos[v]] < pos[u]) return false;
            }
        }

        // 6. Compute forward (block $__blk_<e>) scopes [blockStart[e], e)
        std::vector<int32_t> blockStart(M, -1);
        auto requireBlock = [&](int32_t fromPos, int32_t toPos) {
            if (blockStart[toPos] < 0 || fromPos < blockStart[toPos]) {
                blockStart[toPos] = fromPos;
            }
        };

        std::unordered_set<uint32_t> brTableBlocks;
        for (size_t p = 0; p < M; ++p) {
            uint32_t u = order[p];
            bool isSwitch = !blocks[u].insts.empty() && blocks[u].insts.back().op == LlvmOp::Switch;
            if (isSwitch) {
                if (canUseBrTable(ctx, blocks[u], blocks[u].insts.back())) {
                    brTableBlocks.insert(u);
                }
            }
            for (uint32_t v : succs[u]) {
                int32_t vp = pos[v];
                if (vp > static_cast<int32_t>(p) + 1 || (isSwitch && vp > static_cast<int32_t>(p))) {
                    requireBlock(static_cast<int32_t>(p), vp);
                }
            }
        }

        // Widen blockStart to ensure strict proper nesting with loops and other blocks
        bool changed = true;
        while (changed) {
            changed = false;
            for (size_t e = 0; e < M; ++e) {
                if (blockStart[e] < 0) continue;
                for (size_t h = 0; h < M; ++h) {
                    if (loopEnd[h] < 0) continue;
                    if (static_cast<int32_t>(h) < blockStart[e] &&
                        blockStart[e] <= loopEnd[h] &&
                        loopEnd[h] < static_cast<int32_t>(e)) {
                        blockStart[e] = static_cast<int32_t>(h);
                        changed = true;
                    }
                }
            }
            for (size_t e1 = 0; e1 < M; ++e1) {
                if (blockStart[e1] < 0) continue;
                for (size_t e2 = e1 + 1; e2 < M; ++e2) {
                    if (blockStart[e2] < 0) continue;
                    if (blockStart[e1] < blockStart[e2] && blockStart[e2] < static_cast<int32_t>(e1)) {
                        blockStart[e2] = blockStart[e1];
                        changed = true;
                    }
                }
            }
        }

        // Final nesting sanity check: no block [s, e) may cross into a loop [h, end]
        for (size_t e = 0; e < M; ++e) {
            if (blockStart[e] < 0) continue;
            for (size_t h = 0; h < M; ++h) {
                if (loopEnd[h] < 0) continue;
                if (blockStart[e] < static_cast<int32_t>(h) &&
                    static_cast<int32_t>(h) < static_cast<int32_t>(e) &&
                    static_cast<int32_t>(e) <= loopEnd[h]) {
                    return false;
                }
            }
        }

        // 7. Emit structured WAT in RPO order
        ctx.structuredCfg = true;
        ctx.rpoPos = pos;
        ctx.brTableSwitchBlocks = std::move(brTableBlocks);

        int depth = 2; // 4 spaces base indent inside (func ...)
        auto indentStr = [&]() { return std::string(static_cast<size_t>(depth * 2), ' '); };

        bool closedLoopAtEnd = false;
        for (size_t p = 0; p < M; ++p) {
            // Close any block ending right before p
            if (blockStart[p] >= 0) {
                --depth;
                body << indentStr() << ")\n";
            }

            // Collect blocks opening at p, sorted by descending end (outermost first)
            std::vector<size_t> opens;
            for (size_t e = M; e-- > p + 1;) {
                if (blockStart[e] == static_cast<int32_t>(p)) opens.push_back(e);
            }

            if (loopEnd[p] >= 0) {
                // Blocks ending AFTER this loop wrap outside it
                for (size_t e : opens) {
                    if (static_cast<int32_t>(e) > loopEnd[p]) {
                        body << indentStr() << "(block $__blk_" << e << "\n";
                        ++depth;
                    }
                }
                body << indentStr() << "(loop $__loop_" << p << "\n";
                ++depth;
                // Blocks ending INSIDE this loop open inside it
                for (size_t e : opens) {
                    if (static_cast<int32_t>(e) <= loopEnd[p]) {
                        body << indentStr() << "(block $__blk_" << e << "\n";
                        ++depth;
                    }
                }
            } else {
                for (size_t e : opens) {
                    body << indentStr() << "(block $__blk_" << e << "\n";
                    ++depth;
                }
            }

            uint32_t bi = order[p];
            ctx.curRpoPos = static_cast<uint32_t>(p);
            std::string ind = indentStr();
            body << ind << ";; " << blocks[bi].label << "\n";
            for (const auto& inst : blocks[bi].insts) {
                emitInst(ctx, blocks[bi], inst, body, ind);
            }

            // Close any loops ending at p (innermost first -> descending h)
            closedLoopAtEnd = false;
            for (size_t h = p + 1; h-- > 0;) {
                if (loopEnd[h] == static_cast<int32_t>(p)) {
                    --depth;
                    body << indentStr() << ")\n";
                    if (p == M - 1) closedLoopAtEnd = true;
                }
            }
        }

        // If function returns a value and doesn't end on a top-level return/unreachable,
        // emit trailing (unreachable) so Wasm/SegMem stack validation passes.
        bool hasRet = !flattenType(*ctx.fn.retType).empty();
        if (hasRet) {
            const auto& lastInsts = blocks[order.back()].insts;
            bool endsWithTerm = !lastInsts.empty() &&
                (lastInsts.back().op == LlvmOp::Ret || lastInsts.back().op == LlvmOp::Unreachable);
            if (!endsWithTerm || closedLoopAtEnd) {
                body << "    (unreachable)\n";
            }
        }
        return true;
    }

    std::string compileFunction(const LlvmFunction& fn) {
        FuncCtx ctx{fn};

        // 1. Register block indices
        for (size_t i = 0; i < fn.blocks.size(); ++i) {
            ctx.blockIndex[fn.blocks[i].label] = static_cast<uint32_t>(i);
        }

        // 2. Register parameter locals
        std::vector<std::pair<std::string, std::string>> paramDecls;
        for (const auto& p : fn.params) {
            auto slots = flattenType(*p.type);
            auto names = ctx.ensureValueLocals(p.name, slots, true);
            for (size_t i = 0; i < slots.size(); ++i) {
                paramDecls.emplace_back(names[i], slots[i]);
            }
        }

        // 3. Pre-allocate locals for all SSA results, pack static entry-block allocas,
        //    and run SSA use-count analysis for safe single-use inlining & DCE.
        auto recordUse = [&](const LlvmValue& v, uint32_t bi, bool isPhi) {
            if (!v.isLocal) return;
            ctx.useCount[v.localName]++;
            if (isPhi) ctx.phiUseCount[v.localName]++;
            auto it = ctx.singleUseBlock.find(v.localName);
            if (it == ctx.singleUseBlock.end()) {
                ctx.singleUseBlock[v.localName] = static_cast<int32_t>(bi);
            } else if (it->second != static_cast<int32_t>(bi)) {
                it->second = -2;
            }
        };
        for (size_t bi = 0; bi < fn.blocks.size(); ++bi) {
            for (const auto& inst : fn.blocks[bi].insts) {
                if (!inst.result.empty() && inst.resultType &&
                    inst.resultType->kind != LlvmType::Kind::Void) {
                    auto slots = flattenType(*inst.resultType);
                    if (!slots.empty()) {
                        auto names = ctx.ensureValueLocals(inst.result, slots, false);
                        if (inst.op == LlvmOp::Phi) {
                            for (const auto& nm : names) ctx.phiWatLocals.insert(nm);
                        }
                    }
                }
                if (inst.op == LlvmOp::Alloca && bi == 0 && inst.operands.empty()) {
                    uint32_t sz = mod_.typeSize(*inst.auxType);
                    uint32_t al = std::max(inst.align, mod_.typeAlign(*inst.auxType));
                    if (al == 0) al = 1;
                    ctx.frameSize = (ctx.frameSize + al - 1) & ~(al - 1);
                    ctx.allocaOffsets[inst.result] = ctx.frameSize;
                    ctx.frameSize += (sz == 0 ? 1 : sz);
                }
                for (const auto& op : inst.operands) recordUse(op, static_cast<uint32_t>(bi), false);
                if (inst.op == LlvmOp::Call) {
                    recordUse(inst.callee, static_cast<uint32_t>(bi), false);
                    for (const auto& a : inst.callArgs) recordUse(a, static_cast<uint32_t>(bi), false);
                }
                if (inst.op == LlvmOp::Phi) {
                    for (const auto& [pv, plbl] : inst.phiIncoming) {
                        recordUse(pv, static_cast<uint32_t>(bi), true);
                    }
                }
            }
        }

        if (ctx.frameSize > 0) {
            ctx.localDecls.emplace_back("$__frame", "ptr");
        }
        bool needsDispatch = fn.blocks.size() > 1;
        if (needsDispatch) {
            ctx.localDecls.emplace_back("$__bb", "i32");
        }

        // 4. Emit body into buffer (so any temp locals allocated during emission are captured)
        std::ostringstream body;
        if (ctx.frameSize > 0) {
            body << "    (local.set $__frame (ptr.frame_alloc (i32.const " << ctx.frameSize << ")))\n";
        }

        if (!needsDispatch) {
            if (!fn.blocks.empty()) {
                for (const auto& inst : fn.blocks[0].insts) {
                    emitInst(ctx, fn.blocks[0], inst, body, "    ");
                }
            }
        } else if (!tryEmitStructuredCfg(ctx, body)) {
            // Irreducible CFG fallback: universal $__dispatch state machine
            size_t n = fn.blocks.size();
            body << "    (loop $__dispatch\n";
            for (size_t i = n; i-- > 0;) {
                body << "      (block $__bb_" << i << "\n";
            }
            body << "        (br_table";
            for (size_t i = 0; i < n; ++i) body << " $__bb_" << i;
            body << " $__bb_0 (local.get $__bb))\n";
            for (size_t i = 0; i < n; ++i) {
                body << "      )\n";
                body << "      ;; " << fn.blocks[i].label << "\n";
                for (const auto& inst : fn.blocks[i].insts) {
                    emitInst(ctx, fn.blocks[i], inst, body, "      ");
                }
            }
            body << "    )\n";
            body << "    (unreachable)\n";
        }

        // 5. Assemble function header + used locals + body
        std::string bodyStr = body.str();
        std::ostringstream out;
        out << "  (func " << watFuncId(fn.name);
        if (!shouldInternalize(fn)) {
            out << " (export \"" << registerExport(fn.name) << "\")";
        }
        for (const auto& [pname, ptype] : paramDecls) {
            out << " (param " << pname << " " << ptype << ")";
        }
        auto retSlots = flattenType(*fn.retType);
        if (!retSlots.empty()) {
            out << " (result";
            for (const auto& r : retSlots) out << " " << r;
            out << ")";
        }
        out << "\n";
        for (const auto& [lname, ltype] : ctx.localDecls) {
            if (bodyStr.find(" " + lname + ")") != std::string::npos ||
                bodyStr.find(" " + lname + " ") != std::string::npos) {
                out << "    (local " << lname << " " << ltype << ")\n";
            }
        }
        out << bodyStr;
        out << "  )\n";
        return out.str();
    }

    std::string formatSymbol(std::string_view name) const {
        if (opts_.shortenSymbols) {
            return shortenIdentifier(name, opts_.maxSymbolLen, opts_.symbolHashLen);
        }
        return std::string(name);
    }

    std::string watFuncId(std::string_view name) const {
        if (opts_.shortenSymbols) {
            return "$fn_" + sanitizeId(shortenIdentifier(name, opts_.maxSymbolLen, opts_.symbolHashLen));
        }
        return "$fn_" + sanitizeId(name);
    }

    std::string registerExport(std::string_view origName) {
        std::string exp = formatSymbol(origName);
        auto [it, inserted] = emittedExports_.emplace(exp, std::string(origName));
        if (!inserted && it->second != origName) {
            throw CompileError("export symbol shortening collision: '" + it->second + "' and '" +
                               std::string(origName) + "' both map to '" + exp + "'");
        }
        return exp;
    }

    std::string rawDataPlaceholder(const std::string& llvmName) {
        auto it = rawDataPlaceholders_.find(llvmName);
        if (it != rawDataPlaceholders_.end()) return it->second;
        std::string ph = "$__segmem_data_" + std::to_string(rawDataPlaceholders_.size()) + "__";
        rawDataPlaceholders_.emplace(llvmName, ph);
        return ph;
    }

    void assignDataWatName(const std::string& llvmName,
                           const std::vector<uint8_t>& bytes,
                           uint32_t& anonCounter) {
        std::string base = makeSemanticDataBaseName(llvmName, bytes, anonCounter);
        std::string cand = base;
        uint32_t suffix = 2;
        while (!usedDataNames_.insert(cand).second) {
            cand = base + "_" + std::to_string(suffix++);
        }
        dataWatNames_[llvmName] = std::move(cand);
    }

    std::string watDataId(const std::string& llvmName) const {
        auto it = dataWatNames_.find(llvmName);
        if (it != dataWatNames_.end()) return it->second;
        return "$g_" + sanitizeId(llvmName);
    }

    const LlvmModule& mod_;
    const Llvm2WatOptions& opts_;
    std::unordered_map<std::string, std::string> emittedExports_;
    std::unordered_set<std::string> globalSet_;
    std::unordered_map<std::string, std::string> aliasMap_;
    std::unordered_set<std::string> definedFuncSet_;
    std::unordered_map<std::string, const LlvmFunction*> funcMap_;

    std::vector<std::pair<std::string, std::vector<uint8_t>>> dataSegments_;
    std::unordered_map<std::string, std::string> rawDataPlaceholders_;
    std::unordered_map<std::string, std::string> dataWatNames_;
    std::unordered_set<std::string> usedDataNames_;
    std::vector<GlobalReloc> relocs_;
    std::vector<WatSig> callRefTypes_;
    std::unordered_set<std::string> referencedDecls_;
    std::unordered_set<std::string> referencedGlobals_;

    // Shared Rust runtime (`rust_alloc`) rewrite state
    std::unordered_map<std::string, int64_t> rawVecGrowOneElemSize_;
    std::unordered_map<std::string, int64_t> rawVecAmortizedElemSize_;
    std::unordered_map<std::string, int64_t> rawVecFinishGrowElemSize_;
    std::unordered_set<std::string> skippedRawVecDefs_;
    std::unordered_set<std::string> skippedMonoDefs_;
    std::unordered_map<std::string, std::pair<std::string, std::string>> monoImports_;
    bool needRustAllocGrowOne_ = false;
    bool needRustAllocGrowAmortized_ = false;
    bool needRustAllocFinishGrow_ = false;
    bool needStdPalFillRandom_ = false;
    bool needUdivRem128_ = false;
};

} // namespace

std::string compileLlvmToWat(const LlvmModule& mod, const Llvm2WatOptions& opts) {
    Llvm2WatCompiler compiler(mod, opts);
    std::string wat = compiler.compile();
    if (opts.optimizeWithBinaryen) {
        wat = optimizeWatWithBinaryen(wat, opts.binaryenOptLevel);
    }
    return wat;
}

std::string compileLlvmIrTextToWat(std::string_view irText, const Llvm2WatOptions& opts) {
    LlvmModule mod = parseLlvmIr(irText);
    return compileLlvmToWat(mod, opts);
}

std::vector<uint8_t> compileLlvmToWasm(const LlvmModule& mod, const Llvm2WatOptions& opts) {
    std::string wat = compileLlvmToWat(mod, opts);
    return encodeWatToWasm(wat);
}

std::vector<uint8_t> compileLlvmIrTextToWasm(std::string_view irText, const Llvm2WatOptions& opts) {
    LlvmModule mod = parseLlvmIr(irText);
    return compileLlvmToWasm(mod, opts);
}

CompiledModule compileLlvmToModule(const LlvmModule& mod,
                                   const Llvm2WatOptions& opts,
                                   CompileOptions compileOpts) {
    std::vector<uint8_t> wasm = compileLlvmToWasm(mod, opts);
    return compileWasmBinary(wasm, compileOpts);
}

CompiledModule compileLlvmIrTextToModule(std::string_view irText,
                                         const Llvm2WatOptions& opts,
                                         CompileOptions compileOpts) {
    LlvmModule mod = parseLlvmIr(irText);
    return compileLlvmToModule(mod, opts, compileOpts);
}

std::vector<std::string> shardStdLlvmToDir(const LlvmModule& mod,
                                           const std::string& outDir,
                                           const Llvm2WatOptions& opts) {
    std::filesystem::create_directories(outDir);

    std::unordered_map<std::string, const LlvmFunction*> fnByName;
    for (const auto& fn : mod.functions) {
        fnByName[fn.name] = &fn;
    }

    std::unordered_map<std::string, std::vector<std::string>> shardRoots;
    for (const auto& fn : mod.functions) {
        if (fn.isDecl || fn.isInternal) continue;
        if (isRawVecSymbol(fn.name)) continue;
        std::string shard = stdShardModuleForSymbol(fn.name);
        if (!shard.empty()) {
            shardRoots[shard].push_back(fn.name);
        }
    }

    std::vector<std::string> shardNames;
    shardNames.reserve(shardRoots.size());
    for (const auto& [sname, _] : shardRoots) shardNames.push_back(sname);
    std::sort(shardNames.begin(), shardNames.end());

    for (const auto& shardName : shardNames) {
        std::unordered_set<std::string> included(shardRoots[shardName].begin(),
                                                 shardRoots[shardName].end());
        std::vector<std::string> worklist = shardRoots[shardName];
        while (!worklist.empty()) {
            std::string cur = std::move(worklist.back());
            worklist.pop_back();
            auto it = fnByName.find(cur);
            if (it == fnByName.end() || it->second->isDecl) continue;
            for (const auto& blk : it->second->blocks) {
                for (const auto& inst : blk.insts) {
                    if (inst.op == LlvmOp::Call && !inst.callee.isLocal && inst.callee.constant &&
                        inst.callee.constant->kind == LlvmConst::Kind::GlobalRef) {
                        const std::string& cname = inst.callee.constant->strVal;
                        auto cit = fnByName.find(cname);
                        if (cit != fnByName.end() && !cit->second->isDecl && cit->second->isInternal) {
                            if (included.insert(cname).second) {
                                worklist.push_back(cname);
                            }
                        }
                    }
                }
            }
        }

        LlvmModule subMod;
        subMod.namedTypes = mod.namedTypes;
        subMod.globals = mod.globals;
        subMod.aliases = mod.aliases;
        for (const auto& fn : mod.functions) {
            if (included.count(fn.name)) {
                subMod.functions.push_back(fn);
            } else {
                LlvmFunction decl = fn;
                decl.isDecl = true;
                decl.blocks.clear();
                subMod.functions.push_back(std::move(decl));
            }
        }

        Llvm2WatOptions subOpts = opts;
        subOpts.moduleName = shardName;
        subOpts.internalizeStd = false;
        subOpts.routeStdShards = true;
        subOpts.monoCacheDir.clear();

        auto wasm = compileLlvmToWasm(subMod, subOpts);
        std::filesystem::path outPath = std::filesystem::path(outDir) / (shardName + ".wasm");
        std::ofstream out(outPath, std::ios::binary);
        if (!out) {
            throw CompileError("llvm2wat: cannot write std shard file: " + outPath.string());
        }
        out.write(reinterpret_cast<const char*>(wasm.data()),
                  static_cast<std::streamsize>(wasm.size()));
    }

    return shardNames;
}

} // namespace segmem
