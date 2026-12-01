#include "segmem/llvm_parser.hpp"
#include "segmem/types.hpp"

#include <algorithm>
#include <bit>
#include <cctype>
#include <charconv>
#include <cmath>
#include <cstdlib>
#include <cstring>
#include <stdexcept>
#include <string>
#include <unordered_set>

#include <fcntl.h>
#include <sys/wait.h>
#include <unistd.h>

namespace segmem {

// ---------------------------------------------------------------------------
// DataLayout helpers (64-bit little-endian: ptr = 8 bytes, align 8)
// ---------------------------------------------------------------------------

static uint32_t alignUp(uint32_t val, uint32_t align) {
    if (align <= 1) return val;
    return (val + align - 1) & ~(align - 1);
}

const LlvmType& LlvmModule::resolveType(const LlvmType& ty) const {
    if (ty.kind == LlvmType::Kind::Named) {
        auto it = namedTypes.find(ty.name);
        if (it == namedTypes.end()) {
            throw CompileError("LLVM IR: unknown named type '%" + ty.name + "'");
        }
        return resolveType(*it->second);
    }
    return ty;
}

uint32_t LlvmModule::typeAlign(const LlvmType& ty) const {
    const LlvmType& t = resolveType(ty);
    switch (t.kind) {
        case LlvmType::Kind::Void:
        case LlvmType::Kind::Metadata:
        case LlvmType::Kind::Func:
            return 1;
        case LlvmType::Kind::Int:
            if (t.intBits <= 8) return 1;
            if (t.intBits <= 16) return 2;
            if (t.intBits <= 32) return 4;
            if (t.intBits <= 64) return 8;
            return 16;
        case LlvmType::Kind::Float:
        case LlvmType::Kind::Ptr:
            return 4;
        case LlvmType::Kind::Double:
            return 8;
        case LlvmType::Kind::Array:
            return t.elem ? typeAlign(*t.elem) : 1;
        case LlvmType::Kind::Vector: {
            uint32_t sz = typeSize(t);
            uint32_t ea = t.elem ? typeAlign(*t.elem) : 1;
            return std::max(ea, sz > 16 ? 16u : sz);
        }
        case LlvmType::Kind::Struct: {
            if (t.packed) return 1;
            uint32_t a = 1;
            for (const auto& f : t.fields) {
                a = std::max(a, typeAlign(*f));
            }
            return a;
        }
        case LlvmType::Kind::Named:
            return 1;
    }
    return 1;
}

uint32_t LlvmModule::typeSize(const LlvmType& ty) const {
    const LlvmType& t = resolveType(ty);
    switch (t.kind) {
        case LlvmType::Kind::Void:
        case LlvmType::Kind::Metadata:
        case LlvmType::Kind::Func:
            return 0;
        case LlvmType::Kind::Int:
            return (t.intBits + 7) / 8;
        case LlvmType::Kind::Float:
        case LlvmType::Kind::Ptr:
            return 4;
        case LlvmType::Kind::Double:
            return 8;
        case LlvmType::Kind::Array:
        case LlvmType::Kind::Vector:
            return static_cast<uint32_t>(t.arrayLen) * (t.elem ? typeSize(*t.elem) : 0);
        case LlvmType::Kind::Struct: {
            uint32_t off = 0;
            uint32_t maxAlign = 1;
            for (const auto& f : t.fields) {
                uint32_t fa = t.packed ? 1 : typeAlign(*f);
                maxAlign = std::max(maxAlign, fa);
                off = alignUp(off, fa);
                off += typeSize(*f);
            }
            return t.packed ? off : alignUp(off, maxAlign);
        }
        case LlvmType::Kind::Named:
            return 0;
    }
    return 0;
}

uint32_t LlvmModule::structFieldOffset(const LlvmType& structTy, uint32_t fieldIdx) const {
    const LlvmType& t = resolveType(structTy);
    if (t.kind != LlvmType::Kind::Struct || fieldIdx >= t.fields.size()) {
        throw CompileError("LLVM IR: invalid struct field index " + std::to_string(fieldIdx));
    }
    uint32_t off = 0;
    for (uint32_t i = 0; i <= fieldIdx; ++i) {
        uint32_t fa = t.packed ? 1 : typeAlign(*t.fields[i]);
        off = alignUp(off, fa);
        if (i == fieldIdx) return off;
        off += typeSize(*t.fields[i]);
    }
    return off;
}

// ---------------------------------------------------------------------------
// Lexer & Recursive-Descent Parser
// ---------------------------------------------------------------------------

namespace {

enum class TokKind : uint8_t {
    Eof,
    Ident,       // keyword or bare word (add, i32, ptr, bb1, ...)
    GlobalId,    // @foo or @"..."
    LocalId,     // %foo or %0 or %"..."
    AttrGroup,   // #0
    MetaId,      // !foo or !0
    Int,         // 123, -42
    Float,       // 1.0e+20, -1.25e+01, 0x400921...
    String,      // "..."
    CString,     // c"..."
    LParen,      // (
    RParen,      // )
    LBracket,    // [
    RBracket,    // ]
    LBrace,      // {
    RBrace,      // }
    LAngleBrace, // <{
    RAngleBrace, // }>
    LAngle,      // <
    RAngle,      // >
    Comma,       // ,
    Equals,      // =
    Colon,       // :
    Ellipsis,    // ...
    Star,        // *
};

struct Token {
    TokKind kind = TokKind::Eof;
    std::string text;
    uint32_t line = 1;
};

int hexDigit(char c) {
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return 10 + (c - 'a');
    if (c >= 'A' && c <= 'F') return 10 + (c - 'A');
    return -1;
}

bool isIdentChar(char c) {
    unsigned char uc = static_cast<unsigned char>(c);
    return std::isalnum(uc) || c == '_' || c == '.' || c == '-' || c == '$';
}

class LlvmLexer {
public:
    explicit LlvmLexer(std::string_view src) : src_(src) {}

