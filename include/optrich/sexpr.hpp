#pragma once

#include <cstdint>
#include <string>
#include <string_view>
#include <vector>

namespace optrich {

struct SExpr {
    enum class Kind : uint8_t { Atom, String, List };

    Kind kind = Kind::Atom;
    std::string text;          // Atom text or decoded raw bytes for String
    std::vector<SExpr> list;   // Children for List
    uint32_t line = 1;
    uint32_t col  = 1;

    bool isAtom() const noexcept   { return kind == Kind::Atom; }
    bool isString() const noexcept { return kind == Kind::String; }
    bool isList() const noexcept   { return kind == Kind::List; }

    bool isAtom(std::string_view s) const noexcept {
        return kind == Kind::Atom && text == s;
    }

    bool isListWithHead(std::string_view head) const noexcept {
        return kind == Kind::List && !list.empty() && list[0].isAtom(head);
    }
};

// Parse zero or more top-level S-expressions from WAT source text.
// Throws CompileError on lexical or syntax errors.
std::vector<SExpr> parseSExprs(std::string_view src);

} // namespace optrich
