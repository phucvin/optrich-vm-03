#include "optrich/wat_parser.hpp"

#include <charconv>
#include <string>

namespace optrich {

ValType parseValType(std::string_view s, uint32_t line) {
    if (s == "i32")     return ValType::I32;
    if (s == "i64")     return ValType::I64;
    if (s == "f32")     return ValType::F32;
    if (s == "f64")     return ValType::F64;
    if (s == "handle")  return ValType::Handle;
    if (s == "funcref") return ValType::FuncRef;
    throw CompileError("unknown value type '" + std::string(s) + "'" +
                       (line ? " at line " + std::to_string(line) : ""));
}

namespace {

bool isIdent(const SExpr& e) {
    return e.isAtom() && !e.text.empty() && e.text[0] == '$';
}

uint32_t internType(WatModule& mod, const FuncType& sig) {
    for (uint32_t i = 0; i < mod.types.size(); ++i) {
        if (mod.types[i].sig == sig) {
            return i;
        }
    }
    uint32_t idx = static_cast<uint32_t>(mod.types.size());
    mod.types.push_back(WatTypeDef{"", sig});
    return idx;
}

uint32_t resolveTypeRef(const WatModule& mod, const SExpr& ref) {
    if (!ref.isAtom()) {
        throw CompileError("expected type index or name at line " + std::to_string(ref.line));
    }
    if (isIdent(ref)) {
        auto it = mod.typeNames.find(ref.text);
        if (it == mod.typeNames.end()) {
            throw CompileError("unknown type '" + ref.text + "' at line " + std::to_string(ref.line));
        }
        return it->second;
    }
    uint32_t idx = 0;
    auto [ptr, ec] = std::from_chars(ref.text.data(), ref.text.data() + ref.text.size(), idx);
    if (ec != std::errc() || ptr != ref.text.data() + ref.text.size() || idx >= mod.types.size()) {
        throw CompileError("invalid type index '" + ref.text + "' at line " + std::to_string(ref.line));
    }
    return idx;
}

void parseFuncSigFields(const WatModule& mod,
                        const std::vector<SExpr>& list,
                        size_t& idx,
                        FuncType& outSig,
                        std::vector<std::string>* outParamNames,
                        std::optional<uint32_t>& outTypeIdx) {
    bool hasExplicitType = false;
    bool hasInlineParamsOrResults = false;
    FuncType inlineSig;

    while (idx < list.size()) {
        const SExpr& item = list[idx];
        if (item.isListWithHead("type")) {
            if (item.list.size() != 2) {
                throw CompileError("malformed (type ...) reference at line " + std::to_string(item.line));
            }
            outTypeIdx = resolveTypeRef(mod, item.list[1]);
            hasExplicitType = true;
            ++idx;
        } else if (item.isListWithHead("param")) {
            hasInlineParamsOrResults = true;
            if (item.list.size() >= 3 && isIdent(item.list[1])) {
                if (item.list.size() != 3 || !item.list[2].isAtom()) {
                    throw CompileError("malformed named (param ...) at line " + std::to_string(item.line));
                }
                inlineSig.params.push_back(parseValType(item.list[2].text, item.list[2].line));
                if (outParamNames) outParamNames->push_back(item.list[1].text);
            } else {
                for (size_t j = 1; j < item.list.size(); ++j) {
                    if (!item.list[j].isAtom()) {
                        throw CompileError("expected value type in (param ...) at line " + std::to_string(item.list[j].line));
                    }
                    inlineSig.params.push_back(parseValType(item.list[j].text, item.list[j].line));
                    if (outParamNames) outParamNames->push_back("");
                }
            }
            ++idx;
        } else if (item.isListWithHead("result")) {
            hasInlineParamsOrResults = true;
            for (size_t j = 1; j < item.list.size(); ++j) {
                if (!item.list[j].isAtom()) {
                    throw CompileError("expected value type in (result ...) at line " + std::to_string(item.list[j].line));
                }
                inlineSig.results.push_back(parseValType(item.list[j].text, item.list[j].line));
            }
            ++idx;
        } else {
            break;
        }
    }

    if (hasExplicitType) {
        const FuncType& referenced = mod.types[*outTypeIdx].sig;
        if (hasInlineParamsOrResults && inlineSig != referenced) {
            throw CompileError("inline signature does not match referenced (type ...)");
        }
        outSig = referenced;
        if (outParamNames && outParamNames->empty() && !outSig.params.empty()) {
            outParamNames->resize(outSig.params.size());
        }
    } else {
        outSig = std::move(inlineSig);
    }
}

void parseTypeDecl(WatModule& mod, const SExpr& expr) {
    // (type $name? (func (param ...) (result ...)))
    size_t idx = 1;
    std::string name;
    if (idx < expr.list.size() && isIdent(expr.list[idx])) {
        name = expr.list[idx++].text;
    }
    if (idx >= expr.list.size() || !expr.list[idx].isListWithHead("func")) {
        throw CompileError("expected (func ...) inside (type ...) at line " + std::to_string(expr.line));
    }
    const auto& fnList = expr.list[idx].list;
    size_t fidx = 1;
    FuncType sig;
    std::optional<uint32_t> unusedTypeIdx;
    parseFuncSigFields(mod, fnList, fidx, sig, nullptr, unusedTypeIdx);
    if (fidx != fnList.size()) {
        throw CompileError("unexpected trailing token in (type ...) at line " + std::to_string(expr.line));
    }

    uint32_t typeIdx = static_cast<uint32_t>(mod.types.size());
    if (!name.empty()) {
        if (!mod.typeNames.emplace(name, typeIdx).second) {
            throw CompileError("duplicate type name '" + name + "' at line " + std::to_string(expr.line));
        }
    }
    mod.types.push_back(WatTypeDef{std::move(name), std::move(sig)});
}

void parseImportDecl(WatModule& mod, const SExpr& expr) {
    // (import "mod" "field" (func $name? ...)) or (import "mod" "field" (global $name? (mut T | T)))
    if (expr.list.size() != 4 || !expr.list[1].isString() || !expr.list[2].isString()) {
        throw CompileError("malformed (import ...) at line " + std::to_string(expr.line));
    }
    const SExpr& desc = expr.list[3];
    if (desc.isListWithHead("global")) {
        WatGlobalImport gimp;
        gimp.module = expr.list[1].text;
        gimp.field  = expr.list[2].text;
        size_t idx = 1;
        if (idx < desc.list.size() && isIdent(desc.list[idx])) {
            gimp.name = desc.list[idx++].text;
        }
        if (idx >= desc.list.size()) {
            throw CompileError("missing type in global import at line " + std::to_string(desc.line));
        }
        const SExpr& typeExpr = desc.list[idx++];
        if (typeExpr.isListWithHead("mut")) {
            if (typeExpr.list.size() != 2 || !typeExpr.list[1].isAtom()) {
                throw CompileError("malformed (mut ...) in global import at line " + std::to_string(typeExpr.line));
            }
            gimp.isMutable = true;
            gimp.type = parseValType(typeExpr.list[1].text, typeExpr.list[1].line);
        } else if (typeExpr.isAtom()) {
            gimp.isMutable = false;
            gimp.type = parseValType(typeExpr.text, typeExpr.line);
        } else {
            throw CompileError("invalid global import type at line " + std::to_string(typeExpr.line));
        }
        if (idx != desc.list.size()) {
            throw CompileError("unexpected token in global import descriptor at line " + std::to_string(desc.line));
        }
        mod.globalImports.push_back(std::move(gimp));
        return;
    }
    if (!desc.isListWithHead("func")) {
        throw CompileError("only function and global imports are supported at line " + std::to_string(desc.line));
    }

    WatImport imp;
    imp.module = expr.list[1].text;
    imp.field  = expr.list[2].text;

    size_t idx = 1;
    if (idx < desc.list.size() && isIdent(desc.list[idx])) {
        imp.name = desc.list[idx++].text;
    }
    std::optional<uint32_t> typeIdx;
    parseFuncSigFields(mod, desc.list, idx, imp.sig, nullptr, typeIdx);
    if (idx != desc.list.size()) {
        throw CompileError("unexpected token in import descriptor at line " + std::to_string(desc.line));
    }
    imp.typeIdx = typeIdx.has_value() ? *typeIdx : internType(mod, imp.sig);
    mod.imports.push_back(std::move(imp));
}

void parseFuncDecl(WatModule& mod, const SExpr& expr, std::vector<WatExport>& inlineExports) {
    size_t idx = 1;
    std::string name;
    if (idx < expr.list.size() && isIdent(expr.list[idx])) {
        name = expr.list[idx++].text;
    }

    // Inline exports: (export "foo")*
    std::vector<std::string> exportNames;
    while (idx < expr.list.size() && expr.list[idx].isListWithHead("export")) {
        const auto& ex = expr.list[idx].list;
        if (ex.size() != 2 || !ex[1].isString()) {
            throw CompileError("malformed inline (export ...) at line " + std::to_string(expr.list[idx].line));
        }
        exportNames.push_back(ex[1].text);
        ++idx;
    }

    // Inline import sugar: (func $f (import "mod" "field") (param ...) (result ...))
    if (idx < expr.list.size() && expr.list[idx].isListWithHead("import")) {
        const auto& im = expr.list[idx].list;
        if (im.size() != 3 || !im[1].isString() || !im[2].isString()) {
            throw CompileError("malformed inline (import ...) at line " + std::to_string(expr.list[idx].line));
        }
        ++idx;
        WatImport imp;
        imp.module = im[1].text;
        imp.field  = im[2].text;
        imp.name   = name;
        std::optional<uint32_t> typeIdx;
        parseFuncSigFields(mod, expr.list, idx, imp.sig, nullptr, typeIdx);
        imp.typeIdx = typeIdx.has_value() ? *typeIdx : internType(mod, imp.sig);
        uint32_t impIndex = static_cast<uint32_t>(mod.imports.size());
        mod.imports.push_back(std::move(imp));
        for (const auto& exName : exportNames) {
            inlineExports.push_back(WatExport{WatExport::Kind::Func, exName,
                                              name.empty() ? std::to_string(impIndex) : name});
        }
        return;
    }

    WatFunc fn;
    fn.name = name;
    std::optional<uint32_t> typeIdx;
    parseFuncSigFields(mod, expr.list, idx, fn.sig, &fn.paramNames, typeIdx);
    fn.typeIdx = typeIdx.has_value() ? *typeIdx : internType(mod, fn.sig);

    // Locals: (local $x i32) or (local i32 i64 ...)
    while (idx < expr.list.size() && expr.list[idx].isListWithHead("local")) {
        const auto& loc = expr.list[idx].list;
        if (loc.size() >= 3 && isIdent(loc[1])) {
            if (loc.size() != 3 || !loc[2].isAtom()) {
                throw CompileError("malformed named (local ...) at line " + std::to_string(expr.list[idx].line));
            }
            fn.locals.push_back(WatLocal{loc[1].text, parseValType(loc[2].text, loc[2].line)});
        } else {
            for (size_t j = 1; j < loc.size(); ++j) {
                if (!loc[j].isAtom()) {
                    throw CompileError("expected value type in (local ...) at line " + std::to_string(loc[j].line));
                }
                fn.locals.push_back(WatLocal{"", parseValType(loc[j].text, loc[j].line)});
            }
        }
        ++idx;
    }

    // Remaining expressions are the function body
    for (; idx < expr.list.size(); ++idx) {
        fn.body.push_back(expr.list[idx]);
    }

    uint32_t defIdx = static_cast<uint32_t>(mod.funcs.size());
    mod.funcs.push_back(std::move(fn));
    for (const auto& exName : exportNames) {
        // Placeholder target; if unnamed we resolve using a special marker handled below.
        inlineExports.push_back(WatExport{WatExport::Kind::Func, exName,
                                          name.empty() ? ("__def_func_" + std::to_string(defIdx)) : name});
    }
}

void parseGlobalDecl(WatModule& mod, const SExpr& expr, std::vector<WatExport>& inlineGlobalExports) {
    // (global $name? (export "...")* (import "m" "f")? (mut T | T) init_expr...)
    size_t idx = 1;
    WatGlobal g;
    if (idx < expr.list.size() && isIdent(expr.list[idx])) {
        g.name = expr.list[idx++].text;
    }

    std::vector<std::string> exportNames;
    while (idx < expr.list.size() && expr.list[idx].isListWithHead("export")) {
        const auto& ex = expr.list[idx].list;
        if (ex.size() != 2 || !ex[1].isString()) {
            throw CompileError("malformed inline (export ...) on global at line " + std::to_string(expr.list[idx].line));
        }
        exportNames.push_back(ex[1].text);
        ++idx;
    }

    // Inline global import sugar: (global $g (import "mod" "field") (mut T | T))
    if (idx < expr.list.size() && expr.list[idx].isListWithHead("import")) {
        const auto& im = expr.list[idx].list;
        if (im.size() != 3 || !im[1].isString() || !im[2].isString()) {
            throw CompileError("malformed inline (import ...) on global at line " + std::to_string(expr.list[idx].line));
        }
        ++idx;
        if (idx >= expr.list.size()) {
            throw CompileError("missing type in inline global import at line " + std::to_string(expr.line));
        }
        WatGlobalImport gimp;
        gimp.module = im[1].text;
        gimp.field  = im[2].text;
        gimp.name   = g.name;
        const SExpr& typeExpr = expr.list[idx++];
        if (typeExpr.isListWithHead("mut")) {
            if (typeExpr.list.size() != 2 || !typeExpr.list[1].isAtom()) {
                throw CompileError("malformed (mut ...) global type at line " + std::to_string(typeExpr.line));
            }
            gimp.isMutable = true;
            gimp.type = parseValType(typeExpr.list[1].text, typeExpr.list[1].line);
        } else if (typeExpr.isAtom()) {
            gimp.isMutable = false;
            gimp.type = parseValType(typeExpr.text, typeExpr.line);
        } else {
            throw CompileError("invalid global type at line " + std::to_string(typeExpr.line));
        }
        uint32_t impIdx = static_cast<uint32_t>(mod.globalImports.size());
        mod.globalImports.push_back(std::move(gimp));
        for (const auto& exName : exportNames) {
            inlineGlobalExports.push_back(WatExport{WatExport::Kind::Global, exName,
                                                    g.name.empty() ? std::to_string(impIdx) : g.name});
        }
        return;
    }

    if (idx >= expr.list.size()) {
        throw CompileError("missing type in (global ...) at line " + std::to_string(expr.line));
    }

    const SExpr& typeExpr = expr.list[idx++];
    if (typeExpr.isListWithHead("mut")) {
        if (typeExpr.list.size() != 2 || !typeExpr.list[1].isAtom()) {
            throw CompileError("malformed (mut ...) global type at line " + std::to_string(typeExpr.line));
        }
        g.isMutable = true;
        g.type = parseValType(typeExpr.list[1].text, typeExpr.list[1].line);
    } else if (typeExpr.isAtom()) {
        g.isMutable = false;
        g.type = parseValType(typeExpr.text, typeExpr.line);
    } else {
        throw CompileError("invalid global type at line " + std::to_string(typeExpr.line));
    }

    for (; idx < expr.list.size(); ++idx) {
        g.initExpr.push_back(expr.list[idx]);
    }
    if (g.initExpr.empty()) {
        throw CompileError("missing initializer in (global ...) at line " + std::to_string(expr.line));
    }

    uint32_t defIdx = static_cast<uint32_t>(mod.globals.size());
    for (const auto& exName : exportNames) {
        inlineGlobalExports.push_back(WatExport{WatExport::Kind::Global, exName,
                                                g.name.empty() ? ("__def_global_" + std::to_string(defIdx)) : g.name});
    }
    mod.globals.push_back(std::move(g));
}

void parseDataDecl(WatModule& mod, const SExpr& expr) {
    // (data $name? "bytes..." ...)
    size_t idx = 1;
    WatData d;
    if (idx < expr.list.size() && isIdent(expr.list[idx])) {
        d.name = expr.list[idx++].text;
    }
    for (; idx < expr.list.size(); ++idx) {
        if (!expr.list[idx].isString()) {
            throw CompileError("expected string literal in (data ...) at line " + std::to_string(expr.list[idx].line));
        }
        const std::string& s = expr.list[idx].text;
        d.bytes.insert(d.bytes.end(), s.begin(), s.end());
    }
    uint32_t dIdx = static_cast<uint32_t>(mod.dataSegments.size());
    if (!d.name.empty()) {
        if (!mod.dataNames.emplace(d.name, dIdx).second) {
            throw CompileError("duplicate data segment name '" + d.name + "' at line " + std::to_string(expr.line));
        }
    }
    mod.dataSegments.push_back(std::move(d));
}

void parseExportDecl(WatModule& mod, const SExpr& expr) {
    // (export "name" (func $f)) or (export "name" (global $g))
    if (expr.list.size() != 3 || !expr.list[1].isString() || !expr.list[2].isList() ||
        expr.list[2].list.size() != 2 || !expr.list[2].list[0].isAtom() || !expr.list[2].list[1].isAtom()) {
        throw CompileError("malformed (export ...) at line " + std::to_string(expr.line));
    }
    WatExport ex;
    ex.name = expr.list[1].text;
    const std::string& kind = expr.list[2].list[0].text;
    if (kind == "func") {
        ex.kind = WatExport::Kind::Func;
    } else if (kind == "global") {
        ex.kind = WatExport::Kind::Global;
    } else {
        throw CompileError("unsupported export kind '" + kind + "' at line " + std::to_string(expr.line));
    }
    ex.target = expr.list[2].list[1].text;
    mod.exports.push_back(std::move(ex));
}

} // namespace

WatModule parseWatModule(std::string_view src) {
    std::vector<SExpr> top = parseSExprs(src);
    if (top.empty()) {
        throw CompileError("empty WAT input");
    }

    const std::vector<SExpr>* fields = &top;
    size_t startIdx = 0;
    if (top.size() == 1 && top[0].isListWithHead("module")) {
        fields = &top[0].list;
        startIdx = 1;
        if (startIdx < fields->size() && isIdent((*fields)[startIdx])) {
            ++startIdx; // optional module name
        }
    }

    WatModule mod;
    std::vector<WatExport> inlineFuncExports;
    std::vector<WatExport> inlineGlobalExports;

    // Pass 1: parse (type ...) first so forward type references work.
    for (size_t i = startIdx; i < fields->size(); ++i) {
        const SExpr& item = (*fields)[i];
        if (!item.isList() || item.list.empty() || !item.list[0].isAtom()) {
            throw CompileError("expected module field list at line " + std::to_string(item.line));
        }
        if (item.list[0].text == "type") {
            parseTypeDecl(mod, item);
        }
    }

    // Pass 2: parse all remaining fields.
    for (size_t i = startIdx; i < fields->size(); ++i) {
        const SExpr& item = (*fields)[i];
        const std::string& head = item.list[0].text;
        if (head == "type") {
            continue;
        } else if (head == "import") {
            parseImportDecl(mod, item);
        } else if (head == "func") {
            parseFuncDecl(mod, item, inlineFuncExports);
        } else if (head == "global") {
            parseGlobalDecl(mod, item, inlineGlobalExports);
        } else if (head == "data") {
            parseDataDecl(mod, item);
        } else if (head == "export") {
            parseExportDecl(mod, item);
        } else if (head == "start") {
            if (item.list.size() != 2 || !item.list[1].isAtom()) {
                throw CompileError("malformed (start ...) at line " + std::to_string(item.line));
            }
            mod.startFunc = item.list[1].text;
        } else {
            throw CompileError("unsupported module field '(" + head + " ...)' at line " + std::to_string(item.line));
        }
    }

    // Build unified function index map: imports first [0..imports.size()), then defined funcs.
    for (uint32_t i = 0; i < mod.imports.size(); ++i) {
        if (!mod.imports[i].name.empty()) {
            if (!mod.funcNames.emplace(mod.imports[i].name, i).second) {
                throw CompileError("duplicate function name '" + mod.imports[i].name + "'");
            }
        }
    }
    const uint32_t importCount = static_cast<uint32_t>(mod.imports.size());
    for (uint32_t i = 0; i < mod.funcs.size(); ++i) {
        if (!mod.funcs[i].name.empty()) {
            if (!mod.funcNames.emplace(mod.funcs[i].name, importCount + i).second) {
                throw CompileError("duplicate function name '" + mod.funcs[i].name + "'");
            }
        }
    }

    // Build unified global index map: globalImports first, then defined globals.
    for (uint32_t i = 0; i < mod.globalImports.size(); ++i) {
        if (!mod.globalImports[i].name.empty()) {
            if (!mod.globalNames.emplace(mod.globalImports[i].name, i).second) {
                throw CompileError("duplicate global name '" + mod.globalImports[i].name + "'");
            }
        }
    }
    const uint32_t gImportCount = static_cast<uint32_t>(mod.globalImports.size());
    for (uint32_t i = 0; i < mod.globals.size(); ++i) {
        if (!mod.globals[i].name.empty()) {
            if (!mod.globalNames.emplace(mod.globals[i].name, gImportCount + i).second) {
                throw CompileError("duplicate global name '" + mod.globals[i].name + "'");
            }
        }
    }

    // Resolve placeholder targets for unnamed inline-exported funcs
    for (auto& ex : inlineFuncExports) {
        constexpr std::string_view kPrefix = "__def_func_";
        if (ex.target.starts_with(kPrefix)) {
            uint32_t defIdx = static_cast<uint32_t>(std::stoul(ex.target.substr(kPrefix.size())));
            ex.target = std::to_string(importCount + defIdx);
        }
        mod.exports.push_back(std::move(ex));
    }

    // Resolve placeholder targets for unnamed inline-exported globals
    for (auto& ex : inlineGlobalExports) {
        constexpr std::string_view kPrefix = "__def_global_";
        if (ex.target.starts_with(kPrefix)) {
            uint32_t defIdx = static_cast<uint32_t>(std::stoul(ex.target.substr(kPrefix.size())));
            ex.target = std::to_string(gImportCount + defIdx);
        }
        mod.exports.push_back(std::move(ex));
    }

    return mod;
}

} // namespace optrich