    std::vector<Token> tokenize() {
        std::vector<Token> out;
        while (true) {
            skipWsAndComments();
            if (eof()) {
                out.push_back(Token{TokKind::Eof, "", line_});
                break;
            }
            uint32_t startLine = line_;
            char c = peek();

            if (c == '(') { advance(); out.push_back({TokKind::LParen, "(", startLine}); continue; }
            if (c == ')') { advance(); out.push_back({TokKind::RParen, ")", startLine}); continue; }
            if (c == '[') { advance(); out.push_back({TokKind::LBracket, "[", startLine}); continue; }
            if (c == ']') { advance(); out.push_back({TokKind::RBracket, "]", startLine}); continue; }
            if (c == '{') { advance(); out.push_back({TokKind::LBrace, "{", startLine}); continue; }
            if (c == '}') {
                advance();
                if (!eof() && peek() == '>') {
                    advance();
                    out.push_back({TokKind::RAngleBrace, "}>", startLine});
                } else {
                    out.push_back({TokKind::RBrace, "}", startLine});
                }
                continue;
            }
            if (c == '<' && peek(1) == '{') {
                advance(); advance();
                out.push_back({TokKind::LAngleBrace, "<{", startLine});
                continue;
            }
            if (c == '<') { advance(); out.push_back({TokKind::LAngle, "<", startLine}); continue; }
            if (c == '>') { advance(); out.push_back({TokKind::RAngle, ">", startLine}); continue; }
            if (c == ',') { advance(); out.push_back({TokKind::Comma, ",", startLine}); continue; }
            if (c == '=') { advance(); out.push_back({TokKind::Equals, "=", startLine}); continue; }
            if (c == ':') { advance(); out.push_back({TokKind::Colon, ":", startLine}); continue; }
            if (c == '*') { advance(); out.push_back({TokKind::Star, "*", startLine}); continue; }
            if (c == '.' && peek(1) == '.' && peek(2) == '.') {
                advance(); advance(); advance();
                out.push_back({TokKind::Ellipsis, "...", startLine});
                continue;
            }
            if (c == 'c' && peek(1) == '"') {
                advance(); // 'c'
                std::string bytes = readLlvmString();
                out.push_back({TokKind::CString, std::move(bytes), startLine});
                continue;
            }
            if (c == '"') {
                std::string s = readLlvmString();
                out.push_back({TokKind::String, std::move(s), startLine});
                continue;
            }
            if (c == '@' || c == '%') {
                advance();
                TokKind k = (c == '@') ? TokKind::GlobalId : TokKind::LocalId;
                std::string name;
                if (!eof() && peek() == '"') {
                    name = readLlvmString();
                } else {
                    while (!eof() && isIdentChar(peek())) {
                        name.push_back(advance());
                    }
                }
                out.push_back({k, std::move(name), startLine});
                continue;
            }
            if (c == '#') {
                advance();
                std::string num;
                while (!eof() && std::isdigit(static_cast<unsigned char>(peek()))) {
                    num.push_back(advance());
                }
                out.push_back({TokKind::AttrGroup, std::move(num), startLine});
                continue;
            }
            if (c == '!') {
                advance();
                std::string name;
                if (!eof() && peek() == '"') {
                    name = readLlvmString();
                } else {
                    while (!eof() && isIdentChar(peek())) {
                        name.push_back(advance());
                    }
                }
                out.push_back({TokKind::MetaId, std::move(name), startLine});
                continue;
            }

            // Numbers: hex float (0x...), decimal float, or signed integer
            if (std::isdigit(static_cast<unsigned char>(c)) ||
                (c == '-' && std::isdigit(static_cast<unsigned char>(peek(1))))) {
                std::string tok;
                if (c == '0' && (peek(1) == 'x' || peek(1) == 'X')) {
                    tok.push_back(advance());
                    tok.push_back(advance());
                    // Optional K/L/M/H prefix for half/fp128, then hex digits
                    while (!eof() && isIdentChar(peek())) {
                        tok.push_back(advance());
                    }
                    out.push_back({TokKind::Float, std::move(tok), startLine});
                    continue;
                }
                if (c == '-') tok.push_back(advance());
                while (!eof() && std::isdigit(static_cast<unsigned char>(peek()))) {
                    tok.push_back(advance());
                }
                bool isFloat = false;
                if (!eof() && peek() == '.' && std::isdigit(static_cast<unsigned char>(peek(1)))) {
                    isFloat = true;
                    tok.push_back(advance());
                    while (!eof() && std::isdigit(static_cast<unsigned char>(peek()))) {
                        tok.push_back(advance());
                    }
                }
                if (!eof() && (peek() == 'e' || peek() == 'E')) {
                    isFloat = true;
                    tok.push_back(advance());
                    if (!eof() && (peek() == '+' || peek() == '-')) {
                        tok.push_back(advance());
                    }
                    while (!eof() && std::isdigit(static_cast<unsigned char>(peek()))) {
                        tok.push_back(advance());
                    }
                }
                // Handle labels that start with digits like "0:" or "12.exit:"
                if (!isFloat && !eof() && (peek() == '.' || std::isalpha(static_cast<unsigned char>(peek())) || peek() == '_')) {
                    while (!eof() && isIdentChar(peek())) {
                        tok.push_back(advance());
                    }
                    out.push_back({TokKind::Ident, std::move(tok), startLine});
                } else {
                    out.push_back({isFloat ? TokKind::Float : TokKind::Int, std::move(tok), startLine});
                }
                continue;
            }

            // Identifiers / keywords
            if (isIdentChar(c)) {
                std::string id;
                while (!eof() && isIdentChar(peek())) {
                    id.push_back(advance());
                }
                out.push_back({TokKind::Ident, std::move(id), startLine});
                continue;
            }

            throw CompileError("LLVM IR lex error at line " + std::to_string(startLine) +
                               ": unexpected char '" + std::string(1, c) + "'");
        }
        return out;
    }

private:
    bool eof() const noexcept { return pos_ >= src_.size(); }
    char peek(size_t ahead = 0) const noexcept {
        return (pos_ + ahead < src_.size()) ? src_[pos_ + ahead] : '\0';
    }
    char advance() noexcept {
        char c = src_[pos_++];
        if (c == '\n') ++line_;
        return c;
    }

    void skipWsAndComments() {
        while (!eof()) {
            char c = peek();
            if (c == ' ' || c == '\t' || c == '\r' || c == '\n') {
                advance();
                continue;
            }
            if (c == ';') {
                while (!eof() && peek() != '\n') advance();
                continue;
            }
            break;
        }
    }

    std::string readLlvmString() {
        advance(); // '"'
        std::string out;
        while (!eof() && peek() != '"') {
            char c = advance();
            if (c == '\\') {
                if (eof()) throw CompileError("LLVM IR: unterminated string escape");
                char h1 = peek();
                if (h1 == '\\') {
                    advance();
                    out.push_back('\\');
                } else if (hexDigit(h1) >= 0 && hexDigit(peek(1)) >= 0) {
                    int hi = hexDigit(advance());
                    int lo = hexDigit(advance());
                    out.push_back(static_cast<char>((hi << 4) | lo));
                } else {
                    out.push_back(advance());
                }
            } else {
                out.push_back(c);
            }
        }
        if (eof()) throw CompileError("LLVM IR: unterminated string literal");
        advance(); // '"'
        return out;
    }

    std::string_view src_;
    size_t pos_ = 0;
    uint32_t line_ = 1;
};

double parseLlvmFloat(const std::string& text) {
    if (text.size() > 2 && text[0] == '0' && (text[1] == 'x' || text[1] == 'X')) {
        uint64_t bits = std::strtoull(text.c_str() + 2, nullptr, 16);
        double d = 0.0;
        std::memcpy(&d, &bits, sizeof(d));
        return d;
    }
    return std::strtod(text.c_str(), nullptr);
}

int64_t parseLlvmInt(const std::string& text) {
    if (!text.empty() && text[0] == '-') {
        return std::strtoll(text.c_str(), nullptr, 10);
    }
    // Parse as unsigned first to handle large u64 values like 18446744073709551615
    uint64_t u = std::strtoull(text.c_str(), nullptr, 10);
    return static_cast<int64_t>(u);
}

void parseLlvmInt128(const std::string& text, int64_t& lo, int64_t& hi) {
    bool neg = false;
    size_t i = 0;
    if (!text.empty() && text[0] == '-') {
        neg = true;
        i = 1;
    }
    __extension__ unsigned __int128 acc = 0;
    for (; i < text.size(); ++i) {
        if (text[i] >= '0' && text[i] <= '9') {
            acc = acc * 10 + static_cast<unsigned>(text[i] - '0');
        }
    }
    if (neg) {
        acc = __extension__ static_cast<unsigned __int128>(0) - acc;
    }
    lo = static_cast<int64_t>(static_cast<uint64_t>(acc));
    hi = static_cast<int64_t>(static_cast<uint64_t>(acc >> 64));
}

class LlvmParser {
public:
    explicit LlvmParser(std::vector<Token> toks) : toks_(std::move(toks)) {}

    LlvmModule parse() {
        while (!check(TokKind::Eof)) {
            if (checkIdent("source_filename") || checkIdent("target") ||
                checkIdent("module") || checkIdent("comdat") ||
                checkIdent("attributes") || check(TokKind::MetaId)) {
                parseTopLevelMisc();
            } else if (check(TokKind::Ident) && !cur().text.empty() && cur().text[0] == '$' &&
                       (cur(1).kind == TokKind::Equals ||
                        (cur().text == "$" && cur(1).kind == TokKind::String && cur(2).kind == TokKind::Equals))) {
                // Top-level comdat definition: $name = comdat ... or $"name" = comdat ...
                if (cur().text == "$" && cur(1).kind == TokKind::String) {
                    advance(); // '$'
                    advance(); // "name"
                } else {
                    advance(); // $name
                }
                advance(); // '='
                expectIdent("comdat");
                advance(); // selection kind
            } else if (check(TokKind::LocalId)) {
                parseNamedType();
            } else if (check(TokKind::GlobalId)) {
                parseGlobal();
            } else if (checkIdent("declare")) {
                parseFunction(true);
            } else if (checkIdent("define")) {
                parseFunction(false);
            } else {
                error("unexpected top-level token '" + cur().text + "'");
            }
        }
        // Resolve attribute groups (#N) onto function importModule / importName
        for (size_t i = 0; i < mod_.functions.size(); ++i) {
            auto& fn = mod_.functions[i];
            if (i < fnAttrGroups_.size()) {
                for (const auto& grp : fnAttrGroups_[i]) {
                    if (fn.importModule.empty()) {
                        auto it = attrGroupImportMod_.find(grp);
                        if (it != attrGroupImportMod_.end()) fn.importModule = it->second;
                    }
                    if (fn.importName.empty()) {
                        auto it = attrGroupImportName_.find(grp);
                        if (it != attrGroupImportName_.end()) fn.importName = it->second;
                    }
                }
            }
        }
        return std::move(mod_);
    }

private:
    const Token& cur(size_t ahead = 0) const {
        size_t idx = pos_ + ahead;
        if (idx >= toks_.size()) return toks_.back();
        return toks_[idx];
    }
    const Token& advance() {
        const Token& t = cur();
        if (pos_ + 1 < toks_.size()) ++pos_;
        return t;
    }
    bool check(TokKind k, size_t ahead = 0) const { return cur(ahead).kind == k; }
    bool checkIdent(std::string_view s, size_t ahead = 0) const {
        return cur(ahead).kind == TokKind::Ident && cur(ahead).text == s;
    }
    bool match(TokKind k) {
        if (check(k)) { advance(); return true; }
        return false;
    }
    bool matchIdent(std::string_view s) {
        if (checkIdent(s)) { advance(); return true; }
        return false;
    }
    void expect(TokKind k, const char* what) {
        if (!check(k)) error(std::string("expected ") + what + ", got '" + cur().text + "'");
        advance();
    }
    void expectIdent(std::string_view s) {
        if (!checkIdent(s)) error("expected '" + std::string(s) + "', got '" + cur().text + "'");
        advance();
    }
    [[noreturn]] void error(const std::string& msg) const {
        throw CompileError("LLVM IR parse error at line " + std::to_string(cur().line) + ": " + msg);
    }

