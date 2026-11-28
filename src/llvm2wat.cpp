#include "optrich/llvm2wat.hpp"
#include "optrich/llvm_parser.hpp"
#include "optrich/types.hpp"

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <iomanip>
#include <sstream>
#include <unordered_map>
#include <unordered_set>

namespace optrich {

void registerModuleExports(const LlvmModule& mod,
                           const std::string& moduleName,
                           std::unordered_map<std::string, std::string>& importMap) {
    for (const auto& fn : mod.functions) {
        if (!fn.isDecl && !fn.isInternal) {
            importMap[fn.name] = moduleName;
        }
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

std::string watFuncId(std::string_view name) { return "$fn_" + sanitizeId(name); }
std::string watDataId(std::string_view name) { return "$g_" + sanitizeId(name); }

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

bool isHostTraceName(std::string_view name) {
    return name == "trace_i32" || name == "trace_i64" || name == "trace_f64" ||
           name == "trace_str" || name == "trace_handle" || name == "trace_mem_stats";
}

bool isBuiltinAllocator(std::string_view name) {
    if (name == "malloc" || name == "calloc" || name == "realloc" || name == "free" ||
        name == "memcmp" || name == "optrich_alloc" || name == "optrich_free") {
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
           name.find("12handle_error") != std::string_view::npos;
}

bool isIgnoredDecl(std::string_view name) {
    return name.starts_with("llvm.") || name == "rust_eh_personality" ||
           isHostTraceName(name) || isBuiltinAllocator(name) || isPanicHelper(name);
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
        for (const auto& f : mod_.functions) {
            funcMap_[f.name] = &f;
            if (!f.isDecl) definedFuncSet_.insert(f.name);
        }
    }

    std::string compile() {
        // 1. Lower all defined functions first so we know all referenced globals,
        //    imports, host trace funcs, and indirect call_ref type signatures.
        std::vector<std::string> funcBodies;
        for (const auto& fn : mod_.functions) {
            if (fn.isDecl) continue;
            funcBodies.push_back(compileFunction(fn));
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
            if (!g.isExternDecl && liveGlobals.count(g.name)) {
                serializeGlobal(g);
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

        // 3b. Host trace imports
        emitHostImports(out);

        // 3c. External function imports
        for (const auto& fn : mod_.functions) {
            if (!fn.isDecl) continue;
            if (isIgnoredDecl(fn.name)) continue;
            if (!referencedDecls_.count(fn.name)) continue;

            std::string impMod = opts_.defaultImportModule;
            auto it = opts_.importMap.find(fn.name);
            if (it != opts_.importMap.end()) impMod = it->second;

            out << "  (import \"" << impMod << "\" \"" << fn.name << "\" (func " << watFuncId(fn.name);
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
            out << "  (func $__optrich_init\n";
            for (const auto& r : relocs_) {
                if (r.isFunc) {
                    out << "    (mem.write_i32 (mem.data " << watDataId(r.globalName)
                        << ") (i32.const " << r.byteOffset << ") (funcref.to_i32 (ref.func "
                        << watFuncId(r.targetName) << ")))\n";
                    out << "    (mem.write_handle (mem.data " << watDataId(r.globalName)
                        << ") (i32.const " << (r.byteOffset + 4) << ") (handle.null))\n";
                } else {
                    out << "    (mem.write_i32 (mem.data " << watDataId(r.globalName)
                        << ") (i32.const " << r.byteOffset << ") (i32.const " << r.addend << "))\n";
                    out << "    (mem.write_handle (mem.data " << watDataId(r.globalName)
                        << ") (i32.const " << (r.byteOffset + 4) << ") (mem.data "
                        << watDataId(r.targetName) << "))\n";
                }
            }
            out << "  )\n";
            out << "  (start $__optrich_init)\n";
        }

        // 3f. Defined functions
        for (const auto& fb : funcBodies) {
            out << fb;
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
                return {"handle", "i32"};
            case LlvmType::Kind::Array: {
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
        if (isHostTraceName(name)) {
            usedHostTraces_.insert(name);
            return;
        }
        if (!definedFuncSet_.count(name) && !isIgnoredDecl(name)) {
            referencedDecls_.insert(name);
        }
    }

    void emitHostImports(std::ostringstream& out) const {
        if (usedHostTraces_.count("trace_i32"))
            out << "  (import \"host\" \"trace_i32\" (func $__host_trace_i32 (param handle i32 i32 i32)))\n";
        if (usedHostTraces_.count("trace_i64"))
            out << "  (import \"host\" \"trace_i64\" (func $__host_trace_i64 (param handle i32 i32 i64)))\n";
        if (usedHostTraces_.count("trace_f64"))
            out << "  (import \"host\" \"trace_f64\" (func $__host_trace_f64 (param handle i32 i32 f64)))\n";
        if (usedHostTraces_.count("trace_str"))
            out << "  (import \"host\" \"trace_str\" (func $__host_trace_str (param handle i32 i32 handle i32 i32)))\n";
        if (usedHostTraces_.count("trace_handle"))
            out << "  (import \"host\" \"trace_handle\" (func $__host_trace_handle (param handle i32 i32 handle i32)))\n";
        if (usedHostTraces_.count("trace_mem_stats"))
            out << "  (import \"host\" \"trace_mem_stats\" (func $__host_trace_mem_stats (param handle i32 i32)))\n";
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
            targetName = c.strVal;
            isFunc = (funcMap_.count(c.strVal) > 0 && globalSet_.count(c.strVal) == 0);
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
            uint64_t v = static_cast<uint64_t>(c->intVal);
            for (uint32_t i = 0; i < sz; ++i) {
                out.push_back(static_cast<uint8_t>((v >> (i * 8)) & 0xFF));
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
                out.insert(out.end(), 8, 0);
                return;
            }
            if (c->kind == LlvmConst::Kind::ConstIntToPtr) {
                uint64_t v = static_cast<uint64_t>(c->inner->intVal);
                for (int i = 0; i < 8; ++i) out.push_back(static_cast<uint8_t>((v >> (i * 8)) & 0xFF));
                return;
            }
            out.insert(out.end(), 8, 0);
            return;
        }

        if (c->kind == LlvmConst::Kind::Aggregate) {
            if (t.kind == LlvmType::Kind::Array) {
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
        // All declared WAT locals (excluding params): (name, watType)
        std::vector<std::pair<std::string, std::string>> localDecls;
        std::unordered_set<std::string> declaredNames;

        // Static alloca frame packing
        uint32_t frameSize = 0;
        std::unordered_map<std::string, uint32_t> allocaOffsets;

        // Basic block label -> index
        std::unordered_map<std::string, uint32_t> blockIndex;

        // Temp local counter
        uint32_t tmpCounter = 0;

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
                else if (s == "handle") out.push_back("(handle.null)");
                else out.push_back("(i32.const 0)");
            }
            return out;
        }

        if (c->kind == LlvmConst::Kind::Int) {
            if (t.kind == LlvmType::Kind::Int && t.intBits <= 32) {
                int32_t v = static_cast<int32_t>(c->intVal);
                return {"(i32.const " + std::to_string(v) + ")"};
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
                    return {"(handle.null)", "(funcref.to_i32 (ref.func " + watFuncId(target) + "))"};
                } else {
                    referencedGlobals_.insert(target);
                    return {"(mem.data " + watDataId(target) + ")",
                            "(i32.const " + std::to_string(addend) + ")"};
                }
            }
            if (c->kind == LlvmConst::Kind::ConstIntToPtr) {
                uint64_t v = static_cast<uint64_t>(c->inner->intVal);
                int32_t hi = static_cast<int32_t>(v >> 32);
                int32_t lo = static_cast<int32_t>(v & 0xFFFFFFFFu);
                return {"(handle.from_i32 (i32.const " + std::to_string(hi) + "))",
                        "(i32.const " + std::to_string(lo) + ")"};
            }
            return {"(handle.null)", "(i32.const 0)"};
        }

        if (c->kind == LlvmConst::Kind::ConstPtrToInt) {
            auto p = evalConst(*LlvmType::makePtr(), c->inner.get());
            std::string packed = "(i64.or (i64.shl (i64.extend_i32_u (handle.to_i32 " + p[0] +
                                 ")) (i64.const 32)) (i64.extend_i32_u " + p[1] + "))";
            if (t.kind == LlvmType::Kind::Int && t.intBits <= 32) {
                return {"(i32.wrap_i64 " + packed + ")"};
            }
            return {packed};
        }

        if (c->kind == LlvmConst::Kind::Aggregate) {
            std::vector<std::string> out;
            if (t.kind == LlvmType::Kind::Array) {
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
        return "(i32.and " + expr + " (i32.const " + std::to_string(mask) + "))";
    }

    std::string extendSigned(const LlvmType& ty, const std::string& expr) const {
        const LlvmType& t = mod_.resolveType(ty);
        if (t.kind != LlvmType::Kind::Int || t.intBits >= 32) return expr;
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
            if (d == 0) return offExpr;
            return "(i32.add " + offExpr + " (i32.const " + std::to_string(d) + "))";
        };

        switch (t.kind) {
            case LlvmType::Kind::Int: {
                std::string op;
                if (t.intBits <= 8) op = "mem.read_u8";
                else if (t.intBits <= 16) op = "mem.read_u16";
                else if (t.intBits <= 32) op = "mem.read_i32";
                else op = "mem.read_i64";
                std::string rd = "(" + op + " " + hExpr + " " + addr(byteDelta) + ")";
                if (t.intBits == 1) rd = "(i32.and " + rd + " (i32.const 1))";
                body << ind << "(local.set " << dstLocals[slotIdx++] << " " << rd << ")\n";
                return;
            }
            case LlvmType::Kind::Float:
                body << ind << "(local.set " << dstLocals[slotIdx++] << " (mem.read_f32 "
                     << hExpr << " " << addr(byteDelta) << "))\n";
                return;
            case LlvmType::Kind::Double:
                body << ind << "(local.set " << dstLocals[slotIdx++] << " (mem.read_f64 "
                     << hExpr << " " << addr(byteDelta) << "))\n";
                return;
            case LlvmType::Kind::Ptr:
                body << ind << "(local.set " << dstLocals[slotIdx++] << " (mem.read_handle "
                     << hExpr << " " << addr(byteDelta + 4) << "))\n";
                body << ind << "(local.set " << dstLocals[slotIdx++] << " (mem.read_i32 "
                     << hExpr << " " << addr(byteDelta) << "))\n";
                return;
            case LlvmType::Kind::Array: {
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
            if (d == 0) return offExpr;
            return "(i32.add " + offExpr + " (i32.const " + std::to_string(d) + "))";
        };

        switch (t.kind) {
            case LlvmType::Kind::Int: {
                std::string op;
                if (t.intBits <= 8) op = "mem.write_u8";
                else if (t.intBits <= 16) op = "mem.write_u16";
                else if (t.intBits <= 32) op = "mem.write_i32";
                else op = "mem.write_i64";
                body << ind << "(" << op << " " << hExpr << " " << addr(byteDelta) << " "
                     << valExprs[slotIdx++] << ")\n";
                return;
            }
            case LlvmType::Kind::Float:
                body << ind << "(mem.write_f32 " << hExpr << " " << addr(byteDelta) << " "
                     << valExprs[slotIdx++] << ")\n";
                return;
            case LlvmType::Kind::Double:
                body << ind << "(mem.write_f64 " << hExpr << " " << addr(byteDelta) << " "
                     << valExprs[slotIdx++] << ")\n";
                return;
            case LlvmType::Kind::Ptr: {
                const std::string& vh = valExprs[slotIdx++];
                const std::string& voff = valExprs[slotIdx++];
                body << ind << "(mem.write_i32 " << hExpr << " " << addr(byteDelta) << " " << voff << ")\n";
                body << ind << "(mem.write_handle " << hExpr << " " << addr(byteDelta + 4) << " " << vh << ")\n";
                return;
            }
            case LlvmType::Kind::Array: {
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

        // Break any parallel copy hazards (like a, b = b, a) via temps
        std::vector<std::string> temps;
        temps.reserve(copies.size());
        for (const auto& c : copies) {
            std::string tmp = ctx.allocTemp(c.watType);
            body << ind << "(local.set " << tmp << " " << c.srcExpr << ")\n";
            temps.push_back(tmp);
        }
        for (size_t i = 0; i < copies.size(); ++i) {
            body << ind << "(local.set " << copies[i].dst << " (local.get " << temps[i] << "))\n";
        }
    }

    // -----------------------------------------------------------------------
    // Call / Intrinsic Lowering
    // -----------------------------------------------------------------------
    void emitCall(FuncCtx& ctx,
                  const LlvmInst& inst,
                  std::ostringstream& body,
                  const std::string& ind) {
        bool isDirect = (!inst.callee.isLocal && inst.callee.constant &&
                         inst.callee.constant->kind == LlvmConst::Kind::GlobalRef);
        std::string directName = isDirect ? inst.callee.constant->strVal : "";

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

        // 3. Host trace bridge
        if (isDirect && isHostTraceName(directName)) {
            usedHostTraces_.insert(directName);
            auto a0 = evalValue(ctx, inst.callArgs[0]); // label ptr (h, off)
            auto a1 = evalValue(ctx, inst.callArgs[1]); // label len (i64 -> wrap i32)
            std::string len0 = "(i32.wrap_i64 " + a1[0] + ")";
            if (directName == "trace_mem_stats") {
                body << ind << "(call $__host_trace_mem_stats " << a0[0] << " " << a0[1] << " " << len0 << ")\n";
            } else if (directName == "trace_i32" || directName == "trace_i64" || directName == "trace_f64") {
                auto a2 = evalValue(ctx, inst.callArgs[2]);
                body << ind << "(call $__host_" << directName << " " << a0[0] << " " << a0[1]
                     << " " << len0 << " " << a2[0] << ")\n";
            } else if (directName == "trace_handle") {
                auto a2 = evalValue(ctx, inst.callArgs[2]); // ptr (h, off)
                body << ind << "(call $__host_trace_handle " << a0[0] << " " << a0[1]
                     << " " << len0 << " " << a2[0] << " " << a2[1] << ")\n";
            } else if (directName == "trace_str") {
                auto a2 = evalValue(ctx, inst.callArgs[2]); // str ptr (h, off)
                auto a3 = evalValue(ctx, inst.callArgs[3]); // str len (i64 -> wrap i32)
                body << ind << "(call $__host_trace_str " << a0[0] << " " << a0[1] << " " << len0
                     << " " << a2[0] << " " << a2[1] << " (i32.wrap_i64 " << a3[0] << "))\n";
            }
            return;
        }

        // 4. Builtin allocators & memory ops
        if (isDirect && (directName.find("___rust_alloc_zeroed") != std::string::npos ||
                         directName.find("___rust_alloc") != std::string::npos ||
                         directName == "optrich_alloc" || directName == "malloc")) {
            auto sz = evalValue(ctx, inst.callArgs[0])[0];
            auto dst = ctx.valLocals.at(inst.result);
            body << ind << "(local.set " << dst[0] << " (mem.alloc (i32.wrap_i64 " << sz << ")))\n";
            body << ind << "(local.set " << dst[1] << " (i32.const 0))\n";
            return;
        }
        if (isDirect && directName == "calloc") {
            auto cnt = evalValue(ctx, inst.callArgs[0])[0];
            auto sz = evalValue(ctx, inst.callArgs[1])[0];
            auto dst = ctx.valLocals.at(inst.result);
            body << ind << "(local.set " << dst[0] << " (mem.alloc (i32.wrap_i64 (i64.mul "
                 << cnt << " " << sz << "))))\n";
            body << ind << "(local.set " << dst[1] << " (i32.const 0))\n";
            return;
        }
        if (isDirect && (directName.find("___rust_realloc") != std::string::npos ||
                         directName == "realloc")) {
            auto p = evalValue(ctx, inst.callArgs[0]);
            // __rust_realloc(ptr, old_size, align, new_size) vs realloc(ptr, new_size)
            size_t newSzIdx = (inst.callArgs.size() >= 4) ? 3 : 1;
            auto newSz = evalValue(ctx, inst.callArgs[newSzIdx])[0];
            auto dst = ctx.valLocals.at(inst.result);
            body << ind << "(if (mem.is_null " << p[0] << ")\n";
            body << ind << "  (then (local.set " << dst[0] << " (mem.alloc (i32.wrap_i64 " << newSz << "))))\n";
            body << ind << "  (else (local.set " << dst[0] << " (mem.realloc " << p[0]
                 << " (i32.wrap_i64 " << newSz << ")))))\n";
            body << ind << "(local.set " << dst[1] << " (i32.const 0))\n";
            return;
        }
        if (isDirect && (directName.find("___rust_dealloc") != std::string::npos ||
                         directName == "optrich_free" || directName == "free")) {
            auto p = evalValue(ctx, inst.callArgs[0]);
            if (directName == "optrich_free") {
                // Direct mem.free so double-free / null-free tests behave identically
                body << ind << "(mem.free " << p[0] << ")\n";
            } else {
                body << ind << "(if (i32.eqz (mem.is_null " << p[0] << ")) (then (mem.free " << p[0] << ")))\n";
            }
            return;
        }
        if (isDirect && directName == "memcmp") {
            auto a = evalValue(ctx, inst.callArgs[0]);
            auto b = evalValue(ctx, inst.callArgs[1]);
            auto n = evalValue(ctx, inst.callArgs[2])[0];
            auto dst = ctx.valLocals.at(inst.result);
            body << ind << "(local.set " << dst[0] << " (mem.cmp " << a[0] << " " << a[1]
                 << " " << b[0] << " " << b[1] << " (i32.wrap_i64 " << n << ")))\n";
            return;
        }
        if (isDirect && (directName.starts_with("llvm.memcpy.") || directName.starts_with("llvm.memmove."))) {
            auto dst = evalValue(ctx, inst.callArgs[0]);
            auto src = evalValue(ctx, inst.callArgs[1]);
            auto len = evalValue(ctx, inst.callArgs[2])[0];
            std::string len32 = (inst.callArgs[2].type->intBits > 32) ? ("(i32.wrap_i64 " + len + ")") : len;
            std::string tmpLen = ctx.allocTemp("i32");
            body << ind << "(local.set " << tmpLen << " " << len32 << ")\n";
            body << ind << "(if (local.get " << tmpLen << ") (then (mem.copy "
                 << dst[0] << " " << dst[1] << " " << src[0] << " " << src[1]
                 << " (local.get " << tmpLen << "))))\n";
            return;
        }
        if (isDirect && directName.starts_with("llvm.memset.")) {
            auto dst = evalValue(ctx, inst.callArgs[0]);
            auto val = evalValue(ctx, inst.callArgs[1])[0];
            auto len = evalValue(ctx, inst.callArgs[2])[0];
            std::string len32 = (inst.callArgs[2].type->intBits > 32) ? ("(i32.wrap_i64 " + len + ")") : len;
            std::string tmpLen = ctx.allocTemp("i32");
            body << ind << "(local.set " << tmpLen << " " << len32 << ")\n";
            body << ind << "(if (local.get " << tmpLen << ") (then (mem.fill "
                 << dst[0] << " " << dst[1] << " " << val << " (local.get " << tmpLen << "))))\n";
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
            callExpr << " (funcref.from_i32 " << fnPtr[1] << "))";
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
            std::string ta = ctx.allocTemp(t);
            std::string tb = ctx.allocTemp(t);
            body << ind << "(local.set " << ta << " " << a << ")\n";
            body << ind << "(local.set " << tb << " " << b << ")\n";
            body << ind << "(local.set " << dst[0] << " (select (local.get " << ta << ") (local.get "
                 << tb << ") (" << cmp << " (local.get " << ta << ") (local.get " << tb << "))))\n";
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
        }

        // Bit counting: ctlz, cttz, ctpop
        if (name.starts_with("llvm.ctlz.") || name.starts_with("llvm.cttz.") || name.starts_with("llvm.ctpop.")) {
            bool is64 = name.ends_with(".i64");
            std::string t = is64 ? "i64" : "i32";
            std::string op = name.starts_with("llvm.ctlz.") ? "clz" :
                             name.starts_with("llvm.cttz.") ? "ctz" : "popcnt";
            auto a = evalValue(ctx, inst.callArgs[0])[0];
            body << ind << "(local.set " << dst[0] << " (" << t << "." << op << " " << a << "))\n";
            return true;
        }

        // Float unary intrinsics
        if (name.starts_with("llvm.sqrt.") || name.starts_with("llvm.fabs.") ||
            name.starts_with("llvm.floor.") || name.starts_with("llvm.ceil.") ||
            name.starts_with("llvm.trunc.")) {
            bool isF64 = name.ends_with(".f64");
            std::string t = isF64 ? "f64" : "f32";
            std::string op = name.starts_with("llvm.sqrt.") ? "sqrt" :
                             name.starts_with("llvm.fabs.") ? "abs" :
                             name.starts_with("llvm.floor.") ? "floor" :
                             name.starts_with("llvm.ceil.") ? "ceil" : "trunc";
            auto a = evalValue(ctx, inst.callArgs[0])[0];
            body << ind << "(local.set " << dst[0] << " (" << t << "." << op << " " << a << "))\n";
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
                auto dst = ctx.valLocals.at(inst.result);
                auto it = ctx.allocaOffsets.find(inst.result);
                if (it != ctx.allocaOffsets.end()) {
                    body << ind << "(local.set " << dst[0] << " (local.get $__frame))\n";
                    body << ind << "(local.set " << dst[1] << " (i32.const " << it->second << "))\n";
                } else {
                    // Dynamic alloca fallback
                    uint32_t esz = mod_.typeSize(*inst.auxType);
                    auto cnt = evalValue(ctx, inst.operands[0])[0];
                    std::string cnt32 = (inst.operands[0].type->intBits > 32) ? ("(i32.wrap_i64 " + cnt + ")") : cnt;
                    body << ind << "(local.set " << dst[0] << " (mem.alloc (i32.mul " << cnt32
                         << " (i32.const " << esz << "))))\n";
                    body << ind << "(local.set " << dst[1] << " (i32.const 0))\n";
                }
                return;
            }

            case LlvmOp::Load: {
                auto ptr = evalValue(ctx, inst.operands[0]);
                auto dst = ctx.valLocals.at(inst.result);
                std::string ph = ctx.allocTemp("handle");
                std::string poff = ctx.allocTemp("i32");
                body << ind << "(local.set " << ph << " " << ptr[0] << ")\n";
                body << ind << "(local.set " << poff << " " << ptr[1] << ")\n";
                size_t slotIdx = 0;
                emitLoad(*inst.auxType, "(local.get " + ph + ")", "(local.get " + poff + ")",
                         0, dst, slotIdx, body, ind);
                return;
            }

            case LlvmOp::Store: {
                auto valExprs = evalValue(ctx, inst.operands[0]);
                auto ptr = evalValue(ctx, inst.operands[1]);
                std::string ph = ctx.allocTemp("handle");
                std::string poff = ctx.allocTemp("i32");
                body << ind << "(local.set " << ph << " " << ptr[0] << ")\n";
                body << ind << "(local.set " << poff << " " << ptr[1] << ")\n";
                size_t slotIdx = 0;
                emitStore(*inst.auxType, valExprs, slotIdx,
                          "(local.get " + ph + ")", "(local.get " + poff + ")",
                          0, body, ind);
                return;
            }

            case LlvmOp::GetElementPtr: {
                auto basePtr = evalValue(ctx, inst.operands[0]);
                auto dst = ctx.valLocals.at(inst.result);
                std::string offExpr = basePtr[1];
                const LlvmType* curTy = &mod_.resolveType(*inst.auxType);

                for (size_t i = 1; i < inst.operands.size(); ++i) {
                    const LlvmValue& idxVal = inst.operands[i];
                    if (i == 1) {
                        uint32_t stride = mod_.typeSize(*curTy);
                        if (stride == 0) continue;
                        if (!idxVal.isLocal && idxVal.constant && idxVal.constant->kind == LlvmConst::Kind::Int) {
                            int32_t delta = static_cast<int32_t>(idxVal.constant->intVal * stride);
                            if (delta != 0) {
                                offExpr = "(i32.add " + offExpr + " (i32.const " + std::to_string(delta) + "))";
                            }
                        } else {
                            std::string iv = evalValue(ctx, idxVal)[0];
                            if (idxVal.type->intBits > 32) iv = "(i32.wrap_i64 " + iv + ")";
                            std::string term = (stride == 1) ? iv :
                                "(i32.mul " + iv + " (i32.const " + std::to_string(stride) + "))";
                            offExpr = "(i32.add " + offExpr + " " + term + ")";
                        }
                    } else if (curTy->kind == LlvmType::Kind::Struct) {
                        uint32_t fieldIdx = static_cast<uint32_t>(idxVal.constant->intVal);
                        uint32_t foff = mod_.structFieldOffset(*curTy, fieldIdx);
                        if (foff != 0) {
                            offExpr = "(i32.add " + offExpr + " (i32.const " + std::to_string(foff) + "))";
                        }
                        curTy = &mod_.resolveType(*curTy->fields[fieldIdx]);
                    } else if (curTy->kind == LlvmType::Kind::Array) {
                        curTy = &mod_.resolveType(*curTy->elem);
                        uint32_t stride = mod_.typeSize(*curTy);
                        if (stride != 0) {
                            if (!idxVal.isLocal && idxVal.constant && idxVal.constant->kind == LlvmConst::Kind::Int) {
                                int32_t delta = static_cast<int32_t>(idxVal.constant->intVal * stride);
                                if (delta != 0) {
                                    offExpr = "(i32.add " + offExpr + " (i32.const " + std::to_string(delta) + "))";
                                }
                            } else {
                                std::string iv = evalValue(ctx, idxVal)[0];
                                if (idxVal.type->intBits > 32) iv = "(i32.wrap_i64 " + iv + ")";
                                std::string term = (stride == 1) ? iv :
                                    "(i32.mul " + iv + " (i32.const " + std::to_string(stride) + "))";
                                offExpr = "(i32.add " + offExpr + " " + term + ")";
                            }
                        }
                    }
                }
                body << ind << "(local.set " << dst[0] << " " << basePtr[0] << ")\n";
                body << ind << "(local.set " << dst[1] << " " << offExpr << ")\n";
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
                body << ind << "(local.set " << ctx.valLocals.at(inst.result)[0] << " " << res << ")\n";
                return;
            }

            case LlvmOp::FAdd:
            case LlvmOp::FSub:
            case LlvmOp::FMul:
            case LlvmOp::FDiv: {
                bool isF64 = (inst.resultType->kind == LlvmType::Kind::Double);
                std::string pfx = isF64 ? "f64." : "f32.";
                std::string op = (inst.op == LlvmOp::FAdd) ? "add" :
                                 (inst.op == LlvmOp::FSub) ? "sub" :
                                 (inst.op == LlvmOp::FMul) ? "mul" : "div";
                auto a = evalValue(ctx, inst.operands[0])[0];
                auto b = evalValue(ctx, inst.operands[1])[0];
                body << ind << "(local.set " << ctx.valLocals.at(inst.result)[0]
                     << " (" << pfx << op << " " << a << " " << b << "))\n";
                return;
            }

            case LlvmOp::FNeg: {
                bool isF64 = (inst.resultType->kind == LlvmType::Kind::Double);
                std::string pfx = isF64 ? "f64." : "f32.";
                auto a = evalValue(ctx, inst.operands[0])[0];
                body << ind << "(local.set " << ctx.valLocals.at(inst.result)[0]
                     << " (" << pfx << "neg " << a << "))\n";
                return;
            }

            case LlvmOp::ICmp: {
                const LlvmType& t = mod_.resolveType(*inst.operands[0].type);
                auto dst = ctx.valLocals.at(inst.result)[0];
                if (t.kind == LlvmType::Kind::Ptr) {
                    auto a = evalValue(ctx, inst.operands[0]);
                    auto b = evalValue(ctx, inst.operands[1]);
                    if (inst.pred == "eq") {
                        body << ind << "(local.set " << dst << " (i32.and (mem.eq "
                             << a[0] << " " << b[0] << ") (i32.eq " << a[1] << " " << b[1] << ")))\n";
                    } else if (inst.pred == "ne") {
                        body << ind << "(local.set " << dst << " (i32.eqz (i32.and (mem.eq "
                             << a[0] << " " << b[0] << ") (i32.eq " << a[1] << " " << b[1] << "))))\n";
                    } else {
                        std::string pa = "(i64.or (i64.shl (i64.extend_i32_u (handle.to_i32 " + a[0] +
                                         ")) (i64.const 32)) (i64.extend_i32_u " + a[1] + "))";
                        std::string pb = "(i64.or (i64.shl (i64.extend_i32_u (handle.to_i32 " + b[0] +
                                         ")) (i64.const 32)) (i64.extend_i32_u " + b[1] + "))";
                        std::string op = (inst.pred == "ult") ? "i64.lt_u" :
                                         (inst.pred == "ule") ? "i64.le_u" :
                                         (inst.pred == "ugt") ? "i64.gt_u" :
                                         (inst.pred == "uge") ? "i64.ge_u" :
                                         (inst.pred == "slt") ? "i64.lt_s" :
                                         (inst.pred == "sle") ? "i64.le_s" :
                                         (inst.pred == "sgt") ? "i64.gt_s" : "i64.ge_s";
                        body << ind << "(local.set " << dst << " (" << op << " " << pa << " " << pb << "))\n";
                    }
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
                body << ind << "(local.set " << dst << " (" << pfx << op << " " << a << " " << b << "))\n";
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
                body << ind << "(local.set " << ctx.valLocals.at(inst.result)[0]
                     << " (" << pfx << op << " " << a << " " << b << "))\n";
                return;
            }

            case LlvmOp::Trunc: {
                const LlvmType& srcT = mod_.resolveType(*inst.operands[0].type);
                const LlvmType& dstT = mod_.resolveType(*inst.resultType);
                std::string v = evalValue(ctx, inst.operands[0])[0];
                if (srcT.intBits > 32 && dstT.intBits <= 32) {
                    v = "(i32.wrap_i64 " + v + ")";
                }
                v = maskUnsigned(dstT, v);
                body << ind << "(local.set " << ctx.valLocals.at(inst.result)[0] << " " << v << ")\n";
                return;
            }

            case LlvmOp::ZExt: {
                const LlvmType& srcT = mod_.resolveType(*inst.operands[0].type);
                const LlvmType& dstT = mod_.resolveType(*inst.resultType);
                std::string v = maskUnsigned(srcT, evalValue(ctx, inst.operands[0])[0]);
                if (srcT.intBits <= 32 && dstT.intBits > 32) {
                    v = "(i64.extend_i32_u " + v + ")";
                }
                body << ind << "(local.set " << ctx.valLocals.at(inst.result)[0] << " " << v << ")\n";
                return;
            }

            case LlvmOp::SExt: {
                const LlvmType& srcT = mod_.resolveType(*inst.operands[0].type);
                const LlvmType& dstT = mod_.resolveType(*inst.resultType);
                std::string v = extendSigned(srcT, evalValue(ctx, inst.operands[0])[0]);
                if (srcT.intBits <= 32 && dstT.intBits > 32) {
                    v = "(i64.extend_i32_s " + v + ")";
                }
                body << ind << "(local.set " << ctx.valLocals.at(inst.result)[0] << " " << v << ")\n";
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
                body << ind << "(local.set " << ctx.valLocals.at(inst.result)[0]
                     << " (" << op << " " << v << "))\n";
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
                body << ind << "(local.set " << ctx.valLocals.at(inst.result)[0]
                     << " (f64.promote_f32 " << v << "))\n";
                return;
            }

            case LlvmOp::FPTrunc: {
                auto v = evalValue(ctx, inst.operands[0])[0];
                body << ind << "(local.set " << ctx.valLocals.at(inst.result)[0]
                     << " (f32.demote_f64 " << v << "))\n";
                return;
            }

            case LlvmOp::PtrToInt: {
                auto p = evalValue(ctx, inst.operands[0]);
                std::string packed = "(i64.or (i64.shl (i64.extend_i32_u (handle.to_i32 " + p[0] +
                                     ")) (i64.const 32)) (i64.extend_i32_u " + p[1] + "))";
                if (inst.resultType->intBits <= 32) {
                    packed = "(i32.wrap_i64 " + packed + ")";
                }
                body << ind << "(local.set " << ctx.valLocals.at(inst.result)[0] << " " << packed << ")\n";
                return;
            }

            case LlvmOp::IntToPtr: {
                auto v = evalValue(ctx, inst.operands[0])[0];
                auto dst = ctx.valLocals.at(inst.result);
                std::string tmp = ctx.allocTemp("i64");
                if (inst.operands[0].type->intBits <= 32) {
                    body << ind << "(local.set " << tmp << " (i64.extend_i32_u " << v << "))\n";
                } else {
                    body << ind << "(local.set " << tmp << " " << v << ")\n";
                }
                body << ind << "(local.set " << dst[0]
                     << " (handle.from_i32 (i32.wrap_i64 (i64.shr_u (local.get " << tmp << ") (i64.const 32)))))\n";
                body << ind << "(local.set " << dst[1]
                     << " (i32.wrap_i64 (local.get " << tmp << ")))\n";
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
                auto cond = evalValue(ctx, inst.operands[0])[0];
                auto tv = evalValue(ctx, inst.operands[1]);
                auto fv = evalValue(ctx, inst.operands[2]);
                auto dst = ctx.valLocals.at(inst.result);
                std::string tc = ctx.allocTemp("i32");
                body << ind << "(local.set " << tc << " " << cond << ")\n";
                for (size_t i = 0; i < dst.size(); ++i) {
                    body << ind << "(local.set " << dst[i] << " (select " << tv[i] << " " << fv[i]
                         << " (local.get " << tc << ")))\n";
                }
                return;
            }

            case LlvmOp::ExtractValue: {
                auto agg = evalValue(ctx, inst.operands[0]);
                auto dst = ctx.valLocals.at(inst.result);
                auto [start, count] = aggregateSlotRange(*inst.operands[0].type, inst.aggIndices);
                for (size_t i = 0; i < count; ++i) {
                    body << ind << "(local.set " << dst[i] << " " << agg[start + i] << ")\n";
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
                        body << ind << "(mem.free (local.get $__frame))\n";
                    }
                    body << ind << "(return)\n";
                } else {
                    auto vals = evalValue(ctx, inst.operands[0]);
                    if (ctx.frameSize > 0) {
                        auto rtypes = flattenType(*ctx.fn.retType);
                        std::vector<std::string> rtmps;
                        for (size_t i = 0; i < vals.size(); ++i) {
                            std::string rt = ctx.allocTemp(rtypes[i]);
                            body << ind << "(local.set " << rt << " " << vals[i] << ")\n";
                            rtmps.push_back(rt);
                        }
                        body << ind << "(mem.free (local.get $__frame))\n";
                        body << ind << "(return";
                        for (const auto& rt : rtmps) body << " (local.get " << rt << ")";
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
                std::string tv = ctx.allocTemp(is64 ? "i64" : "i32");
                body << ind << "(local.set " << tv << " " << v << ")\n";
                for (const auto& [caseVal, target] : inst.switchCases) {
                    std::string cmp = is64
                        ? "(i64.eq (local.get " + tv + ") (i64.const " + std::to_string(caseVal) + "))"
                        : "(i32.eq (local.get " + tv + ") (i32.const " + std::to_string(static_cast<int32_t>(caseVal)) + "))";
                    body << ind << "(if " << cmp << " (then\n";
                    emitPhiCopies(ctx, bb.label, target, body, ind + "  ");
                    body << ind << "  (local.set $__bb (i32.const " << ctx.blockIndex.at(target) << "))\n";
                    body << ind << "  (br $__dispatch)))\n";
                }
                emitPhiCopies(ctx, bb.label, inst.trueLabel, body, ind);
                body << ind << "(local.set $__bb (i32.const " << ctx.blockIndex.at(inst.trueLabel) << "))\n";
                body << ind << "(br $__dispatch)\n";
                return;
            }

            case LlvmOp::Unreachable:
                body << ind << "(unreachable)\n";
                return;

            default:
                throw CompileError("llvm2wat: unhandled instruction op in @" + ctx.fn.name);
        }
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

        // 3. Pre-allocate locals for all SSA results and pack static entry-block allocas
        for (size_t bi = 0; bi < fn.blocks.size(); ++bi) {
            for (const auto& inst : fn.blocks[bi].insts) {
                if (!inst.result.empty() && inst.resultType &&
                    inst.resultType->kind != LlvmType::Kind::Void) {
                    auto slots = flattenType(*inst.resultType);
                    if (!slots.empty()) {
                        ctx.ensureValueLocals(inst.result, slots, false);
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
            }
        }

        if (ctx.frameSize > 0) {
            ctx.localDecls.emplace_back("$__frame", "handle");
        }
        bool needsDispatch = fn.blocks.size() > 1;
        if (needsDispatch) {
            ctx.localDecls.emplace_back("$__bb", "i32");
        }

        // 4. Emit body into buffer (so any temp locals allocated during emission are captured)
        std::ostringstream body;
        if (ctx.frameSize > 0) {
            body << "    (local.set $__frame (mem.alloc (i32.const " << ctx.frameSize << ")))\n";
        }

        if (!needsDispatch) {
            if (!fn.blocks.empty()) {
                for (const auto& inst : fn.blocks[0].insts) {
                    emitInst(ctx, fn.blocks[0], inst, body, "    ");
                }
            }
        } else {
            // Stage A universal CFG dispatcher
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

        // 5. Assemble function header + locals + body
        std::ostringstream out;
        out << "  (func " << watFuncId(fn.name);
        if (!fn.isInternal) {
            out << " (export \"" << fn.name << "\")";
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
            out << "    (local " << lname << " " << ltype << ")\n";
        }
        out << body.str();
        out << "  )\n";
        return out.str();
    }

    const LlvmModule& mod_;
    const Llvm2WatOptions& opts_;
    std::unordered_set<std::string> globalSet_;
    std::unordered_set<std::string> definedFuncSet_;
    std::unordered_map<std::string, const LlvmFunction*> funcMap_;

    std::vector<std::pair<std::string, std::vector<uint8_t>>> dataSegments_;
    std::vector<GlobalReloc> relocs_;
    std::vector<WatSig> callRefTypes_;
    std::unordered_set<std::string> usedHostTraces_;
    std::unordered_set<std::string> referencedDecls_;
    std::unordered_set<std::string> referencedGlobals_;
};

} // namespace

std::string compileLlvmToWat(const LlvmModule& mod, const Llvm2WatOptions& opts) {
    Llvm2WatCompiler compiler(mod, opts);
    return compiler.compile();
}

std::string compileLlvmIrTextToWat(std::string_view irText, const Llvm2WatOptions& opts) {
    LlvmModule mod = parseLlvmIr(irText);
    return compileLlvmToWat(mod, opts);
}

} // namespace optrich
