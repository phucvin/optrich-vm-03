#include "optrich/sexpr.hpp"
#include "optrich/types.hpp"

#include <cctype>
#include <string>

namespace optrich {

namespace {

class Lexer {
public:
    explicit Lexer(std::string_view src) : src_(src) {}

    std::vector<SExpr> parseAll() {
        std::vector<SExpr> out;
        skipWhitespaceAndComments();
        while (!eof()) {
            if (peek() == ')') {
                error("unexpected ')'");
            }
            out.push_back(parseOne());
            skipWhitespaceAndComments();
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
        if (c == '\n') {
            ++line_;
            col_ = 1;
        } else {
            ++col_;
        }
        return c;
    }

    [[noreturn]] void error(const std::string& msg) const {
        throw CompileError("WAT parse error at " + std::to_string(line_) + ":" +
                           std::to_string(col_) + ": " + msg);
    }

    void skipWhitespaceAndComments() {
        while (!eof()) {
            char c = peek();
            if (c == ' ' || c == '\t' || c == '\r' || c == '\n') {
                advance();
                continue;
            }
            // Line comment: ;; ...
            if (c == ';' && peek(1) == ';') {
                while (!eof() && peek() != '\n') {
                    advance();
                }
                continue;
            }
            // Nested block comment: (; ... ;)
            if (c == '(' && peek(1) == ';') {
                advance();
                advance();
                int depth = 1;
                while (!eof() && depth > 0) {
                    if (peek() == '(' && peek(1) == ';') {
                        advance();
                        advance();
                        ++depth;
                    } else if (peek() == ';' && peek(1) == ')') {
                        advance();
                        advance();
                        --depth;
                    } else {
                        advance();
                    }
                }
                if (depth > 0) {
                    error("unterminated block comment '(;'");
                }
                continue;
            }
            break;
        }
    }

    static int hexVal(char c) {
        if (c >= '0' && c <= '9') return c - '0';
        if (c >= 'a' && c <= 'f') return 10 + (c - 'a');
        if (c >= 'A' && c <= 'F') return 10 + (c - 'A');
        return -1;
    }

    static void appendUtf8(std::string& out, uint32_t cp) {
        if (cp <= 0x7F) {
            out.push_back(static_cast<char>(cp));
        } else if (cp <= 0x7FF) {
            out.push_back(static_cast<char>(0xC0 | (cp >> 6)));
            out.push_back(static_cast<char>(0x80 | (cp & 0x3F)));
        } else if (cp <= 0xFFFF) {
            out.push_back(static_cast<char>(0xE0 | (cp >> 12)));
            out.push_back(static_cast<char>(0x80 | ((cp >> 6) & 0x3F)));
            out.push_back(static_cast<char>(0x80 | (cp & 0x3F)));
        } else {
            out.push_back(static_cast<char>(0xF0 | (cp >> 18)));
            out.push_back(static_cast<char>(0x80 | ((cp >> 12) & 0x3F)));
            out.push_back(static_cast<char>(0x80 | ((cp >> 6) & 0x3F)));
            out.push_back(static_cast<char>(0x80 | (cp & 0x3F)));
        }
    }

    SExpr parseString() {
        SExpr expr;
        expr.kind = SExpr::Kind::String;
        expr.line = line_;
        expr.col  = col_;
        advance(); // opening '"'

        while (!eof() && peek() != '"') {
            char c = advance();
            if (c == '\\') {
                if (eof()) error("unterminated string escape");
                char e = advance();
                switch (e) {
                    case 't':  expr.text.push_back('\t'); break;
                    case 'n':  expr.text.push_back('\n'); break;
                    case 'r':  expr.text.push_back('\r'); break;
                    case '"':  expr.text.push_back('"');  break;
                    case '\'': expr.text.push_back('\''); break;
                    case '\\': expr.text.push_back('\\'); break;
                    case '0': {
                        // Support both C-style \0 and Wasm \00 hex escape
                        int h2 = hexVal(peek());
                        if (h2 >= 0) {
                            advance();
                            expr.text.push_back(static_cast<char>(h2));
                        } else {
                            expr.text.push_back('\0');
                        }
                        break;
                    }
                    case 'u': {
                        if (peek() != '{') error("expected '{' after \\u");
                        advance();
                        uint32_t cp = 0;
                        int digits = 0;
                        while (!eof() && peek() != '}') {
                            int hv = hexVal(advance());
                            if (hv < 0) error("invalid hex digit in \\u{...}");
                            cp = (cp << 4) | static_cast<uint32_t>(hv);
                            ++digits;
                            if (cp > 0x10FFFF) error("unicode codepoint out of range");
                        }
                        if (digits == 0 || eof()) error("unterminated \\u{...}");
                        advance(); // '}'
                        appendUtf8(expr.text, cp);
                        break;
                    }
                    default: {
                        int h1 = hexVal(e);
                        if (h1 >= 0) {
                            int h2 = hexVal(peek());
                            if (h2 < 0) error("expected two hex digits in \\xx escape");
                            advance();
                            expr.text.push_back(static_cast<char>((h1 << 4) | h2));
                        } else {
                            error(std::string("unknown string escape \\") + e);
                        }
                        break;
                    }
                }
            } else {
                expr.text.push_back(c);
            }
        }

        if (eof()) error("unterminated string literal");
        advance(); // closing '"'
        return expr;
    }

    SExpr parseAtom() {
        SExpr expr;
        expr.kind = SExpr::Kind::Atom;
        expr.line = line_;
        expr.col  = col_;
        while (!eof()) {
            char c = peek();
            if (c == ' ' || c == '\t' || c == '\r' || c == '\n' ||
                c == '(' || c == ')' || c == '"' || c == ';') {
                break;
            }
            expr.text.push_back(advance());
        }
        return expr;
    }

    SExpr parseList() {
        SExpr expr;
        expr.kind = SExpr::Kind::List;
        expr.line = line_;
        expr.col  = col_;
        advance(); // '('
        skipWhitespaceAndComments();
        while (!eof() && peek() != ')') {
            expr.list.push_back(parseOne());
            skipWhitespaceAndComments();
        }
        if (eof()) {
            error("unterminated '('");
        }
        advance(); // ')'
        return expr;
    }

    SExpr parseOne() {
        char c = peek();
        if (c == '(') return parseList();
        if (c == '"') return parseString();
        return parseAtom();
    }

    std::string_view src_;
    size_t pos_    = 0;
    uint32_t line_ = 1;
    uint32_t col_  = 1;
};

} // namespace

std::vector<SExpr> parseSExprs(std::string_view src) {
    Lexer lex(src);
    return lex.parseAll();
}

} // namespace optrich