    void skipBalanced(TokKind open, TokKind close) {
        expect(open, "opening delimiter");
        int depth = 1;
        while (!check(TokKind::Eof) && depth > 0) {
            if (check(open)) ++depth;
            else if (check(close)) --depth;
            advance();
        }
    }

    void skipMetadataTrailing() {
        while (check(TokKind::Comma) && cur(1).kind == TokKind::MetaId) {
            advance(); // ','
            advance(); // !tag
            if (check(TokKind::MetaId)) advance(); // !N
            else if (check(TokKind::LBrace)) skipBalanced(TokKind::LBrace, TokKind::RBrace);
        }
    }

    void parseTopLevelMisc() {
        if (matchIdent("source_filename")) {
            expect(TokKind::Equals, "'='");
            expect(TokKind::String, "filename string");
            return;
        }
        if (matchIdent("target")) {
            if (matchIdent("datalayout")) {
                expect(TokKind::Equals, "'='");
                mod_.targetDataLayout = cur().text;
                expect(TokKind::String, "datalayout string");
            } else if (matchIdent("triple")) {
                expect(TokKind::Equals, "'='");
                mod_.targetTriple = cur().text;
                expect(TokKind::String, "triple string");
            } else {
                advance();
            }
            return;
        }
        if (matchIdent("attributes")) {
            std::string grpId = cur().text;
            expect(TokKind::AttrGroup, "#N");
            expect(TokKind::Equals, "'='");
            expect(TokKind::LBrace, "'{'");
            int depth = 1;
            while (!check(TokKind::Eof) && depth > 0) {
                if (check(TokKind::LBrace)) {
                    ++depth;
                    advance();
                } else if (check(TokKind::RBrace)) {
                    --depth;
                    advance();
                } else if (depth == 1 && check(TokKind::String) && cur(1).kind == TokKind::Equals &&
                           cur(2).kind == TokKind::String) {
                    std::string k = advance().text;
                    advance(); // '='
                    std::string v = advance().text;
                    if (k == "wasm-import-module") attrGroupImportMod_[grpId] = v;
                    else if (k == "wasm-import-name") attrGroupImportName_[grpId] = v;
                } else {
                    advance();
                }
            }
            return;
        }
        if (check(TokKind::MetaId)) {
            // !llvm.module.flags = !{...} or !0 = !{...} or !0 = distinct !...
            advance();
            expect(TokKind::Equals, "'='");
            if (matchIdent("distinct")) {}
            if (check(TokKind::MetaId)) advance(); // ! or !DI...
            if (check(TokKind::LBrace)) skipBalanced(TokKind::LBrace, TokKind::RBrace);
            else if (check(TokKind::LParen)) skipBalanced(TokKind::LParen, TokKind::RParen);
            return;
        }
        if (matchIdent("module")) {
            expectIdent("asm");
            while (check(TokKind::String)) advance();
            return;
        }
        // Fallback: skip until newline-like top-level token
        advance();
    }

    void parseNamedType() {
        std::string name = advance().text;
        expect(TokKind::Equals, "'='");
        expectIdent("type");
        if (matchIdent("opaque")) {
            mod_.namedTypes[name] = LlvmType::makeStruct({}, false);
        } else {
            mod_.namedTypes[name] = parseType();
        }
    }

    // -----------------------------------------------------------------------
    // Attributes (parameter, return, function, linkage)
    // -----------------------------------------------------------------------
    bool isAttrKeyword(std::string_view s) const {
        static const std::unordered_set<std::string_view> kAttrs = {
            "zeroext", "signext", "inreg", "byval", "byref", "preallocated", "inalloca",
            "sret", "elementtype", "align", "noalias", "nocapture", "nofree", "nest",
            "returned", "nonnull", "dereferenceable", "dereferenceable_or_null",
            "swiftself", "swiftasync", "swifterror", "immarg", "noundef", "nofpclass",
            "alignstack", "allocalign", "allocptr", "readnone", "readonly", "writeonly",
            "writable", "initializes", "dead_on_unwind", "dead_on_return", "range",
            "captures", "memory", "unnamed_addr", "local_unnamed_addr", "dso_local",
            "dso_preemptable", "hidden", "protected", "default", "dllimport", "dllexport",
            "ccc", "fastcc", "coldcc", "tailcc", "swiftcc", "preserve_mostcc", "preserve_allcc",
            "aarch64_vector_pcs", "nounwind", "noreturn", "willreturn", "nosync",
            "mustprogress", "speculatable", "nocallback", "cold", "noinline", "alwaysinline",
            "optnone", "optsize", "minsize", "uwtable", "ssp", "sspstrong", "sspreq",
            "naked", "convergent", "argmemonly", "inaccessiblememonly", "nofunction",
            "noimplicitfloat", "nonlazybind", "noredzone", "norecurse", "returns_twice",
            "safestack", "sanitize_address", "sanitize_memory", "sanitize_thread",
            "strictfp", "vscale_range", "allocsize", "stackprobe",
        };
        return kAttrs.count(s) > 0;
    }

    void skipAttributes(std::vector<std::string>* outGroups = nullptr, bool* outNonNull = nullptr) {
        while (true) {
            if (check(TokKind::AttrGroup)) {
                if (outGroups) outGroups->push_back(cur().text);
                advance();
                continue;
            }
            if (check(TokKind::String)) {
                advance();
                if (match(TokKind::Equals)) {
                    if (check(TokKind::String)) advance();
                }
                continue;
            }
            if (check(TokKind::Ident) && isAttrKeyword(cur().text)) {
                std::string attr = advance().text;
                if (outNonNull && (attr == "nonnull" || attr == "dereferenceable")) {
                    *outNonNull = true;
                }
                if (attr == "align" && check(TokKind::Int)) {
                    advance();
                } else if (check(TokKind::LParen)) {
                    skipBalanced(TokKind::LParen, TokKind::RParen);
                }
                continue;
            }
            break;
        }
    }

    // -----------------------------------------------------------------------
    // Types
    // -----------------------------------------------------------------------
    LlvmTypePtr parseType() {
        LlvmTypePtr base = parseBaseType();
        // Check for function pointer/type suffix: retType (paramTypes...)
        // Note: only consume '(' if it's clearly a function type in a context expecting a type.
        return base;
    }

    LlvmTypePtr parseBaseType() {
        if (matchIdent("void")) return LlvmType::makeVoid();
        if (matchIdent("float")) return LlvmType::makeFloat();
        if (matchIdent("double")) return LlvmType::makeDouble();
        if (matchIdent("ptr")) {
            // Optional addrspace(N)
            if (matchIdent("addrspace")) {
                skipBalanced(TokKind::LParen, TokKind::RParen);
            }
            return LlvmType::makePtr();
        }
        if (matchIdent("metadata")) return LlvmType::makeMetadata();
        if (check(TokKind::Ident) && cur().text.size() >= 2 && cur().text[0] == 'i' &&
            std::isdigit(static_cast<unsigned char>(cur().text[1]))) {
            uint32_t bits = static_cast<uint32_t>(std::stoul(cur().text.substr(1)));
            advance();
            return LlvmType::makeInt(bits);
        }
        if (check(TokKind::LocalId)) {
            std::string name = advance().text;
            return LlvmType::makeNamed(std::move(name));
        }
        if (match(TokKind::LBracket)) {
            uint64_t len = static_cast<uint64_t>(parseLlvmInt(cur().text));
            expect(TokKind::Int, "array length");
            expectIdent("x");
            LlvmTypePtr elem = parseType();
            expect(TokKind::RBracket, "']'");
            return LlvmType::makeArray(len, std::move(elem));
        }
        if (match(TokKind::LBrace)) {
            std::vector<LlvmTypePtr> fields;
            if (!check(TokKind::RBrace)) {
                do {
                    fields.push_back(parseType());
                } while (match(TokKind::Comma));
            }
            expect(TokKind::RBrace, "'}'");
            return LlvmType::makeStruct(std::move(fields), false);
        }
        if (match(TokKind::LAngleBrace)) {
            std::vector<LlvmTypePtr> fields;
            if (!check(TokKind::RAngleBrace)) {
                do {
                    fields.push_back(parseType());
                } while (match(TokKind::Comma));
            }
            expect(TokKind::RAngleBrace, "'}>'");
            return LlvmType::makeStruct(std::move(fields), true);
        }
        if (match(TokKind::LAngle)) {
            matchIdent("vscale");
            matchIdent("x");
            uint64_t len = static_cast<uint64_t>(parseLlvmInt(cur().text));
            expect(TokKind::Int, "vector length");
            expectIdent("x");
            LlvmTypePtr elem = parseType();
            expect(TokKind::RAngle, "'>'");
            return LlvmType::makeVector(len, std::move(elem));
        }
        error("expected LLVM type, got '" + cur().text + "'");
    }

