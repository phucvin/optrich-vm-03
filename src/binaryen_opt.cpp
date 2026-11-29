#include "optrich/binaryen_opt.hpp"
#include "optrich/sexpr.hpp"
#include "optrich/types.hpp"

#include <algorithm>
#include <cstdlib>
#include <fstream>
#include <set>
#include <sstream>
#include <string>
#include <sys/wait.h>
#include <unistd.h>
#include <unordered_map>
#include <unordered_set>
#include <utility>
#include <vector>

namespace optrich {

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

// ---- Optrich Shim Table ----

struct OpSig {
    std::vector<std::string> params;
    std::vector<std::string> results;
};

const std::unordered_map<std::string, OpSig>& optrichOpSigs() {
    static const std::unordered_map<std::string, OpSig> kSigs = {
        {"mem.alloc",        {{"i32"}, {"eqref"}}},
        {"mem.free",         {{"eqref"}, {}}},
        {"mem.frame_alloc",  {{"i32"}, {"eqref"}}},
        {"mem.frame_free",   {{"eqref"}, {}}},
        {"mem.realloc",      {{"eqref", "i32"}, {"eqref"}}},
        {"mem.len",          {{"eqref"}, {"i32"}}},
        {"mem.copy",         {{"eqref", "i32", "eqref", "i32", "i32"}, {}}},
        {"mem.fill",         {{"eqref", "i32", "i32", "i32"}, {}}},
        {"mem.cmp",          {{"eqref", "i32", "eqref", "i32", "i32"}, {"i32"}}},
        {"mem.read_u8",      {{"eqref", "i32"}, {"i32"}}},
        {"mem.read_i8",      {{"eqref", "i32"}, {"i32"}}},
        {"mem.read_u16",     {{"eqref", "i32"}, {"i32"}}},
        {"mem.read_i16",     {{"eqref", "i32"}, {"i32"}}},
        {"mem.read_i32",     {{"eqref", "i32"}, {"i32"}}},
        {"mem.read_i64",     {{"eqref", "i32"}, {"i64"}}},
        {"mem.read_f32",     {{"eqref", "i32"}, {"f32"}}},
        {"mem.read_f64",     {{"eqref", "i32"}, {"f64"}}},
        {"mem.read_handle",  {{"eqref", "i32"}, {"eqref"}}},
        {"mem.read_func",    {{"eqref", "i32"}, {"funcref"}}},
        {"mem.read_ptr",     {{"eqref", "i32"}, {"eqref", "i32"}}},
        {"mem.write_u8",     {{"eqref", "i32", "i32"}, {}}},
        {"mem.write_u16",    {{"eqref", "i32", "i32"}, {}}},
        {"mem.write_i32",    {{"eqref", "i32", "i32"}, {}}},
        {"mem.write_i64",    {{"eqref", "i32", "i64"}, {}}},
        {"mem.write_f32",    {{"eqref", "i32", "f32"}, {}}},
        {"mem.write_f64",    {{"eqref", "i32", "f64"}, {}}},
        {"mem.write_handle", {{"eqref", "i32", "eqref"}, {}}},
        {"mem.write_func",   {{"eqref", "i32", "funcref"}, {}}},
        {"mem.write_ptr",    {{"eqref", "i32", "eqref", "i32"}, {}}},
        {"handle.to_i32",    {{"eqref"}, {"i32"}}},
        {"handle.from_i32",  {{"i32"}, {"eqref"}}},
        {"funcref.to_i32",   {{"funcref"}, {"i32"}}},
        {"funcref.from_i32", {{"i32"}, {"funcref"}}},
        {"ptr.add",          {{"i64", "i32"}, {"i64"}}},
        {"ptr.alloc",        {{"i32"}, {"i64"}}},
        {"ptr.free",         {{"i64"}, {}}},
        {"ptr.frame_alloc",  {{"i32"}, {"i64"}}},
        {"ptr.frame_free",   {{"i64"}, {}}},
        {"ptr.realloc",      {{"i64", "i32"}, {"i64"}}},
        {"ptr.len",          {{"i64"}, {"i32"}}},
        {"ptr.copy",         {{"i64", "i64", "i32"}, {}}},
        {"ptr.fill",         {{"i64", "i32", "i32"}, {}}},
        {"ptr.cmp",          {{"i64", "i64", "i32"}, {"i32"}}},
        {"ptr.read_u8",      {{"i64", "i32"}, {"i32"}}},
        {"ptr.read_i8",      {{"i64", "i32"}, {"i32"}}},
        {"ptr.read_u16",     {{"i64", "i32"}, {"i32"}}},
        {"ptr.read_i16",     {{"i64", "i32"}, {"i32"}}},
        {"ptr.read_i32",     {{"i64", "i32"}, {"i32"}}},
        {"ptr.read_i64",     {{"i64", "i32"}, {"i64"}}},
        {"ptr.read_f32",     {{"i64", "i32"}, {"f32"}}},
        {"ptr.read_f64",     {{"i64", "i32"}, {"f64"}}},
        {"ptr.write_u8",     {{"i64", "i32", "i32"}, {}}},
        {"ptr.write_u16",    {{"i64", "i32", "i32"}, {}}},
        {"ptr.write_i32",    {{"i64", "i32", "i32"}, {}}},
        {"ptr.write_i64",    {{"i64", "i32", "i64"}, {}}},
        {"ptr.write_f32",    {{"i64", "i32", "f32"}, {}}},
        {"ptr.write_f64",    {{"i64", "i32", "f64"}, {}}},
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
    return (t == "handle") ? "eqref" : t;
}

std::string liftType(const std::string& t) {
    return (t == "eqref") ? "handle" : t;
}

// ---- Lowering: Optrich WAT -> Standard Wasm (+GC/multivalue) WAT ----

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
    if (op == "handle.null" || op == "mem.data" || op == "mem.alloc" ||
        op == "mem.frame_alloc" || op == "mem.realloc" || op == "mem.read_handle" ||
        op == "handle.from_i32") {
        return "eqref";
    }
    if (op == "ref.func" || op == "mem.read_func" || op == "funcref.from_i32") {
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
    if (op.starts_with("i32.") || op == "mem.is_null" || op == "mem.eq" ||
        op == "mem.len" || op == "mem.cmp" || op == "mem.read_u8" || op == "mem.read_i8" ||
        op == "mem.read_u16" || op == "mem.read_i16" || op == "mem.read_i32" ||
        op == "ptr.len" || op == "ptr.cmp" || op == "ptr.read_u8" || op == "ptr.read_i8" ||
        op == "ptr.read_u16" || op == "ptr.read_i16" || op == "ptr.read_i32" ||
        op == "handle.to_i32" || op == "funcref.to_i32") {
        return "i32";
    }
    if (op.starts_with("i64.") || op == "mem.read_i64" || op == "ptr.read_i64" ||
        op == "ptr.add" || op == "ptr.alloc" || op == "ptr.frame_alloc" ||
        op == "ptr.realloc" || op == "ptr.data") return "i64";
    if (op.starts_with("f32.") || op == "mem.read_f32" || op == "ptr.read_f32") return "f32";
    if (op.starts_with("f64.") || op == "mem.read_f64" || op == "ptr.read_f64") return "f64";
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
    if (op == "handle.null") {
        return mkList({mkAtom("ref.null"), mkAtom("eq")});
    }
    if (op == "mem.is_null" && node.list.size() >= 2) {
        return mkList({mkAtom("ref.is_null"), lowerExpr(node.list[1], localTypes, ctx)});
    }
    if (op == "mem.eq" && node.list.size() >= 3) {
        return mkList({mkAtom("ref.eq"),
                       lowerExpr(node.list[1], localTypes, ctx),
                       lowerExpr(node.list[2], localTypes, ctx)});
    }
    if (op == "mem.data" && node.list.size() >= 2) {
        return mkList({mkAtom("global.get"), mkAtom("$__data_" + stripDollar(node.list[1].text))});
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
    if (optrichOpSigs().count(op)) {
        ctx.usedShims.insert(op);
        std::vector<SExpr> out;
        out.reserve(node.list.size() + 1);
        out.push_back(mkAtom("call"));
        out.push_back(mkAtom(shimFuncName(op)));
        for (size_t i = 1; i < node.list.size(); ++i) {
            out.push_back(lowerExpr(node.list[i], localTypes, ctx));
        }
        return mkList(std::move(out));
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
    for (const auto& dname : ctx.dataNames) {
        std::string gname = "$__data_" + stripDollar(dname);
        shimImports.push_back(mkList({
            mkAtom("import"), mkStr("__optrich_data"), mkStr(dname),
            mkList({mkAtom("global"), mkAtom(gname), mkAtom("eqref")})
        }));
    }
    for (const auto& dname : ctx.usedPtrData) {
        std::string gname = "$__pdata_" + stripDollar(dname);
        shimImports.push_back(mkList({
            mkAtom("import"), mkStr("__optrich_pdata"), mkStr(dname),
            mkList({mkAtom("global"), mkAtom(gname), mkAtom("i64")})
        }));
    }
    const auto& sigs = optrichOpSigs();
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
            mkAtom("import"), mkStr("__optrich"), mkStr(op), mkList(std::move(fdesc))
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
            mkAtom("import"), mkStr("__optrich_call_ref"), mkStr(sigName), mkList(std::move(fdesc))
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

// ---- Lifting: Standard Wasm WAT (from wasm-opt) -> Optrich WAT ----

struct LiftMaps {
    std::unordered_map<std::string, std::string> dataGlobals;
    std::unordered_map<std::string, std::string> ptrDataGlobals;
    std::unordered_map<std::string, std::string> shims;
    std::unordered_map<std::string, std::string> callRefs;
    std::unordered_map<std::string, std::vector<std::string>> funcResults;
};

struct LiftFuncCtx {
    std::unordered_map<std::string, std::vector<std::string>> tupleLocals;
    uint32_t tmpCounter = 0;
    std::vector<std::pair<std::string, std::string>> extraLocals;

    std::vector<std::string> allocTupleTmp(const std::vector<std::string>& types) {
        std::vector<std::string> names;
        uint32_t idx = tmpCounter++;
        names.reserve(types.size());
        for (size_t k = 0; k < types.size(); ++k) {
            std::string n = "$__ltmp_" + std::to_string(idx) + "_" + std::to_string(k);
            extraLocals.emplace_back(n, types[k]);
            names.push_back(std::move(n));
        }
        return names;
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
        return mkList({mkAtom("handle.null")});
    }
    if (op == "ref.is_null" && node.list.size() >= 2) {
        return mkList({mkAtom("mem.is_null"), liftExpr(node.list[1], maps, fctx)});
    }
    if (op == "ref.eq" && node.list.size() >= 3) {
        return mkList({mkAtom("mem.eq"),
                       liftExpr(node.list[1], maps, fctx),
                       liftExpr(node.list[2], maps, fctx)});
    }
    if (op == "global.get" && node.list.size() >= 2) {
        auto it = maps.dataGlobals.find(node.list[1].text);
        if (it != maps.dataGlobals.end()) {
            return mkList({mkAtom("mem.data"), mkAtom(it->second)});
        }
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
                    body.push_back(mkList({mkAtom("local.set"), mkAtom(slots[s])}));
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
                            types.push_back(liftType(val.list[j].list[r].text));
                        }
                        break;
                    }
                }
            }
        }
        auto slots = fctx.allocTupleTmp(types);
        std::vector<SExpr> body = {
            mkAtom("block"),
            mkList({mkAtom("result"), mkAtom(types[k])})
        };
        appendMaybeSpliced(body, std::move(val));
        for (size_t s = slots.size(); s-- > 0;) {
            body.push_back(mkList({mkAtom("local.set"), mkAtom(slots[s])}));
        }
        body.push_back(mkList({mkAtom("local.get"), mkAtom(slots[k])}));
        return mkList(std::move(body));
    }
    if (op == "local.set" && node.list.size() >= 2 && fctx.tupleLocals.count(node.list[1].text)) {
        auto slots = fctx.slotNames(node.list[1].text);
        std::vector<SExpr> body = {mkAtom("__SPLICE__")};
        if (node.list.size() == 3) {
            appendMaybeSpliced(body, liftExpr(node.list[2], maps, fctx));
        }
        for (size_t s = slots.size(); s-- > 0;) {
            body.push_back(mkList({mkAtom("local.set"), mkAtom(slots[s])}));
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
            if (node.list[i].isAtom()) {
                out.push_back(mkAtom(liftType(node.list[i].text)));
            } else {
                out.push_back(node.list[i]);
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
            if (modName == "__optrich_data") {
                maps.dataGlobals[desc.list[1].text] = fieldName;
                continue;
            }
            if (modName == "__optrich_pdata") {
                maps.ptrDataGlobals[desc.list[1].text] = fieldName;
                continue;
            }
            if (modName == "__optrich") {
                maps.shims[desc.list[1].text] = fieldName;
                continue;
            }
            if (modName == "__optrich_call_ref") {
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
                            types.push_back(liftType(c.list[2].list[t].text));
                        }
                        for (size_t k = 0; k < types.size(); ++k) {
                            localDecls.push_back(mkList({
                                mkAtom("local"),
                                mkAtom(tname + "__t" + std::to_string(k)),
                                mkAtom(types[k])
                            }));
                        }
                        fctx.tupleLocals[tname] = std::move(types);
                    } else {
                        localDecls.push_back(liftExpr(c, maps, fctx));
                    }
                    ++idx;
                } else {
                    break;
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
                    out.push_back(mkList({mkAtom("mut"), mkAtom(liftType(ty.list[1].text))}));
                } else {
                    out.push_back(mkAtom(liftType(ty.text)));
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

    std::vector<SExpr> outMod;
    outMod.push_back(mkAtom("module"));
    for (const auto& t : ctx.typeNodes) outMod.push_back(t);
    for (const auto& d : ctx.dataNodes) outMod.push_back(d);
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

    std::string inTmpl  = "/tmp/optrich_wopt_in_XXXXXX";
    std::string outTmpl = "/tmp/optrich_wopt_out_XXXXXX";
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
    std::string optSrc = ss.str();

    auto optSExprs = parseSExprs(optSrc);
    if (optSExprs.size() != 1 || !optSExprs[0].isListWithHead("module")) {
        throw CompileError("wasm-opt did not produce a single (module ...)");
    }
    SExpr liftedMod = liftModule(optSExprs[0], ctx);
    return formatSExpr(liftedMod);
}

} // namespace optrich
