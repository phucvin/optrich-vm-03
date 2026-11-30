#include "segmem/binaryen_opt.hpp"
#include "segmem/sexpr.hpp"
#include "segmem/types.hpp"

#include <algorithm>
#include <cstdlib>
#include <fstream>
#include <memory>
#include <set>
#include <sstream>
#include <string>
#include <sys/wait.h>
#include <unistd.h>
#include <unordered_map>
#include <unordered_set>
#include <utility>
#include <vector>

#ifdef SEGMEM_USE_LIBBINARYEN
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wunused-parameter"
#pragma GCC diagnostic ignored "-Wpedantic"
#include "ir/effects.h"
#include "parser/wat-parser.h"
#include "pass.h"
#include "support/colors.h"
#include "wasm.h"
#pragma GCC diagnostic pop
#endif

namespace segmem {

namespace {

// ---- Helpers to construct SExpr nodes ----

SExpr mkAtom(std::string s) {
    SExpr e;
    e.kind = SExpr::Kind::Atom;
    e.text = std::move(s);
    return e;
}

SExpr mkStr(std::string s) {
    SExpr e;
    e.kind = SExpr::Kind::String;
    e.text = std::move(s);
    return e;
}

SExpr mkList(std::vector<SExpr> items) {
    SExpr e;
    e.kind = SExpr::Kind::List;
    e.list = std::move(items);
    return e;
}

bool isIdentAtom(const SExpr& e) {
    return e.isAtom() && !e.text.empty() && e.text[0] == '$';
}

std::string stripDollar(std::string_view s) {
    return (!s.empty() && s[0] == '$') ? std::string(s.substr(1)) : std::string(s);
}

// ---- SExpr WAT Formatter ----

void writeEscapedWatString(std::string& out, std::string_view bytes) {
    static constexpr char kHex[] = "0123456789abcdef";
    out.push_back('"');
    for (unsigned char c : bytes) {
        if (c == '"') {
            out += "\\\"";
        } else if (c == '\\') {
            out += "\\\\";
        } else if (c >= 0x20 && c < 0x7f) {
            out.push_back(static_cast<char>(c));
        } else {
            out.push_back('\\');
            out.push_back(kHex[(c >> 4) & 0xF]);
            out.push_back(kHex[c & 0xF]);
        }
    }
    out.push_back('"');
}

void formatSExprImpl(const SExpr& node, int indent, std::string& out) {
    if (node.isString()) {
        writeEscapedWatString(out, node.text);
        return;
    }
    if (node.isAtom()) {
        out += node.text;
        return;
    }
    if (node.list.empty()) {
        out += "()";
        return;
    }

    const std::string_view head = node.list[0].isAtom() ? std::string_view(node.list[0].text) : std::string_view{};

    if (head == "module") {
        out += "(module\n";
        for (size_t i = 1; i < node.list.size(); ++i) {
            out.append(2, ' ');
            formatSExprImpl(node.list[i], 2, out);
            out.push_back('\n');
        }
        out.push_back(')');
        return;
    }

    if (head == "func") {
        out += "(func";
        size_t idx = 1;
        while (idx < node.list.size()) {
            const SExpr& c = node.list[idx];
            if (isIdentAtom(c)) {
                out.push_back(' ');
                out += c.text;
                ++idx;
            } else if (c.isList() && !c.list.empty() && c.list[0].isAtom() &&
                       (c.list[0].text == "export" || c.list[0].text == "import" ||
                        c.list[0].text == "type" || c.list[0].text == "param" ||
                        c.list[0].text == "result")) {
                out.push_back(' ');
                formatSExprImpl(c, indent, out);
                ++idx;
            } else {
                break;
            }
        }
        if (idx == node.list.size()) {
            out.push_back(')');
            return;
        }
        out.push_back('\n');
        for (; idx < node.list.size(); ++idx) {
            out.append(static_cast<size_t>(indent + 2), ' ');
            formatSExprImpl(node.list[idx], indent + 2, out);
            out.push_back('\n');
        }
        out.append(static_cast<size_t>(indent), ' ');
        out.push_back(')');
        return;
    }

    if (head == "block" || head == "loop") {
        out.push_back('(');
        out += head;
        size_t idx = 1;
        if (idx < node.list.size() && isIdentAtom(node.list[idx])) {
            out.push_back(' ');
            out += node.list[idx].text;
            ++idx;
        }
        while (idx < node.list.size() && node.list[idx].isList() && !node.list[idx].list.empty() &&
               node.list[idx].list[0].isAtom() &&
               (node.list[idx].list[0].text == "type" || node.list[idx].list[0].text == "param" ||
                node.list[idx].list[0].text == "result")) {
            out.push_back(' ');
            formatSExprImpl(node.list[idx], indent, out);
            ++idx;
        }
        out.push_back('\n');
        for (; idx < node.list.size(); ++idx) {
            out.append(static_cast<size_t>(indent + 2), ' ');
            formatSExprImpl(node.list[idx], indent + 2, out);
            out.push_back('\n');
        }
        out.append(static_cast<size_t>(indent), ' ');
        out.push_back(')');
        return;
    }

    if (head == "if") {
        out += "(if";
        size_t idx = 1;
        while (idx < node.list.size() && node.list[idx].isList() && !node.list[idx].list.empty() &&
               node.list[idx].list[0].isAtom() &&
               (node.list[idx].list[0].text == "type" || node.list[idx].list[0].text == "param" ||
                node.list[idx].list[0].text == "result")) {
            out.push_back(' ');
            formatSExprImpl(node.list[idx], indent, out);
            ++idx;
        }
        while (idx < node.list.size() &&
               !(node.list[idx].isListWithHead("then") || node.list[idx].isListWithHead("else"))) {
            out.push_back(' ');
            formatSExprImpl(node.list[idx], indent, out);
            ++idx;
        }
        out.push_back('\n');
        for (; idx < node.list.size(); ++idx) {
            out.append(static_cast<size_t>(indent + 2), ' ');
            formatSExprImpl(node.list[idx], indent + 2, out);
            out.push_back('\n');
        }
        out.append(static_cast<size_t>(indent), ' ');
        out.push_back(')');
        return;
    }

    if (head == "then" || head == "else") {
        out.push_back('(');
        out += head;
        out.push_back('\n');
        for (size_t idx = 1; idx < node.list.size(); ++idx) {
            out.append(static_cast<size_t>(indent + 2), ' ');
            formatSExprImpl(node.list[idx], indent + 2, out);
            out.push_back('\n');
        }
        out.append(static_cast<size_t>(indent), ' ');
        out.push_back(')');
        return;
    }

    out.push_back('(');
    for (size_t i = 0; i < node.list.size(); ++i) {
        if (i > 0) out.push_back(' ');
        formatSExprImpl(node.list[i], indent, out);
    }
    out.push_back(')');
}

std::string formatSExpr(const SExpr& node) {
    std::string out;
    out.reserve(4096);
    formatSExprImpl(node, 0, out);
    out.push_back('\n');
    return out;
}

// ---- SegMem Shim Table ----

struct OpSig {
    std::vector<std::string> params;
    std::vector<std::string> results;
};

const std::unordered_map<std::string, OpSig>& segmemOpSigs() {
    static const std::unordered_map<std::string, OpSig> kSigs = {
        {"funcref.to_i32",   {{"funcref"}, {"i32"}}},
        {"funcref.from_i32", {{"i32"}, {"funcref"}}},
        {"ptr.to_i64",       {{"eqref"}, {"i64"}}},
        {"ptr.from_i64",     {{"i64"}, {"eqref"}}},
        {"ptr.add",          {{"eqref", "i32"}, {"eqref"}}},
        {"ptr.alloc",        {{"i32"}, {"eqref"}}},
        {"ptr.free",         {{"eqref"}, {}}},
        {"ptr.frame_alloc",  {{"i32"}, {"eqref"}}},
        {"ptr.frame_free",   {{"eqref"}, {}}},
        {"ptr.realloc",      {{"eqref", "i32"}, {"eqref"}}},
        {"ptr.len",          {{"eqref"}, {"i32"}}},
        {"ptr.copy",         {{"eqref", "eqref", "i32"}, {}}},
        {"ptr.fill",         {{"eqref", "i32", "i32"}, {}}},
        {"ptr.cmp",          {{"eqref", "eqref", "i32"}, {"i32"}}},
        {"ptr.read_u8",      {{"eqref", "i32"}, {"i32"}}},
        {"ptr.read_i8",      {{"eqref", "i32"}, {"i32"}}},
        {"ptr.read_u16",     {{"eqref", "i32"}, {"i32"}}},
        {"ptr.read_i16",     {{"eqref", "i32"}, {"i32"}}},
        {"ptr.read_i32",     {{"eqref", "i32"}, {"i32"}}},
        {"ptr.read_i64",     {{"eqref", "i32"}, {"i64"}}},
        {"ptr.read_f32",     {{"eqref", "i32"}, {"f32"}}},
        {"ptr.read_f64",     {{"eqref", "i32"}, {"f64"}}},
        {"ptr.read_ptr",     {{"eqref", "i32"}, {"eqref"}}},
        {"ptr.write_u8",     {{"eqref", "i32", "i32"}, {}}},
        {"ptr.write_u16",    {{"eqref", "i32", "i32"}, {}}},
        {"ptr.write_i32",    {{"eqref", "i32", "i32"}, {}}},
        {"ptr.write_i64",    {{"eqref", "i32", "i64"}, {}}},
        {"ptr.write_f32",    {{"eqref", "i32", "f32"}, {}}},
        {"ptr.write_f64",    {{"eqref", "i32", "f64"}, {}}},
        {"ptr.write_ptr",    {{"eqref", "i32", "eqref"}, {}}},
    };
    return kSigs;
}

std::string shimFuncName(std::string_view op) {
    std::string name = "$__op_";
    name.reserve(6 + op.size());
    for (char c : op) {
        name.push_back(c == '.' ? '_' : c);
    }
    return name;
}

std::string lowerType(const std::string& t) {
    return (t == "ptr") ? "eqref" : t;
}

std::string liftType(const std::string& t) {
    return (t == "eqref") ? "ptr" : t;
}

std::string liftTypeNodeStr(const SExpr& node) {
    if (node.isAtom()) return liftType(node.text);
    if (node.isListWithHead("ref")) {
        // (ref eq), (ref null eq), (ref none), (ref null none), (ref func), (ref null func)
        const std::string& heap = node.list.back().text;
        if (heap == "eq" || heap == "none" || heap == "any") return "ptr";
        if (heap == "func" || heap == "nofunc") return "funcref";
    }
    return "i32";
}

SExpr liftTypeNode(const SExpr& node) {
    if (node.isAtom()) return mkAtom(liftType(node.text));
    if (node.isListWithHead("ref")) {
        const std::string& heap = node.list.back().text;
        if (heap == "eq" || heap == "none" || heap == "any") return mkAtom("ptr");
        if (heap == "func" || heap == "nofunc") return mkAtom("funcref");
    }
    return node;
}

bool isZeroExtRead(const SExpr& e, std::string_view readOp) {
    if (e.isListWithHead(readOp)) return true;
    if (e.isListWithHead("local.tee") && e.list.size() == 3 &&
        e.list[2].isListWithHead(readOp)) {
        return true;
    }
    return false;
}

bool isI32Const(const SExpr& e, std::string_view val) {
    return e.isListWithHead("i32.const") && e.list.size() == 2 &&
           e.list[1].isAtom(val);
}

// ---- Lowering: SegMem WAT -> Standard Wasm (+GC/multivalue) WAT ----

struct LowerCtx {
    std::vector<SExpr> dataNodes;
    std::vector<std::string> dataNames;
    std::unordered_map<std::string, OpSig> typeSigs;
    std::vector<SExpr> typeNodes;
    std::set<std::string> usedShims;
    std::set<std::string> usedPtrData;
    std::set<std::string> usedCallRefSigs;
    std::set<std::string> usedRefFuncs;
    std::unordered_map<std::string, std::vector<std::string>> funcResults;
    std::unordered_map<std::string, std::string> globalTypes;
};

OpSig parseSigFromList(const std::vector<SExpr>& items, size_t startIdx) {
    OpSig sig;
    size_t idx = startIdx;
    while (idx < items.size()) {
        const SExpr& it = items[idx];
        if (it.isListWithHead("param")) {
            if (it.list.size() >= 3 && isIdentAtom(it.list[1])) {
                sig.params.push_back(lowerType(it.list[2].text));
            } else {
                for (size_t j = 1; j < it.list.size(); ++j) {
                    sig.params.push_back(lowerType(it.list[j].text));
                }
            }
            ++idx;
        } else if (it.isListWithHead("result")) {
            for (size_t j = 1; j < it.list.size(); ++j) {
                sig.results.push_back(lowerType(it.list[j].text));
            }
            ++idx;
        } else if (it.isListWithHead("type") || it.isListWithHead("export") || it.isListWithHead("import")) {
            ++idx;
        } else {
            break;
        }
    }
    return sig;
}

std::string inferExprType(const SExpr& node,
                          const std::unordered_map<std::string, std::string>& localTypes,
                          const LowerCtx& ctx) {
    if (!node.isList() || node.list.empty() || !node.list[0].isAtom()) return {};
    const std::string& op = node.list[0].text;
    if ((op == "local.get" || op == "local.tee") && node.list.size() >= 2) {
        auto it = localTypes.find(node.list[1].text);
        return it == localTypes.end() ? std::string{} : it->second;
    }
    if (op == "global.get" && node.list.size() >= 2) {
        auto it = ctx.globalTypes.find(node.list[1].text);
        return it == ctx.globalTypes.end() ? std::string{} : it->second;
    }
    if (op == "ptr.null" || op == "ptr.data" || op == "ptr.alloc" ||
        op == "ptr.frame_alloc" || op == "ptr.realloc" || op == "ptr.add" ||
        op == "ptr.read_ptr" || op == "ptr.from_i64") {
        return "eqref";
    }
    if (op == "ref.func" || op == "funcref.from_i32") {
        return "funcref";
    }
    if (op == "select" && node.list.size() >= 3) {
        std::string t = inferExprType(node.list[1], localTypes, ctx);
        return t.empty() ? inferExprType(node.list[2], localTypes, ctx) : t;
    }
    if (op == "call" && node.list.size() >= 2) {
        auto it = ctx.funcResults.find(node.list[1].text);
        if (it != ctx.funcResults.end() && it->second.size() == 1) return it->second[0];
        return {};
    }
    if (op.starts_with("i32.") || op == "ptr.is_null" || op == "ptr.eq" || op == "ptr.ne" ||
        op == "ptr.len" || op == "ptr.cmp" || op == "ptr.read_u8" || op == "ptr.read_i8" ||
        op == "ptr.read_u16" || op == "ptr.read_i16" || op == "ptr.read_i32" ||
        op == "funcref.to_i32") {
        return "i32";
    }
    if (op.starts_with("i64.") || op == "ptr.read_i64" || op == "ptr.to_i64") return "i64";
    if (op.starts_with("f32.") || op == "ptr.read_f32") return "f32";
    if (op.starts_with("f64.") || op == "ptr.read_f64") return "f64";
    return {};
}

SExpr lowerExpr(const SExpr& node,
                const std::unordered_map<std::string, std::string>& localTypes,
                LowerCtx& ctx) {
    if (!node.isList() || node.list.empty()) return node;
    if (!node.list[0].isAtom()) {
        std::vector<SExpr> out;
        out.reserve(node.list.size());
        for (const auto& c : node.list) out.push_back(lowerExpr(c, localTypes, ctx));
        return mkList(std::move(out));
    }

    const std::string& op = node.list[0].text;
    if (op == "ptr.null") {
        return mkList({mkAtom("ref.null"), mkAtom("eq")});
    }
    if (op == "ptr.is_null" && node.list.size() >= 2) {
        return mkList({mkAtom("ref.is_null"), lowerExpr(node.list[1], localTypes, ctx)});
    }
    if (op == "ptr.eq" && node.list.size() >= 3) {
        return mkList({mkAtom("ref.eq"),
                       lowerExpr(node.list[1], localTypes, ctx),
                       lowerExpr(node.list[2], localTypes, ctx)});
    }
    if (op == "ptr.ne" && node.list.size() >= 3) {
        return mkList({mkAtom("i32.eqz"),
                       mkList({mkAtom("ref.eq"),
                               lowerExpr(node.list[1], localTypes, ctx),
                               lowerExpr(node.list[2], localTypes, ctx)})});
    }
    if (op == "ptr.data" && node.list.size() >= 2) {
        ctx.usedPtrData.insert(node.list[1].text);
        return mkList({mkAtom("global.get"), mkAtom("$__pdata_" + stripDollar(node.list[1].text))});
    }
    if (op == "ref.func" && node.list.size() >= 2) {
        ctx.usedRefFuncs.insert(node.list[1].text);
        return mkList({mkAtom("ref.func"), node.list[1]});
    }
    if (op == "call_ref" && node.list.size() >= 2 && node.list[1].isListWithHead("type")) {
        const std::string& sigName = node.list[1].list[1].text;
        ctx.usedCallRefSigs.insert(sigName);
        std::vector<SExpr> out;
        out.reserve(node.list.size());
        out.push_back(mkAtom("call"));
        out.push_back(mkAtom("$__op_call_ref_" + stripDollar(sigName)));
        for (size_t i = 2; i < node.list.size(); ++i) {
            out.push_back(lowerExpr(node.list[i], localTypes, ctx));
        }
        return mkList(std::move(out));
    }
    if (segmemOpSigs().count(op)) {
        ctx.usedShims.insert(op);
        std::vector<SExpr> out;
        out.reserve(node.list.size() + 1);
        out.push_back(mkAtom("call"));
        out.push_back(mkAtom(shimFuncName(op)));
        for (size_t i = 1; i < node.list.size(); ++i) {
            out.push_back(lowerExpr(node.list[i], localTypes, ctx));
        }
        SExpr callExpr = mkList(std::move(out));
        if (op == "ptr.read_u8") {
            return mkList({mkAtom("i32.and"), std::move(callExpr),
                           mkList({mkAtom("i32.const"), mkAtom("255")})});
        }
        if (op == "ptr.read_u16") {
            return mkList({mkAtom("i32.and"), std::move(callExpr),
                           mkList({mkAtom("i32.const"), mkAtom("65535")})});
        }
        return callExpr;
    }
    if (op == "select") {
        bool hasResult = node.list.size() > 1 && node.list[1].isListWithHead("result");
        if (!hasResult && node.list.size() == 4) {
            std::string t = inferExprType(node.list[1], localTypes, ctx);
            if (t.empty()) t = inferExprType(node.list[2], localTypes, ctx);
            SExpr a = lowerExpr(node.list[1], localTypes, ctx);
            SExpr b = lowerExpr(node.list[2], localTypes, ctx);
            SExpr c = lowerExpr(node.list[3], localTypes, ctx);
            if (t == "eqref" || t == "funcref") {
                return mkList({mkAtom("select"), mkList({mkAtom("result"), mkAtom(t)}),
                               std::move(a), std::move(b), std::move(c)});
            }
            return mkList({mkAtom("select"), std::move(a), std::move(b), std::move(c)});
        }
    }
    if (op == "param" || op == "result" || op == "local") {
        std::vector<SExpr> out;
        out.reserve(node.list.size());
        out.push_back(node.list[0]);
        for (size_t i = 1; i < node.list.size(); ++i) {
            if (node.list[i].isAtom()) {
                out.push_back(mkAtom(lowerType(node.list[i].text)));
            } else {
                out.push_back(node.list[i]);
            }
        }
        return mkList(std::move(out));
    }

    std::vector<SExpr> out;
    out.reserve(node.list.size());
    for (const auto& c : node.list) {
        out.push_back(lowerExpr(c, localTypes, ctx));
    }
    return mkList(std::move(out));
}

SExpr lowerModule(const SExpr& mod, LowerCtx& ctx) {
    if (!mod.isListWithHead("module")) {
        throw CompileError("Binaryen bridge expected top-level (module ...)");
    }

    // Pass 1: collect types, data, globals, func signatures
    for (size_t i = 1; i < mod.list.size(); ++i) {
        const SExpr& item = mod.list[i];
        if (!item.isList() || item.list.empty() || !item.list[0].isAtom()) continue;
        const std::string& head = item.list[0].text;
        if (head == "type" && item.list.size() >= 3 && item.list[2].isListWithHead("func")) {
            std::string tname = item.list[1].text;
            ctx.typeSigs[tname] = parseSigFromList(item.list[2].list, 1);
            ctx.typeNodes.push_back(item);
        } else if (head == "data" && item.list.size() >= 2) {
            ctx.dataNames.push_back(item.list[1].text);
            ctx.dataNodes.push_back(item);
        } else if (head == "global" && item.list.size() >= 3) {
            std::string gname = item.list[1].text;
            size_t idx = 2;
            while (idx < item.list.size() && item.list[idx].isListWithHead("export")) ++idx;
            if (idx < item.list.size()) {
                const SExpr& ty = item.list[idx];
                if (ty.isListWithHead("mut") && ty.list.size() >= 2) {
                    ctx.globalTypes[gname] = lowerType(ty.list[1].text);
                } else if (ty.isAtom()) {
                    ctx.globalTypes[gname] = lowerType(ty.text);
                }
            }
        } else if (head == "import" && item.list.size() >= 4 && item.list[3].isListWithHead("func")) {
            const auto& desc = item.list[3].list;
            bool named = desc.size() > 1 && isIdentAtom(desc[1]);
            if (named) {
                ctx.funcResults[desc[1].text] = parseSigFromList(desc, 2).results;
            }
        } else if (head == "func" && item.list.size() > 1 && isIdentAtom(item.list[1])) {
            ctx.funcResults[item.list[1].text] = parseSigFromList(item.list, 2).results;
        }
    }

    // Pass 2: lower items
    std::vector<SExpr> loweredTypes;
    std::vector<SExpr> loweredImports;
    std::vector<SExpr> loweredRest;
    const std::unordered_map<std::string, std::string> emptyLocals;

    for (size_t i = 1; i < mod.list.size(); ++i) {
        const SExpr& item = mod.list[i];
        if (!item.isList() || item.list.empty() || !item.list[0].isAtom()) continue;
        const std::string& head = item.list[0].text;
        if (head == "data") continue;
        if (head == "type") {
            loweredTypes.push_back(lowerExpr(item, emptyLocals, ctx));
        } else if (head == "import") {
            loweredImports.push_back(lowerExpr(item, emptyLocals, ctx));
        } else if (head == "global") {
            std::vector<SExpr> out;
            out.push_back(mkAtom("global"));
            size_t idx = 1;
            if (idx < item.list.size() && isIdentAtom(item.list[idx])) {
                out.push_back(item.list[idx++]);
            }
            while (idx < item.list.size() && item.list[idx].isListWithHead("export")) {
                out.push_back(item.list[idx++]);
            }
            if (idx < item.list.size()) {
                const SExpr& ty = item.list[idx++];
                if (ty.isListWithHead("mut") && ty.list.size() >= 2) {
                    out.push_back(mkList({mkAtom("mut"), mkAtom(lowerType(ty.list[1].text))}));
                } else {
                    out.push_back(mkAtom(lowerType(ty.text)));
                }
            }
            for (; idx < item.list.size(); ++idx) {
                out.push_back(lowerExpr(item.list[idx], emptyLocals, ctx));
            }
            loweredRest.push_back(mkList(std::move(out)));
        } else if (head == "func") {
            bool isInlineImport = false;
            for (size_t k = 1; k < std::min<size_t>(item.list.size(), 4); ++k) {
                if (item.list[k].isListWithHead("import")) {
                    isInlineImport = true;
                    break;
                }
            }
            if (isInlineImport) {
                loweredImports.push_back(lowerExpr(item, emptyLocals, ctx));
                continue;
            }
            std::unordered_map<std::string, std::string> localTypes;
            std::vector<SExpr> out;
            out.reserve(item.list.size());
            out.push_back(mkAtom("func"));
            size_t idx = 1;
            if (idx < item.list.size() && isIdentAtom(item.list[idx])) {
                out.push_back(item.list[idx++]);
            }
            while (idx < item.list.size()) {
                const SExpr& c = item.list[idx];
                if (c.isList() && !c.list.empty() && c.list[0].isAtom() &&
                    (c.list[0].text == "export" || c.list[0].text == "import" ||
                     c.list[0].text == "type" || c.list[0].text == "param" ||
                     c.list[0].text == "result" || c.list[0].text == "local")) {
                    if ((c.list[0].text == "param" || c.list[0].text == "local") &&
                        c.list.size() == 3 && isIdentAtom(c.list[1])) {
                        localTypes[c.list[1].text] = lowerType(c.list[2].text);
                    }
                    out.push_back(lowerExpr(c, localTypes, ctx));
                    ++idx;
                } else {
                    break;
                }
            }
            for (; idx < item.list.size(); ++idx) {
                out.push_back(lowerExpr(item.list[idx], localTypes, ctx));
            }
            loweredRest.push_back(mkList(std::move(out)));
        } else {
            loweredRest.push_back(lowerExpr(item, emptyLocals, ctx));
        }
    }

    // Build shim imports
    std::vector<SExpr> shimImports;
    for (const auto& dname : ctx.usedPtrData) {
        std::string gname = "$__pdata_" + stripDollar(dname);
        shimImports.push_back(mkList({
            mkAtom("import"), mkStr("__segmem_pdata"), mkStr(dname),
            mkList({mkAtom("global"), mkAtom(gname), mkList({mkAtom("ref"), mkAtom("eq")})})
        }));
    }
    const auto& sigs = segmemOpSigs();
    for (const auto& op : ctx.usedShims) {
        const auto& sig = sigs.at(op);
        std::vector<SExpr> fdesc = {mkAtom("func"), mkAtom(shimFuncName(op))};
        if (!sig.params.empty()) {
            std::vector<SExpr> p = {mkAtom("param")};
            for (const auto& t : sig.params) p.push_back(mkAtom(t));
            fdesc.push_back(mkList(std::move(p)));
        }
        if (!sig.results.empty()) {
            std::vector<SExpr> r = {mkAtom("result")};
            for (const auto& t : sig.results) r.push_back(mkAtom(t));
            fdesc.push_back(mkList(std::move(r)));
        }
        shimImports.push_back(mkList({
            mkAtom("import"), mkStr("__segmem"), mkStr(op), mkList(std::move(fdesc))
        }));
    }
    for (const auto& sigName : ctx.usedCallRefSigs) {
        const auto& sig = ctx.typeSigs.at(sigName);
        std::vector<SExpr> fdesc = {mkAtom("func"), mkAtom("$__op_call_ref_" + stripDollar(sigName))};
        std::vector<SExpr> p = {mkAtom("param")};
        for (const auto& t : sig.params) p.push_back(mkAtom(t));
        p.push_back(mkAtom("funcref"));
        fdesc.push_back(mkList(std::move(p)));
        if (!sig.results.empty()) {
            std::vector<SExpr> r = {mkAtom("result")};
            for (const auto& t : sig.results) r.push_back(mkAtom(t));
            fdesc.push_back(mkList(std::move(r)));
        }
        shimImports.push_back(mkList({
            mkAtom("import"), mkStr("__segmem_call_ref"), mkStr(sigName), mkList(std::move(fdesc))
        }));
    }

    std::vector<SExpr> outMod;
    outMod.push_back(mkAtom("module"));
    for (auto& e : loweredTypes) outMod.push_back(std::move(e));
    for (auto& e : loweredImports) outMod.push_back(std::move(e));
    for (auto& e : shimImports) outMod.push_back(std::move(e));
    if (!ctx.usedRefFuncs.empty()) {
        std::vector<SExpr> elem = {mkAtom("elem"), mkAtom("declare"), mkAtom("func")};
        for (const auto& fn : ctx.usedRefFuncs) elem.push_back(mkAtom(fn));
        outMod.push_back(mkList(std::move(elem)));
    }
    for (auto& e : loweredRest) outMod.push_back(std::move(e));
    return mkList(std::move(outMod));
}

// ---- Lifting: Standard Wasm WAT (from wasm-opt) -> SegMem WAT ----

struct LiftMaps {
    std::unordered_map<std::string, std::string> dataGlobals;
    std::unordered_map<std::string, std::string> ptrDataGlobals;
    std::unordered_map<std::string, std::string> shims;
    std::unordered_map<std::string, std::string> callRefs;
    std::unordered_map<std::string, std::vector<std::string>> funcResults;
};

struct LiftFuncCtx {
    std::unordered_map<std::string, std::vector<std::string>> tupleLocals;
    std::unordered_map<std::string, std::vector<bool>> tupleUsedSlots;
    uint32_t tmpCounter = 0;
    std::vector<std::pair<std::string, std::string>> extraLocals;