    // -----------------------------------------------------------------------
    // Globals
    // -----------------------------------------------------------------------
    void parseGlobal() {
        LlvmGlobal g;
        g.name = advance().text; // @name
        expect(TokKind::Equals, "'='");

        // Linkage / visibility / thread_local / addrspace / unnamed_addr
        bool isAlias = false;
        while (check(TokKind::Ident)) {
            const std::string& w = cur().text;
            if (w == "private" || w == "internal") {
                g.isInternal = true;
                advance();
            } else if (w == "external") {
                g.isExternDecl = true;
                advance();
            } else if (w == "linkonce" || w == "linkonce_odr" || w == "weak" || w == "weak_odr" ||
                       w == "common" || w == "appending" || w == "available_externally" ||
                       w == "extern_weak" || w == "dso_local" || w == "dso_preemptable" ||
                       w == "unnamed_addr" || w == "local_unnamed_addr" || w == "hidden" ||
                       w == "protected" || w == "default" || w == "externally_initialized") {
                advance();
            } else if (w == "addrspace" || w == "thread_local") {
                advance();
                if (check(TokKind::LParen)) skipBalanced(TokKind::LParen, TokKind::RParen);
            } else if (w == "alias" || w == "ifunc") {
                isAlias = true;
                advance();
                break;
            } else if (w == "constant") {
                g.isConstant = true;
                advance();
                break;
            } else if (w == "global") {
                g.isConstant = false;
                advance();
                break;
            } else {
                break;
            }
        }

        if (isAlias) {
            // @name = [linkage] alias <aliaseeType>, <ptrType> <aliaseeConst> [, attrs...]
            parseType();
            if (check(TokKind::LParen)) {
                skipBalanced(TokKind::LParen, TokKind::RParen); // function type param list
            }
            expect(TokKind::Comma, "',' in alias");
            LlvmTypePtr tgtTy = parseType();
            LlvmConstPtr tgtConst = parseConstant(tgtTy);
            // Trailing comma-separated attributes / metadata
            while (match(TokKind::Comma)) {
                if (matchIdent("section")) {
                    expect(TokKind::String, "section name");
                } else if (matchIdent("comdat")) {
                    if (check(TokKind::LParen)) skipBalanced(TokKind::LParen, TokKind::RParen);
                } else if (check(TokKind::MetaId)) {
                    advance();
                    if (check(TokKind::MetaId)) advance();
                } else {
                    advance();
                }
            }
            // Extract target symbol name (unwrap bitcast/gep if needed)
            const LlvmConst* c = tgtConst.get();
            while (c) {
                if (c->kind == LlvmConst::Kind::GlobalRef) {
                    mod_.aliases.push_back(LlvmAlias{g.name, c->strVal, g.isInternal});
                    break;
                } else if (c->kind == LlvmConst::Kind::ConstBitCast && c->inner) {
                    c = c->inner.get();
                } else if (c->kind == LlvmConst::Kind::ConstGep && c->gepBase) {
                    c = c->gepBase.get();
                } else {
                    break;
                }
            }
            return;
        }

        g.type = parseType();

        // Optional initializer (absent for `external global T`)
        if (!g.isExternDecl && !check(TokKind::Comma) && !check(TokKind::Eof) &&
            !check(TokKind::GlobalId) && !checkIdent("define") && !checkIdent("declare") &&
            !checkIdent("attributes") && !check(TokKind::MetaId)) {
            g.init = parseConstant(g.type);
        }

        // Trailing comma-separated global attributes: , align N, section "...", comdat, !guid !0
        while (match(TokKind::Comma)) {
            if (matchIdent("align")) {
                g.align = static_cast<uint32_t>(parseLlvmInt(cur().text));
                expect(TokKind::Int, "align value");
            } else if (matchIdent("section")) {
                expect(TokKind::String, "section name");
            } else if (matchIdent("comdat")) {
                if (check(TokKind::LParen)) skipBalanced(TokKind::LParen, TokKind::RParen);
            } else if (check(TokKind::MetaId)) {
                advance();
                if (check(TokKind::MetaId)) advance();
            } else {
                advance();
            }
        }

        mod_.globals.push_back(std::move(g));
    }

    // -----------------------------------------------------------------------
    // Constants & Values
    // -----------------------------------------------------------------------
    LlvmConstPtr parseConstant(LlvmTypePtr ty) {
        auto c = std::make_shared<LlvmConst>();
        c->type = ty;

        if (matchIdent("zeroinitializer")) {
            c->kind = LlvmConst::Kind::ZeroInit;
            return c;
        }
        if (matchIdent("undef") || matchIdent("poison")) {
            c->kind = LlvmConst::Kind::Undef;
            return c;
        }
        if (matchIdent("null")) {
            c->kind = LlvmConst::Kind::Null;
            return c;
        }
        if (matchIdent("true")) {
            c->kind = LlvmConst::Kind::Int;
            c->intVal = 1;
            return c;
        }
        if (matchIdent("false")) {
            c->kind = LlvmConst::Kind::Int;
            c->intVal = 0;
            return c;
        }
        if (check(TokKind::Int)) {
            c->kind = LlvmConst::Kind::Int;
            std::string txt = advance().text;
            if (ty && ty->kind == LlvmType::Kind::Int && ty->intBits > 64) {
                parseLlvmInt128(txt, c->intVal, c->intValHi);
            } else {
                c->intVal = parseLlvmInt(txt);
                c->intValHi = (c->intVal < 0) ? -1 : 0;
            }
            return c;
        }
        if (check(TokKind::Float)) {
            c->kind = LlvmConst::Kind::Float;
            c->floatVal = parseLlvmFloat(advance().text);
            return c;
        }
        if (check(TokKind::GlobalId)) {
            c->kind = LlvmConst::Kind::GlobalRef;
            c->strVal = advance().text;
            return c;
        }
        if (check(TokKind::CString)) {
            c->kind = LlvmConst::Kind::StringBytes;
            c->strVal = advance().text;
            return c;
        }
        if (match(TokKind::LBracket)) {
            c->kind = LlvmConst::Kind::Aggregate;
            if (!check(TokKind::RBracket)) {
                do {
                    LlvmTypePtr et = parseType();
                    c->elems.push_back(parseConstant(et));
                } while (match(TokKind::Comma));
            }
            expect(TokKind::RBracket, "']'");
            return c;
        }
        if (match(TokKind::LBrace)) {
            c->kind = LlvmConst::Kind::Aggregate;
            c->packed = false;
            if (!check(TokKind::RBrace)) {
                do {
                    LlvmTypePtr et = parseType();
                    c->elems.push_back(parseConstant(et));
                } while (match(TokKind::Comma));
            }
            expect(TokKind::RBrace, "'}'");
            return c;
        }
        if (match(TokKind::LAngleBrace)) {
            c->kind = LlvmConst::Kind::Aggregate;
            c->packed = true;
            if (!check(TokKind::RAngleBrace)) {
                do {
                    LlvmTypePtr et = parseType();
                    c->elems.push_back(parseConstant(et));
                } while (match(TokKind::Comma));
            }
            expect(TokKind::RAngleBrace, "'}>'");
            return c;
        }
        if (match(TokKind::LAngle)) {
            c->kind = LlvmConst::Kind::Aggregate;
            if (!check(TokKind::RAngle)) {
                do {
                    LlvmTypePtr et = parseType();
                    c->elems.push_back(parseConstant(et));
                } while (match(TokKind::Comma));
            }
            expect(TokKind::RAngle, "'>'");
            return c;
        }
        if (matchIdent("splat")) {
            c->kind = LlvmConst::Kind::Aggregate;
            expect(TokKind::LParen, "'('");
            LlvmTypePtr et = parseType();
            LlvmConstPtr ev = parseConstant(et);
            expect(TokKind::RParen, "')'");
            uint64_t n = (ty && ty->kind == LlvmType::Kind::Vector) ? ty->arrayLen : 1;
            for (uint64_t i = 0; i < n; ++i) {
                c->elems.push_back(ev);
            }
            return c;
        }
        if (matchIdent("getelementptr")) {
            while (true) {
                if (matchIdent("inbounds") || matchIdent("nuw") || matchIdent("nusw")) continue;
                if (matchIdent("inrange")) {
                    if (check(TokKind::LParen)) skipBalanced(TokKind::LParen, TokKind::RParen);
                    continue;
                }
                break;
            }
            expect(TokKind::LParen, "'('");
            c->kind = LlvmConst::Kind::ConstGep;
            c->gepBaseType = parseType();
            expect(TokKind::Comma, "','");
            LlvmTypePtr ptrTy = parseType();
            c->gepBase = parseConstant(ptrTy);
            while (match(TokKind::Comma)) {
                if (matchIdent("inrange")) {
                    if (check(TokKind::LParen)) skipBalanced(TokKind::LParen, TokKind::RParen);
                }
                LlvmTypePtr idxTy = parseType();
                c->gepIndices.push_back(parseConstant(idxTy));
            }
            expect(TokKind::RParen, "')'");
            return c;
        }
        if (matchIdent("asm")) {
            c->kind = LlvmConst::Kind::InlineAsm;
            while (matchIdent("sideeffect") || matchIdent("alignstack") ||
                   matchIdent("inteldialect") || matchIdent("unwind")) {}
            if (check(TokKind::String)) {
                c->strVal = advance().text;
            }
            if (match(TokKind::Comma) && check(TokKind::String)) {
                advance(); // constraints
            }
            return c;
        }
        if (matchIdent("inttoptr") || matchIdent("ptrtoint") || matchIdent("bitcast")) {
            std::string op = toks_[pos_ - 1].text;
            expect(TokKind::LParen, "'('");
            LlvmTypePtr srcTy = parseType();
            LlvmConstPtr inner = parseConstant(srcTy);
            expectIdent("to");
            LlvmTypePtr dstTy = parseType();
            expect(TokKind::RParen, "')'");
            c->type = dstTy;
            c->inner = std::move(inner);
            if (op == "inttoptr") c->kind = LlvmConst::Kind::ConstIntToPtr;
            else if (op == "ptrtoint") c->kind = LlvmConst::Kind::ConstPtrToInt;
            else c->kind = LlvmConst::Kind::ConstBitCast;
            return c;
        }
        error("unexpected constant token '" + cur().text + "'");
    }

