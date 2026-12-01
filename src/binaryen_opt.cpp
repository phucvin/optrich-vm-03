#include "segmem/binaryen_opt.hpp"
#include "segmem/sexpr.hpp"
#include "segmem/types.hpp"

#include <algorithm>
#include <cstdlib>
#include <fstream>
#include <map>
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
#include "ir/iteration.h"
#include "parser/wat-parser.h"
#include "pass.h"
#include "support/colors.h"
#include "wasm-builder.h"
#include "wasm-traversal.h"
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
    std::unordered_map<std::string, std::string> dataBytes; // "$name" -> raw bytes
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
            if (item.list.size() >= 3 && item.list[2].isString()) {
                ctx.dataBytes[item.list[1].text] = item.list[2].text;
            }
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

#ifdef SEGMEM_USE_LIBBINARYEN

// ---- Phase 2 Custom Binaryen IR Passes ----

static bool isPtrReadShim(wasm::Name n) {
    return n.str.rfind("__op_ptr_read_", 0) == 0;
}

static bool isPtrWriteShim(wasm::Name n) {
    return n.str.rfind("__op_ptr_write_", 0) == 0;
}

static bool isCallRefShim(wasm::Name n) {
    return n.str.rfind("__op_call_ref_", 0) == 0;
}

static bool getI32Const(wasm::Expression* e, uint32_t& out) {
    if (auto* c = e ? e->dynCast<wasm::Const>() : nullptr) {
        if (c->value.type == wasm::Type::i32) {
            out = static_cast<uint32_t>(c->value.geti32());
            return true;
        }
    }
    return false;
}

static bool getI64Const(wasm::Expression* e, int64_t& out) {
    if (auto* c = e ? e->dynCast<wasm::Const>() : nullptr) {
        if (c->value.type == wasm::Type::i64) {
            out = c->value.geti64();
            return true;
        }
    }
    return false;
}

static void collectWrittenLocals(wasm::Expression* expr, std::unordered_set<wasm::Index>& out) {
    if (!expr) return;
    struct Scanner : public wasm::PostWalker<Scanner> {
        std::unordered_set<wasm::Index>& out;
        explicit Scanner(std::unordered_set<wasm::Index>& o) : out(o) {}
        void visitLocalSet(wasm::LocalSet* curr) { out.insert(curr->index); }
    };
    Scanner s(out);
    s.walk(expr);
}

static bool blockHasBranchTo(wasm::Expression* expr, wasm::Name target) {
    if (!expr || !target.is()) return false;
    struct Scanner : public wasm::PostWalker<Scanner> {
        wasm::Name target;
        bool found = false;
        explicit Scanner(wasm::Name t) : target(t) {}
        void visitBreak(wasm::Break* curr) {
            if (curr->name == target) found = true;
        }
        void visitSwitch(wasm::Switch* curr) {
            if (curr->default_ == target) found = true;
            for (auto t : curr->targets) {
                if (t == target) found = true;
            }
        }
    };
    Scanner s(target);
    s.walk(expr);
    return s.found;
}

static wasm::Name ensureWriteShim(wasm::Module& mod,
                                  const wasm::PassOptions& opts,
                                  const char* opName,
                                  const char* shimName,
                                  wasm::Type valType) {
    wasm::Name name(shimName);
    if (!mod.getFunctionOrNull(name)) {
        auto fn = std::make_unique<wasm::Function>();
        fn->name = name;
        fn->module = "__segmem";
        fn->base = opName;
        fn->type = wasm::HeapType(wasm::Signature(
            wasm::Type({wasm::Type(wasm::HeapType::eq, wasm::Nullable), wasm::Type::i32, valType}),
            wasm::Type::none));
        mod.addFunction(std::move(fn));
        if (opts.funcEffectsMap) {
            wasm::EffectAnalyzer eff(opts, mod);
            eff.writesMemory = true;
            eff.trap = true;
            opts.funcEffectsMap->emplace(name, eff);
        }
    }
    return name;
}

// Match (call $__op_ptr_from_i64 (i64.extend_i32_u (call $__op_funcref_to_i32 (ref.func $f))))
static wasm::Name matchPtrFromRefFunc(wasm::Expression* e) {
    auto* c1 = e ? e->dynCast<wasm::Call>() : nullptr;
    if (!c1 || c1->target != "__op_ptr_from_i64" || c1->operands.size() != 1) return wasm::Name();
    auto* ext = c1->operands[0]->dynCast<wasm::Unary>();
    if (!ext || ext->op != wasm::UnaryOp::ExtendUInt32) return wasm::Name();
    auto* c2 = ext->value->dynCast<wasm::Call>();
    if (!c2 || c2->target != "__op_funcref_to_i32" || c2->operands.size() != 1) return wasm::Name();
    auto* rf = c2->operands[0]->dynCast<wasm::RefFunc>();
    return rf ? rf->func : wasm::Name();
}

// ---- Pass 1: SegMemOffsetFoldPass ----
// Folds ptr.add into ptr.read_*/ptr.write_* and nested ptr.add, both directly
// and across single-def / scoped local aliases ($tmp = ptr.add($base, c)).

struct SegMemOffsetFoldPass : public wasm::Pass {
    struct PtrAlias {
        wasm::Index base;
        uint32_t offset;
        bool operator==(const PtrAlias& o) const { return base == o.base && offset == o.offset; }
    };
    using AliasEnv = std::unordered_map<wasm::Index, PtrAlias>;

    static void invalidate(AliasEnv& env, wasm::Index local) {
        env.erase(local);
        for (auto it = env.begin(); it != env.end();) {
            if (it->second.base == local) {
                it = env.erase(it);
            } else {
                ++it;
            }
        }
    }

    static void invalidateSet(AliasEnv& env, const std::unordered_set<wasm::Index>& locals) {
        for (wasm::Index l : locals) invalidate(env, l);
    }

    static AliasEnv intersect(const AliasEnv& a, const AliasEnv& b) {
        AliasEnv res;
        for (const auto& [k, v] : a) {
            auto it = b.find(k);
            if (it != b.end() && it->second == v) {
                res.emplace(k, v);
            }
        }
        return res;
    }