    std::string allocSingleTmp(const std::string& type) {
        std::string n = "$__ltmp_" + std::to_string(tmpCounter++);
        extraLocals.emplace_back(n, type);
        return n;
    }

    bool isSlotUsed(const std::string& tname, size_t k) const {
        auto it = tupleUsedSlots.find(tname);
        if (it == tupleUsedSlots.end() || k >= it->second.size()) return true;
        return it->second[k];
    }

    std::vector<std::string> slotNames(const std::string& tname) const {
        size_t n = tupleLocals.at(tname).size();
        std::vector<std::string> out;
        out.reserve(n);
        for (size_t k = 0; k < n; ++k) {
            out.push_back(tname + "__t" + std::to_string(k));
        }
        return out;
    }
};

void scanTupleUses(const SExpr& node, LiftFuncCtx& fctx) {
    if (!node.isList() || node.list.empty()) return;
    if (node.list[0].isAtom()) {
        const std::string& op = node.list[0].text;
        if (op == "tuple.extract" && node.list.size() >= 4) {
            size_t k = static_cast<size_t>(std::stoul(node.list[2].text));
            const SExpr& inner = node.list[3];
            if (inner.isList() && !inner.list.empty() && inner.list[0].isAtom()) {
                const std::string& iop = inner.list[0].text;
                if (iop == "local.get" && inner.list.size() >= 2) {
                    if (auto it = fctx.tupleUsedSlots.find(inner.list[1].text);
                        it != fctx.tupleUsedSlots.end() && k < it->second.size()) {
                        it->second[k] = true;
                        return;
                    }
                }
                if (iop == "local.tee" && inner.list.size() >= 3) {
                    if (auto it = fctx.tupleUsedSlots.find(inner.list[1].text);
                        it != fctx.tupleUsedSlots.end() && k < it->second.size()) {
                        it->second[k] = true;
                        scanTupleUses(inner.list[2], fctx);
                        return;
                    }
                }
            }
            scanTupleUses(inner, fctx);
            return;
        }
        if (op == "drop" && node.list.size() == 2) {
            const SExpr& inner = node.list[1];
            if (inner.isListWithHead("local.get") && inner.list.size() >= 2 &&
                fctx.tupleUsedSlots.count(inner.list[1].text)) {
                return;
            }
        }
        if (op == "tuple.drop" && node.list.size() >= 3) {
            const SExpr& inner = node.list[2];
            if (inner.isListWithHead("local.get") && inner.list.size() >= 2 &&
                fctx.tupleUsedSlots.count(inner.list[1].text)) {
                return;
            }
        }
        if ((op == "local.get" || op == "local.tee") && node.list.size() >= 2) {
            if (auto it = fctx.tupleUsedSlots.find(node.list[1].text);
                it != fctx.tupleUsedSlots.end()) {
                std::fill(it->second.begin(), it->second.end(), true);
            }
        }
    }
    for (size_t i = 1; i < node.list.size(); ++i) {
        scanTupleUses(node.list[i], fctx);
    }
}

void collectUsedDataAndTypes(const SExpr& node,
                             std::unordered_set<std::string>& usedData,
                             std::unordered_set<std::string>& usedTypes) {
    if (!node.isList() || node.list.empty()) return;
    if (node.list[0].isAtom()) {
        const std::string& op = node.list[0].text;
        if (op == "ptr.data" && node.list.size() >= 2 && node.list[1].isAtom()) {
            usedData.insert(node.list[1].text);
            return;
        }
        if (op == "type" && node.list.size() >= 2 && node.list[1].isAtom()) {
            usedTypes.insert(node.list[1].text);
            return;
        }
    }
    for (size_t i = 0; i < node.list.size(); ++i) {
        collectUsedDataAndTypes(node.list[i], usedData, usedTypes);
    }
}

SExpr liftExpr(const SExpr& node, const LiftMaps& maps, LiftFuncCtx& fctx);

void appendMaybeSpliced(std::vector<SExpr>& dst, SExpr&& val) {
    if (val.isListWithHead("__SPLICE__")) {
        for (size_t i = 1; i < val.list.size(); ++i) {
            dst.push_back(std::move(val.list[i]));
        }
    } else {
        dst.push_back(std::move(val));
    }
}

std::vector<SExpr> liftExprList(const std::vector<SExpr>& nodes, size_t startIdx,
                                const LiftMaps& maps, LiftFuncCtx& fctx) {
    std::vector<SExpr> out;
    out.reserve(nodes.size() - startIdx);
    for (size_t i = startIdx; i < nodes.size(); ++i) {
        appendMaybeSpliced(out, liftExpr(nodes[i], maps, fctx));
    }
    return out;
}

SExpr liftExpr(const SExpr& node, const LiftMaps& maps, LiftFuncCtx& fctx) {
    if (!node.isList() || node.list.empty()) return node;
    if (!node.list[0].isAtom()) {
        return mkList(liftExprList(node.list, 0, maps, fctx));
    }

    const std::string& op = node.list[0].text;
    if (op == "ref.null" && node.list.size() == 2 &&
        (node.list[1].isAtom("eq") || node.list[1].isAtom("none") || node.list[1].isAtom("any"))) {
        return mkList({mkAtom("ptr.null")});
    }
    if (op == "ref.is_null" && node.list.size() >= 2) {
        return mkList({mkAtom("ptr.is_null"), liftExpr(node.list[1], maps, fctx)});
    }
    if (op == "ref.eq" && node.list.size() >= 3) {
        return mkList({mkAtom("ptr.eq"),
                       liftExpr(node.list[1], maps, fctx),
                       liftExpr(node.list[2], maps, fctx)});
    }
    if (op == "i32.eqz" && node.list.size() == 2 &&
        node.list[1].isListWithHead("ref.eq") && node.list[1].list.size() >= 3) {
        return mkList({mkAtom("ptr.ne"),
                       liftExpr(node.list[1].list[1], maps, fctx),
                       liftExpr(node.list[1].list[2], maps, fctx)});
    }
    if (op == "i32.and" && node.list.size() == 3) {
        SExpr a = liftExpr(node.list[1], maps, fctx);
        SExpr b = liftExpr(node.list[2], maps, fctx);
        if ((isZeroExtRead(a, "ptr.read_u8") && isI32Const(b, "255")) ||
            (isZeroExtRead(a, "ptr.read_u16") && isI32Const(b, "65535"))) {
            return a;
        }
        if ((isZeroExtRead(b, "ptr.read_u8") && isI32Const(a, "255")) ||
            (isZeroExtRead(b, "ptr.read_u16") && isI32Const(a, "65535"))) {
            return b;
        }
        return mkList({mkAtom("i32.and"), std::move(a), std::move(b)});
    }
    if (op == "ref.as_non_null" && node.list.size() >= 2) {
        return liftExpr(node.list[1], maps, fctx);
    }
    if (op == "global.get" && node.list.size() >= 2) {
        auto pit = maps.ptrDataGlobals.find(node.list[1].text);
        if (pit != maps.ptrDataGlobals.end()) {
            return mkList({mkAtom("ptr.data"), mkAtom(pit->second)});
        }
        return node;
    }
    if (op == "call" && node.list.size() >= 2) {
        const std::string& target = node.list[1].text;
        auto args = liftExprList(node.list, 2, maps, fctx);
        if (auto it = maps.shims.find(target); it != maps.shims.end()) {
            std::vector<SExpr> out;
            out.reserve(1 + args.size());
            out.push_back(mkAtom(it->second));
            for (auto& a : args) out.push_back(std::move(a));
            return mkList(std::move(out));
        }
        if (auto it = maps.callRefs.find(target); it != maps.callRefs.end()) {
            std::vector<SExpr> out;
            out.reserve(2 + args.size());
            out.push_back(mkAtom("call_ref"));
            out.push_back(mkList({mkAtom("type"), mkAtom(it->second)}));
            for (auto& a : args) out.push_back(std::move(a));
            return mkList(std::move(out));
        }
        std::vector<SExpr> out;
        out.reserve(2 + args.size());
        out.push_back(mkAtom("call"));
        out.push_back(mkAtom(target));
        for (auto& a : args) out.push_back(std::move(a));
        return mkList(std::move(out));
    }
    if (op == "select") {
        std::vector<SExpr> out = {mkAtom("select")};
        for (size_t i = 1; i < node.list.size(); ++i) {
            if (node.list[i].isListWithHead("result")) continue;
            out.push_back(liftExpr(node.list[i], maps, fctx));
        }
        return mkList(std::move(out));
    }

    // ---- Binaryen tuple pseudo-op desugaring ----
    if (op == "tuple.drop" && node.list.size() >= 3) {
        size_t arity = static_cast<size_t>(std::stoul(node.list[1].text));
        std::vector<SExpr> out = {mkAtom("__SPLICE__")};
        appendMaybeSpliced(out, liftExpr(node.list[2], maps, fctx));
        for (size_t k = 0; k < arity; ++k) {
            out.push_back(mkList({mkAtom("drop")}));
        }
        return mkList(std::move(out));
    }
    if (op == "tuple.make") {
        auto elems = liftExprList(node.list, 2, maps, fctx);
        std::vector<SExpr> out = {mkAtom("__SPLICE__")};
        for (auto& e : elems) out.push_back(std::move(e));
        return mkList(std::move(out));
    }
    if (op == "tuple.extract" && node.list.size() >= 4) {
        size_t arity = static_cast<size_t>(std::stoul(node.list[1].text));
        size_t k     = static_cast<size_t>(std::stoul(node.list[2].text));
        const SExpr& inner = node.list[3];
        if (inner.isList() && !inner.list.empty() && inner.list[0].isAtom()) {
            const std::string& iop = inner.list[0].text;
            if (iop == "local.get" && inner.list.size() >= 2 &&
                fctx.tupleLocals.count(inner.list[1].text)) {
                auto slots = fctx.slotNames(inner.list[1].text);
                return mkList({mkAtom("local.get"), mkAtom(slots[k])});
            }
            if (iop == "local.tee" && inner.list.size() >= 3 &&
                fctx.tupleLocals.count(inner.list[1].text)) {
                const std::string& tname = inner.list[1].text;
                auto slots = fctx.slotNames(tname);
                const auto& types = fctx.tupleLocals.at(tname);
                std::vector<SExpr> body = {
                    mkAtom("block"),
                    mkList({mkAtom("result"), mkAtom(types[k])})
                };
                appendMaybeSpliced(body, liftExpr(inner.list[2], maps, fctx));
                for (size_t s = slots.size(); s-- > 0;) {
                    if (fctx.isSlotUsed(tname, s)) {
                        body.push_back(mkList({mkAtom("local.set"), mkAtom(slots[s])}));
                    } else {
                        body.push_back(mkList({mkAtom("drop")}));
                    }
                }
                body.push_back(mkList({mkAtom("local.get"), mkAtom(slots[k])}));
                return mkList(std::move(body));
            }
            if (iop == "tuple.make") {
                auto elems = liftExprList(inner.list, 2, maps, fctx);
                return std::move(elems[k]);
            }
        }
        SExpr val = liftExpr(inner, maps, fctx);
        std::vector<std::string> types(arity, "i32");
        if (val.isList() && !val.list.empty() && val.list[0].isAtom()) {
            const std::string& vop = val.list[0].text;
            if (vop == "mem.read_ptr") {
                types = {"handle", "i32"};
            } else if (vop == "call" && val.list.size() >= 2) {
                if (auto it = maps.funcResults.find(val.list[1].text); it != maps.funcResults.end()) {
                    types = it->second;
                }
            } else if (vop == "block" || vop == "if" || vop == "loop") {
                for (size_t j = 1; j < val.list.size(); ++j) {
                    if (val.list[j].isListWithHead("result")) {
                        types.clear();
                        for (size_t r = 1; r < val.list[j].list.size(); ++r) {
                            types.push_back(liftTypeNodeStr(val.list[j].list[r]));
                        }
                        break;
                    }
                }
            }
        }
        if (k == 0) {
            if (arity <= 1) return val;
            std::vector<SExpr> body = {
                mkAtom("block"),
                mkList({mkAtom("result"), mkAtom(types[0])})
            };
            appendMaybeSpliced(body, std::move(val));
            for (size_t d = 1; d < arity; ++d) {
                body.push_back(mkList({mkAtom("drop")}));
            }
            return mkList(std::move(body));
        }
        std::string tmp = fctx.allocSingleTmp(types[k]);
        std::vector<SExpr> body = {
            mkAtom("block"),
            mkList({mkAtom("result"), mkAtom(types[k])})
        };
        appendMaybeSpliced(body, std::move(val));
        for (size_t d = k + 1; d < arity; ++d) {
            body.push_back(mkList({mkAtom("drop")}));
        }
        body.push_back(mkList({mkAtom("local.set"), mkAtom(tmp)}));
        for (size_t d = 0; d < k; ++d) {
            body.push_back(mkList({mkAtom("drop")}));
        }
        body.push_back(mkList({mkAtom("local.get"), mkAtom(tmp)}));
        return mkList(std::move(body));
    }
    if (op == "local.set" && node.list.size() >= 2 && fctx.tupleLocals.count(node.list[1].text)) {
        const std::string& tname = node.list[1].text;
        auto slots = fctx.slotNames(tname);
        std::vector<SExpr> body = {mkAtom("__SPLICE__")};
        if (node.list.size() == 3) {
            appendMaybeSpliced(body, liftExpr(node.list[2], maps, fctx));
        }
        for (size_t s = slots.size(); s-- > 0;) {
            if (fctx.isSlotUsed(tname, s)) {
                body.push_back(mkList({mkAtom("local.set"), mkAtom(slots[s])}));
            } else {
                body.push_back(mkList({mkAtom("drop")}));
            }
        }
        return mkList(std::move(body));
    }
    if (op == "local.tee" && node.list.size() == 3 && fctx.tupleLocals.count(node.list[1].text)) {
        auto slots = fctx.slotNames(node.list[1].text);
        std::vector<SExpr> body = {mkAtom("__SPLICE__")};
        appendMaybeSpliced(body, liftExpr(node.list[2], maps, fctx));
        for (size_t s = slots.size(); s-- > 0;) {
            body.push_back(mkList({mkAtom("local.set"), mkAtom(slots[s])}));
        }
        for (const auto& s : slots) {
            body.push_back(mkList({mkAtom("local.get"), mkAtom(s)}));
        }
        return mkList(std::move(body));
    }
    if (op == "local.get" && node.list.size() == 2 && fctx.tupleLocals.count(node.list[1].text)) {
        auto slots = fctx.slotNames(node.list[1].text);
        std::vector<SExpr> body = {mkAtom("__SPLICE__")};
        for (const auto& s : slots) {
            body.push_back(mkList({mkAtom("local.get"), mkAtom(s)}));
        }
        return mkList(std::move(body));
    }
    if (op == "drop" && node.list.size() == 2) {
        const SExpr& inner = node.list[1];
        if (inner.isList() && !inner.list.empty() && inner.list[0].isAtom()) {
            if (inner.list[0].text == "local.get" && inner.list.size() >= 2 &&
                fctx.tupleLocals.count(inner.list[1].text)) {
                return mkList({mkAtom("nop")});
            }
            if (inner.list[0].text == "tuple.make") {
                auto elems = liftExprList(inner.list, 2, maps, fctx);
                std::vector<SExpr> out = {mkAtom("__SPLICE__")};
                for (auto& e : elems) out.push_back(mkList({mkAtom("drop"), std::move(e)}));
                return mkList(std::move(out));
            }
            SExpr val = liftExpr(inner, maps, fctx);
            if (val.isList() && !val.list.empty() && val.list[0].isAtom()) {
                if (val.list[0].text == "mem.read_ptr") {
                    return mkList({mkAtom("__SPLICE__"), std::move(val),
                                   mkList({mkAtom("drop")}), mkList({mkAtom("drop")})});
                }
                if (val.list[0].text == "call" && val.list.size() >= 2) {
                    if (auto it = maps.funcResults.find(val.list[1].text);
                        it != maps.funcResults.end() && it->second.size() > 1) {
                        std::vector<SExpr> out = {mkAtom("__SPLICE__"), std::move(val)};
                        for (size_t d = 0; d < it->second.size(); ++d) {
                            out.push_back(mkList({mkAtom("drop")}));
                        }
                        return mkList(std::move(out));
                    }
                }
            }
            return mkList({mkAtom("drop"), std::move(val)});
        }
    }
    if (op == "param" || op == "result" || op == "local") {
        std::vector<SExpr> out = {node.list[0]};
        for (size_t i = 1; i < node.list.size(); ++i) {
            if (isIdentAtom(node.list[i])) {
                out.push_back(node.list[i]);
            } else {
                out.push_back(liftTypeNode(node.list[i]));
            }
        }
        return mkList(std::move(out));
    }
    if (op == "block" || op == "loop") {
        std::vector<SExpr> out = {node.list[0]};
        size_t idx = 1;
        if (idx < node.list.size() && isIdentAtom(node.list[idx])) {
            out.push_back(node.list[idx++]);
        }
        while (idx < node.list.size() && node.list[idx].isList() && !node.list[idx].list.empty() &&
               node.list[idx].list[0].isAtom() &&
               (node.list[idx].list[0].text == "type" || node.list[idx].list[0].text == "param" ||
                node.list[idx].list[0].text == "result")) {
            out.push_back(liftExpr(node.list[idx++], maps, fctx));
        }
        auto body = liftExprList(node.list, idx, maps, fctx);
        for (auto& b : body) out.push_back(std::move(b));
        return mkList(std::move(out));
    }
    if (op == "then" || op == "else") {
        std::vector<SExpr> out = {node.list[0]};
        auto body = liftExprList(node.list, 1, maps, fctx);
        for (auto& b : body) out.push_back(std::move(b));
        return mkList(std::move(out));
    }
    if (op == "if") {
        std::vector<SExpr> out = {node.list[0]};
        size_t idx = 1;
        while (idx < node.list.size() && node.list[idx].isList() && !node.list[idx].list.empty() &&
               node.list[idx].list[0].isAtom() &&
               (node.list[idx].list[0].text == "type" || node.list[idx].list[0].text == "param" ||
                node.list[idx].list[0].text == "result")) {
            out.push_back(liftExpr(node.list[idx++], maps, fctx));
        }
        auto rest = liftExprList(node.list, idx, maps, fctx);
        for (auto& r : rest) out.push_back(std::move(r));
        return mkList(std::move(out));
    }

    std::vector<SExpr> out = {node.list[0]};
    auto rest = liftExprList(node.list, 1, maps, fctx);
    for (auto& r : rest) out.push_back(std::move(r));
    return mkList(std::move(out));
}

SExpr liftModule(const SExpr& optMod, const LowerCtx& ctx) {
    if (!optMod.isListWithHead("module")) {
        throw CompileError("Binaryen bridge expected top-level (module ...) from wasm-opt");
    }

    LiftMaps maps;
    for (size_t i = 1; i < optMod.list.size(); ++i) {
        const SExpr& item = optMod.list[i];
        if (!item.isList() || item.list.empty() || !item.list[0].isAtom()) continue;
        if (item.list[0].text == "func" && item.list.size() > 1 && isIdentAtom(item.list[1])) {
            auto sig = parseSigFromList(item.list, 2);
            std::vector<std::string> lifted;
            for (const auto& t : sig.results) lifted.push_back(liftType(t));
            maps.funcResults[item.list[1].text] = std::move(lifted);
        } else if (item.list[0].text == "import" && item.list.size() >= 4 &&
                   item.list[3].isListWithHead("func")) {
            const auto& desc = item.list[3].list;
            if (desc.size() > 1 && isIdentAtom(desc[1])) {
                auto sig = parseSigFromList(desc, 2);
                std::vector<std::string> lifted;
                for (const auto& t : sig.results) lifted.push_back(liftType(t));
                maps.funcResults[desc[1].text] = std::move(lifted);
            }
        }
    }

    std::vector<SExpr> kept;
    LiftFuncCtx emptyFctx;

    for (size_t i = 1; i < optMod.list.size(); ++i) {
        const SExpr& item = optMod.list[i];
        if (!item.isList() || item.list.empty() || !item.list[0].isAtom()) continue;
        const std::string& head = item.list[0].text;
        if (head == "elem" || head == "type") continue;
        if (head == "import" && item.list.size() >= 4) {
            const std::string& modName   = item.list[1].text;
            const std::string& fieldName = item.list[2].text;
            const SExpr& desc            = item.list[3];
            if (modName == "__segmem_pdata") {
                maps.ptrDataGlobals[desc.list[1].text] = fieldName;
                continue;
            }
            if (modName == "__segmem") {
                maps.shims[desc.list[1].text] = fieldName;
                continue;
            }
            if (modName == "__segmem_call_ref") {
                maps.callRefs[desc.list[1].text] = fieldName;
                continue;
            }
            SExpr liftedImp = liftExpr(item, maps, emptyFctx);
            if (liftedImp.list[3].isListWithHead("func")) {
                std::vector<SExpr> fdesc;
                for (auto& c : liftedImp.list[3].list) {
                    if (!c.isListWithHead("type")) fdesc.push_back(std::move(c));
                }
                liftedImp.list[3] = mkList(std::move(fdesc));
            }
            kept.push_back(std::move(liftedImp));
            continue;
        }
        if (head == "func") {
            LiftFuncCtx fctx;
            std::vector<SExpr> header = {mkAtom("func")};
            std::vector<SExpr> localDecls;
            std::vector<std::string> tupleDeclOrder;
            size_t idx = 1;
            if (idx < item.list.size() && isIdentAtom(item.list[idx])) {
                header.push_back(item.list[idx++]);
            }
            while (idx < item.list.size()) {
                const SExpr& c = item.list[idx];
                if (c.isList() && !c.list.empty() && c.list[0].isAtom() &&
                    (c.list[0].text == "export" || c.list[0].text == "import" ||
                     c.list[0].text == "type" || c.list[0].text == "param" ||
                     c.list[0].text == "result")) {
                    if (c.list[0].text != "type") {
                        header.push_back(liftExpr(c, maps, fctx));
                    }
                    ++idx;
                } else if (c.isListWithHead("local")) {
                    if (c.list.size() == 3 && isIdentAtom(c.list[1]) &&
                        c.list[2].isListWithHead("tuple")) {
                        const std::string& tname = c.list[1].text;
                        std::vector<std::string> types;
                        for (size_t t = 1; t < c.list[2].list.size(); ++t) {
                            types.push_back(liftTypeNodeStr(c.list[2].list[t]));
                        }
                        fctx.tupleUsedSlots[tname] = std::vector<bool>(types.size(), false);
                        fctx.tupleLocals[tname] = std::move(types);
                        tupleDeclOrder.push_back(tname);
                    } else {
                        localDecls.push_back(liftExpr(c, maps, fctx));
                    }
                    ++idx;
                } else {
                    break;
                }
            }
            if (!tupleDeclOrder.empty()) {
                for (size_t b = idx; b < item.list.size(); ++b) {
                    scanTupleUses(item.list[b], fctx);
                }
                for (const auto& tname : tupleDeclOrder) {
                    const auto& types = fctx.tupleLocals.at(tname);
                    for (size_t k = 0; k < types.size(); ++k) {
                        if (fctx.isSlotUsed(tname, k)) {
                            localDecls.push_back(mkList({
                                mkAtom("local"),
                                mkAtom(tname + "__t" + std::to_string(k)),
                                mkAtom(types[k])
                            }));
                        }
                    }
                }
            }
            auto bodyNodes = liftExprList(item.list, idx, maps, fctx);
            for (const auto& [ename, ety] : fctx.extraLocals) {
                localDecls.push_back(mkList({mkAtom("local"), mkAtom(ename), mkAtom(ety)}));
            }
            std::vector<SExpr> fnOut;
            fnOut.reserve(header.size() + localDecls.size() + bodyNodes.size());
            for (auto& h : header) fnOut.push_back(std::move(h));
            for (auto& l : localDecls) fnOut.push_back(std::move(l));
            for (auto& b : bodyNodes) fnOut.push_back(std::move(b));
            kept.push_back(mkList(std::move(fnOut)));
            continue;
        }
        if (head == "global") {
            std::vector<SExpr> out = {mkAtom("global")};
            size_t idx = 1;
            if (idx < item.list.size() && isIdentAtom(item.list[idx])) {
                out.push_back(item.list[idx++]);
            }
            while (idx < item.list.size() && item.list[idx].isListWithHead("export")) {
                out.push_back(item.list[idx++]);
            }
            if (idx < item.list.size()) {
                const SExpr& ty = item.list[idx++];
                if (ty.isListWithHead("mut") && ty.list.size() >= 2) {
                    out.push_back(mkList({mkAtom("mut"), liftTypeNode(ty.list[1])}));
                } else {
                    out.push_back(liftTypeNode(ty));
                }
            }
            for (; idx < item.list.size(); ++idx) {
                out.push_back(liftExpr(item.list[idx], maps, emptyFctx));
            }
            kept.push_back(mkList(std::move(out)));
            continue;
        }
        kept.push_back(liftExpr(item, maps, emptyFctx));
    }

    std::unordered_set<std::string> usedData;
    std::unordered_set<std::string> usedTypes;
    for (const auto& k : kept) {
        collectUsedDataAndTypes(k, usedData, usedTypes);
    }

    std::vector<SExpr> outMod;
    outMod.push_back(mkAtom("module"));
    for (const auto& t : ctx.typeNodes) {
        if (t.list.size() >= 2 && usedTypes.count(t.list[1].text)) {
            outMod.push_back(t);
        }
    }
    for (const auto& d : ctx.dataNodes) {
        if (d.list.size() >= 2 && usedData.count(d.list[1].text)) {
            outMod.push_back(d);
        }
    }
    for (auto& k : kept) outMod.push_back(std::move(k));
    return mkList(std::move(outMod));
}

} // namespace

std::string optimizeWatWithBinaryen(std::string_view watSrc, std::string_view optLevel) {
    auto sexprs = parseSExprs(watSrc);
    if (sexprs.size() != 1 || !sexprs[0].isListWithHead("module")) {
        throw CompileError("Binaryen bridge expected a single top-level (module ...)");
    }

    LowerCtx ctx;
    SExpr loweredMod = lowerModule(sexprs[0], ctx);
    std::string loweredWat = formatSExpr(loweredMod);

    std::string optSrc;
#ifdef SEGMEM_USE_LIBBINARYEN
    Colors::setEnabled(false);

    wasm::Module wasmMod;
    wasmMod.features.setGC(true);
    wasmMod.features.setMultivalue(true);
    wasmMod.features.setReferenceTypes(true);
    wasmMod.features.setTruncSat(true);
    wasmMod.features.setSignExt(true);

    auto parsed = wasm::WATParser::parseModule(wasmMod, loweredWat);
    if (auto* err = parsed.getErr()) {
        throw CompileError("Binaryen WATParser failed: " + err->msg);
    }

    wasm::PassOptions passOptions;
    if (optLevel == "-O0") {
        passOptions.optimizeLevel = 0;
        passOptions.shrinkLevel = 0;
    } else if (optLevel == "-O1") {
        passOptions.optimizeLevel = 1;
        passOptions.shrinkLevel = 0;
    } else if (optLevel == "-O2") {
        passOptions.optimizeLevel = 2;
        passOptions.shrinkLevel = 0;
    } else if (optLevel == "-O3") {
        passOptions.optimizeLevel = 3;
        passOptions.shrinkLevel = 0;
    } else if (optLevel == "-O4") {
        passOptions.optimizeLevel = 4;
        passOptions.shrinkLevel = 0;
    } else if (optLevel == "-Os") {
        passOptions.optimizeLevel = 2;
        passOptions.shrinkLevel = 1;
    } else if (optLevel == "-Oz") {
        passOptions.optimizeLevel = 2;
        passOptions.shrinkLevel = 2;
    } else {
        passOptions.setDefaultOptimizationOptions();
    }

    // Model SegMem shims' exact memory/trap effects so Binaryen's passes
    // (local-cse, dce, simplify-locals, licm, code-pushing, etc.) can optimize
    // around them instead of treating every shim as an opaque call.
    static const char* const kPureShims[] = {
        "__op_ptr_add",
        "__op_ptr_to_i64",
        "__op_ptr_from_i64",
        "__op_funcref_to_i32",
        "__op_funcref_from_i32",
    };
    static const char* const kReadShims[] = {
        "__op_ptr_len",
        "__op_ptr_cmp",
        "__op_ptr_read_u8",
        "__op_ptr_read_i8",
        "__op_ptr_read_u16",
        "__op_ptr_read_i16",
        "__op_ptr_read_i32",
        "__op_ptr_read_i64",
        "__op_ptr_read_f32",
        "__op_ptr_read_f64",
        "__op_ptr_read_ptr",
    };
    static const char* const kWriteShims[] = {
        "__op_ptr_write_u8",
        "__op_ptr_write_u16",
        "__op_ptr_write_i32",
        "__op_ptr_write_i64",
        "__op_ptr_write_f32",
        "__op_ptr_write_f64",
        "__op_ptr_write_ptr",
        "__op_ptr_fill",
    };
    static const char* const kReadWriteShims[] = {
        "__op_ptr_copy",
        "__op_ptr_alloc",
        "__op_ptr_free",
        "__op_ptr_frame_alloc",
        "__op_ptr_frame_free",
        "__op_ptr_realloc",
    };
    auto effectsMap = std::make_shared<wasm::FuncEffectsMap>();
    wasm::EffectAnalyzer pureEffects(passOptions, wasmMod);
    wasm::EffectAnalyzer readEffects(passOptions, wasmMod);
    readEffects.readsMemory = true;
    readEffects.trap = true;
    wasm::EffectAnalyzer writeEffects(passOptions, wasmMod);
    writeEffects.writesMemory = true;
    writeEffects.trap = true;
    wasm::EffectAnalyzer rwEffects(passOptions, wasmMod);
    rwEffects.readsMemory = true;
    rwEffects.writesMemory = true;
    rwEffects.trap = true;

    auto registerEffects = [&](const auto& shims, const wasm::EffectAnalyzer& eff) {
        for (const char* shim : shims) {
            wasm::Name name(shim);
            if (wasmMod.getFunctionOrNull(name)) {
                effectsMap->emplace(name, eff);
            }
        }
    };
    registerEffects(kPureShims, pureEffects);
    registerEffects(kReadShims, readEffects);
    registerEffects(kWriteShims, writeEffects);
    registerEffects(kReadWriteShims, rwEffects);
    if (!effectsMap->empty()) {
        passOptions.funcEffectsMap = std::move(effectsMap);
    }

    if (passOptions.optimizeLevel > 0 || passOptions.shrinkLevel > 0) {
        wasm::PassRunner runner(&wasmMod, passOptions);
        runner.addDefaultOptimizationPasses();
        if (passOptions.optimizeLevel >= 2) {
            runner.add("licm");
            runner.add("vacuum");
            runner.add("remove-unused-brs");
            runner.add("optimize-instructions");
        }
        runner.run();
    }

    std::ostringstream ss;
    ss << wasmMod;
    optSrc = ss.str();
#else
    std::string inTmpl  = "/tmp/segmem_wopt_in_XXXXXX";
    std::string outTmpl = "/tmp/segmem_wopt_out_XXXXXX";
    int inFd = ::mkstemp(inTmpl.data());
    if (inFd < 0) throw CompileError("mkstemp failed for wasm-opt input");
    int outFd = ::mkstemp(outTmpl.data());
    if (outFd < 0) {
        ::close(inFd);
        ::unlink(inTmpl.c_str());
        throw CompileError("mkstemp failed for wasm-opt output");
    }
    ::close(inFd);
    ::close(outFd);

    struct Cleanup {
        std::string a, b;
        ~Cleanup() {
            ::unlink(a.c_str());
            ::unlink(b.c_str());
        }
    } cleanup{inTmpl, outTmpl};

    {
        std::ofstream out(inTmpl, std::ios::binary);
        if (!out) throw CompileError("cannot write temp WAT file: " + inTmpl);
        out.write(loweredWat.data(), static_cast<std::streamsize>(loweredWat.size()));
    }

    std::string optStr(optLevel);
    pid_t pid = ::fork();
    if (pid < 0) throw CompileError("fork failed while invoking wasm-opt");
    if (pid == 0) {
        std::vector<char*> argv = {
            const_cast<char*>("wasm-opt"),
            const_cast<char*>("--enable-gc"),
            const_cast<char*>("--enable-multivalue"),
            const_cast<char*>("--enable-reference-types"),
            const_cast<char*>("--enable-nontrapping-float-to-int"),
            const_cast<char*>("--enable-sign-ext"),
            const_cast<char*>("-S"),
            const_cast<char*>(inTmpl.c_str()),
            const_cast<char*>("-o"),
            const_cast<char*>(outTmpl.c_str()),
            const_cast<char*>(optStr.c_str()),
            nullptr
        };
        ::execvp("wasm-opt", argv.data());
        _exit(127);
    }

    int status = 0;
    if (::waitpid(pid, &status, 0) < 0) {
        throw CompileError("waitpid failed for wasm-opt");
    }
    if (!WIFEXITED(status) || WEXITSTATUS(status) != 0) {
        throw CompileError("wasm-opt failed (exit " +
                           std::to_string(WIFEXITED(status) ? WEXITSTATUS(status) : -1) +
                           "; is binaryen installed on PATH?)");
    }

    std::ifstream in(outTmpl, std::ios::binary);
    if (!in) throw CompileError("cannot read wasm-opt output file: " + outTmpl);
    std::ostringstream ss;
    ss << in.rdbuf();
    optSrc = ss.str();
#endif

    auto optSExprs = parseSExprs(optSrc);
    if (optSExprs.size() != 1 || !optSExprs[0].isListWithHead("module")) {
        throw CompileError("wasm-opt did not produce a single (module ...)");
    }
    SExpr liftedMod = liftModule(optSExprs[0], ctx);
    return formatSExpr(liftedMod);
}

} // namespace segmem