    LlvmValue parseValue(LlvmTypePtr ty) {
        LlvmValue v;
        v.type = ty;
        if (check(TokKind::LocalId)) {
            v.isLocal = true;
            v.localName = advance().text;
            return v;
        }
        v.isLocal = false;
        v.constant = parseConstant(ty);
        return v;
    }

    // -----------------------------------------------------------------------
    // Functions
    // -----------------------------------------------------------------------
    void parseFunction(bool isDecl) {
        advance(); // define / declare
        LlvmFunction fn;
        fn.isDecl = isDecl;
        std::vector<std::string> curFnAttrGroups;

        // Skip linkage / visibility / calling conv / return attributes before return type
        while (true) {
            if (checkIdent("private") || checkIdent("internal")) {
                fn.isInternal = true;
                advance();
            } else if (checkIdent("external") || checkIdent("linkonce") || checkIdent("linkonce_odr") ||
                       checkIdent("weak") || checkIdent("weak_odr") || checkIdent("available_externally") ||
                       checkIdent("dso_local") || checkIdent("dso_preemptable") ||
                       checkIdent("hidden") || checkIdent("protected") || checkIdent("default") ||
                       checkIdent("dllimport") || checkIdent("dllexport")) {
                advance();
            } else if (check(TokKind::Ident) && isAttrKeyword(cur().text)) {
                skipAttributes();
            } else {
                break;
            }
        }

        fn.retType = parseType();
        if (!check(TokKind::GlobalId)) {
            error("expected function name @..., got '" + cur().text + "'");
        }
        fn.name = advance().text;

        expect(TokKind::LParen, "'('");
        uint32_t anonIdx = 0;
        if (!check(TokKind::RParen)) {
            do {
                if (match(TokKind::Ellipsis)) break;
                LlvmTypePtr pty = parseType();
                skipAttributes();
                std::string pname;
                if (check(TokKind::LocalId)) {
                    pname = advance().text;
                } else {
                    pname = std::to_string(anonIdx++);
                }
                fn.params.push_back(LlvmParam{std::move(pty), std::move(pname)});
            } while (match(TokKind::Comma));
        }
        expect(TokKind::RParen, "')'");

        // Trailing function attributes / section / comdat / personality / metadata
        while (!check(TokKind::Eof) && !check(TokKind::LBrace)) {
            if (isDecl) {
                // Stop at next top-level declaration
                if (checkIdent("declare") || checkIdent("define") || checkIdent("attributes") ||
                    check(TokKind::GlobalId) || check(TokKind::LocalId)) {
                    break;
                }
                if (check(TokKind::MetaId) && cur(1).kind == TokKind::Equals) {
                    break;
                }
            }
            if (matchIdent("personality")) {
                parseType();
                if (check(TokKind::GlobalId)) advance();
                else if (checkIdent("bitcast")) {
                    advance();
                    skipBalanced(TokKind::LParen, TokKind::RParen);
                }
            } else if (matchIdent("section")) {
                expect(TokKind::String, "section string");
            } else if (matchIdent("comdat")) {
                if (check(TokKind::LParen)) skipBalanced(TokKind::LParen, TokKind::RParen);
            } else if (matchIdent("align")) {
                expect(TokKind::Int, "align int");
            } else if (check(TokKind::MetaId)) {
                advance();
                if (check(TokKind::MetaId)) advance();
            } else if (check(TokKind::AttrGroup)) {
                curFnAttrGroups.push_back(advance().text);
            } else if (check(TokKind::String) && cur(1).kind == TokKind::Equals &&
                       cur(2).kind == TokKind::String) {
                std::string k = advance().text;
                advance(); // '='
                std::string v = advance().text;
                if (k == "wasm-import-module") fn.importModule = v;
                else if (k == "wasm-import-name") fn.importName = v;
            } else if (check(TokKind::String) ||
                       (check(TokKind::Ident) && isAttrKeyword(cur().text))) {
                skipAttributes(&curFnAttrGroups);
            } else {
                break;
            }
        }

        if (!isDecl) {
            expect(TokKind::LBrace, "'{'");
            uint32_t anonBlockIdx = 0;
            for (const auto& p : fn.params) {
                if (!p.name.empty() && std::all_of(p.name.begin(), p.name.end(),
                        [](unsigned char c) { return std::isdigit(c); })) {
                    uint32_t id = static_cast<uint32_t>(std::stoul(p.name));
                    if (id + 1 > anonBlockIdx) anonBlockIdx = id + 1;
                }
            }
            LlvmBasicBlock* curBlock = nullptr;
            while (!check(TokKind::RBrace) && !check(TokKind::Eof)) {
                // Basic block label: `<ident>:` or `<int>:`
                if ((check(TokKind::Ident) || check(TokKind::Int)) && cur(1).kind == TokKind::Colon) {
                    std::string lbl = advance().text;
                    advance(); // ':'
                    fn.blocks.push_back(LlvmBasicBlock{std::move(lbl), {}});
                    curBlock = &fn.blocks.back();
                    continue;
                }
                if (!curBlock) {
                    fn.blocks.push_back(LlvmBasicBlock{std::to_string(anonBlockIdx++), {}});
                    curBlock = &fn.blocks.back();
                }
                curBlock->insts.push_back(parseInstruction());
            }
            expect(TokKind::RBrace, "'}'");
        }

        fnAttrGroups_.push_back(std::move(curFnAttrGroups));
        mod_.functions.push_back(std::move(fn));
    }