    wasm::Expression* walkExpr(wasm::Expression* expr,
                               wasm::Function* func,
                               wasm::Builder& builder,
                               AliasEnv& env) {
        if (!expr) return nullptr;

        if (auto* blk = expr->dynCast<wasm::Block>()) {
            bool hasBr = blockHasBranchTo(blk, blk->name);
            AliasEnv preEnv;
            std::unordered_set<wasm::Index> written;
            if (hasBr) {
                preEnv = env;
                collectWrittenLocals(blk, written);
            }
            for (auto& child : blk->list) {
                child = walkExpr(child, func, builder, env);
            }
            if (hasBr) {
                env = std::move(preEnv);
                invalidateSet(env, written);
            }
            return blk;
        }

        if (auto* iff = expr->dynCast<wasm::If>()) {
            iff->condition = walkExpr(iff->condition, func, builder, env);
            AliasEnv trueEnv = env;
            AliasEnv falseEnv = env;
            iff->ifTrue = walkExpr(iff->ifTrue, func, builder, trueEnv);
            if (iff->ifFalse) {
                iff->ifFalse = walkExpr(iff->ifFalse, func, builder, falseEnv);
            }
            if (iff->ifTrue->type == wasm::Type::unreachable && iff->ifFalse) {
                env = std::move(falseEnv);
            } else if (iff->ifFalse && iff->ifFalse->type == wasm::Type::unreachable) {
                env = std::move(trueEnv);
            } else {
                env = intersect(trueEnv, falseEnv);
            }
            return iff;
        }

        if (auto* lp = expr->dynCast<wasm::Loop>()) {
            std::unordered_set<wasm::Index> written;
            collectWrittenLocals(lp->body, written);
            invalidateSet(env, written);
            AliasEnv loopEnv = env;
            lp->body = walkExpr(lp->body, func, builder, loopEnv);
            invalidateSet(env, written);
            return lp;
        }

        if (auto* ls = expr->dynCast<wasm::LocalSet>()) {
            ls->value = walkExpr(ls->value, func, builder, env);
            invalidate(env, ls->index);
            // Check if value is (__op_ptr_add (local.get $base) (i32.const c))
            if (auto* call = ls->value->dynCast<wasm::Call>()) {
                uint32_t c = 0;
                if (call->target == "__op_ptr_add" && call->operands.size() == 2 &&
                    getI32Const(call->operands[1], c)) {
                    if (auto* lg = call->operands[0]->dynCast<wasm::LocalGet>()) {
                        if (lg->index != ls->index) {
                            auto it = env.find(lg->index);
                            if (it != env.end() && it->second.base != ls->index) {
                                env[ls->index] = {it->second.base, it->second.offset + c};
                            } else {
                                env[ls->index] = {lg->index, c};
                            }
                        }
                    }
                }
            }
            return ls;
        }

        if (auto* call = expr->dynCast<wasm::Call>()) {
            for (auto& op : call->operands) {
                op = walkExpr(op, func, builder, env);
            }

            // 1) (__op_ptr_add p 0) -> p
            // 2) (__op_ptr_add (__op_ptr_add p c1) c2) -> (__op_ptr_add p (c1+c2))
            // 3) (__op_ptr_add (local.get $tmp) c2) where $tmp = $base + c1 -> (__op_ptr_add $base (c1+c2))
            if (call->target == "__op_ptr_add" && call->operands.size() == 2) {
                uint32_t c2 = 0;
                if (getI32Const(call->operands[1], c2)) {
                    if (c2 == 0) {
                        return call->operands[0];
                    }
                    if (auto* inner = call->operands[0]->dynCast<wasm::Call>()) {
                        uint32_t c1 = 0;
                        if (inner->target == "__op_ptr_add" && inner->operands.size() == 2 &&
                            getI32Const(inner->operands[1], c1)) {
                            call->operands[0] = inner->operands[0];
                            call->operands[1] = builder.makeConst(wasm::Literal(static_cast<int32_t>(c1 + c2)));
                            if (c1 + c2 == 0) return call->operands[0];
                        }
                    } else if (auto* lg = call->operands[0]->dynCast<wasm::LocalGet>()) {
                        if (auto it = env.find(lg->index); it != env.end()) {
                            uint32_t total = it->second.offset + c2;
                            call->operands[0] = builder.makeLocalGet(it->second.base, func->getLocalType(it->second.base));
                            call->operands[1] = builder.makeConst(wasm::Literal(static_cast<int32_t>(total)));
                            if (total == 0) return call->operands[0];
                        }
                    }
                }
                return call;
            }

            // 4) Fold ptr.add into ptr.read_* / ptr.write_*
            bool isRead = isPtrReadShim(call->target) && call->operands.size() == 2;
            bool isWrite = isPtrWriteShim(call->target) && call->operands.size() == 3;
            if (isRead || isWrite) {
                uint32_t c2 = 0;
                bool offIsConst = getI32Const(call->operands[1], c2);

                // Direct: (__op_ptr_read/write (__op_ptr_add p off) c2 ...)
                if (auto* inner = call->operands[0]->dynCast<wasm::Call>()) {
                    if (inner->target == "__op_ptr_add" && inner->operands.size() == 2) {
                        uint32_t c1 = 0;
                        if (offIsConst && getI32Const(inner->operands[1], c1)) {
                            call->operands[0] = inner->operands[0];
                            call->operands[1] = builder.makeConst(wasm::Literal(static_cast<int32_t>(c1 + c2)));
                            return call;
                        }
                        if (offIsConst && c2 == 0) {
                            call->operands[0] = inner->operands[0];
                            call->operands[1] = inner->operands[1];
                            return call;
                        }
                    }
                }

                // Local alias: (__op_ptr_read/write (local.get $tmp) c2 ...)
                if (offIsConst) {
                    if (auto* lg = call->operands[0]->dynCast<wasm::LocalGet>()) {
                        if (auto it = env.find(lg->index); it != env.end()) {
                            call->operands[0] = builder.makeLocalGet(it->second.base, func->getLocalType(it->second.base));
                            call->operands[1] = builder.makeConst(wasm::Literal(static_cast<int32_t>(it->second.offset + c2)));
                            return call;
                        }
                    }

                    // Local tee: (__op_ptr_read/write (local.tee $tmp (__op_ptr_add (local.get $base) c1)) c2 [val])
                    if (auto* tee = call->operands[0]->dynCast<wasm::LocalSet>()) {
                        if (tee->isTee()) {
                            if (auto* inner = tee->value->dynCast<wasm::Call>()) {
                                uint32_t c1 = 0;
                                if (inner->target == "__op_ptr_add" && inner->operands.size() == 2 &&
                                    getI32Const(inner->operands[1], c1)) {
                                    if (auto* baseLg = inner->operands[0]->dynCast<wasm::LocalGet>()) {
                                        // Ensure $base is not modified by write's value operand.
                                        bool safe = true;
                                        if (isWrite) {
                                            std::unordered_set<wasm::Index> valWritten;
                                            collectWrittenLocals(call->operands[2], valWritten);
                                            if (valWritten.count(baseLg->index)) safe = false;
                                        }
                                        if (safe) {
                                            wasm::Index baseIdx = baseLg->index;
                                            wasm::Index tmpIdx = tee->index;
                                            auto* setStmt = builder.makeLocalSet(tmpIdx, tee->value);
                                            call->operands[0] = builder.makeLocalGet(baseIdx, func->getLocalType(baseIdx));
                                            call->operands[1] = builder.makeConst(wasm::Literal(static_cast<int32_t>(c1 + c2)));
                                            return builder.makeBlock({setStmt, call});
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
            return call;
        }

        for (wasm::Expression*& child : wasm::ChildIterator(expr)) {
            child = walkExpr(child, func, builder, env);
        }
        return expr;
    }

    void run(wasm::Module* module) override {
        wasm::Builder builder(*module);
        for (auto& fn : module->functions) {
            if (fn->imported() || !fn->body) continue;
            AliasEnv env;
            fn->body = walkExpr(fn->body, fn.get(), builder, env);
        }
    }
};

// ---- Pass 2: SegMemPeepholePass ----
// 1. i32.wrap_i64(i64.extend_i32_u/s $x) local equivalence
// 2. ptr.to_i64 / ptr.from_i64 & funcref.to_i32 / funcref.from_i32 inverse cancellation
//    (including cross-local ref.func roundtrips and single-def if-i64 carrier retyping)
// 3. call_ref(ref.func $f) devirtualization -> (call $f ...)
// 4. Small constant ptr.fill (<= 24B) & ptr.copy from ptr.data (<= 8B) expansion

struct SegMemPeepholePass : public wasm::Pass {
    const std::unordered_map<std::string, std::string>& dataBytesByGlobal; // "__pdata_..." -> bytes
    const wasm::PassOptions& passOptions;

    SegMemPeepholePass(const std::unordered_map<std::string, std::string>& db,
                       const wasm::PassOptions& opts)
        : dataBytesByGlobal(db), passOptions(opts) {}

    struct Env {
        std::unordered_map<wasm::Index, wasm::Index> extToSrc;     // i64 ext local -> i32 src local
        std::unordered_map<wasm::Index, wasm::Name> ptrToRefFunc;  // ptr local -> ref.func name
    };

    static void invalidate(Env& env, wasm::Index local) {
        env.extToSrc.erase(local);
        for (auto it = env.extToSrc.begin(); it != env.extToSrc.end();) {
            if (it->second == local) it = env.extToSrc.erase(it);
            else ++it;
        }
        env.ptrToRefFunc.erase(local);
    }

    static void invalidateSet(Env& env, const std::unordered_set<wasm::Index>& locals) {
        for (wasm::Index l : locals) invalidate(env, l);
    }

    static Env intersect(const Env& a, const Env& b) {
        Env res;
        for (const auto& [k, v] : a.extToSrc) {
            auto it = b.extToSrc.find(k);
            if (it != b.extToSrc.end() && it->second == v) res.extToSrc.emplace(k, v);
        }
        for (const auto& [k, v] : a.ptrToRefFunc) {
            auto it = b.ptrToRefFunc.find(k);
            if (it != b.ptrToRefFunc.end() && it->second == v) res.ptrToRefFunc.emplace(k, v);
        }
        return res;
    }

    // Helper: split dst into (baseExpr, baseOffset, needsTmpLocal)
    struct DstInfo {
        wasm::Expression* baseExpr;
        uint32_t baseOff;
        bool isSimple; // local.get or global.get (can be safely duplicated)
    };

    static DstInfo analyzeDst(wasm::Expression* dst) {
        if (auto* add = dst->dynCast<wasm::Call>()) {
            uint32_t c = 0;
            if (add->target == "__op_ptr_add" && add->operands.size() == 2 &&
                getI32Const(add->operands[1], c)) {
                auto* b = add->operands[0];
                if (b->is<wasm::LocalGet>() || b->is<wasm::GlobalGet>()) {
                    return {b, c, true};
                }
            }
        }
        if (dst->is<wasm::LocalGet>() || dst->is<wasm::GlobalGet>()) {
            return {dst, 0, true};
        }
        return {dst, 0, false};
    }

    static wasm::Expression* cloneSimple(wasm::Expression* simple, wasm::Builder& builder) {
        if (auto* lg = simple->dynCast<wasm::LocalGet>()) {
            return builder.makeLocalGet(lg->index, lg->type);
        }
        if (auto* gg = simple->dynCast<wasm::GlobalGet>()) {
            return builder.makeGlobalGet(gg->name, gg->type);
        }
        return simple;
    }

    wasm::Expression* expandConstWrites(wasm::Expression* dst,
                                        const std::vector<uint8_t>& bytes,
                                        wasm::Module& mod,
                                        wasm::Function* func,
                                        wasm::Builder& builder) {
        DstInfo info = analyzeDst(dst);
        std::vector<wasm::Expression*> stmts;
        wasm::Expression* baseRef = info.baseExpr;
        wasm::Index tmpIdx = 0;
        bool usedTmp = false;
        if (!info.isSimple) {
            tmpIdx = wasm::Builder::addVar(func, wasm::Type(wasm::HeapType::eq, wasm::Nullable));
            stmts.push_back(builder.makeLocalSet(tmpIdx, dst));
            usedTmp = true;
        }
        auto getBase = [&]() -> wasm::Expression* {
            if (usedTmp) {
                return builder.makeLocalGet(tmpIdx, wasm::Type(wasm::HeapType::eq, wasm::Nullable));
            }
            return cloneSimple(baseRef, builder);
        };

        // Partition into chunks of 8, 4, 2, 1 bytes; emit highest offset first
        // so any OOB trap on dst fires before mutating lower bytes.
        struct Chunk { uint32_t off; uint32_t width; };
        std::vector<Chunk> chunks;
        uint32_t pos = 0;
        uint32_t n = static_cast<uint32_t>(bytes.size());
        while (pos < n) {
            uint32_t rem = n - pos;
            uint32_t w = (rem >= 8) ? 8 : (rem >= 4) ? 4 : (rem >= 2) ? 2 : 1;
            chunks.push_back({pos, w});
            pos += w;
        }
        for (size_t i = chunks.size(); i-- > 0;) {
            uint32_t off = chunks[i].off;
            uint32_t w = chunks[i].width;
            wasm::Expression* offExpr = builder.makeConst(wasm::Literal(static_cast<int32_t>(info.baseOff + off)));
            if (w == 8) {
                uint64_t v = 0;
                for (uint32_t b = 0; b < 8; ++b) v |= static_cast<uint64_t>(bytes[off + b]) << (b * 8);
                wasm::Name shim = ensureWriteShim(mod, passOptions, "ptr.write_i64", "__op_ptr_write_i64", wasm::Type::i64);
                stmts.push_back(builder.makeCall(shim, {getBase(), offExpr, builder.makeConst(wasm::Literal(static_cast<int64_t>(v)))}, wasm::Type::none));
            } else if (w == 4) {
                uint32_t v = 0;
                for (uint32_t b = 0; b < 4; ++b) v |= static_cast<uint32_t>(bytes[off + b]) << (b * 8);
                wasm::Name shim = ensureWriteShim(mod, passOptions, "ptr.write_i32", "__op_ptr_write_i32", wasm::Type::i32);
                stmts.push_back(builder.makeCall(shim, {getBase(), offExpr, builder.makeConst(wasm::Literal(static_cast<int32_t>(v)))}, wasm::Type::none));
            } else if (w == 2) {
                uint32_t v = static_cast<uint32_t>(bytes[off]) | (static_cast<uint32_t>(bytes[off + 1]) << 8);
                wasm::Name shim = ensureWriteShim(mod, passOptions, "ptr.write_u16", "__op_ptr_write_u16", wasm::Type::i32);
                stmts.push_back(builder.makeCall(shim, {getBase(), offExpr, builder.makeConst(wasm::Literal(static_cast<int32_t>(v)))}, wasm::Type::none));
            } else {
                uint32_t v = bytes[off];
                wasm::Name shim = ensureWriteShim(mod, passOptions, "ptr.write_u8", "__op_ptr_write_u8", wasm::Type::i32);
                stmts.push_back(builder.makeCall(shim, {getBase(), offExpr, builder.makeConst(wasm::Literal(static_cast<int32_t>(v)))}, wasm::Type::none));
            }
        }
        return (stmts.size() == 1) ? stmts[0] : builder.makeBlock(stmts);
    }

    wasm::Expression* walkExpr(wasm::Expression* expr,
                               wasm::Module& mod,
                               wasm::Function* func,
                               wasm::Builder& builder,
                               Env& env) {
        if (!expr) return nullptr;

        if (auto* blk = expr->dynCast<wasm::Block>()) {
            bool hasBr = blockHasBranchTo(blk, blk->name);
            Env preEnv;
            std::unordered_set<wasm::Index> written;
            if (hasBr) {
                preEnv = env;
                collectWrittenLocals(blk, written);
            }
            for (auto& child : blk->list) {
                child = walkExpr(child, mod, func, builder, env);
            }
            if (hasBr) {
                env = std::move(preEnv);
                invalidateSet(env, written);
            }
            return blk;
        }

        if (auto* iff = expr->dynCast<wasm::If>()) {
            iff->condition = walkExpr(iff->condition, mod, func, builder, env);
            Env trueEnv = env;
            Env falseEnv = env;
            iff->ifTrue = walkExpr(iff->ifTrue, mod, func, builder, trueEnv);
            if (iff->ifFalse) {
                iff->ifFalse = walkExpr(iff->ifFalse, mod, func, builder, falseEnv);
            }
            if (iff->ifTrue->type == wasm::Type::unreachable && iff->ifFalse) {
                env = std::move(falseEnv);
            } else if (iff->ifFalse && iff->ifFalse->type == wasm::Type::unreachable) {
                env = std::move(trueEnv);
            } else {
                env = intersect(trueEnv, falseEnv);
            }
            return iff;
        }

        if (auto* lp = expr->dynCast<wasm::Loop>()) {
            std::unordered_set<wasm::Index> written;
            collectWrittenLocals(lp->body, written);
            invalidateSet(env, written);
            Env loopEnv = env;
            lp->body = walkExpr(lp->body, mod, func, builder, loopEnv);
            invalidateSet(env, written);
            return lp;
        }

        if (auto* ls = expr->dynCast<wasm::LocalSet>()) {
            ls->value = walkExpr(ls->value, mod, func, builder, env);
            invalidate(env, ls->index);
            // Track $ext = i64.extend_i32_u/s($src)
            if (auto* u = ls->value->dynCast<wasm::Unary>()) {
                if (u->op == wasm::UnaryOp::ExtendUInt32 || u->op == wasm::UnaryOp::ExtendSInt32) {
                    if (auto* lg = u->value->dynCast<wasm::LocalGet>()) {
                        env.extToSrc[ls->index] = lg->index;
                    } else if (auto* innerTee = u->value->dynCast<wasm::LocalSet>()) {
                        if (innerTee->isTee()) {
                            env.extToSrc[ls->index] = innerTee->index;
                        }
                    }
                }
            }
            // Track $p = ptr.from_i64(i64.extend_i32_u(funcref.to_i32(ref.func $f)))
            if (wasm::Name fnName = matchPtrFromRefFunc(ls->value); fnName.is()) {
                env.ptrToRefFunc[ls->index] = fnName;
            }
            return ls;
        }

        if (auto* u = expr->dynCast<wasm::Unary>()) {
            u->value = walkExpr(u->value, mod, func, builder, env);
            if (u->op == wasm::UnaryOp::WrapInt64) {
                // Direct: i32.wrap_i64(i64.extend_i32_u/s(x)) -> x
                if (auto* inner = u->value->dynCast<wasm::Unary>()) {
                    if (inner->op == wasm::UnaryOp::ExtendUInt32 ||
                        inner->op == wasm::UnaryOp::ExtendSInt32) {
                        return inner->value;
                    }
                }
                // Local equivalence: i32.wrap_i64(local.get $ext) -> local.get $src
                if (auto* lg = u->value->dynCast<wasm::LocalGet>()) {
                    if (auto it = env.extToSrc.find(lg->index); it != env.extToSrc.end()) {
                        return builder.makeLocalGet(it->second, func->getLocalType(it->second));
                    }
                }
            }
            return u;
        }

        if (auto* call = expr->dynCast<wasm::Call>()) {
            for (auto& op : call->operands) {
                op = walkExpr(op, mod, func, builder, env);
            }

            // Direct inverse cancellations
            if (call->operands.size() == 1) {
                if (call->target == "__op_ptr_to_i64") {
                    if (auto* inner = call->operands[0]->dynCast<wasm::Call>()) {
                        if (inner->target == "__op_ptr_from_i64" && inner->operands.size() == 1) {
                            return inner->operands[0];
                        }
                    }
                } else if (call->target == "__op_ptr_from_i64") {
                    if (auto* inner = call->operands[0]->dynCast<wasm::Call>()) {
                        if (inner->target == "__op_ptr_to_i64" && inner->operands.size() == 1) {
                            return inner->operands[0];
                        }
                    }
                } else if (call->target == "__op_funcref_to_i32") {
                    if (auto* inner = call->operands[0]->dynCast<wasm::Call>()) {
                        if (inner->target == "__op_funcref_from_i32" && inner->operands.size() == 1) {
                            return inner->operands[0];
                        }
                    }
                } else if (call->target == "__op_funcref_from_i32") {
                    if (auto* inner = call->operands[0]->dynCast<wasm::Call>()) {
                        if (inner->target == "__op_funcref_to_i32" && inner->operands.size() == 1) {
                            return inner->operands[0];
                        }
                    }
                    // Cross-local: funcref.from_i32(i32.wrap_i64(ptr.to_i64(local.get $p)))
                    // where $p = ptr.from_i64(i64.extend_i32_u(funcref.to_i32(ref.func $f)))
                    if (auto* wrap = call->operands[0]->dynCast<wasm::Unary>()) {
                        if (wrap->op == wasm::UnaryOp::WrapInt64) {
                            if (auto* toI64 = wrap->value->dynCast<wasm::Call>()) {
                                if (toI64->target == "__op_ptr_to_i64" && toI64->operands.size() == 1) {
                                    if (auto* lg = toI64->operands[0]->dynCast<wasm::LocalGet>()) {
                                        if (auto it = env.ptrToRefFunc.find(lg->index); it != env.ptrToRefFunc.end()) {
                                            if (auto* targetFn = mod.getFunctionOrNull(it->second)) {
                                                return builder.makeRefFunc(targetFn->name, targetFn->type);
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // Devirtualize: (call $__op_call_ref_<sig> args... (ref.func $f)) -> (call $f args...)
            if (isCallRefShim(call->target) && !call->operands.empty()) {
                if (auto* rf = call->operands.back()->dynCast<wasm::RefFunc>()) {
                    if (auto* targetFn = mod.getFunctionOrNull(rf->func)) {
                        std::vector<wasm::Expression*> directArgs;
                        directArgs.reserve(call->operands.size() - 1);
                        for (size_t i = 0; i + 1 < call->operands.size(); ++i) {
                            directArgs.push_back(call->operands[i]);
                        }
                        return builder.makeCall(targetFn->name, directArgs, targetFn->getResults(), call->isReturn);
                    }
                }
            }

            // Small constant ptr.fill (<= 24B)
            if (call->target == "__op_ptr_fill" && call->operands.size() == 3) {
                uint32_t byteVal = 0, len = 0;
                if (getI32Const(call->operands[1], byteVal) &&
                    getI32Const(call->operands[2], len) &&
                    len > 0 && len <= 24) {
                    std::vector<uint8_t> bytes(len, static_cast<uint8_t>(byteVal & 0xFFu));
                    return expandConstWrites(call->operands[0], bytes, mod, func, builder);
                }
            }

            // Small constant ptr.copy from ptr.data (<= 8B)
            if (call->target == "__op_ptr_copy" && call->operands.size() == 3) {
                uint32_t len = 0;
                if (getI32Const(call->operands[2], len) && len > 0 && len <= 8) {
                    if (auto* gg = call->operands[1]->dynCast<wasm::GlobalGet>()) {
                        auto it = dataBytesByGlobal.find(std::string(gg->name.str));
                        if (it != dataBytesByGlobal.end() && len <= it->second.size()) {
                            std::vector<uint8_t> bytes(len);
                            for (uint32_t i = 0; i < len; ++i) {
                                bytes[i] = static_cast<uint8_t>(it->second[i]);
                            }
                            return expandConstWrites(call->operands[0], bytes, mod, func, builder);
                        }
                    }
                }
            }

            return call;
        }

        for (wasm::Expression*& child : wasm::ChildIterator(expr)) {
            child = walkExpr(child, mod, func, builder, env);
        }
        return expr;
    }

    // Retype single-def i64 locals carrying (if (result i64) (ptr.to_i64 p) (i64.const c))
    // whose only uses are (call $__op_ptr_from_i64 (local.get $x)).
    static void retypeIfPtrCarriers(wasm::Module& mod, wasm::Function* func, wasm::Builder& builder) {
        if (!mod.getFunctionOrNull("__op_ptr_from_i64")) return;

        struct UseScanner : public wasm::PostWalker<UseScanner> {
            std::unordered_map<wasm::Index, uint32_t> defCount;
            std::unordered_map<wasm::Index, wasm::LocalSet*> singleDef;
            std::unordered_map<wasm::Index, uint32_t> getCount;
            std::unordered_map<wasm::Index, uint32_t> fromI64GetCount;

            void visitLocalSet(wasm::LocalSet* curr) {
                if (curr->isTee()) {
                    defCount[curr->index] += 2; // skip tees
                    return;
                }
                if (++defCount[curr->index] == 1) {
                    singleDef[curr->index] = curr;
                }
            }
            void visitLocalGet(wasm::LocalGet* curr) {
                getCount[curr->index]++;
            }
            void visitCall(wasm::Call* curr) {
                if (curr->target == "__op_ptr_from_i64" && curr->operands.size() == 1) {
                    if (auto* lg = curr->operands[0]->dynCast<wasm::LocalGet>()) {
                        fromI64GetCount[lg->index]++;
                    }
                }
            }
        };

        UseScanner scan;
        scan.walk(func->body);

        auto unwrapTailExpr = [](wasm::Expression* arm) -> wasm::Expression** {
            if (auto* blk = arm->dynCast<wasm::Block>()) {
                if (!blk->list.empty()) return &blk->list.back();
            }
            return nullptr;
        };

        auto isPtrToI64OrConst = [](wasm::Expression* e, bool& isPtrToI64) -> bool {
            isPtrToI64 = false;
            if (!e) return false;
            if (auto* c = e->dynCast<wasm::Call>()) {
                if (c->target == "__op_ptr_to_i64" && c->operands.size() == 1) {
                    isPtrToI64 = true;
                    return true;
                }
            }
            int64_t dummy = 0;
            return getI64Const(e, dummy);
        };

        std::unordered_map<wasm::Index, wasm::Index> replacedToPtrLocal;

        for (const auto& [idx, defs] : scan.defCount) {
            if (defs != 1) continue;
            if (func->getLocalType(idx) != wasm::Type::i64) continue;
            uint32_t gets = scan.getCount[idx];
            if (gets == 0 || gets != scan.fromI64GetCount[idx]) continue;

            wasm::LocalSet* def = scan.singleDef[idx];
            auto* iff = def->value->dynCast<wasm::If>();
            if (!iff || !iff->ifFalse || iff->type != wasm::Type::i64) continue;

            // Check both arms (either direct expression or last expr of an untargeted block)
            auto checkArm = [&](wasm::Expression*& arm, wasm::Expression**& tailSlot, bool& isPtr) -> bool {
                if (auto* blk = arm->dynCast<wasm::Block>()) {
                    if (blockHasBranchTo(blk, blk->name)) return false;
                    tailSlot = unwrapTailExpr(blk);
                    if (!tailSlot) return false;
                    return isPtrToI64OrConst(*tailSlot, isPtr);
                }
                tailSlot = &arm;
                return isPtrToI64OrConst(arm, isPtr);
            };

            wasm::Expression** trueTail = nullptr;
            wasm::Expression** falseTail = nullptr;
            bool trueIsPtr = false, falseIsPtr = false;
            if (!checkArm(iff->ifTrue, trueTail, trueIsPtr)) continue;
            if (!checkArm(iff->ifFalse, falseTail, falseIsPtr)) continue;
            if (!trueIsPtr && !falseIsPtr) continue;

            wasm::Type eqrefTy(wasm::HeapType::eq, wasm::Nullable);
            auto convertTail = [&](wasm::Expression** slot, bool isPtr) {
                if (isPtr) {
                    *slot = (*slot)->cast<wasm::Call>()->operands[0];
                } else {
                    *slot = builder.makeCall("__op_ptr_from_i64", {*slot}, eqrefTy);
                }
            };
            convertTail(trueTail, trueIsPtr);
            convertTail(falseTail, falseIsPtr);
            if (auto* tb = iff->ifTrue->dynCast<wasm::Block>()) tb->finalize();
            if (auto* fb = iff->ifFalse->dynCast<wasm::Block>()) fb->finalize();
            iff->finalize();

            wasm::Index newLocal = wasm::Builder::addVar(func, eqrefTy);
            def->index = newLocal;
            def->finalize();
            replacedToPtrLocal[idx] = newLocal;
        }

        if (!replacedToPtrLocal.empty()) {
            struct Replacer : public wasm::PostWalker<Replacer> {
                const std::unordered_map<wasm::Index, wasm::Index>& map;
                wasm::Builder& builder;
                Replacer(const std::unordered_map<wasm::Index, wasm::Index>& m, wasm::Builder& b)
                    : map(m), builder(b) {}
                void visitCall(wasm::Call* curr) {
                    if (curr->target == "__op_ptr_from_i64" && curr->operands.size() == 1) {
                        if (auto* lg = curr->operands[0]->dynCast<wasm::LocalGet>()) {
                            if (auto it = map.find(lg->index); it != map.end()) {
                                replaceCurrent(builder.makeLocalGet(
                                    it->second, wasm::Type(wasm::HeapType::eq, wasm::Nullable)));
                            }
                        }
                    }
                }
            };
            Replacer rep(replacedToPtrLocal, builder);
            rep.walk(func->body);
        }
    }

    void run(wasm::Module* module) override {
        wasm::Builder builder(*module);
        for (auto& fn : module->functions) {
            if (fn->imported() || !fn->body) continue;
            Env env;
            fn->body = walkExpr(fn->body, *module, fn.get(), builder, env);
            retypeIfPtrCarriers(*module, fn.get(), builder);
        }
    }
};

// ---- Pass 3: SegMemNonNullFlowPass ----
// Dominator-based non-null propagation for eqref locals across ptr.is_null
// branches and ptr.read_*/ptr.write_*/ptr.len dereferences.

struct SegMemNonNullFlowPass : public wasm::Pass {
    using NonNullSet = std::unordered_set<wasm::Index>;

    static NonNullSet intersect(const NonNullSet& a, const NonNullSet& b) {
        NonNullSet res;
        for (wasm::Index x : a) {
            if (b.count(x)) res.insert(x);
        }
        return res;
    }

    static bool isExprKnownNonNull(wasm::Expression* e, const NonNullSet& nonNull) {
        if (!e) return false;
        if (auto* lg = e->dynCast<wasm::LocalGet>()) {
            return nonNull.count(lg->index) > 0;
        }
        if (auto* gg = e->dynCast<wasm::GlobalGet>()) {
            return gg->name.str.rfind("__pdata_", 0) == 0;
        }
        if (matchPtrFromRefFunc(e).is()) {
            return true;
        }
        if (auto* c = e->dynCast<wasm::Call>()) {
            if (c->target == "__op_ptr_from_i64" && c->operands.size() == 1) {
                int64_t v = 0;
                if (getI64Const(c->operands[0], v) && v != 0) return true;
            }
        }
        return false;
    }

    // Extract local index from (ref.is_null (local.get/tee $x))
    static bool extractIsNullLocal(wasm::Expression* cond, wasm::Index& outIdx, bool& negated) {
        negated = false;
        if (auto* u = cond->dynCast<wasm::Unary>()) {
            if (u->op == wasm::UnaryOp::EqZInt32) {
                cond = u->value;
                negated = true;
            }
        }
        if (auto* rn = cond->dynCast<wasm::RefIsNull>()) {
            if (auto* lg = rn->value->dynCast<wasm::LocalGet>()) {
                outIdx = lg->index;
                return true;
            }
            if (auto* ls = rn->value->dynCast<wasm::LocalSet>()) {
                if (ls->isTee()) {
                    outIdx = ls->index;
                    return true;
                }
            }
        }
        return false;
    }

    wasm::Expression* walkExpr(wasm::Expression* expr,
                               wasm::Function* func,
                               wasm::Builder& builder,
                               NonNullSet& nonNull) {
        if (!expr) return nullptr;

        if (auto* blk = expr->dynCast<wasm::Block>()) {
            bool hasBr = blockHasBranchTo(blk, blk->name);
            NonNullSet preSet;
            std::unordered_set<wasm::Index> written;
            if (hasBr) {
                preSet = nonNull;
                collectWrittenLocals(blk, written);
            }
            for (auto& child : blk->list) {
                // Check for (br_if $b (ref.is_null $x)) BEFORE walking simplifies it away
                wasm::Index brNullIdx = 0;
                bool brHasNullCheck = false;
                if (auto* br = child->dynCast<wasm::Break>()) {
                    if (br->condition) {
                        bool neg = false;
                        if (extractIsNullLocal(br->condition, brNullIdx, neg) && !neg) {
                            brHasNullCheck = true;
                        }
                    }
                }
                // Check for (if (ref.is_null $x) (then <unreachable>))
                wasm::Index ifNullIdx = 0;
                bool ifTrapsOnNull = false;
                if (auto* iff = child->dynCast<wasm::If>()) {
                    bool neg = false;
                    if (!iff->ifFalse && iff->ifTrue->type == wasm::Type::unreachable &&
                        extractIsNullLocal(iff->condition, ifNullIdx, neg) && !neg) {
                        ifTrapsOnNull = true;
                    }
                }

                child = walkExpr(child, func, builder, nonNull);

                if (brHasNullCheck) nonNull.insert(brNullIdx);
                if (ifTrapsOnNull) nonNull.insert(ifNullIdx);
            }
            if (hasBr) {
                // Keep pre-block facts not overwritten in block, plus any facts valid on fallthrough
                // only if no branch could have bypassed them; conservatively keep preSet \ written.
                NonNullSet next;
                for (wasm::Index x : preSet) {
                    if (!written.count(x)) next.insert(x);
                }
                nonNull = std::move(next);
            }
            return blk;
        }

        if (auto* iff = expr->dynCast<wasm::If>()) {
            wasm::Index condLocal = 0;
            bool negated = false;
            bool hasNullCond = extractIsNullLocal(iff->condition, condLocal, negated);

            iff->condition = walkExpr(iff->condition, func, builder, nonNull);

            NonNullSet trueSet = nonNull;
            NonNullSet falseSet = nonNull;
            if (hasNullCond) {
                if (negated) trueSet.insert(condLocal);
                else falseSet.insert(condLocal);
            }

            iff->ifTrue = walkExpr(iff->ifTrue, func, builder, trueSet);
            if (iff->ifFalse) {
                iff->ifFalse = walkExpr(iff->ifFalse, func, builder, falseSet);
            }

            if (iff->ifTrue->type == wasm::Type::unreachable) {
                nonNull = std::move(falseSet);
            } else if (iff->ifFalse && iff->ifFalse->type == wasm::Type::unreachable) {
                nonNull = std::move(trueSet);
            } else {
                nonNull = intersect(trueSet, falseSet);
            }
            return iff;
        }

        if (auto* lp = expr->dynCast<wasm::Loop>()) {
            std::unordered_set<wasm::Index> written;
            collectWrittenLocals(lp->body, written);
            for (wasm::Index l : written) nonNull.erase(l);
            NonNullSet loopSet = nonNull;
            lp->body = walkExpr(lp->body, func, builder, loopSet);
            for (wasm::Index l : written) nonNull.erase(l);
            return lp;
        }

        if (auto* ls = expr->dynCast<wasm::LocalSet>()) {
            ls->value = walkExpr(ls->value, func, builder, nonNull);
            if (isExprKnownNonNull(ls->value, nonNull)) {
                nonNull.insert(ls->index);
            } else {
                nonNull.erase(ls->index);
            }
            return ls;
        }

        if (auto* rn = expr->dynCast<wasm::RefIsNull>()) {
            rn->value = walkExpr(rn->value, func, builder, nonNull);
            if (isExprKnownNonNull(rn->value, nonNull)) {
                // Pure expressions (local.get, global.get, ptr.from_i64(const), ref.func chain)
                return builder.makeConst(wasm::Literal(int32_t(0)));
            }
            if (auto* tee = rn->value->dynCast<wasm::LocalSet>()) {
                if (tee->isTee() && nonNull.count(tee->index)) {
                    auto* setStmt = builder.makeLocalSet(tee->index, tee->value);
                    return builder.makeBlock({setStmt, builder.makeConst(wasm::Literal(int32_t(0)))});
                }
            }
            return rn;
        }

        if (auto* call = expr->dynCast<wasm::Call>()) {
            for (auto& op : call->operands) {
                op = walkExpr(op, func, builder, nonNull);
            }
            // Dereference implies base pointer is non-null (null handle traps).
            if ((isPtrReadShim(call->target) || isPtrWriteShim(call->target) ||
                 call->target == "__op_ptr_len") && !call->operands.empty()) {
                wasm::Expression* base = call->operands[0];
                if (auto* lg = base->dynCast<wasm::LocalGet>()) {
                    nonNull.insert(lg->index);
                } else if (auto* tee = base->dynCast<wasm::LocalSet>()) {
                    if (tee->isTee()) nonNull.insert(tee->index);
                }
            }
            return call;
        }

        for (wasm::Expression*& child : wasm::ChildIterator(expr)) {
            child = walkExpr(child, func, builder, nonNull);
        }
        return expr;
    }

    void run(wasm::Module* module) override {
        wasm::Builder builder(*module);
        for (auto& fn : module->functions) {
            if (fn->imported() || !fn->body) continue;
            NonNullSet nonNull;
            fn->body = walkExpr(fn->body, fn.get(), builder, nonNull);
        }
    }
};

// ---- Phase 3 Custom Binaryen IR Passes ----

enum class AccessKind { None, U8, I8, U16, I16, I32, I64, F32, F64, Ptr };

struct AccessDesc {
    bool isRead = false;
    uint32_t width = 0;
    AccessKind kind = AccessKind::None;
    wasm::Type wasmType = wasm::Type::none;
};

static AccessDesc describePtrAccess(wasm::Name target) {
    wasm::Type eqrefTy(wasm::HeapType::eq, wasm::Nullable);
    if (target == "__op_ptr_read_u8")   return {true, 1, AccessKind::U8,  wasm::Type::i32};
    if (target == "__op_ptr_read_i8")   return {true, 1, AccessKind::I8,  wasm::Type::i32};
    if (target == "__op_ptr_read_u16")  return {true, 2, AccessKind::U16, wasm::Type::i32};
    if (target == "__op_ptr_read_i16")  return {true, 2, AccessKind::I16, wasm::Type::i32};
    if (target == "__op_ptr_read_i32")  return {true, 4, AccessKind::I32, wasm::Type::i32};
    if (target == "__op_ptr_read_i64")  return {true, 8, AccessKind::I64, wasm::Type::i64};
    if (target == "__op_ptr_read_f32")  return {true, 4, AccessKind::F32, wasm::Type::f32};
    if (target == "__op_ptr_read_f64")  return {true, 8, AccessKind::F64, wasm::Type::f64};
    if (target == "__op_ptr_read_ptr")  return {true, 8, AccessKind::Ptr, eqrefTy};
    if (target == "__op_ptr_write_u8")  return {false, 1, AccessKind::U8,  wasm::Type::i32};
    if (target == "__op_ptr_write_u16") return {false, 2, AccessKind::U16, wasm::Type::i32};
    if (target == "__op_ptr_write_i32") return {false, 4, AccessKind::I32, wasm::Type::i32};
    if (target == "__op_ptr_write_i64") return {false, 8, AccessKind::I64, wasm::Type::i64};
    if (target == "__op_ptr_write_f32") return {false, 4, AccessKind::F32, wasm::Type::f32};
    if (target == "__op_ptr_write_f64") return {false, 8, AccessKind::F64, wasm::Type::f64};
    if (target == "__op_ptr_write_ptr") return {false, 8, AccessKind::Ptr, eqrefTy};
    return {};
}

static wasm::Name ensurePureConvShim(wasm::Module& mod,
                                     const wasm::PassOptions& opts,
                                     const char* opName,
                                     const char* shimName,
                                     wasm::Type paramType,
                                     wasm::Type resType) {
    wasm::Name name(shimName);
    if (!mod.getFunctionOrNull(name)) {
        auto fn = std::make_unique<wasm::Function>();
        fn->name = name;
        fn->module = "__segmem";
        fn->base = opName;
        fn->type = wasm::HeapType(wasm::Signature(paramType, resType));
        mod.addFunction(std::move(fn));
        if (opts.funcEffectsMap) {
            wasm::EffectAnalyzer eff(opts, mod);
            opts.funcEffectsMap->emplace(name, eff);
        }
    }
    return name;
}

// ---- Pass 4: SegMemFrameSROAPass ----
// Promotes non-escaping single-def ptr.frame_alloc(const_size) frames whose
// accesses are all constant-offset, non-overlapping ptr.read_*/ptr.write_*
// into scalar Wasm locals (supporting mixed i64/ptr 8B union slots).

struct SegMemFrameSROAPass : public wasm::Pass {
    const wasm::PassOptions& passOptions;
    explicit SegMemFrameSROAPass(const wasm::PassOptions& opts) : passOptions(opts) {}

    struct SlotInfo {
        uint32_t width = 0;
        AccessKind kind = AccessKind::None;
        bool mixedI64Ptr = false;
        bool valid = true;
        wasm::Index localIdx = 0;
    };

    struct FrameCand {
        uint32_t size = 0;
        uint32_t defCount = 0;
        bool defIsTee = false;
        uint32_t totalUses = 0;
        uint32_t validUses = 0;
        std::map<uint32_t, SlotInfo> slots;
    };

    void runOnFunc(wasm::Module& mod, wasm::Function* func, wasm::Builder& builder) {
        std::unordered_map<wasm::Index, FrameCand> cands;

        // Pass 1: count defs, total uses, and identify single-def frame_alloc locals.
        struct DefUseScan : public wasm::PostWalker<DefUseScan> {
            std::unordered_map<wasm::Index, FrameCand>& cands;
            std::unordered_map<wasm::Index, uint32_t> allDefs;
            std::unordered_map<wasm::Index, uint32_t> allGets;
            explicit DefUseScan(std::unordered_map<wasm::Index, FrameCand>& c) : cands(c) {}
            void visitLocalSet(wasm::LocalSet* curr) {
                allDefs[curr->index]++;
                if (curr->isTee()) allGets[curr->index]++;
                if (auto* call = curr->value->dynCast<wasm::Call>()) {
                    uint32_t sz = 0;
                    if (call->target == "__op_ptr_frame_alloc" && call->operands.size() == 1 &&
                        getI32Const(call->operands[0], sz) && sz > 0) {
                        auto& cand = cands[curr->index];
                        cand.size = sz;
                        cand.defIsTee = curr->isTee();
                    }
                }
            }
            void visitLocalGet(wasm::LocalGet* curr) {
                allGets[curr->index]++;
            }
        };
        DefUseScan dus(cands);
        dus.walk(func->body);

        for (auto it = cands.begin(); it != cands.end();) {
            uint32_t defs = dus.allDefs[it->first];
            if (defs != 1) {
                it = cands.erase(it);
            } else {
                it->second.defCount = 1;
                it->second.totalUses = dus.allGets[it->first];
                ++it;
            }
        }
        if (cands.empty()) return;

        // Pass 2: validate every read/write/frame_free use of candidate frames.
        struct UseValidate : public wasm::PostWalker<UseValidate> {
            std::unordered_map<wasm::Index, FrameCand>& cands;
            explicit UseValidate(std::unordered_map<wasm::Index, FrameCand>& c) : cands(c) {}

            static bool extractBaseLocal(wasm::Expression* base, wasm::Index& outIdx) {
                if (auto* lg = base->dynCast<wasm::LocalGet>()) {
                    outIdx = lg->index;
                    return true;
                }
                if (auto* tee = base->dynCast<wasm::LocalSet>()) {
                    if (tee->isTee()) {
                        outIdx = tee->index;
                        return true;
                    }
                }
                return false;
            }

            void visitCall(wasm::Call* curr) {
                if (curr->target == "__op_ptr_frame_free" && curr->operands.size() == 1) {
                    wasm::Index idx = 0;
                    if (extractBaseLocal(curr->operands[0], idx)) {
                        if (auto it = cands.find(idx); it != cands.end()) {
                            it->second.validUses++;
                        }
                    }
                    return;
                }
                AccessDesc ad = describePtrAccess(curr->target);
                if (ad.kind == AccessKind::None) return;
                if ((ad.isRead && curr->operands.size() != 2) ||
                    (!ad.isRead && curr->operands.size() != 3)) return;

                wasm::Index idx = 0;
                uint32_t off = 0;
                if (!extractBaseLocal(curr->operands[0], idx)) return;
                auto it = cands.find(idx);
                if (it == cands.end()) return;
                if (!getI32Const(curr->operands[1], off)) return;
                if (static_cast<uint64_t>(off) + ad.width > it->second.size) return;

                it->second.validUses++;
                auto& slot = it->second.slots[off];
                if (slot.kind == AccessKind::None) {
                    slot.width = ad.width;
                    slot.kind = ad.kind;
                } else if (slot.width != ad.width) {
                    slot.valid = false;
                } else if (slot.kind != ad.kind) {
                    if ((slot.kind == AccessKind::I64 && ad.kind == AccessKind::Ptr) ||
                        (slot.kind == AccessKind::Ptr && ad.kind == AccessKind::I64)) {
                        slot.mixedI64Ptr = true;
                        slot.kind = AccessKind::I64;
                    } else {
                        slot.valid = false;
                    }
                }
            }
        };
        UseValidate uv(cands);
        uv.walk(func->body);

        // Filter to valid, non-escaping, non-overlapping frames.
        for (auto it = cands.begin(); it != cands.end();) {
            auto& fc = it->second;
            bool ok = (fc.validUses == fc.totalUses);
            uint64_t prevEnd = 0;
            for (const auto& [off, slot] : fc.slots) {
                if (!slot.valid) { ok = false; break; }
                // Skip signed sub-32-bit for simplicity (rare on frames).
                if (slot.kind == AccessKind::I8 || slot.kind == AccessKind::I16) {
                    ok = false; break;
                }
                if (off < prevEnd) { ok = false; break; }
                prevEnd = static_cast<uint64_t>(off) + slot.width;
            }
            if (!ok) {
                it = cands.erase(it);
            } else {
                ++it;
            }
        }
        if (cands.empty()) return;

        // Allocate scalar locals for each promoted slot.
        wasm::Type eqrefTy(wasm::HeapType::eq, wasm::Nullable);
        for (auto& [fidx, fc] : cands) {
            for (auto& [off, slot] : fc.slots) {
                wasm::Type ty = wasm::Type::i32;
                if (slot.mixedI64Ptr || slot.kind == AccessKind::I64) ty = wasm::Type::i64;
                else if (slot.kind == AccessKind::Ptr) ty = eqrefTy;
                else if (slot.kind == AccessKind::F32) ty = wasm::Type::f32;
                else if (slot.kind == AccessKind::F64) ty = wasm::Type::f64;
                slot.localIdx = wasm::Builder::addVar(func, ty);
            }
        }

        // Pass 3: rewrite frame_alloc, frame_free, reads, and writes.
        struct Rewriter : public wasm::PostWalker<Rewriter> {
            wasm::Module& mod;
            const wasm::PassOptions& opts;
            wasm::Builder& builder;
            std::unordered_map<wasm::Index, FrameCand>& cands;

            Rewriter(wasm::Module& m, const wasm::PassOptions& o, wasm::Builder& b,
                     std::unordered_map<wasm::Index, FrameCand>& c)
                : mod(m), opts(o), builder(b), cands(c) {}

            static bool extractBaseLocal(wasm::Expression* base, wasm::Index& outIdx) {
                if (auto* lg = base->dynCast<wasm::LocalGet>()) {
                    outIdx = lg->index;
                    return true;
                }
                if (auto* tee = base->dynCast<wasm::LocalSet>()) {
                    if (tee->isTee()) {
                        outIdx = tee->index;
                        return true;
                    }
                }
                return false;
            }

            void visitLocalSet(wasm::LocalSet* curr) {
                if (!curr->isTee() && cands.count(curr->index)) {
                    replaceCurrent(builder.makeNop());
                }
            }

            void visitCall(wasm::Call* curr) {
                if (curr->target == "__op_ptr_frame_free" && curr->operands.size() == 1) {
                    wasm::Index idx = 0;
                    if (extractBaseLocal(curr->operands[0], idx) && cands.count(idx)) {
                        replaceCurrent(builder.makeNop());
                    }
                    return;
                }
                AccessDesc ad = describePtrAccess(curr->target);
                if (ad.kind == AccessKind::None) return;
                wasm::Index idx = 0;
                uint32_t off = 0;
                if (!extractBaseLocal(curr->operands[0], idx)) return;
                auto it = cands.find(idx);
                if (it == cands.end()) return;
                if (!getI32Const(curr->operands[1], off)) return;

                const auto& slot = it->second.slots.at(off);
                wasm::Type eqrefTy(wasm::HeapType::eq, wasm::Nullable);
                if (ad.isRead) {
                    wasm::Type localTy = (slot.mixedI64Ptr || slot.kind == AccessKind::I64) ? wasm::Type::i64
                                       : (slot.kind == AccessKind::Ptr) ? eqrefTy
                                       : ad.wasmType;
                    wasm::Expression* get = builder.makeLocalGet(slot.localIdx, localTy);
                    if (slot.mixedI64Ptr && ad.kind == AccessKind::Ptr) {
                        wasm::Name conv = ensurePureConvShim(mod, opts, "ptr.from_i64", "__op_ptr_from_i64", wasm::Type::i64, eqrefTy);
                        get = builder.makeCall(conv, {get}, eqrefTy);
                    }
                    replaceCurrent(get);
                } else {
                    wasm::Expression* val = curr->operands[2];
                    if (slot.mixedI64Ptr && ad.kind == AccessKind::Ptr) {
                        wasm::Name conv = ensurePureConvShim(mod, opts, "ptr.to_i64", "__op_ptr_to_i64", eqrefTy, wasm::Type::i64);
                        val = builder.makeCall(conv, {val}, wasm::Type::i64);
                    } else if (slot.kind == AccessKind::U8) {
                        val = builder.makeBinary(wasm::AndInt32, val, builder.makeConst(wasm::Literal(int32_t(255))));
                    } else if (slot.kind == AccessKind::U16) {
                        val = builder.makeBinary(wasm::AndInt32, val, builder.makeConst(wasm::Literal(int32_t(65535))));
                    }
                    replaceCurrent(builder.makeLocalSet(slot.localIdx, val));
                }
            }
        };
        Rewriter rw(mod, passOptions, builder, cands);
        rw.walk(func->body);
    }

    void run(wasm::Module* module) override {
        wasm::Builder builder(*module);
        for (auto& fn : module->functions) {
            if (fn->imported() || !fn->body) continue;
            runOnFunc(*module, fn.get(), builder);
        }
    }
};

// ---- Pass 5: SegMemDeadReadPass ----
// Eliminates (drop (ptr.read_* (local.get $p) (i32.const off))) when provably
// in-bounds (either $p is a single-def ptr.frame_alloc(size) with off+w <= size,
// or dominated by an earlier read/write on $p at >= off+w with no intervening
// free/realloc/call).

struct SegMemDeadReadPass : public wasm::Pass {
    using BoundMap = std::unordered_map<wasm::Index, uint64_t>;

    static BoundMap intersect(const BoundMap& a, const BoundMap& b) {
        BoundMap res;
        for (const auto& [k, v] : a) {
            auto it = b.find(k);
            if (it != b.end()) {
                res[k] = std::min(v, it->second);
            }
        }
        return res;
    }

    static bool isMemorySafeShim(wasm::Name target) {
        return target == "__op_ptr_add" ||
               target == "__op_ptr_to_i64" ||
               target == "__op_ptr_from_i64" ||
               target == "__op_funcref_to_i32" ||
               target == "__op_funcref_from_i32" ||
               target == "__op_ptr_len" ||
               target == "__op_ptr_cmp" ||
               isPtrReadShim(target) ||
               isPtrWriteShim(target) ||
               target == "__op_ptr_fill" ||
               target == "__op_ptr_copy" ||
               target == "__op_ptr_alloc" ||
               target == "__op_ptr_frame_alloc";
    }

    wasm::Expression* walkExpr(wasm::Expression* expr,
                               const std::unordered_map<wasm::Index, uint32_t>& frameSizes,
                               wasm::Builder& builder,
                               BoundMap& bounds) {
        if (!expr) return nullptr;

        if (auto* blk = expr->dynCast<wasm::Block>()) {
            bool hasBr = blockHasBranchTo(blk, blk->name);
            BoundMap preBounds;
            std::unordered_set<wasm::Index> written;
            if (hasBr) {
                preBounds = bounds;
                collectWrittenLocals(blk, written);
            }
            for (auto& child : blk->list) {
                child = walkExpr(child, frameSizes, builder, bounds);
            }
            if (hasBr) {
                BoundMap next;
                for (const auto& [k, v] : preBounds) {
                    if (!written.count(k)) next[k] = v;
                }
                bounds = std::move(next);
            }
            return blk;
        }

        if (auto* iff = expr->dynCast<wasm::If>()) {
            iff->condition = walkExpr(iff->condition, frameSizes, builder, bounds);
            BoundMap tB = bounds, fB = bounds;
            iff->ifTrue = walkExpr(iff->ifTrue, frameSizes, builder, tB);
            if (iff->ifFalse) {
                iff->ifFalse = walkExpr(iff->ifFalse, frameSizes, builder, fB);
            }
            if (iff->ifTrue->type == wasm::Type::unreachable && iff->ifFalse) {
                bounds = std::move(fB);
            } else if (iff->ifFalse && iff->ifFalse->type == wasm::Type::unreachable) {
                bounds = std::move(tB);
            } else {
                bounds = intersect(tB, fB);
            }
            return iff;
        }

        if (auto* lp = expr->dynCast<wasm::Loop>()) {
            bounds.clear();
            BoundMap loopB;
            lp->body = walkExpr(lp->body, frameSizes, builder, loopB);
            bounds.clear();
            return lp;
        }

        if (auto* ls = expr->dynCast<wasm::LocalSet>()) {
            ls->value = walkExpr(ls->value, frameSizes, builder, bounds);
            bounds.erase(ls->index);
            return ls;
        }

        if (auto* dr = expr->dynCast<wasm::Drop>()) {
            if (auto* call = dr->value->dynCast<wasm::Call>()) {
                AccessDesc ad = describePtrAccess(call->target);
                uint32_t off = 0;
                if (ad.isRead && call->operands.size() == 2 && getI32Const(call->operands[1], off)) {
                    if (auto* lg = call->operands[0]->dynCast<wasm::LocalGet>()) {
                        uint64_t end = static_cast<uint64_t>(off) + ad.width;
                        bool inBounds = false;
                        if (auto fit = frameSizes.find(lg->index); fit != frameSizes.end() && end <= fit->second) {
                            inBounds = true;
                        } else if (auto bit = bounds.find(lg->index); bit != bounds.end() && end <= bit->second) {
                            inBounds = true;
                        }
                        if (inBounds) {
                            return builder.makeNop();
                        }
                    }
                }
            }
            dr->value = walkExpr(dr->value, frameSizes, builder, bounds);
            return dr;
        }

        if (auto* call = expr->dynCast<wasm::Call>()) {
            for (auto& op : call->operands) {
                op = walkExpr(op, frameSizes, builder, bounds);
            }
            AccessDesc ad = describePtrAccess(call->target);
            uint32_t off = 0;
            if (ad.kind != AccessKind::None && call->operands.size() >= 2 &&
                getI32Const(call->operands[1], off)) {
                wasm::Index idx = 0;
                bool hasLocal = false;
                if (auto* lg = call->operands[0]->dynCast<wasm::LocalGet>()) {
                    idx = lg->index; hasLocal = true;
                } else if (auto* tee = call->operands[0]->dynCast<wasm::LocalSet>()) {
                    if (tee->isTee()) { idx = tee->index; hasLocal = true; }
                }
                if (hasLocal) {
                    uint64_t end = static_cast<uint64_t>(off) + ad.width;
                    auto& cur = bounds[idx];
                    if (end > cur) cur = end;
                }
            } else if (!isMemorySafeShim(call->target)) {
                bounds.clear();
            }
            return call;
        }

        for (wasm::Expression*& child : wasm::ChildIterator(expr)) {
            child = walkExpr(child, frameSizes, builder, bounds);
        }
        return expr;
    }

    void run(wasm::Module* module) override {
        wasm::Builder builder(*module);
        for (auto& fn : module->functions) {
            if (fn->imported() || !fn->body) continue;
            // Collect single-def frame_alloc sizes for this function.
            struct FrameScan : public wasm::PostWalker<FrameScan> {
                std::unordered_map<wasm::Index, uint32_t> defs;
                std::unordered_map<wasm::Index, uint32_t> sizes;
                void visitLocalSet(wasm::LocalSet* curr) {
                    defs[curr->index]++;
                    if (auto* call = curr->value->dynCast<wasm::Call>()) {
                        uint32_t sz = 0;
                        if (call->target == "__op_ptr_frame_alloc" && call->operands.size() == 1 &&
                            getI32Const(call->operands[0], sz) && sz > 0) {
                            sizes[curr->index] = sz;
                        }
                    }
                }
            };
            FrameScan fs;
            fs.walk(fn->body);
            std::unordered_map<wasm::Index, uint32_t> frameSizes;
            for (const auto& [idx, sz] : fs.sizes) {
                if (fs.defs[idx] == 1) frameSizes[idx] = sz;
            }
            BoundMap bounds;
            fn->body = walkExpr(fn->body, frameSizes, builder, bounds);
        }
    }
};

// ---- Pass 6: SegMemTrampolineAndAliasPass ----
// Redirects trivial forwarding functions `(func $f (param ...) (call $g (local.get 0) ...))`
// (both unexported vtable trampolines and exported forwarding wrappers) directly to $g.

struct SegMemTrampolineAndAliasPass : public wasm::Pass {
    void run(wasm::Module* module) override {
        std::unordered_map<wasm::Name, wasm::Name> forwardTo;
        for (auto& fn : module->functions) {
            if (fn->imported() || !fn->body || fn->name == module->start) continue;
            auto* call = fn->body->dynCast<wasm::Call>();
            if (!call || call->target == fn->name) continue;
            // Never forward to synthetic SegMem opcode shims (__op_*): they are
            // lifted back to opcodes and cannot be exported or referenced by ref.func.
            if (call->target.str.starts_with("__op_")) continue;
            auto* targetFn = module->getFunctionOrNull(call->target);
            if (!targetFn || targetFn->type != fn->type) continue;
            if (call->operands.size() != fn->getNumParams()) continue;
            bool exact = true;
            for (wasm::Index i = 0; i < fn->getNumParams(); ++i) {
                auto* lg = call->operands[i]->dynCast<wasm::LocalGet>();
                if (!lg || lg->index != i) {
                    exact = false;
                    break;
                }
            }
            if (exact) {
                forwardTo[fn->name] = targetFn->name;
            }
        }
        if (forwardTo.empty()) return;

        // Resolve transitive forwarding chains safely (avoid cycles).
        std::unordered_map<wasm::Name, wasm::Name> resolved;
        for (const auto& [src, _] : forwardTo) {
            wasm::Name cur = src;
            std::unordered_set<wasm::Name> seen;
            while (forwardTo.count(cur) && !seen.count(cur)) {
                seen.insert(cur);
                cur = forwardTo[cur];
            }
            if (cur != src) resolved[src] = cur;
        }
        if (resolved.empty()) return;

        // Redirect exports.
        for (auto& exp : module->exports) {
            if (exp->kind == wasm::ExternalKind::Function) {
                if (auto it = resolved.find(exp->value); it != resolved.end()) {
                    exp->value = it->second;
                }
            }
        }

        // Redirect all Call and RefFunc references across the module.
        struct Redirector : public wasm::PostWalker<Redirector> {
            const std::unordered_map<wasm::Name, wasm::Name>& map;
            explicit Redirector(const std::unordered_map<wasm::Name, wasm::Name>& m) : map(m) {}
            void visitCall(wasm::Call* curr) {
                if (auto it = map.find(curr->target); it != map.end()) {
                    curr->target = it->second;
                }
            }
            void visitRefFunc(wasm::RefFunc* curr) {
                if (auto it = map.find(curr->func); it != map.end()) {
                    curr->func = it->second;
                }
            }
        };
        Redirector redir(resolved);
        redir.walkModule(module);
    }
};

// ---- Pass 7: SegMemPruneUnusedTupleReturnPass ----
// Prunes unused elements from internal multivalue-returning functions when all
// callers only extract a strict subset of the returned tuple.

struct SegMemPruneUnusedTupleReturnPass : public wasm::Pass {
    static bool isPureScalar(wasm::Expression* e) {
        return e && (e->is<wasm::LocalGet>() || e->is<wasm::Const>() || e->is<wasm::GlobalGet>());
    }

    void run(wasm::Module* module) override {
        std::unordered_set<wasm::Name> exportedOrTaken;
        for (const auto& exp : module->exports) {
            if (exp->kind == wasm::ExternalKind::Function) exportedOrTaken.insert(exp->value);
        }
        if (module->start.is()) exportedOrTaken.insert(module->start);

        struct RefScan : public wasm::PostWalker<RefScan> {
            std::unordered_set<wasm::Name>& taken;
            explicit RefScan(std::unordered_set<wasm::Name>& t) : taken(t) {}
            void visitRefFunc(wasm::RefFunc* curr) { taken.insert(curr->func); }
        };
        RefScan rs(exportedOrTaken);
        rs.walkModule(module);

        struct Cand {
            wasm::Function* fn = nullptr;
            std::vector<bool> used;
            uint32_t callCount = 0;
            bool ok = true;
        };
        std::unordered_map<wasm::Name, Cand> cands;
        for (auto& fn : module->functions) {
            if (fn->imported() || !fn->body || exportedOrTaken.count(fn->name)) continue;
            wasm::Type res = fn->getResults();
            if (!res.isTuple() || res.size() < 2) continue;
            Cand c;
            c.fn = fn.get();
            c.used.assign(res.size(), false);
            cands[fn->name] = std::move(c);
        }
        if (cands.empty()) return;

        // Scan all call sites across the module to check how each candidate's result is used.
        struct CallSiteScan {
            std::unordered_map<wasm::Name, Cand>& cands;
            void walk(wasm::Expression* e) {
                if (!e) return;
                if (auto* te = e->dynCast<wasm::TupleExtract>()) {
                    if (auto* call = te->tuple->dynCast<wasm::Call>()) {
                        if (auto it = cands.find(call->target); it != cands.end()) {
                            it->second.callCount++;
                            if (te->index < it->second.used.size()) {
                                it->second.used[te->index] = true;
                            } else {
                                it->second.ok = false;
                            }
                            for (auto* op : call->operands) walk(op);
                            return;
                        }
                    }
                }
                if (auto* dr = e->dynCast<wasm::Drop>()) {
                    if (auto* call = dr->value->dynCast<wasm::Call>()) {
                        if (auto it = cands.find(call->target); it != cands.end()) {
                            it->second.callCount++;
                            for (auto* op : call->operands) walk(op);
                            return;
                        }
                    }
                }
                if (auto* call = e->dynCast<wasm::Call>()) {
                    if (auto it = cands.find(call->target); it != cands.end()) {
                        // Used directly without tuple.extract or drop -> bail.
                        it->second.ok = false;
                    }
                }
                for (wasm::Expression* child : wasm::ChildIterator(e)) {
                    walk(child);
                }
            }
        };
        CallSiteScan css{cands};
        for (auto& fn : module->functions) {
            if (!fn->imported() && fn->body) css.walk(fn->body);
        }

        // Verify each candidate's body exits via TupleMake (no unexpected early returns)
        // and all unused tuple operands are pure so dropping them preserves exact effects.
        wasm::Builder builder(*module);
        std::unordered_map<wasm::Name, std::vector<int>> prunedRemap; // oldIdx -> newIdx (-1 if dropped)
        std::unordered_map<wasm::Name, wasm::Type> prunedNewType;

        for (auto& [name, c] : cands) {
            if (!c.ok || c.callCount == 0) continue;
            size_t keptCount = 0;
            std::vector<wasm::Type> keptTypes;
            std::vector<int> remap(c.used.size(), -1);
            for (size_t i = 0; i < c.used.size(); ++i) {
                if (c.used[i]) {
                    remap[i] = static_cast<int>(keptCount++);
                    keptTypes.push_back(c.fn->getResults()[i]);
                }
            }
            if (keptCount == 0 || keptCount == c.used.size()) continue;

            // Check for any Return inside body (bail if any Return is not a TupleMake).
            bool bodyOk = true;
            std::vector<wasm::Expression**> exitSlots;
            struct RetCheck : public wasm::PostWalker<RetCheck> {
                bool& ok;
                std::vector<wasm::Expression**>& slots;
                RetCheck(bool& o, std::vector<wasm::Expression**>& s) : ok(o), slots(s) {}
                void visitReturn(wasm::Return* curr) {
                    if (!curr->value || !curr->value->is<wasm::TupleMake>()) {
                        ok = false;
                    } else {
                        slots.push_back(&curr->value);
                    }
                }
            };
            RetCheck rc(bodyOk, exitSlots);
            rc.walk(c.fn->body);
            if (!bodyOk) continue;

            // Locate tail expression of fn->body.
            wasm::Expression** tailSlot = &c.fn->body;
            wasm::Block* tailBlk = nullptr;
            if (auto* blk = c.fn->body->dynCast<wasm::Block>()) {
                if (blockHasBranchTo(blk, blk->name) || blk->list.empty()) continue;
                tailBlk = blk;
                tailSlot = &blk->list.back();
            }
            if (!(*tailSlot)->is<wasm::TupleMake>()) continue;
            exitSlots.push_back(tailSlot);

            // Ensure all unused operands of every exit TupleMake are pure.
            for (wasm::Expression** slot : exitSlots) {
                auto* tm = (*slot)->cast<wasm::TupleMake>();
                if (tm->operands.size() != c.used.size()) { bodyOk = false; break; }
                for (size_t i = 0; i < c.used.size(); ++i) {
                    if (!c.used[i] && !isPureScalar(tm->operands[i])) {
                        bodyOk = false;
                        break;
                    }
                }
                if (!bodyOk) break;
            }
            if (!bodyOk) continue;

            wasm::Type newResType = (keptTypes.size() == 1) ? keptTypes[0] : wasm::Type(keptTypes);
            c.fn->type = wasm::HeapType(wasm::Signature(c.fn->getParams(), newResType));
            for (wasm::Expression** slot : exitSlots) {
                auto* tm = (*slot)->cast<wasm::TupleMake>();
                std::vector<wasm::Expression*> keptOps;
                for (size_t i = 0; i < c.used.size(); ++i) {
                    if (c.used[i]) keptOps.push_back(tm->operands[i]);
                }
                if (keptOps.size() == 1) {
                    *slot = keptOps[0];
                } else {
                    *slot = builder.makeTupleMake(keptOps);
                }
            }
            if (tailBlk) tailBlk->finalize();

            prunedRemap[name] = std::move(remap);
            prunedNewType[name] = newResType;
        }

        if (prunedRemap.empty()) return;

        // Update all call sites across the module.
        struct CallSiteRewrite : public wasm::PostWalker<CallSiteRewrite> {
            const std::unordered_map<wasm::Name, std::vector<int>>& remap;
            const std::unordered_map<wasm::Name, wasm::Type>& newType;
            CallSiteRewrite(const std::unordered_map<wasm::Name, std::vector<int>>& r,
                            const std::unordered_map<wasm::Name, wasm::Type>& nt)
                : remap(r), newType(nt) {}

            void visitTupleExtract(wasm::TupleExtract* curr) {
                if (auto* call = curr->tuple->dynCast<wasm::Call>()) {
                    auto it = remap.find(call->target);
                    if (it != remap.end()) {
                        wasm::Type nt = newType.at(call->target);
                        call->type = nt;
                        if (!nt.isTuple()) {
                            replaceCurrent(call);
                        } else {
                            curr->index = static_cast<wasm::Index>(it->second[curr->index]);
                            curr->finalize();
                        }
                    }
                }
            }
            void visitDrop(wasm::Drop* curr) {
                if (auto* call = curr->value->dynCast<wasm::Call>()) {
                    if (auto it = newType.find(call->target); it != newType.end()) {
                        call->type = it->second;
                        curr->finalize();
                    }
                }
            }
        };
        CallSiteRewrite csr(prunedRemap, prunedNewType);
        csr.walkModule(module);
    }
};

#endif // SEGMEM_USE_LIBBINARYEN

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
        std::unordered_map<std::string, std::string> dataBytesByGlobal;
        for (const auto& [dname, bytes] : ctx.dataBytes) {
            dataBytesByGlobal["__pdata_" + stripDollar(dname)] = bytes;
        }

        wasm::PassRunner runner(&wasmMod, passOptions);
        if (passOptions.optimizeLevel >= 2) {
            runner.add(std::make_unique<SegMemOffsetFoldPass>());
            runner.add(std::make_unique<SegMemPeepholePass>(dataBytesByGlobal, passOptions));
            runner.add(std::make_unique<SegMemNonNullFlowPass>());
        }
        runner.addDefaultOptimizationPasses();
        if (passOptions.optimizeLevel >= 2) {
            runner.add(std::make_unique<SegMemNonNullFlowPass>());
            runner.add(std::make_unique<SegMemPeepholePass>(dataBytesByGlobal, passOptions));
            runner.add(std::make_unique<SegMemOffsetFoldPass>());
            runner.add("simplify-locals");
            runner.add("vacuum");
            runner.add(std::make_unique<SegMemPruneUnusedTupleReturnPass>());
            runner.add(std::make_unique<SegMemFrameSROAPass>(passOptions));
            runner.add(std::make_unique<SegMemDeadReadPass>());
            runner.add(std::make_unique<SegMemTrampolineAndAliasPass>());
            runner.add(std::make_unique<SegMemPeepholePass>(dataBytesByGlobal, passOptions));
            runner.add("licm");
            runner.add("inlining-optimizing");
            runner.add("optimize-instructions");
            runner.add("simplify-locals");
            runner.add("coalesce-locals");
            runner.add("dce");
            runner.add("vacuum");
            runner.add("remove-unused-brs");
            runner.add("optimize-instructions");
            runner.add("remove-unused-module-elements");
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