    // -----------------------------------------------------------------------
    // Instructions
    // -----------------------------------------------------------------------
    LlvmInst parseInstruction() {
        LlvmInst inst;
        if (check(TokKind::LocalId) && cur(1).kind == TokKind::Equals) {
            inst.result = advance().text;
            advance(); // '='
        }

        // Optional tail/musttail/notail prefix
        if (matchIdent("tail") || matchIdent("musttail") || matchIdent("notail")) {}

        std::string opStr = cur().text;
        expect(TokKind::Ident, "instruction opcode");

        if (opStr == "ret") {
            inst.op = LlvmOp::Ret;
            LlvmTypePtr rty = parseType();
            inst.auxType = rty;
            if (rty->kind != LlvmType::Kind::Void) {
                inst.operands.push_back(parseValue(rty));
            }
        } else if (opStr == "br") {
            inst.op = LlvmOp::Br;
            if (matchIdent("label")) {
                if (!check(TokKind::LocalId)) error("expected label %...");
                inst.trueLabel = advance().text;
            } else {
                LlvmTypePtr cty = parseType();
                inst.operands.push_back(parseValue(cty));
                expect(TokKind::Comma, "','");
                expectIdent("label");
                if (!check(TokKind::LocalId)) error("expected true label");
                inst.trueLabel = advance().text;
                expect(TokKind::Comma, "','");
                expectIdent("label");
                if (!check(TokKind::LocalId)) error("expected false label");
                inst.falseLabel = advance().text;
            }
        } else if (opStr == "switch") {
            inst.op = LlvmOp::Switch;
            LlvmTypePtr ty = parseType();
            inst.operands.push_back(parseValue(ty));
            expect(TokKind::Comma, "','");
            expectIdent("label");
            inst.trueLabel = advance().text; // default label
            expect(TokKind::LBracket, "'['");
            while (!check(TokKind::RBracket) && !check(TokKind::Eof)) {
                LlvmTypePtr cty = parseType();
                (void)cty;
                int64_t val = parseLlvmInt(cur().text);
                expect(TokKind::Int, "switch case int");
                expect(TokKind::Comma, "','");
                expectIdent("label");
                std::string target = advance().text;
                inst.switchCases.emplace_back(val, std::move(target));
            }
            expect(TokKind::RBracket, "']'");
        } else if (opStr == "unreachable") {
            inst.op = LlvmOp::Unreachable;
        } else if (opStr == "add" || opStr == "sub" || opStr == "mul" ||
                   opStr == "udiv" || opStr == "sdiv" || opStr == "urem" || opStr == "srem" ||
                   opStr == "shl" || opStr == "lshr" || opStr == "ashr" ||
                   opStr == "and" || opStr == "or" || opStr == "xor") {
            if (opStr == "add") inst.op = LlvmOp::Add;
            else if (opStr == "sub") inst.op = LlvmOp::Sub;
            else if (opStr == "mul") inst.op = LlvmOp::Mul;
            else if (opStr == "udiv") inst.op = LlvmOp::UDiv;
            else if (opStr == "sdiv") inst.op = LlvmOp::SDiv;
            else if (opStr == "urem") inst.op = LlvmOp::URem;
            else if (opStr == "srem") inst.op = LlvmOp::SRem;
            else if (opStr == "shl") inst.op = LlvmOp::Shl;
            else if (opStr == "lshr") inst.op = LlvmOp::LShr;
            else if (opStr == "ashr") inst.op = LlvmOp::AShr;
            else if (opStr == "and") inst.op = LlvmOp::And;
            else if (opStr == "or") inst.op = LlvmOp::Or;
            else inst.op = LlvmOp::Xor;

            while (matchIdent("nuw") || matchIdent("nsw") || matchIdent("exact") || matchIdent("disjoint")) {}
            LlvmTypePtr ty = parseType();
            inst.resultType = ty;
            inst.operands.push_back(parseValue(ty));
            expect(TokKind::Comma, "','");
            inst.operands.push_back(parseValue(ty));
        } else if (opStr == "fadd" || opStr == "fsub" || opStr == "fmul" ||
                   opStr == "fdiv" || opStr == "frem") {
            if (opStr == "fadd") inst.op = LlvmOp::FAdd;
            else if (opStr == "fsub") inst.op = LlvmOp::FSub;
            else if (opStr == "fmul") inst.op = LlvmOp::FMul;
            else if (opStr == "fdiv") inst.op = LlvmOp::FDiv;
            else inst.op = LlvmOp::FRem;

            skipFastMathFlags();
            LlvmTypePtr ty = parseType();
            inst.resultType = ty;
            inst.operands.push_back(parseValue(ty));
            expect(TokKind::Comma, "','");
            inst.operands.push_back(parseValue(ty));
        } else if (opStr == "fneg") {
            inst.op = LlvmOp::FNeg;
            skipFastMathFlags();
            LlvmTypePtr ty = parseType();
            inst.resultType = ty;
            inst.operands.push_back(parseValue(ty));
        } else if (opStr == "alloca") {
            inst.op = LlvmOp::Alloca;
            inst.resultType = LlvmType::makePtr();
            while (matchIdent("inalloca") || matchIdent("swifterror")) {}
            inst.auxType = parseType();
            // Optional `, i64 %n` and/or `, align N`
            while (match(TokKind::Comma)) {
                if (matchIdent("align")) {
                    inst.align = static_cast<uint32_t>(parseLlvmInt(cur().text));
                    expect(TokKind::Int, "align int");
                } else if (matchIdent("addrspace")) {
                    skipBalanced(TokKind::LParen, TokKind::RParen);
                } else if (check(TokKind::MetaId)) {
                    advance();
                    if (check(TokKind::MetaId)) advance();
                } else {
                    LlvmTypePtr cntTy = parseType();
                    inst.operands.push_back(parseValue(cntTy));
                }
            }
        } else if (opStr == "load") {
            inst.op = LlvmOp::Load;
            if (matchIdent("atomic")) {}
            if (matchIdent("volatile")) {}
            LlvmTypePtr ty = parseType();
            inst.resultType = ty;
            inst.auxType = ty;
            expect(TokKind::Comma, "','");
            LlvmTypePtr ptrTy = parseType();
            inst.operands.push_back(parseValue(ptrTy));
            skipAtomicOrdering();
            // Optional align / metadata
            while (match(TokKind::Comma)) {
                if (matchIdent("align")) {
                    inst.align = static_cast<uint32_t>(parseLlvmInt(cur().text));
                    expect(TokKind::Int, "align int");
                } else if (check(TokKind::MetaId)) {
                    advance();
                    if (check(TokKind::MetaId)) advance();
                } else {
                    advance();
                }
            }
        } else if (opStr == "store") {
            inst.op = LlvmOp::Store;
            if (matchIdent("atomic")) {}
            if (matchIdent("volatile")) {}
            LlvmTypePtr valTy = parseType();
            inst.auxType = valTy;
            inst.operands.push_back(parseValue(valTy));
            expect(TokKind::Comma, "','");
            LlvmTypePtr ptrTy = parseType();
            inst.operands.push_back(parseValue(ptrTy));
            skipAtomicOrdering();
            while (match(TokKind::Comma)) {
                if (matchIdent("align")) {
                    inst.align = static_cast<uint32_t>(parseLlvmInt(cur().text));
                    expect(TokKind::Int, "align int");
                } else if (check(TokKind::MetaId)) {
                    advance();
                    if (check(TokKind::MetaId)) advance();
                } else {
                    advance();
                }
            }
        } else if (opStr == "atomicrmw") {
            inst.op = LlvmOp::AtomicRMW;
            if (matchIdent("volatile")) {}
            inst.pred = cur().text;
            expect(TokKind::Ident, "atomicrmw operation");
            LlvmTypePtr ptrTy = parseType();
            inst.operands.push_back(parseValue(ptrTy));
            expect(TokKind::Comma, "','");
            LlvmTypePtr valTy = parseType();
            inst.resultType = valTy;
            inst.auxType = valTy;
            inst.operands.push_back(parseValue(valTy));
            skipAtomicOrdering();
            while (match(TokKind::Comma)) {
                if (matchIdent("align")) {
                    inst.align = static_cast<uint32_t>(parseLlvmInt(cur().text));
                    expect(TokKind::Int, "align int");
                } else if (check(TokKind::MetaId)) {
                    advance();
                    if (check(TokKind::MetaId)) advance();
                } else {
                    advance();
                }
            }
        } else if (opStr == "cmpxchg") {
            inst.op = LlvmOp::CmpXchg;
            while (matchIdent("weak") || matchIdent("volatile")) {}
            LlvmTypePtr ptrTy = parseType();
            inst.operands.push_back(parseValue(ptrTy));
            expect(TokKind::Comma, "','");
            LlvmTypePtr cmpTy = parseType();
            inst.auxType = cmpTy;
            inst.operands.push_back(parseValue(cmpTy));
            expect(TokKind::Comma, "','");
            LlvmTypePtr newTy = parseType();
            inst.operands.push_back(parseValue(newTy));
            inst.resultType = LlvmType::makeStruct({cmpTy, LlvmType::makeInt(1)}, false);
            skipAtomicOrdering();
            skipAtomicOrdering(); // failure ordering
            while (match(TokKind::Comma)) {
                if (matchIdent("align")) {
                    inst.align = static_cast<uint32_t>(parseLlvmInt(cur().text));
                    expect(TokKind::Int, "align int");
                } else if (check(TokKind::MetaId)) {
                    advance();
                    if (check(TokKind::MetaId)) advance();
                } else {
                    advance();
                }
            }
        } else if (opStr == "fence") {
            inst.op = LlvmOp::Fence;
            skipAtomicOrdering();
        } else if (opStr == "getelementptr") {
            inst.op = LlvmOp::GetElementPtr;
            inst.resultType = LlvmType::makePtr();
            while (matchIdent("inbounds") || matchIdent("nuw") || matchIdent("nusw")) {}
            inst.auxType = parseType();
            expect(TokKind::Comma, "','");
            LlvmTypePtr ptrTy = parseType();
            inst.operands.push_back(parseValue(ptrTy));
            while (match(TokKind::Comma)) {
                if (check(TokKind::MetaId)) {
                    advance();
                    if (check(TokKind::MetaId)) advance();
                    continue;
                }
                if (matchIdent("inrange")) {
                    if (check(TokKind::LParen)) skipBalanced(TokKind::LParen, TokKind::RParen);
                }
                LlvmTypePtr idxTy = parseType();
                inst.operands.push_back(parseValue(idxTy));
            }
        } else if (opStr == "trunc" || opStr == "zext" || opStr == "sext" ||
                   opStr == "fptoui" || opStr == "fptosi" || opStr == "uitofp" ||
                   opStr == "sitofp" || opStr == "fptrunc" || opStr == "fpext" ||
                   opStr == "ptrtoint" || opStr == "inttoptr" || opStr == "bitcast") {
            if (opStr == "trunc") inst.op = LlvmOp::Trunc;
            else if (opStr == "zext") inst.op = LlvmOp::ZExt;
            else if (opStr == "sext") inst.op = LlvmOp::SExt;
            else if (opStr == "fptoui") inst.op = LlvmOp::FPToUI;
            else if (opStr == "fptosi") inst.op = LlvmOp::FPToSI;
            else if (opStr == "uitofp") inst.op = LlvmOp::UIToFP;
            else if (opStr == "sitofp") inst.op = LlvmOp::SIToFP;
            else if (opStr == "fptrunc") inst.op = LlvmOp::FPTrunc;
            else if (opStr == "fpext") inst.op = LlvmOp::FPExt;
            else if (opStr == "ptrtoint") inst.op = LlvmOp::PtrToInt;
            else if (opStr == "inttoptr") inst.op = LlvmOp::IntToPtr;
            else inst.op = LlvmOp::BitCast;

            while (matchIdent("nneg") || matchIdent("nuw") || matchIdent("nsw")) {}
            LlvmTypePtr srcTy = parseType();
            inst.operands.push_back(parseValue(srcTy));
            expectIdent("to");
            LlvmTypePtr dstTy = parseType();
            inst.resultType = dstTy;
            inst.auxType = dstTy;
        } else if (opStr == "icmp" || opStr == "fcmp") {
            inst.op = (opStr == "icmp") ? LlvmOp::ICmp : LlvmOp::FCmp;
            if (opStr == "fcmp") skipFastMathFlags();
            if (opStr == "icmp" && matchIdent("samesign")) {}
            inst.pred = cur().text;
            expect(TokKind::Ident, "comparison predicate");
            LlvmTypePtr ty = parseType();
            if (ty->kind == LlvmType::Kind::Vector) {
                inst.resultType = LlvmType::makeVector(ty->arrayLen, LlvmType::makeInt(1));
            } else {
                inst.resultType = LlvmType::makeInt(1);
            }
            inst.operands.push_back(parseValue(ty));
            expect(TokKind::Comma, "','");
            inst.operands.push_back(parseValue(ty));
        } else if (opStr == "phi") {
            inst.op = LlvmOp::Phi;
            skipFastMathFlags();
            LlvmTypePtr ty = parseType();
            inst.resultType = ty;
            do {
                expect(TokKind::LBracket, "'['");
                LlvmValue val = parseValue(ty);
                expect(TokKind::Comma, "','");
                if (!check(TokKind::LocalId)) error("expected phi block label %...");
                std::string lbl = advance().text;
                expect(TokKind::RBracket, "']'");
                inst.phiIncoming.emplace_back(std::move(val), std::move(lbl));
            } while (match(TokKind::Comma) && check(TokKind::LBracket));
            // Note: if trailing metadata followed a comma, handle it below
            if (check(TokKind::MetaId)) {
                advance();
                if (check(TokKind::MetaId)) advance();
            }
        } else if (opStr == "select") {
            inst.op = LlvmOp::Select;
            skipFastMathFlags();
            LlvmTypePtr condTy = parseType();
            inst.operands.push_back(parseValue(condTy));
            expect(TokKind::Comma, "','");
            LlvmTypePtr tTy = parseType();
            inst.resultType = tTy;
            inst.operands.push_back(parseValue(tTy));
            expect(TokKind::Comma, "','");
            LlvmTypePtr fTy = parseType();
            inst.operands.push_back(parseValue(fTy));
        } else if (opStr == "call") {
            inst.op = LlvmOp::Call;
            skipFastMathFlags();
            skipAttributes(); // calling conv + return attrs
            LlvmTypePtr retTy = parseType();
            // Optional explicit function signature `(paramTypes...)` before callee
            if (check(TokKind::LParen)) {
                skipBalanced(TokKind::LParen, TokKind::RParen);
            }
            inst.resultType = retTy;
            inst.auxType = retTy;
            inst.callee = parseValue(LlvmType::makePtr());

            expect(TokKind::LParen, "'('");
            if (!check(TokKind::RParen)) {
                do {
                    LlvmTypePtr aty = parseType();
                    bool argNonNull = false;
                    skipAttributes(nullptr, &argNonNull);
                    if (aty->kind == LlvmType::Kind::Metadata) {
                        // e.g. metadata !12
                        if (check(TokKind::MetaId)) advance();
                        if (check(TokKind::LBrace)) skipBalanced(TokKind::LBrace, TokKind::RBrace);
                        LlvmValue mv;
                        mv.type = aty;
                        inst.callArgs.push_back(std::move(mv));
                    } else {
                        inst.callArgs.push_back(parseValue(aty));
                    }
                    inst.callArgNonNull.push_back(argNonNull);
                } while (match(TokKind::Comma));
            }
            expect(TokKind::RParen, "')'");
            // Optional operand bundles: [ "tag"(args...), ... ] and trailing call attributes (#N, nounwind, etc.)
            skipAttributes();
            while (check(TokKind::LBracket)) {
                skipBalanced(TokKind::LBracket, TokKind::RBracket);
                skipAttributes();
            }
        } else if (opStr == "extractvalue") {
            inst.op = LlvmOp::ExtractValue;
            LlvmTypePtr aggTy = parseType();
            inst.operands.push_back(parseValue(aggTy));
            LlvmTypePtr curTy = aggTy;
            while (match(TokKind::Comma)) {
                if (check(TokKind::MetaId)) {
                    advance();
                    if (check(TokKind::MetaId)) advance();
                    break;
                }
                uint32_t idx = static_cast<uint32_t>(parseLlvmInt(cur().text));
                expect(TokKind::Int, "extractvalue index");
                inst.aggIndices.push_back(idx);
                const LlvmType& resolved = mod_.resolveType(*curTy);
                if (resolved.kind == LlvmType::Kind::Struct && idx < resolved.fields.size()) {
                    curTy = resolved.fields[idx];
                } else if (resolved.kind == LlvmType::Kind::Array && resolved.elem) {
                    curTy = resolved.elem;
                }
            }
            inst.resultType = curTy;
        } else if (opStr == "insertvalue") {
            inst.op = LlvmOp::InsertValue;
            LlvmTypePtr aggTy = parseType();
            inst.resultType = aggTy;
            inst.operands.push_back(parseValue(aggTy));
            expect(TokKind::Comma, "','");
            LlvmTypePtr elemTy = parseType();
            inst.operands.push_back(parseValue(elemTy));
            while (match(TokKind::Comma)) {
                if (check(TokKind::MetaId)) {
                    advance();
                    if (check(TokKind::MetaId)) advance();
                    break;
                }
                uint32_t idx = static_cast<uint32_t>(parseLlvmInt(cur().text));
                expect(TokKind::Int, "insertvalue index");
                inst.aggIndices.push_back(idx);
            }
        } else if (opStr == "extractelement") {
            inst.op = LlvmOp::ExtractElement;
            LlvmTypePtr vecTy = parseType();
            inst.operands.push_back(parseValue(vecTy));
            expect(TokKind::Comma, "','");
            LlvmTypePtr idxTy = parseType();
            inst.operands.push_back(parseValue(idxTy));
            const LlvmType& resolved = mod_.resolveType(*vecTy);
            inst.resultType = resolved.elem ? resolved.elem : LlvmType::makeInt(32);
        } else if (opStr == "insertelement") {
            inst.op = LlvmOp::InsertElement;
            LlvmTypePtr vecTy = parseType();
            inst.resultType = vecTy;
            inst.operands.push_back(parseValue(vecTy));
            expect(TokKind::Comma, "','");
            LlvmTypePtr elemTy = parseType();
            inst.operands.push_back(parseValue(elemTy));
            expect(TokKind::Comma, "','");
            LlvmTypePtr idxTy = parseType();
            inst.operands.push_back(parseValue(idxTy));
        } else if (opStr == "shufflevector") {
            inst.op = LlvmOp::ShuffleVector;
            LlvmTypePtr v1Ty = parseType();
            inst.operands.push_back(parseValue(v1Ty));
            expect(TokKind::Comma, "','");
            LlvmTypePtr v2Ty = parseType();
            inst.operands.push_back(parseValue(v2Ty));
            expect(TokKind::Comma, "','");
            LlvmTypePtr maskTy = parseType();
            LlvmConstPtr maskConst = parseConstant(maskTy);
            uint64_t outLen = (maskTy && maskTy->kind == LlvmType::Kind::Vector) ? maskTy->arrayLen : 1;
            const LlvmType& resolvedV1 = mod_.resolveType(*v1Ty);
            inst.resultType = LlvmType::makeVector(outLen, resolvedV1.elem ? resolvedV1.elem : LlvmType::makeInt(32));
            if (maskConst->kind == LlvmConst::Kind::ZeroInit) {
                inst.shuffleMask.assign(outLen, 0);
            } else if (maskConst->kind == LlvmConst::Kind::Undef) {
                inst.shuffleMask.assign(outLen, -1);
            } else if (maskConst->kind == LlvmConst::Kind::Aggregate) {
                for (const auto& el : maskConst->elems) {
                    if (el->kind == LlvmConst::Kind::Int) {
                        inst.shuffleMask.push_back(static_cast<int32_t>(el->intVal));
                    } else {
                        inst.shuffleMask.push_back(-1);
                    }
                }
            }
        } else if (opStr == "freeze") {
            inst.op = LlvmOp::Freeze;
            LlvmTypePtr ty = parseType();
            inst.resultType = ty;
            inst.operands.push_back(parseValue(ty));
        } else {
            error("unsupported LLVM instruction '" + opStr + "'");
        }

        skipMetadataTrailing();
        return inst;
    }

    void skipFastMathFlags() {
        while (matchIdent("nnan") || matchIdent("ninf") || matchIdent("nsz") ||
               matchIdent("arcp") || matchIdent("contract") || matchIdent("afn") ||
               matchIdent("reassoc") || matchIdent("fast")) {}
    }

    void skipAtomicOrdering() {
        if (matchIdent("syncscope")) {
            if (check(TokKind::LParen)) skipBalanced(TokKind::LParen, TokKind::RParen);
        }
        if (matchIdent("unordered") || matchIdent("monotonic") || matchIdent("acquire") ||
            matchIdent("release") || matchIdent("acq_rel") || matchIdent("seq_cst")) {}
    }

    std::vector<Token> toks_;
    size_t pos_ = 0;
    LlvmModule mod_;
    std::vector<std::vector<std::string>> fnAttrGroups_;
    std::unordered_map<std::string, std::string> attrGroupImportMod_;
    std::unordered_map<std::string, std::string> attrGroupImportName_;
};

} // namespace

bool isLlvmBitcode(const uint8_t* data, size_t size) noexcept {
    if (!data || size < 4) return false;
    // Raw LLVM bitcode stream: 'B', 'C', 0xC0, 0xDE
    if (data[0] == 0x42 && data[1] == 0x43 && data[2] == 0xC0 && data[3] == 0xDE) {
        return true;
    }
    // LLVM bitcode wrapper: 0x0B17C0DE (little-endian: DE C0 17 0B)
    if (data[0] == 0xDE && data[1] == 0xC0 && data[2] == 0x17 && data[3] == 0x0B) {
        return true;
    }
    return false;
}

bool isLlvmBitcode(std::string_view data) noexcept {
    return isLlvmBitcode(reinterpret_cast<const uint8_t*>(data.data()), data.size());
}

namespace {

struct ExecResult {
    bool spawned = false;
    int  exitCode = -1;
    std::string out;
    std::string err;
};

ExecResult runSubprocessCapture(const std::vector<std::string>& argv) {
    ExecResult res;
    int outPipe[2] = {-1, -1};
    int errPipe[2] = {-1, -1};
    if (::pipe(outPipe) != 0) return res;
    if (::pipe(errPipe) != 0) {
        ::close(outPipe[0]);
        ::close(outPipe[1]);
        return res;
    }

    pid_t pid = ::fork();
    if (pid < 0) {
        ::close(outPipe[0]); ::close(outPipe[1]);
        ::close(errPipe[0]); ::close(errPipe[1]);
        return res;
    }
    if (pid == 0) {
        ::dup2(outPipe[1], STDOUT_FILENO);
        ::dup2(errPipe[1], STDERR_FILENO);
        ::close(outPipe[0]); ::close(outPipe[1]);
        ::close(errPipe[0]); ::close(errPipe[1]);

        std::vector<char*> cargv;
        cargv.reserve(argv.size() + 1);
        for (const auto& s : argv) cargv.push_back(const_cast<char*>(s.c_str()));
        cargv.push_back(nullptr);
        ::execvp(cargv[0], cargv.data());
        ::_exit(127);
    }

    ::close(outPipe[1]);
    ::close(errPipe[1]);

    // Read both pipes (drain stdout then stderr; stderr is small for disassemblers)
    char buf[4096];
    ssize_t n;
    while ((n = ::read(outPipe[0], buf, sizeof(buf))) > 0) {
        res.out.append(buf, static_cast<size_t>(n));
    }
    while ((n = ::read(errPipe[0], buf, sizeof(buf))) > 0) {
        res.err.append(buf, static_cast<size_t>(n));
    }
    ::close(outPipe[0]);
    ::close(errPipe[0]);

    int status = 0;
    ::waitpid(pid, &status, 0);
    if (WIFEXITED(status)) {
        res.exitCode = WEXITSTATUS(status);
        res.spawned  = (res.exitCode != 127);
    }
    return res;
}

} // namespace

std::string disassembleLlvmBitcode(std::string_view bitcode) {
    if (!isLlvmBitcode(bitcode)) {
        throw CompileError("LLVM bitcode: invalid magic header");
    }

    // Write bitcode to a private temporary file with .bc suffix
    std::string tmpl = "/tmp/segmem_bc_XXXXXX.bc";
    int fd = ::mkstemps(tmpl.data(), 3);
    if (fd < 0) {
        throw CompileError("LLVM bitcode: failed to create temporary file");
    }
    struct TempFileGuard {
        std::string path;
        ~TempFileGuard() { if (!path.empty()) ::unlink(path.c_str()); }
    } guard{tmpl};

    const uint8_t* ptr = reinterpret_cast<const uint8_t*>(bitcode.data());
    size_t remaining = bitcode.size();
    while (remaining > 0) {
        ssize_t w = ::write(fd, ptr, remaining);
        if (w <= 0) {
            ::close(fd);
            throw CompileError("LLVM bitcode: failed to write temporary file");
        }
        ptr += w;
        remaining -= static_cast<size_t>(w);
    }
    ::close(fd);

    std::vector<std::vector<std::string>> candidates;
    if (const char* envTool = std::getenv("SEGMEM_LLVM_DIS"); envTool && envTool[0] != '\0') {
        candidates.push_back({envTool, tmpl, "-o", "-"});
    }
    candidates.push_back({"llvm-dis", tmpl, "-o", "-"});
    candidates.push_back({
        "clang", "--target=wasm64-unknown-unknown", "-x", "ir",
        "-S", "-emit-llvm", "-O0", "-Wno-override-module", tmpl, "-o", "-"
    });

    std::string lastErr;
    for (const auto& cmd : candidates) {
        ExecResult r = runSubprocessCapture(cmd);
        if (!r.spawned) continue;
        if (r.exitCode == 0 && !r.out.empty()) {
            return r.out;
        }
        lastErr = r.err.empty() ? ("exit code " + std::to_string(r.exitCode)) : r.err;
        break; // Tool existed and rejected the bitcode as malformed
    }

    if (lastErr.empty()) {
        throw CompileError("LLVM bitcode: no disassembler found (install llvm-dis or clang, or set SEGMEM_LLVM_DIS)");
    }
    throw CompileError("LLVM bitcode decode failed: " + lastErr);
}

LlvmModule parseLlvmIr(std::string_view src) {
    if (isLlvmBitcode(src)) {
        std::string irText = disassembleLlvmBitcode(src);
        LlvmLexer lexer(irText);
        auto toks = lexer.tokenize();
        LlvmParser parser(std::move(toks));
        return parser.parse();
    }
    LlvmLexer lexer(src);
    auto toks = lexer.tokenize();
    LlvmParser parser(std::move(toks));
    return parser.parse();
}

} // namespace segmem
