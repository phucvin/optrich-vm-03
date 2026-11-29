#include "optrich/runtime.hpp"
#include "optrich/minify.hpp"
#include "optrich/wasm_binary.hpp"
#include "optrich/compiler.hpp"

#include <bit>
#include <cmath>
#include <cstring>
#include <limits>
#include <ostream>
#include <string>

namespace optrich {

namespace {

template <typename F>
F wasmMin(F a, F b) {
    if (std::isnan(a) || std::isnan(b)) return std::numeric_limits<F>::quiet_NaN();
    if (a == 0 && b == 0) return std::signbit(a) ? a : b;
    return a < b ? a : b;
}

template <typename F>
F wasmMax(F a, F b) {
    if (std::isnan(a) || std::isnan(b)) return std::numeric_limits<F>::quiet_NaN();
    if (a == 0 && b == 0) return std::signbit(a) ? b : a;
    return a > b ? a : b;
}

template <typename F>
F wasmNearest(F v) {
    if (std::isnan(v) || std::isinf(v) || v == 0) return v;
    return std::nearbyint(v);
}

template <typename Int, typename F>
Int wasmTrunc(F v) {
    if (std::isnan(v)) throw TrapError("invalid conversion to integer (NaN)");
    F t = std::trunc(v);
    if constexpr (std::is_same_v<Int, int32_t>) {
        if (t < -2147483648.0 || t >= 2147483648.0) throw TrapError("integer overflow in trunc");
        return static_cast<int32_t>(t);
    } else if constexpr (std::is_same_v<Int, uint32_t>) {
        if (t < 0.0 || t >= 4294967296.0) throw TrapError("integer overflow in trunc");
        return static_cast<uint32_t>(t);
    } else if constexpr (std::is_same_v<Int, int64_t>) {
        if (t < -9223372036854775808.0 || t >= 9223372036854775808.0) throw TrapError("integer overflow in trunc");
        return static_cast<int64_t>(t);
    } else {
        if (t < 0.0 || t >= 18446744073709551616.0) throw TrapError("integer overflow in trunc");
        return static_cast<uint64_t>(t);
    }
}

template <typename Int, typename F>
Int wasmTruncSat(F v) {
    if (std::isnan(v)) return 0;
    F t = std::trunc(v);
    if constexpr (std::is_same_v<Int, int32_t>) {
        if (t <= -2147483648.0) return std::numeric_limits<int32_t>::min();
        if (t >= 2147483648.0)  return std::numeric_limits<int32_t>::max();
        return static_cast<int32_t>(t);
    } else if constexpr (std::is_same_v<Int, uint32_t>) {
        if (t <= 0.0)          return 0;
        if (t >= 4294967296.0) return std::numeric_limits<uint32_t>::max();
        return static_cast<uint32_t>(t);
    } else if constexpr (std::is_same_v<Int, int64_t>) {
        if (t <= -9223372036854775808.0) return std::numeric_limits<int64_t>::min();
        if (t >= 9223372036854775808.0)  return std::numeric_limits<int64_t>::max();
        return static_cast<int64_t>(t);
    } else {
        if (t <= 0.0)                    return 0;
        if (t >= 18446744073709551616.0) return std::numeric_limits<uint64_t>::max();
        return static_cast<uint64_t>(t);
    }
}

std::string linkKey(std::string_view mod, std::string_view field) {
    return std::string(mod) + "." + std::string(field);
}

void registerLinkedAliases(std::unordered_map<std::string, FuncRef>& table,
                           std::string_view mod,
                           std::string_view field,
                           FuncRef id) {
    table[linkKey(mod, field)] = id;
    std::string shortMod   = shortenIdentifier(mod);
    std::string shortField = shortenIdentifier(field);
    if (shortField != field) {
        table.try_emplace(linkKey(mod, shortField), id);
    }
    if (shortMod != mod) {
        table.try_emplace(linkKey(shortMod, field), id);
    }
    if (shortMod != mod && shortField != field) {
        table.try_emplace(linkKey(shortMod, shortField), id);
    }
}

auto findLinkedFunc(const std::unordered_map<std::string, FuncRef>& table,
                    std::string_view mod,
                    std::string_view field) {
    auto it = table.find(linkKey(mod, field));
    if (it != table.end()) return it;
    std::string shortField = shortenIdentifier(field);
    if (shortField != field) {
        it = table.find(linkKey(mod, shortField));
        if (it != table.end()) return it;
    }
    std::string shortMod = shortenIdentifier(mod);
    if (shortMod != mod) {
        it = table.find(linkKey(shortMod, field));
        if (it != table.end()) return it;
        if (shortField != field) {
            it = table.find(linkKey(shortMod, shortField));
            if (it != table.end()) return it;
        }
    }
    return table.end();
}

} // namespace

// ============================================================================
// LinkedInstance
// ============================================================================

std::vector<TypedValue> LinkedInstance::invoke(std::string_view exportName,
                                               const std::vector<TypedValue>& args) {
    return rt_->invokeFuncRef(exportedFuncRef(exportName), args);
}

FuncRef LinkedInstance::exportedFuncRef(std::string_view exportName) const {
    auto it = mod_->exportedFuncs.find(std::string(exportName));
    if (it == mod_->exportedFuncs.end()) {
        std::string shortened = shortenIdentifier(exportName);
        if (shortened != exportName) {
            it = mod_->exportedFuncs.find(shortened);
        }
    }
    if (it == mod_->exportedFuncs.end()) {
        throw TrapError("unknown exported function '" + std::string(exportName) +
                        "' in module '" + name_ + "'");
    }
    return funcRefs_[it->second];
}

TypedValue LinkedInstance::getGlobal(std::string_view exportName) const {
    auto it = mod_->exportedGlobals.find(std::string(exportName));
    if (it == mod_->exportedGlobals.end()) {
        std::string shortened = shortenIdentifier(exportName);
        if (shortened != exportName) {
            it = mod_->exportedGlobals.find(shortened);
        }
    }
    if (it == mod_->exportedGlobals.end()) {
        throw TrapError("unknown exported global '" + std::string(exportName) +
                        "' in module '" + name_ + "'");
    }
    uint32_t idx = it->second;
    return TypedValue{mod_->globals[idx].type, globals_[idx]};
}

// ============================================================================
// Runtime & Linker
// ============================================================================

Runtime::Runtime(uint32_t maxBlockSize)
    : mem_(maxBlockSize),
      stack_(kDefaultStackSlots),
      frames_(kMaxCallDepth) {
    // Reserve index 0 as kNullFuncRef sentinel.
    funcTable_.push_back(FuncEntry{});
}

FuncRef Runtime::registerHostFunc(std::string_view modName,
                                  std::string_view fieldName,
                                  FuncType sig,
                                  HostFunc fn) {
    FuncRef id = static_cast<FuncRef>(funcTable_.size());
    FuncEntry entry;
    entry.kind   = FuncEntry::Kind::Host;
    entry.sig    = std::move(sig);
    entry.hostFn = std::move(fn);
    funcTable_.push_back(std::move(entry));
    registerLinkedAliases(linkedFuncs_, modName, fieldName, id);
    return id;
}

void Runtime::registerHostFuncs(std::ostream& out, bool packedPtr) {
    auto readStr = [](MemoryStore& mem, HandleId h, uint32_t off, uint32_t len) {
        std::string s(len, '\0');
        if (len > 0) mem.readBytes(h, off, s.data(), len);
        return s;
    };
    auto readPtrStr = [&](MemoryStore& mem, uint64_t p, uint32_t len) {
        return readStr(mem, static_cast<HandleId>(p >> 32), static_cast<uint32_t>(p), len);
    };

    registerHostFunc("host", "print_i32",
                     FuncType{{ValType::I32}, {}},
                     [&out](MemoryStore&, const std::vector<TypedValue>& args) {
                         out << args[0].val.i32 << "\n";
                         return std::vector<TypedValue>{};
                     });
    registerHostFunc("host", "print_i64",
                     FuncType{{ValType::I64}, {}},
                     [&out](MemoryStore&, const std::vector<TypedValue>& args) {
                         out << args[0].val.i64 << "\n";
                         return std::vector<TypedValue>{};
                     });
    registerHostFunc("host", "print_f64",
                     FuncType{{ValType::F64}, {}},
                     [&out](MemoryStore&, const std::vector<TypedValue>& args) {
                         out << args[0].val.f64 << "\n";
                         return std::vector<TypedValue>{};
                     });

    if (packedPtr) {
        registerHostFunc("host", "print_str",
                         FuncType{{ValType::I64, ValType::I32}, {}},
                         [&out, readPtrStr](MemoryStore& mem, const std::vector<TypedValue>& args) {
                             out << readPtrStr(mem, args[0].val.u64, args[1].val.u32) << "\n";
                             return std::vector<TypedValue>{};
                         });
        registerHostFunc("host", "trace_i32",
                         FuncType{{ValType::I64, ValType::I32, ValType::I32}, {}},
                         [&out, readPtrStr](MemoryStore& mem, const std::vector<TypedValue>& args) {
                             std::string label = readPtrStr(mem, args[0].val.u64, args[1].val.u32);
                             out << label << ": " << args[2].val.i32 << "\n";
                             return std::vector<TypedValue>{};
                         });
        registerHostFunc("host", "trace_i64",
                         FuncType{{ValType::I64, ValType::I32, ValType::I64}, {}},
                         [&out, readPtrStr](MemoryStore& mem, const std::vector<TypedValue>& args) {
                             std::string label = readPtrStr(mem, args[0].val.u64, args[1].val.u32);
                             out << label << ": " << args[2].val.i64 << "\n";
                             return std::vector<TypedValue>{};
                         });
        registerHostFunc("host", "trace_f64",
                         FuncType{{ValType::I64, ValType::I32, ValType::F64}, {}},
                         [&out, readPtrStr](MemoryStore& mem, const std::vector<TypedValue>& args) {
                             std::string label = readPtrStr(mem, args[0].val.u64, args[1].val.u32);
                             out << label << ": " << args[2].val.f64 << "\n";
                             return std::vector<TypedValue>{};
                         });
        registerHostFunc("host", "trace_str",
                         FuncType{{ValType::I64, ValType::I32, ValType::I64, ValType::I32}, {}},
                         [&out, readPtrStr](MemoryStore& mem, const std::vector<TypedValue>& args) {
                             std::string label = readPtrStr(mem, args[0].val.u64, args[1].val.u32);
                             std::string val   = readPtrStr(mem, args[2].val.u64, args[3].val.u32);
                             out << label << ": \"" << val << "\"\n";
                             return std::vector<TypedValue>{};
                         });
        registerHostFunc("host", "trace_handle",
                         FuncType{{ValType::I64, ValType::I32, ValType::I64}, {}},
                         [&out, readPtrStr](MemoryStore& mem, const std::vector<TypedValue>& args) {
                             std::string label = readPtrStr(mem, args[0].val.u64, args[1].val.u32);
                             uint64_t p        = args[2].val.u64;
                             HandleId h        = static_cast<HandleId>(p >> 32);
                             uint32_t off      = static_cast<uint32_t>(p);
                             if (h == kNullHandle) {
                                 out << label << ": null off=" << off << "\n";
                             } else {
                                 out << label << ": h=" << h << " off=" << off
                                     << " len=" << mem.byteLen(h) << "\n";
                             }
                             return std::vector<TypedValue>{};
                         });
        registerHostFunc("host", "trace_mem_stats",
                         FuncType{{ValType::I64, ValType::I32}, {}},
                         [&out, readPtrStr](MemoryStore& mem, const std::vector<TypedValue>& args) {
                             std::string label = readPtrStr(mem, args[0].val.u64, args[1].val.u32);
                             MemoryStats st    = mem.stats();
                             out << label
                                 << ": live_blocks=" << st.liveBlocks
                                 << " live_bytes=" << st.liveBytes
                                 << " total_allocs=" << st.totalAllocs
                                 << " total_frees=" << st.totalFrees
                                 << " peak_blocks=" << st.peakLiveBlocks
                                 << " peak_bytes=" << st.peakLiveBytes
                                 << " total_bytes=" << st.totalBytesAllocated << "\n";
                             return std::vector<TypedValue>{};
                         });
        return;
    }

    registerHostFunc("host", "print_str",
                     FuncType{{ValType::Handle, ValType::I32, ValType::I32}, {}},
                     [&out, readStr](MemoryStore& mem, const std::vector<TypedValue>& args) {
                         out << readStr(mem, args[0].val.handle, args[1].val.u32, args[2].val.u32) << "\n";
                         return std::vector<TypedValue>{};
                     });

    registerHostFunc("host", "trace_i32",
                     FuncType{{ValType::Handle, ValType::I32, ValType::I32, ValType::I32}, {}},
                     [&out, readStr](MemoryStore& mem, const std::vector<TypedValue>& args) {
                         std::string label = readStr(mem, args[0].val.handle, args[1].val.u32, args[2].val.u32);
                         out << label << ": " << args[3].val.i32 << "\n";
                         return std::vector<TypedValue>{};
                     });
    registerHostFunc("host", "trace_i64",
                     FuncType{{ValType::Handle, ValType::I32, ValType::I32, ValType::I64}, {}},
                     [&out, readStr](MemoryStore& mem, const std::vector<TypedValue>& args) {
                         std::string label = readStr(mem, args[0].val.handle, args[1].val.u32, args[2].val.u32);
                         out << label << ": " << args[3].val.i64 << "\n";
                         return std::vector<TypedValue>{};
                     });
    registerHostFunc("host", "trace_f64",
                     FuncType{{ValType::Handle, ValType::I32, ValType::I32, ValType::F64}, {}},
                     [&out, readStr](MemoryStore& mem, const std::vector<TypedValue>& args) {
                         std::string label = readStr(mem, args[0].val.handle, args[1].val.u32, args[2].val.u32);
                         out << label << ": " << args[3].val.f64 << "\n";
                         return std::vector<TypedValue>{};
                     });
    registerHostFunc("host", "trace_str",
                     FuncType{{ValType::Handle, ValType::I32, ValType::I32,
                               ValType::Handle, ValType::I32, ValType::I32}, {}},
                     [&out, readStr](MemoryStore& mem, const std::vector<TypedValue>& args) {
                         std::string label = readStr(mem, args[0].val.handle, args[1].val.u32, args[2].val.u32);
                         std::string val   = readStr(mem, args[3].val.handle, args[4].val.u32, args[5].val.u32);
                         out << label << ": \"" << val << "\"\n";
                         return std::vector<TypedValue>{};
                     });
    registerHostFunc("host", "trace_handle",
                     FuncType{{ValType::Handle, ValType::I32, ValType::I32,
                               ValType::Handle, ValType::I32}, {}},
                     [&out, readStr](MemoryStore& mem, const std::vector<TypedValue>& args) {
                         std::string label = readStr(mem, args[0].val.handle, args[1].val.u32, args[2].val.u32);
                         HandleId h        = args[3].val.handle;
                         uint32_t off      = args[4].val.u32;
                         if (h == kNullHandle) {
                             out << label << ": null off=" << off << "\n";
                         } else {
                             out << label << ": h=" << h << " off=" << off
                                 << " len=" << mem.byteLen(h) << "\n";
                         }
                         return std::vector<TypedValue>{};
                     });
    registerHostFunc("host", "trace_mem_stats",
                     FuncType{{ValType::Handle, ValType::I32, ValType::I32}, {}},
                     [&out, readStr](MemoryStore& mem, const std::vector<TypedValue>& args) {
                         std::string label = readStr(mem, args[0].val.handle, args[1].val.u32, args[2].val.u32);
                         MemoryStats st    = mem.stats();
                         out << label
                             << ": live_blocks=" << st.liveBlocks
                             << " live_bytes=" << st.liveBytes
                             << " total_allocs=" << st.totalAllocs
                             << " total_frees=" << st.totalFrees
                             << " peak_blocks=" << st.peakLiveBlocks
                             << " peak_bytes=" << st.peakLiveBytes
                             << " total_bytes=" << st.totalBytesAllocated << "\n";
                         return std::vector<TypedValue>{};
                     });
}

FuncRef Runtime::addGuestFunc(LinkedInstance* inst, uint32_t definedFuncIdx, const FuncType& sig) {
    FuncRef id = static_cast<FuncRef>(funcTable_.size());
    FuncEntry entry;
    entry.kind           = FuncEntry::Kind::Guest;
    entry.sig            = sig;
    entry.inst           = inst;
    entry.definedFuncIdx = definedFuncIdx;
    funcTable_.push_back(std::move(entry));
    return id;
}

LinkedInstance& Runtime::instantiateWat(std::string_view name,
                                        std::string_view watSrc,
                                        CompileOptions opts) {
    return instantiate(name, compileWat(watSrc, opts));
}

LinkedInstance& Runtime::instantiateWasm(std::string_view name,
                                         const std::vector<uint8_t>& wasmBytes,
                                         CompileOptions opts) {
    return instantiate(name, compileWasmBinary(wasmBytes, opts));
}

LinkedInstance& Runtime::instantiate(std::string_view name, CompiledModule mod) {
    std::string modName(name);
    if (instancesByName_.count(modName)) {
        throw TrapError("linker error: duplicate module name '" + modName + "'");
    }

    auto modPtr  = std::make_unique<CompiledModule>(std::move(mod));
    auto instPtr = std::make_unique<LinkedInstance>();
    const CompiledModule* cm = modPtr.get();
    LinkedInstance* inst     = instPtr.get();

    inst->name_ = modName;
    inst->rt_   = this;
    inst->mod_  = cm;

    // 1. Resolve all imports against Linker table and verify signatures
    inst->importTargets_.resize(cm->imports.size());
    inst->funcRefs_.resize(cm->totalFuncCount());
    for (size_t i = 0; i < cm->imports.size(); ++i) {
        const auto& imp = cm->imports[i];
        auto it = findLinkedFunc(linkedFuncs_, imp.module, imp.field);
        if (it == linkedFuncs_.end()) {
            throw TrapError("linker error: unresolved import '" + imp.module + "." + imp.field +
                            "' required by module '" + modName + "'");
        }
        FuncRef targetRef = it->second;
        const FuncEntry& target = funcTable_[targetRef];
        if (target.sig != imp.sig) {
            throw TrapError("linker error: signature mismatch for import '" + imp.module + "." +
                            imp.field + "' in module '" + modName + "'");
        }
        inst->importTargets_[i] = targetRef;
        inst->funcRefs_[i]      = targetRef;
    }

    // 2. Register all defined functions into the flat runtime FuncRef table
    const uint32_t importCount = static_cast<uint32_t>(cm->imports.size());
    for (uint32_t i = 0; i < cm->funcs.size(); ++i) {
        FuncRef ref = addGuestFunc(inst, i, cm->funcs[i].sig);
        inst->funcRefs_[importCount + i] = ref;
    }

    // 3. Allocate static (data ...) segments in the shared MemoryStore
    inst->dataHandles_.reserve(cm->dataSegments.size());
    for (const auto& seg : cm->dataSegments) {
        HandleId h = mem_.alloc(static_cast<uint32_t>(seg.bytes.size()));
        if (!seg.bytes.empty()) {
            mem_.writeBytes(h, 0, seg.bytes.data(), static_cast<uint32_t>(seg.bytes.size()));
        }
        inst->dataHandles_.push_back(h);
    }

    // 4. Initialize globals (using global FuncRefs and shared data handles)
    inst->globals_.resize(cm->globals.size());
    for (size_t i = 0; i < cm->globals.size(); ++i) {
        const auto& g = cm->globals[i];
        switch (g.initKind) {
            case CompiledGlobal::InitKind::ConstSlot:
                inst->globals_[i] = g.initSlot;
                break;
            case CompiledGlobal::InitKind::RefFunc:
                inst->globals_[i] = Slot::fromFuncRef(inst->funcRefs_[g.initIndex]);
                break;
            case CompiledGlobal::InitKind::MemData:
                inst->globals_[i] = Slot::fromHandle(inst->dataHandles_[g.initIndex]);
                break;
            case CompiledGlobal::InitKind::PtrData:
                inst->globals_[i].u64 = static_cast<uint64_t>(inst->dataHandles_[g.initIndex]) << 32;
                break;
        }
    }

    // 5. Commit ownership and publish exported functions to the Linker
    modules_.push_back(std::move(modPtr));
    instances_.push_back(std::move(instPtr));
    instancesByName_[modName] = inst;

    for (const auto& [exName, modFuncIdx] : cm->exportedFuncs) {
        registerLinkedAliases(linkedFuncs_, modName, exName, inst->funcRefs_[modFuncIdx]);
    }

    // 6. Execute optional (start ...) function
    if (cm->startFunc.has_value()) {
        invokeFuncRef(inst->funcRefs_[*cm->startFunc], {});
    }

    return *inst;
}

LinkedInstance& Runtime::instantiateWithResolverImpl(
    std::string_view name,
    CompiledModule mod,
    const ModuleResolver& resolver,
    std::unordered_set<std::string>& loading) {
    std::string modName(name);
    if (auto it = instancesByName_.find(modName); it != instancesByName_.end()) {
        return *it->second;
    }
    if (!loading.insert(modName).second) {
        throw TrapError("linker error: cyclic module dependency involving '" + modName + "'");
    }

    // Collect distinct unsatisfied dependency module names in deterministic import order.
    std::vector<std::string> deps;
    std::unordered_set<std::string> seenDeps;
    for (const auto& imp : mod.imports) {
        if (findLinkedFunc(linkedFuncs_, imp.module, imp.field) != linkedFuncs_.end()) continue;
        if (instancesByName_.count(imp.module)) continue;
        if (seenDeps.insert(imp.module).second) {
            deps.push_back(imp.module);
        }
    }

    for (const auto& depName : deps) {
        if (instancesByName_.count(depName)) continue;
        if (loading.count(depName)) {
            throw TrapError("linker error: cyclic module dependency involving '" + depName + "'");
        }
        CompiledModule depMod = resolver(depName);
        instantiateWithResolverImpl(depName, std::move(depMod), resolver, loading);
    }

    loading.erase(modName);
    return instantiate(modName, std::move(mod));
}

LinkedInstance& Runtime::instantiateWithResolver(std::string_view name,
                                                 CompiledModule mod,
                                                 const ModuleResolver& resolver) {
    std::unordered_set<std::string> loading;
    return instantiateWithResolverImpl(name, std::move(mod), resolver, loading);
}

void Runtime::instantiateGraph(std::vector<std::pair<std::string, CompiledModule>> modules) {
    std::vector<std::string> order;
    order.reserve(modules.size());
    std::unordered_map<std::string, CompiledModule> pending;
    pending.reserve(modules.size());

    for (auto& [modName, mod] : modules) {
        if (instancesByName_.count(modName) || pending.count(modName)) {
            throw TrapError("linker error: duplicate module name '" + modName + "'");
        }
        order.push_back(modName);
        pending.emplace(std::move(modName), std::move(mod));
    }

    ModuleResolver resolver = [&](std::string_view depName) -> CompiledModule {
        auto it = pending.find(std::string(depName));
        if (it == pending.end()) {
            throw TrapError("linker error: unresolved module '" + std::string(depName) + "'");
        }
        CompiledModule m = std::move(it->second);
        pending.erase(it);
        return m;
    };

    for (const auto& modName : order) {
        auto it = pending.find(modName);
        if (it == pending.end()) continue; // already instantiated as a dependency
        CompiledModule m = std::move(it->second);
        pending.erase(it);
        instantiateWithResolver(modName, std::move(m), resolver);
    }
}

bool Runtime::hasInstance(std::string_view name) const noexcept {
    return instancesByName_.count(std::string(name)) != 0;
}

bool Runtime::hasLinkedFunc(std::string_view modName, std::string_view fieldName) const noexcept {
    return findLinkedFunc(linkedFuncs_, modName, fieldName) != linkedFuncs_.end();
}

LinkedInstance& Runtime::instance(std::string_view name) {
    auto it = instancesByName_.find(std::string(name));
    if (it == instancesByName_.end()) {
        throw TrapError("unknown module instance '" + std::string(name) + "'");
    }
    return *it->second;
}

std::vector<TypedValue> Runtime::invoke(std::string_view modName,
                                        std::string_view exportName,
                                        const std::vector<TypedValue>& args) {
    return instance(modName).invoke(exportName, args);
}

std::vector<TypedValue> Runtime::invokeFuncRef(FuncRef fref,
                                               const std::vector<TypedValue>& args) {
    if (fref == kNullFuncRef || fref >= funcTable_.size()) {
        throw TrapError("invalid funcref " + std::to_string(fref));
    }
    const FuncEntry& entry = funcTable_[fref];
    if (args.size() != entry.sig.params.size()) {
        throw TrapError("argument count mismatch: expected " + std::to_string(entry.sig.params.size()) +
                        ", got " + std::to_string(args.size()));
    }
    for (size_t i = 0; i < args.size(); ++i) {
        if (args[i].type != entry.sig.params[i]) {
            throw TrapError(std::string("argument ") + std::to_string(i) + " type mismatch: expected " +
                            valTypeName(entry.sig.params[i]) + ", got " + valTypeName(args[i].type));
        }
    }

    if (entry.kind == FuncEntry::Kind::Host) {
        return entry.hostFn(mem_, args);
    }

    for (size_t i = 0; i < args.size(); ++i) {
        stack_[i] = args[i].val;
    }

    if (jitEnabled_ && isJitSupported()) {
        if (!executeGuestJit(entry.inst, entry.definedFuncIdx, stack_.data(), 0)) {
            executeGuest(entry.inst, entry.definedFuncIdx, stack_.data());
        }
    } else {
        executeGuest(entry.inst, entry.definedFuncIdx, stack_.data());
    }

    std::vector<TypedValue> results;
    results.reserve(entry.sig.results.size());
    for (size_t i = 0; i < entry.sig.results.size(); ++i) {
        results.push_back(TypedValue{entry.sig.results[i], stack_[i]});
    }
    return results;
}

void Runtime::callHostEntry(const FuncEntry& entry, Slot*& sp, Slot* stackEnd) {
    const size_t nParams  = entry.sig.params.size();
    const size_t nResults = entry.sig.results.size();
    Slot* argStart = sp - nParams;

    std::vector<TypedValue> hostArgs;
    hostArgs.reserve(nParams);
    for (size_t i = 0; i < nParams; ++i) {
        hostArgs.push_back(TypedValue{entry.sig.params[i], argStart[i]});
    }

    std::vector<TypedValue> hostRes = entry.hostFn(mem_, hostArgs);
    if (hostRes.size() != nResults) {
        throw TrapError("host function returned wrong arity");
    }
    if (argStart + nResults > stackEnd) {
        throw TrapError("operand stack overflow");
    }
    for (size_t i = 0; i < nResults; ++i) {
        argStart[i] = hostRes[i].val;
    }
    sp = argStart + nResults;
}

struct JitRuntimeBridge {
    static int callTarget(JitContext* ctx, FuncRef targetRef, const FuncType* expectedSig, Slot* sp) {
        try {
            Runtime* rt = ctx->rt;
            if (targetRef == kNullFuncRef || targetRef >= rt->funcTable_.size()) {
                throw TrapError("call_ref: null or invalid funcref " + std::to_string(targetRef));
            }
            const Runtime::FuncEntry& entry = rt->funcTable_[targetRef];
            if (expectedSig && entry.sig != *expectedSig) {
                throw TrapError("call_ref: indirect call signature mismatch");
            }
            if (entry.kind == Runtime::FuncEntry::Kind::Host) {
                Slot* curSp = sp;
                rt->callHostEntry(entry, curSp, ctx->stackEnd);
                ctx->syncMemory();
                return 0;
            }
            if (ctx->callDepth + 1 >= ctx->maxCallDepth) {
                throw TrapError("call stack exhausted");
            }
            Slot* calleeLocals = sp - entry.sig.params.size();
            if (!rt->executeGuestJit(entry.inst, entry.definedFuncIdx, calleeLocals, ctx->callDepth + 1)) {
                rt->executeGuest(entry.inst, entry.definedFuncIdx, calleeLocals);
            }
            ctx->syncMemory();
            return 0;
        } catch (...) {
            ctx->pendingTrap = std::current_exception();
            return 1;
        }
    }

    static int callImport(JitContext* ctx, uint32_t importIdx, Slot* sp) {
        FuncRef targetRef = ctx->inst->importTargets_[importIdx];
        return callTarget(ctx, targetRef, nullptr, sp);
    }

    static int callRef(JitContext* ctx, uint32_t typeIdx, Slot* sp) {
        Slot* refSlot = sp - 1;
        FuncRef fref  = refSlot->funcref;
        const FuncType& expected = ctx->inst->mod_->types[typeIdx];
        return callTarget(ctx, fref, &expected, refSlot);
    }

    static int callLocalInterp(JitContext* ctx, uint32_t definedFuncIdx, Slot* calleeLocals) {
        try {
            ctx->rt->executeGuest(ctx->inst, definedFuncIdx, calleeLocals);
            ctx->syncMemory();
            return 0;
        } catch (...) {
            ctx->pendingTrap = std::current_exception();
            return 1;
        }
    }

    static int memAlloc(JitContext* ctx, uint32_t size, HandleId* out) {
        try {
            *out = ctx->mem->alloc(size);
            ctx->syncMemory();
            return 0;
        } catch (...) { ctx->pendingTrap = std::current_exception(); return 1; }
    }
    static int memFree(JitContext* ctx, HandleId h) {
        try {
            ctx->mem->free(h);
            ctx->syncMemory();
            return 0;
        } catch (...) { ctx->pendingTrap = std::current_exception(); return 1; }
    }
    static int memFrameAlloc(JitContext* ctx, uint32_t size, HandleId* out) {
        try {
            *out = ctx->mem->allocFrame(size);
            ctx->syncMemory();
            return 0;
        } catch (...) { ctx->pendingTrap = std::current_exception(); return 1; }
    }
    static int memFrameFree(JitContext* ctx, HandleId h) {
        try {
            ctx->mem->freeFrame(h);
            ctx->syncMemory();
            return 0;
        } catch (...) { ctx->pendingTrap = std::current_exception(); return 1; }
    }
    static int memRealloc(JitContext* ctx, HandleId h, uint32_t newSize, HandleId* out) {
        try {
            *out = ctx->mem->realloc(h, newSize);
            ctx->syncMemory();
            return 0;
        } catch (...) { ctx->pendingTrap = std::current_exception(); return 1; }
    }
    static int memLen(JitContext* ctx, HandleId h, uint32_t* out) {
        try {
            *out = ctx->mem->byteLen(h);
            return 0;
        } catch (...) { ctx->pendingTrap = std::current_exception(); return 1; }
    }
    static int memCopy(JitContext* ctx, HandleId dst, uint32_t dstOff, HandleId src, uint32_t srcOff, uint32_t len) {
        try {
            ctx->mem->copy(dst, dstOff, src, srcOff, len);
            return 0;
        } catch (...) { ctx->pendingTrap = std::current_exception(); return 1; }
    }
    static int memFill(JitContext* ctx, HandleId dst, uint32_t dstOff, uint8_t val, uint32_t len) {
        try {
            ctx->mem->fill(dst, dstOff, val, len);
            return 0;
        } catch (...) { ctx->pendingTrap = std::current_exception(); return 1; }
    }
    static int memCmp(JitContext* ctx, HandleId a, uint32_t aOff, HandleId b, uint32_t bOff, uint32_t len, int32_t* out) {
        try {
            *out = ctx->mem->cmp(a, aOff, b, bOff, len);
            return 0;
        } catch (...) { ctx->pendingTrap = std::current_exception(); return 1; }
    }
    static int trapMemRead(JitContext* ctx, HandleId h, uint32_t off, uint32_t len) {
        try {
            (void)ctx->mem->checkedReadPtr(h, off, len);
            throw TrapError("memory trap: read check failed");
        } catch (...) { ctx->pendingTrap = std::current_exception(); return 1; }
    }
    static int trapMemWrite(JitContext* ctx, HandleId h, uint32_t off, uint32_t len) {
        try {
            (void)ctx->mem->checkedWritePtr(h, off, len);
            throw TrapError("memory trap: write check failed");
        } catch (...) { ctx->pendingTrap = std::current_exception(); return 1; }
    }
    static int trapMsg(JitContext* ctx, const char* msg) {
        ctx->pendingTrap = std::make_exception_ptr(TrapError(msg));
        return 1;
    }
    static uint32_t popcnt32(uint32_t x) { return static_cast<uint32_t>(std::popcount(x)); }
    static uint64_t popcnt64(uint64_t x) { return static_cast<uint64_t>(std::popcount(x)); }
};

static const JitHelpers kJitHelpers = {
    &JitRuntimeBridge::callImport,
    &JitRuntimeBridge::callRef,
    &JitRuntimeBridge::callLocalInterp,
    &JitRuntimeBridge::memAlloc,
    &JitRuntimeBridge::memFree,
    &JitRuntimeBridge::memFrameAlloc,
    &JitRuntimeBridge::memFrameFree,
    &JitRuntimeBridge::memRealloc,
    &JitRuntimeBridge::memLen,
    &JitRuntimeBridge::memCopy,
    &JitRuntimeBridge::memFill,
    &JitRuntimeBridge::memCmp,
    &JitRuntimeBridge::trapMemRead,
    &JitRuntimeBridge::trapMemWrite,
    &JitRuntimeBridge::trapMsg,
    &JitRuntimeBridge::popcnt32,
    &JitRuntimeBridge::popcnt64,
};

void Runtime::ensureJitCompiled(LinkedInstance* inst) {
    if (!inst->jitCompiled_) {
        inst->jitCode_     = compileModuleJit(*inst->mod_);
        inst->jitCompiled_ = true;
    }
}

size_t Runtime::jitCompiledFuncCount(std::string_view modName) {
    LinkedInstance& inst = instance(modName);
    ensureJitCompiled(&inst);
    return inst.jitCode_.compiledCount;
}

bool Runtime::executeGuestJit(LinkedInstance* inst,
                              uint32_t definedFuncIdx,
                              Slot* argBase,
                              uint32_t callDepth) {
    ensureJitCompiled(inst);
    if (definedFuncIdx >= inst->jitCode_.funcs.size()) return false;
    JitFuncPtr fnPtr = inst->jitCode_.funcs[definedFuncIdx];
    if (!fnPtr) return false;

    JitContext ctx;
    ctx.mem            = &mem_;
    ctx.rt             = this;
    ctx.inst           = inst;
    ctx.globalsPtr     = inst->globals_.data();
    ctx.dataHandlesPtr = inst->dataHandles_.data();
    ctx.funcRefsPtr    = inst->funcRefs_.data();
    ctx.jitFuncsPtr    = inst->jitCode_.funcs.data();
    ctx.helpers        = &kJitHelpers;
    ctx.stackEnd       = stack_.data() + stack_.size();
    ctx.callDepth      = callDepth;
    ctx.maxCallDepth   = static_cast<uint32_t>(kMaxCallDepth);
    ctx.syncMemory();

    int rc = fnPtr(&ctx, argBase);
    if (rc != 0) {
        if (ctx.pendingTrap) {
            std::rethrow_exception(ctx.pendingTrap);
        }
        throw TrapError("JIT execution trap");
    }
    return true;
}

#if defined(__GNUC__) || defined(__clang__)
#define OPTRICH_RT_COMPUTED_GOTO 1
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wpedantic"
#else
#define OPTRICH_RT_COMPUTED_GOTO 0
#endif

void Runtime::executeGuest(LinkedInstance* startInst, uint32_t definedFuncIdx, Slot* argBase) {
    LinkedInstance* inst = startInst;
    const CompiledFunc* allFuncs    = inst->mod_->funcs.data();
    Slot*               globals     = inst->globals_.data();
    const HandleId*     dataHandles = inst->dataHandles_.data();
    const FuncRef*      localRefs   = inst->funcRefs_.data();
    const FuncRef*      importRefs  = inst->importTargets_.data();

    const CompiledFunc* fn = &allFuncs[definedFuncIdx];
    Slot* stackEnd = stack_.data() + stack_.size();
    if (argBase + fn->localCount + fn->maxStack > stackEnd) {
        throw TrapError("operand stack overflow");
    }

    Slot* locals = argBase;
    for (uint32_t i = fn->paramCount; i < fn->localCount; ++i) {
        locals[i].u64 = 0;
    }
    Slot* sp = locals + fn->localCount;
    const Instr* pc = fn->code.data();
    size_t frameDepth = 0;

    MemoryStore& mem = mem_;
    const Block* blocks       = mem.blocksData();
    const uint8_t* blockFlags = mem.blockFlagsData();
    uint32_t blockCount       = mem.blocksCount();
    const FuncEntry* funcTable = funcTable_.data();
    const size_t funcTableSize = funcTable_.size();

#define REFRESH_MEM_CACHE() do { \
    blocks     = mem.blocksData(); \
    blockFlags = mem.blockFlagsData(); \
    blockCount = mem.blocksCount(); \
} while (0)

    auto bindInstance = [&](LinkedInstance* nextInst) {
        inst        = nextInst;
        allFuncs    = inst->mod_->funcs.data();
        globals     = inst->globals_.data();
        dataHandles = inst->dataHandles_.data();
        localRefs   = inst->funcRefs_.data();
        importRefs  = inst->importTargets_.data();
    };

    Instr ins{};

#if OPTRICH_RT_COMPUTED_GOTO
    static const void* const kDispatch[static_cast<size_t>(Op::Count_)] = {
        &&L_Nop,
        &&L_Unreachable,
        &&L_Jump,
        &&L_JumpIfZero,
        &&L_JumpIfNonZero,
        &&L_Br,
        &&L_BrIf,
        &&L_BrTable,
        &&L_Return,
        &&L_CallLocal,
        &&L_CallImport,
        &&L_CallRef,

        &&L_Drop,
        &&L_Select,

        &&L_I32Const,
        &&L_I64Const,
        &&L_F32Const,
        &&L_F64Const,
        &&L_HandleNull,
        &&L_RefNullFunc,
        &&L_RefFunc,
        &&L_RefIsNull,

        &&L_LocalGet,
        &&L_LocalSet,
        &&L_LocalTee,
        &&L_GlobalGet,
        &&L_GlobalSet,

        &&L_I32Eqz,
        &&L_I32Eq, &&L_I32Ne, &&L_I32LtS, &&L_I32LtU, &&L_I32GtS, &&L_I32GtU,
        &&L_I32LeS, &&L_I32LeU, &&L_I32GeS, &&L_I32GeU,
        &&L_I32Clz, &&L_I32Ctz, &&L_I32Popcnt,
        &&L_I32Add, &&L_I32Sub, &&L_I32Mul, &&L_I32DivS, &&L_I32DivU, &&L_I32RemS, &&L_I32RemU,
        &&L_I32And, &&L_I32Or, &&L_I32Xor, &&L_I32Shl, &&L_I32ShrS, &&L_I32ShrU, &&L_I32Rotl, &&L_I32Rotr,

        &&L_I64Eqz,
        &&L_I64Eq, &&L_I64Ne, &&L_I64LtS, &&L_I64LtU, &&L_I64GtS, &&L_I64GtU,
        &&L_I64LeS, &&L_I64LeU, &&L_I64GeS, &&L_I64GeU,
        &&L_I64Clz, &&L_I64Ctz, &&L_I64Popcnt,
        &&L_I64Add, &&L_I64Sub, &&L_I64Mul, &&L_I64DivS, &&L_I64DivU, &&L_I64RemS, &&L_I64RemU,
        &&L_I64And, &&L_I64Or, &&L_I64Xor, &&L_I64Shl, &&L_I64ShrS, &&L_I64ShrU, &&L_I64Rotl, &&L_I64Rotr,

        &&L_F32Eq, &&L_F32Ne, &&L_F32Lt, &&L_F32Gt, &&L_F32Le, &&L_F32Ge,
        &&L_F32Abs, &&L_F32Neg, &&L_F32Ceil, &&L_F32Floor, &&L_F32Trunc, &&L_F32Nearest, &&L_F32Sqrt,
        &&L_F32Add, &&L_F32Sub, &&L_F32Mul, &&L_F32Div, &&L_F32Min, &&L_F32Max, &&L_F32Copysign,

        &&L_F64Eq, &&L_F64Ne, &&L_F64Lt, &&L_F64Gt, &&L_F64Le, &&L_F64Ge,
        &&L_F64Abs, &&L_F64Neg, &&L_F64Ceil, &&L_F64Floor, &&L_F64Trunc, &&L_F64Nearest, &&L_F64Sqrt,
        &&L_F64Add, &&L_F64Sub, &&L_F64Mul, &&L_F64Div, &&L_F64Min, &&L_F64Max, &&L_F64Copysign,

        &&L_I32WrapI64,
        &&L_I64ExtendI32S, &&L_I64ExtendI32U,
        &&L_I32Extend8S, &&L_I32Extend16S,
        &&L_I64Extend8S, &&L_I64Extend16S, &&L_I64Extend32S,
        &&L_I32TruncF32S, &&L_I32TruncF32U, &&L_I32TruncF64S, &&L_I32TruncF64U,
        &&L_I64TruncF32S, &&L_I64TruncF32U, &&L_I64TruncF64S, &&L_I64TruncF64U,
        &&L_I32TruncSatF32S, &&L_I32TruncSatF32U, &&L_I32TruncSatF64S, &&L_I32TruncSatF64U,
        &&L_I64TruncSatF32S, &&L_I64TruncSatF32U, &&L_I64TruncSatF64S, &&L_I64TruncSatF64U,
        &&L_F32ConvertI32S, &&L_F32ConvertI32U, &&L_F32ConvertI64S, &&L_F32ConvertI64U,
        &&L_F32DemoteF64,
        &&L_F64ConvertI32S, &&L_F64ConvertI32U, &&L_F64ConvertI64S, &&L_F64ConvertI64U,
        &&L_F64PromoteF32,
        &&L_I32ReinterpretF32, &&L_I64ReinterpretF64, &&L_F32ReinterpretI32, &&L_F64ReinterpretI64,
        &&L_HandleToI32, &&L_HandleFromI32, &&L_FuncRefToI32, &&L_FuncRefFromI32,

        &&L_MemAlloc, &&L_MemFree, &&L_MemFrameAlloc, &&L_MemFrameFree, &&L_MemRealloc, &&L_MemLen, &&L_MemIsNull, &&L_MemEq, &&L_MemData,
        &&L_MemReadU8, &&L_MemReadI8, &&L_MemReadU16, &&L_MemReadI16,
        &&L_MemReadI32, &&L_MemReadI64, &&L_MemReadPtr,
        &&L_MemWriteU8, &&L_MemWriteU16,
        &&L_MemWriteI32, &&L_MemWriteI64, &&L_MemWritePtr,
        &&L_MemCopy, &&L_MemFill, &&L_MemCmp,

        &&L_PtrAdd, &&L_PtrAlloc, &&L_PtrFree, &&L_PtrFrameAlloc, &&L_PtrFrameFree,
        &&L_PtrRealloc, &&L_PtrLen, &&L_PtrData,
        &&L_PtrReadU8, &&L_PtrReadI8, &&L_PtrReadU16, &&L_PtrReadI16,
        &&L_PtrReadI32, &&L_PtrReadI64,
        &&L_PtrWriteU8, &&L_PtrWriteU16,
        &&L_PtrWriteI32, &&L_PtrWriteI64,
        &&L_PtrCopy, &&L_PtrFill, &&L_PtrCmp,

        &&L_LocalIncI32,
        &&L_LocalMove,
        &&L_LocalSetConstI32,
        &&L_LocalGetAddI32,
        &&L_LocalGetConstAddI32,
        &&L_LocalGetLocalLtS,
        &&L_LocalGetLocalGtS,
        &&L_LocalGetConstLtS,
        &&L_LocalMemReadI32,
        &&L_LocalMemReadI32Imm,
        &&L_LocalMemReadI64,
        &&L_LocalMemReadI64Imm,
        &&L_LocalMemReadU8,
        &&L_LocalMemReadPtr,
        &&L_LocalMemReadPtrImm,
        &&L_LocalMemReadI32ToLocal,
        &&L_LocalMemReadI32ImmToLocal,
        &&L_LocalMemReadI64ImmToLocal,
        &&L_LocalMemReadU8ToLocal,
        &&L_LocalMemWriteI32,
        &&L_LocalMemWriteI32Imm,
        &&L_LocalMemWriteI64Imm,
        &&L_LocalMemWriteU8Imm,
        &&L_LocalPtrReadI32,
        &&L_LocalPtrReadI32Imm,
        &&L_LocalPtrReadI64,
        &&L_LocalPtrReadI64Imm,
        &&L_LocalPtrReadU8,
        &&L_LocalPtrReadU8Imm,
        &&L_LocalPtrReadI32ToLocal,
        &&L_LocalPtrReadI32ImmToLocal,
        &&L_LocalPtrReadI64ImmToLocal,
        &&L_LocalPtrReadU8ToLocal,
        &&L_LocalPtrWriteI32Imm,
        &&L_LocalPtrWriteI64Imm,
        &&L_LocalPtrWriteU8Imm,
        &&L_LocalPtrAddImm,
        &&L_JumpIfLocalGeSmallC,
        &&L_JumpIfLocalGeLocalS,
        &&L_JumpIfLocalGeLocalU,
        &&L_I32AddC,
        &&L_I32SubC,
        &&L_I32MulC,
        &&L_I32ShrUC,
    };

#define DISPATCH() do { ins = *pc++; goto *kDispatch[static_cast<size_t>(ins.op)]; } while (0)
#define CASE(name) L_##name:
#else
#define DISPATCH() continue
#define CASE(name) case Op::name:
#endif

    auto doBranch = [&](const BranchInfo& bi) {
        if (bi.dropCount > 0) {
            Slot* dst = sp - bi.arity - bi.dropCount;
            Slot* src = sp - bi.arity;
            for (uint32_t k = 0; k < bi.arity; ++k) {
                dst[k] = src[k];
            }
            sp -= bi.dropCount;
        }
        pc = fn->code.data() + bi.targetPc;
    };

#if OPTRICH_RT_COMPUTED_GOTO
    DISPATCH();
#else
    for (;;) {
        ins = *pc++;
        switch (ins.op) {
#endif

    // ---- Control Flow ----
    CASE(Nop) { DISPATCH(); }

    CASE(Unreachable) {
        throw TrapError("unreachable executed");
    }

    CASE(Jump) {
        pc = fn->code.data() + ins.b;
        DISPATCH();
    }

    CASE(JumpIfZero) {
        int32_t c = (--sp)->i32;
        if (c == 0) pc = fn->code.data() + ins.b;
        DISPATCH();
    }

    CASE(JumpIfNonZero) {
        int32_t c = (--sp)->i32;
        if (c != 0) pc = fn->code.data() + ins.b;
        DISPATCH();
    }

    CASE(Br) {
        doBranch(fn->branches[ins.b]);
        DISPATCH();
    }

    CASE(BrIf) {
        int32_t c = (--sp)->i32;
        if (c != 0) doBranch(fn->branches[ins.b]);
        DISPATCH();
    }

    CASE(BrTable) {
        uint32_t idx = (--sp)->u32;
        const BrTableInfo& tbl = fn->brTables[ins.b];
        uint32_t bi = (idx < tbl.branchIndices.size()) ? tbl.branchIndices[idx] : tbl.defaultBranchIdx;
        doBranch(fn->branches[bi]);
        DISPATCH();
    }

    CASE(Return) {
        const uint32_t resCount = fn->resultCount;
        Slot* resSrc = sp - resCount;
        for (uint32_t k = 0; k < resCount; ++k) {
            locals[k] = resSrc[k];
        }
        sp = locals + resCount;
        if (frameDepth == 0) {
            return;
        }
        const CallFrame& cf = frames_[--frameDepth];
        if (cf.inst != inst) {
            bindInstance(cf.inst);
        }
        fn     = cf.fn;
        pc     = cf.pc;
        locals = cf.locals;
        DISPATCH();
    }

    CASE(CallLocal) {
        if (frameDepth >= kMaxCallDepth) [[unlikely]] {
            throw TrapError("call stack overflow");
        }
        const CompiledFunc* callee = &allFuncs[ins.b];
        Slot* calleeLocals = sp - callee->paramCount;
        if (calleeLocals + callee->localCount + callee->maxStack > stackEnd) [[unlikely]] {
            throw TrapError("operand stack overflow");
        }
        frames_[frameDepth++] = CallFrame{inst, fn, pc, locals};
        for (uint32_t i = callee->paramCount; i < callee->localCount; ++i) {
            calleeLocals[i].u64 = 0;
        }
        fn     = callee;
        locals = calleeLocals;
        sp     = calleeLocals + callee->localCount;
        pc     = callee->code.data();
        DISPATCH();
    }

    // Direct cross-module call (zero host boxing) or host import call
    CASE(CallImport) {
        const FuncEntry& entry = funcTable[importRefs[ins.b]];
        if (entry.kind == FuncEntry::Kind::Host) {
            callHostEntry(entry, sp, stackEnd);
            REFRESH_MEM_CACHE();
            DISPATCH();
        }
        if (frameDepth >= kMaxCallDepth) [[unlikely]] {
            throw TrapError("call stack overflow");
        }
        LinkedInstance* calleeInst = entry.inst;
        const CompiledFunc* callee = &calleeInst->mod_->funcs[entry.definedFuncIdx];
        Slot* calleeLocals = sp - callee->paramCount;
        if (calleeLocals + callee->localCount + callee->maxStack > stackEnd) [[unlikely]] {
            throw TrapError("operand stack overflow");
        }
        frames_[frameDepth++] = CallFrame{inst, fn, pc, locals};
        if (calleeInst != inst) {
            bindInstance(calleeInst);
        }
        for (uint32_t i = callee->paramCount; i < callee->localCount; ++i) {
            calleeLocals[i].u64 = 0;
        }
        fn     = callee;
        locals = calleeLocals;
        sp     = calleeLocals + callee->localCount;
        pc     = callee->code.data();
        DISPATCH();
    }

    // Cross-module or intra-module indirect call via flat runtime FuncRef table
    CASE(CallRef) {
        FuncRef fref = (--sp)->funcref;
        if (fref == kNullFuncRef) [[unlikely]] {
            throw TrapError("call_ref trap: null function reference");
        }
        if (fref >= funcTableSize) [[unlikely]] {
            throw TrapError("call_ref trap: invalid funcref " + std::to_string(fref));
        }
        const FuncEntry& entry = funcTable[fref];
        if (entry.sig != inst->mod_->types[ins.b]) [[unlikely]] {
            throw TrapError("call_ref trap: signature mismatch");
        }
        if (entry.kind == FuncEntry::Kind::Host) {
            callHostEntry(entry, sp, stackEnd);
            REFRESH_MEM_CACHE();
            DISPATCH();
        }
        if (frameDepth >= kMaxCallDepth) [[unlikely]] {
            throw TrapError("call stack overflow");
        }
        LinkedInstance* calleeInst = entry.inst;
        const CompiledFunc* callee = &calleeInst->mod_->funcs[entry.definedFuncIdx];
        Slot* calleeLocals = sp - callee->paramCount;
        if (calleeLocals + callee->localCount + callee->maxStack > stackEnd) [[unlikely]] {
            throw TrapError("operand stack overflow");
        }
        frames_[frameDepth++] = CallFrame{inst, fn, pc, locals};
        if (calleeInst != inst) {
            bindInstance(calleeInst);
        }
        for (uint32_t i = callee->paramCount; i < callee->localCount; ++i) {
            calleeLocals[i].u64 = 0;
        }
        fn     = callee;
        locals = calleeLocals;
        sp     = calleeLocals + callee->localCount;
        pc     = callee->code.data();
        DISPATCH();
    }

    // ---- Parametric ----
    CASE(Drop) { --sp; DISPATCH(); }

    CASE(Select) {
        int32_t c = (--sp)->i32;
        Slot b = *--sp;
        if (c == 0) sp[-1] = b;
        DISPATCH();
    }

    // ---- Constants & Refs ----
    CASE(I32Const)    { (sp++)->u32 = ins.b; DISPATCH(); }
    CASE(I64Const)    { (sp++)->u64 = fn->constPool[ins.b]; DISPATCH(); }
    CASE(F32Const)    { (sp++)->u32 = ins.b; DISPATCH(); }
    CASE(F64Const)    { (sp++)->u64 = fn->constPool[ins.b]; DISPATCH(); }
    CASE(HandleNull)  { (sp++)->handle = kNullHandle; DISPATCH(); }
    CASE(RefNullFunc) { (sp++)->funcref = kNullFuncRef; DISPATCH(); }
    CASE(RefFunc)     { (sp++)->funcref = localRefs[ins.b]; DISPATCH(); }
    CASE(RefIsNull)   { sp[-1].i32 = (sp[-1].funcref == kNullFuncRef) ? 1 : 0; DISPATCH(); }

    // ---- Locals & Globals ----
    CASE(LocalGet)  { *sp++ = locals[ins.b]; DISPATCH(); }
    CASE(LocalSet)  { locals[ins.b] = *--sp; DISPATCH(); }
    CASE(LocalTee)  { locals[ins.b] = sp[-1]; DISPATCH(); }
    CASE(GlobalGet) { *sp++ = globals[ins.b]; DISPATCH(); }
    CASE(GlobalSet) { globals[ins.b] = *--sp; DISPATCH(); }

    // ---- i32 ----
    CASE(I32Eqz)    { sp[-1].i32 = (sp[-1].i32 == 0) ? 1 : 0; DISPATCH(); }
    CASE(I32Eq)     { --sp; sp[-1].i32 = (sp[-1].i32 == sp[0].i32); DISPATCH(); }
    CASE(I32Ne)     { --sp; sp[-1].i32 = (sp[-1].i32 != sp[0].i32); DISPATCH(); }
    CASE(I32LtS)    { --sp; sp[-1].i32 = (sp[-1].i32 <  sp[0].i32); DISPATCH(); }
    CASE(I32LtU)    { --sp; sp[-1].i32 = (sp[-1].u32 <  sp[0].u32); DISPATCH(); }
    CASE(I32GtS)    { --sp; sp[-1].i32 = (sp[-1].i32 >  sp[0].i32); DISPATCH(); }
    CASE(I32GtU)    { --sp; sp[-1].i32 = (sp[-1].u32 >  sp[0].u32); DISPATCH(); }
    CASE(I32LeS)    { --sp; sp[-1].i32 = (sp[-1].i32 <= sp[0].i32); DISPATCH(); }
    CASE(I32LeU)    { --sp; sp[-1].i32 = (sp[-1].u32 <= sp[0].u32); DISPATCH(); }
    CASE(I32GeS)    { --sp; sp[-1].i32 = (sp[-1].i32 >= sp[0].i32); DISPATCH(); }
    CASE(I32GeU)    { --sp; sp[-1].i32 = (sp[-1].u32 >= sp[0].u32); DISPATCH(); }
    CASE(I32Clz)    { sp[-1].i32 = std::countl_zero(sp[-1].u32); DISPATCH(); }
    CASE(I32Ctz)    { sp[-1].i32 = std::countr_zero(sp[-1].u32); DISPATCH(); }
    CASE(I32Popcnt) { sp[-1].i32 = std::popcount(sp[-1].u32); DISPATCH(); }
    CASE(I32Add)    { --sp; sp[-1].u32 = sp[-1].u32 + sp[0].u32; DISPATCH(); }
    CASE(I32Sub)    { --sp; sp[-1].u32 = sp[-1].u32 - sp[0].u32; DISPATCH(); }
    CASE(I32Mul)    { --sp; sp[-1].u32 = sp[-1].u32 * sp[0].u32; DISPATCH(); }
    CASE(I32DivS) {
        --sp;
        int32_t a = sp[-1].i32, b = sp[0].i32;
        if (b == 0) throw TrapError("integer divide by zero");
        if (a == std::numeric_limits<int32_t>::min() && b == -1) throw TrapError("integer overflow");
        sp[-1].i32 = a / b;
        DISPATCH();
    }
    CASE(I32DivU) {
        --sp;
        if (sp[0].u32 == 0) throw TrapError("integer divide by zero");
        sp[-1].u32 = sp[-1].u32 / sp[0].u32;
        DISPATCH();
    }
    CASE(I32RemS) {
        --sp;
        int32_t a = sp[-1].i32, b = sp[0].i32;
        if (b == 0) throw TrapError("integer divide by zero");
        if (a == std::numeric_limits<int32_t>::min() && b == -1) sp[-1].i32 = 0;
        else sp[-1].i32 = a % b;
        DISPATCH();
    }
    CASE(I32RemU) {
        --sp;
        if (sp[0].u32 == 0) throw TrapError("integer divide by zero");
        sp[-1].u32 = sp[-1].u32 % sp[0].u32;
        DISPATCH();
    }
    CASE(I32And)  { --sp; sp[-1].u32 &= sp[0].u32; DISPATCH(); }
    CASE(I32Or)   { --sp; sp[-1].u32 |= sp[0].u32; DISPATCH(); }
    CASE(I32Xor)  { --sp; sp[-1].u32 ^= sp[0].u32; DISPATCH(); }
    CASE(I32Shl)  { --sp; sp[-1].u32 <<= (sp[0].u32 & 31u); DISPATCH(); }
    CASE(I32ShrS) { --sp; sp[-1].i32 >>= (sp[0].u32 & 31u); DISPATCH(); }
    CASE(I32ShrU) { --sp; sp[-1].u32 >>= (sp[0].u32 & 31u); DISPATCH(); }
    CASE(I32Rotl) { --sp; sp[-1].u32 = std::rotl(sp[-1].u32, static_cast<int>(sp[0].u32 & 31u)); DISPATCH(); }
    CASE(I32Rotr) { --sp; sp[-1].u32 = std::rotr(sp[-1].u32, static_cast<int>(sp[0].u32 & 31u)); DISPATCH(); }

    // ---- i64 ----
    CASE(I64Eqz)    { sp[-1].i32 = (sp[-1].i64 == 0) ? 1 : 0; DISPATCH(); }
    CASE(I64Eq)     { --sp; sp[-1].i32 = (sp[-1].i64 == sp[0].i64); DISPATCH(); }
    CASE(I64Ne)     { --sp; sp[-1].i32 = (sp[-1].i64 != sp[0].i64); DISPATCH(); }
    CASE(I64LtS)    { --sp; sp[-1].i32 = (sp[-1].i64 <  sp[0].i64); DISPATCH(); }
    CASE(I64LtU)    { --sp; sp[-1].i32 = (sp[-1].u64 <  sp[0].u64); DISPATCH(); }
    CASE(I64GtS)    { --sp; sp[-1].i32 = (sp[-1].i64 >  sp[0].i64); DISPATCH(); }
    CASE(I64GtU)    { --sp; sp[-1].i32 = (sp[-1].u64 >  sp[0].u64); DISPATCH(); }
    CASE(I64LeS)    { --sp; sp[-1].i32 = (sp[-1].i64 <= sp[0].i64); DISPATCH(); }
    CASE(I64LeU)    { --sp; sp[-1].i32 = (sp[-1].u64 <= sp[0].u64); DISPATCH(); }
    CASE(I64GeS)    { --sp; sp[-1].i32 = (sp[-1].i64 >= sp[0].i64); DISPATCH(); }
    CASE(I64GeU)    { --sp; sp[-1].i32 = (sp[-1].u64 >= sp[0].u64); DISPATCH(); }
    CASE(I64Clz)    { sp[-1].i64 = std::countl_zero(sp[-1].u64); DISPATCH(); }
    CASE(I64Ctz)    { sp[-1].i64 = std::countr_zero(sp[-1].u64); DISPATCH(); }
    CASE(I64Popcnt) { sp[-1].i64 = std::popcount(sp[-1].u64); DISPATCH(); }
    CASE(I64Add)    { --sp; sp[-1].u64 = sp[-1].u64 + sp[0].u64; DISPATCH(); }
    CASE(I64Sub)    { --sp; sp[-1].u64 = sp[-1].u64 - sp[0].u64; DISPATCH(); }
    CASE(I64Mul)    { --sp; sp[-1].u64 = sp[-1].u64 * sp[0].u64; DISPATCH(); }
    CASE(I64DivS) {
        --sp;
        int64_t a = sp[-1].i64, b = sp[0].i64;
        if (b == 0) throw TrapError("integer divide by zero");
        if (a == std::numeric_limits<int64_t>::min() && b == -1) throw TrapError("integer overflow");
        sp[-1].i64 = a / b;
        DISPATCH();
    }
    CASE(I64DivU) {
        --sp;
        if (sp[0].u64 == 0) throw TrapError("integer divide by zero");
        sp[-1].u64 = sp[-1].u64 / sp[0].u64;
        DISPATCH();
    }
    CASE(I64RemS) {
        --sp;
        int64_t a = sp[-1].i64, b = sp[0].i64;
        if (b == 0) throw TrapError("integer divide by zero");
        if (a == std::numeric_limits<int64_t>::min() && b == -1) sp[-1].i64 = 0;
        else sp[-1].i64 = a % b;
        DISPATCH();
    }
    CASE(I64RemU) {
        --sp;
        if (sp[0].u64 == 0) throw TrapError("integer divide by zero");
        sp[-1].u64 = sp[-1].u64 % sp[0].u64;
        DISPATCH();
    }
    CASE(I64And)  { --sp; sp[-1].u64 &= sp[0].u64; DISPATCH(); }
    CASE(I64Or)   { --sp; sp[-1].u64 |= sp[0].u64; DISPATCH(); }
    CASE(I64Xor)  { --sp; sp[-1].u64 ^= sp[0].u64; DISPATCH(); }
    CASE(I64Shl)  { --sp; sp[-1].u64 <<= (sp[0].u64 & 63u); DISPATCH(); }
    CASE(I64ShrS) { --sp; sp[-1].i64 >>= (sp[0].u64 & 63u); DISPATCH(); }
    CASE(I64ShrU) { --sp; sp[-1].u64 >>= (sp[0].u64 & 63u); DISPATCH(); }
    CASE(I64Rotl) { --sp; sp[-1].u64 = std::rotl(sp[-1].u64, static_cast<int>(sp[0].u64 & 63u)); DISPATCH(); }
    CASE(I64Rotr) { --sp; sp[-1].u64 = std::rotr(sp[-1].u64, static_cast<int>(sp[0].u64 & 63u)); DISPATCH(); }

    // ---- f32 ----
    CASE(F32Eq)       { --sp; sp[-1].i32 = (sp[-1].f32 == sp[0].f32); DISPATCH(); }
    CASE(F32Ne)       { --sp; sp[-1].i32 = (sp[-1].f32 != sp[0].f32); DISPATCH(); }
    CASE(F32Lt)       { --sp; sp[-1].i32 = (sp[-1].f32 <  sp[0].f32); DISPATCH(); }
    CASE(F32Gt)       { --sp; sp[-1].i32 = (sp[-1].f32 >  sp[0].f32); DISPATCH(); }
    CASE(F32Le)       { --sp; sp[-1].i32 = (sp[-1].f32 <= sp[0].f32); DISPATCH(); }
    CASE(F32Ge)       { --sp; sp[-1].i32 = (sp[-1].f32 >= sp[0].f32); DISPATCH(); }
    CASE(F32Abs)      { sp[-1].f32 = std::fabs(sp[-1].f32); DISPATCH(); }
    CASE(F32Neg)      { sp[-1].f32 = -sp[-1].f32; DISPATCH(); }
    CASE(F32Ceil)     { sp[-1].f32 = std::ceil(sp[-1].f32); DISPATCH(); }
    CASE(F32Floor)    { sp[-1].f32 = std::floor(sp[-1].f32); DISPATCH(); }
    CASE(F32Trunc)    { sp[-1].f32 = std::trunc(sp[-1].f32); DISPATCH(); }
    CASE(F32Nearest)  { sp[-1].f32 = wasmNearest(sp[-1].f32); DISPATCH(); }
    CASE(F32Sqrt)     { sp[-1].f32 = std::sqrt(sp[-1].f32); DISPATCH(); }
    CASE(F32Add)      { --sp; sp[-1].f32 = sp[-1].f32 + sp[0].f32; DISPATCH(); }
    CASE(F32Sub)      { --sp; sp[-1].f32 = sp[-1].f32 - sp[0].f32; DISPATCH(); }
    CASE(F32Mul)      { --sp; sp[-1].f32 = sp[-1].f32 * sp[0].f32; DISPATCH(); }
    CASE(F32Div)      { --sp; sp[-1].f32 = sp[-1].f32 / sp[0].f32; DISPATCH(); }
    CASE(F32Min)      { --sp; sp[-1].f32 = wasmMin(sp[-1].f32, sp[0].f32); DISPATCH(); }
    CASE(F32Max)      { --sp; sp[-1].f32 = wasmMax(sp[-1].f32, sp[0].f32); DISPATCH(); }
    CASE(F32Copysign) { --sp; sp[-1].f32 = std::copysign(sp[-1].f32, sp[0].f32); DISPATCH(); }

    // ---- f64 ----
    CASE(F64Eq)       { --sp; sp[-1].i32 = (sp[-1].f64 == sp[0].f64); DISPATCH(); }
    CASE(F64Ne)       { --sp; sp[-1].i32 = (sp[-1].f64 != sp[0].f64); DISPATCH(); }
    CASE(F64Lt)       { --sp; sp[-1].i32 = (sp[-1].f64 <  sp[0].f64); DISPATCH(); }
    CASE(F64Gt)       { --sp; sp[-1].i32 = (sp[-1].f64 >  sp[0].f64); DISPATCH(); }
    CASE(F64Le)       { --sp; sp[-1].i32 = (sp[-1].f64 <= sp[0].f64); DISPATCH(); }
    CASE(F64Ge)       { --sp; sp[-1].i32 = (sp[-1].f64 >= sp[0].f64); DISPATCH(); }
    CASE(F64Abs)      { sp[-1].f64 = std::fabs(sp[-1].f64); DISPATCH(); }
    CASE(F64Neg)      { sp[-1].f64 = -sp[-1].f64; DISPATCH(); }
    CASE(F64Ceil)     { sp[-1].f64 = std::ceil(sp[-1].f64); DISPATCH(); }
    CASE(F64Floor)    { sp[-1].f64 = std::floor(sp[-1].f64); DISPATCH(); }
    CASE(F64Trunc)    { sp[-1].f64 = std::trunc(sp[-1].f64); DISPATCH(); }
    CASE(F64Nearest)  { sp[-1].f64 = wasmNearest(sp[-1].f64); DISPATCH(); }
    CASE(F64Sqrt)     { sp[-1].f64 = std::sqrt(sp[-1].f64); DISPATCH(); }
    CASE(F64Add)      { --sp; sp[-1].f64 = sp[-1].f64 + sp[0].f64; DISPATCH(); }
    CASE(F64Sub)      { --sp; sp[-1].f64 = sp[-1].f64 - sp[0].f64; DISPATCH(); }
    CASE(F64Mul)      { --sp; sp[-1].f64 = sp[-1].f64 * sp[0].f64; DISPATCH(); }
    CASE(F64Div)      { --sp; sp[-1].f64 = sp[-1].f64 / sp[0].f64; DISPATCH(); }
    CASE(F64Min)      { --sp; sp[-1].f64 = wasmMin(sp[-1].f64, sp[0].f64); DISPATCH(); }
    CASE(F64Max)      { --sp; sp[-1].f64 = wasmMax(sp[-1].f64, sp[0].f64); DISPATCH(); }
    CASE(F64Copysign) { --sp; sp[-1].f64 = std::copysign(sp[-1].f64, sp[0].f64); DISPATCH(); }

    // ---- Conversions ----
    CASE(I32WrapI64)        { sp[-1].i32 = static_cast<int32_t>(sp[-1].i64); DISPATCH(); }
    CASE(I64ExtendI32S)     { sp[-1].i64 = static_cast<int64_t>(sp[-1].i32); DISPATCH(); }
    CASE(I64ExtendI32U)     { sp[-1].u64 = static_cast<uint64_t>(sp[-1].u32); DISPATCH(); }
    CASE(I32Extend8S)       { sp[-1].i32 = static_cast<int32_t>(static_cast<int8_t>(sp[-1].i32)); DISPATCH(); }
    CASE(I32Extend16S)      { sp[-1].i32 = static_cast<int32_t>(static_cast<int16_t>(sp[-1].i32)); DISPATCH(); }
    CASE(I64Extend8S)       { sp[-1].i64 = static_cast<int64_t>(static_cast<int8_t>(sp[-1].i64)); DISPATCH(); }
    CASE(I64Extend16S)      { sp[-1].i64 = static_cast<int64_t>(static_cast<int16_t>(sp[-1].i64)); DISPATCH(); }
    CASE(I64Extend32S)      { sp[-1].i64 = static_cast<int64_t>(static_cast<int32_t>(sp[-1].i64)); DISPATCH(); }
    CASE(I32TruncF32S)      { sp[-1].i32 = wasmTrunc<int32_t>(sp[-1].f32); DISPATCH(); }
    CASE(I32TruncF32U)      { sp[-1].u32 = wasmTrunc<uint32_t>(sp[-1].f32); DISPATCH(); }
    CASE(I32TruncF64S)      { sp[-1].i32 = wasmTrunc<int32_t>(sp[-1].f64); DISPATCH(); }
    CASE(I32TruncF64U)      { sp[-1].u32 = wasmTrunc<uint32_t>(sp[-1].f64); DISPATCH(); }
    CASE(I64TruncF32S)      { sp[-1].i64 = wasmTrunc<int64_t>(sp[-1].f32); DISPATCH(); }
    CASE(I64TruncF32U)      { sp[-1].u64 = wasmTrunc<uint64_t>(sp[-1].f32); DISPATCH(); }
    CASE(I64TruncF64S)      { sp[-1].i64 = wasmTrunc<int64_t>(sp[-1].f64); DISPATCH(); }
    CASE(I64TruncF64U)      { sp[-1].u64 = wasmTrunc<uint64_t>(sp[-1].f64); DISPATCH(); }
    CASE(I32TruncSatF32S)   { sp[-1].i32 = wasmTruncSat<int32_t>(sp[-1].f32); DISPATCH(); }
    CASE(I32TruncSatF32U)   { sp[-1].u32 = wasmTruncSat<uint32_t>(sp[-1].f32); DISPATCH(); }
    CASE(I32TruncSatF64S)   { sp[-1].i32 = wasmTruncSat<int32_t>(sp[-1].f64); DISPATCH(); }
    CASE(I32TruncSatF64U)   { sp[-1].u32 = wasmTruncSat<uint32_t>(sp[-1].f64); DISPATCH(); }
    CASE(I64TruncSatF32S)   { sp[-1].i64 = wasmTruncSat<int64_t>(sp[-1].f32); DISPATCH(); }
    CASE(I64TruncSatF32U)   { sp[-1].u64 = wasmTruncSat<uint64_t>(sp[-1].f32); DISPATCH(); }
    CASE(I64TruncSatF64S)   { sp[-1].i64 = wasmTruncSat<int64_t>(sp[-1].f64); DISPATCH(); }
    CASE(I64TruncSatF64U)   { sp[-1].u64 = wasmTruncSat<uint64_t>(sp[-1].f64); DISPATCH(); }
    CASE(F32ConvertI32S)    { sp[-1].f32 = static_cast<float>(sp[-1].i32); DISPATCH(); }
    CASE(F32ConvertI32U)    { sp[-1].f32 = static_cast<float>(sp[-1].u32); DISPATCH(); }
    CASE(F32ConvertI64S)    { sp[-1].f32 = static_cast<float>(sp[-1].i64); DISPATCH(); }
    CASE(F32ConvertI64U)    { sp[-1].f32 = static_cast<float>(sp[-1].u64); DISPATCH(); }
    CASE(F32DemoteF64)      { sp[-1].f32 = static_cast<float>(sp[-1].f64); DISPATCH(); }
    CASE(F64ConvertI32S)    { sp[-1].f64 = static_cast<double>(sp[-1].i32); DISPATCH(); }
    CASE(F64ConvertI32U)    { sp[-1].f64 = static_cast<double>(sp[-1].u32); DISPATCH(); }
    CASE(F64ConvertI64S)    { sp[-1].f64 = static_cast<double>(sp[-1].i64); DISPATCH(); }
    CASE(F64ConvertI64U)    { sp[-1].f64 = static_cast<double>(sp[-1].u64); DISPATCH(); }
    CASE(F64PromoteF32)     { sp[-1].f64 = static_cast<double>(sp[-1].f32); DISPATCH(); }
    CASE(I32ReinterpretF32) { DISPATCH(); }
    CASE(I64ReinterpretF64) { DISPATCH(); }
    CASE(F32ReinterpretI32) { DISPATCH(); }
    CASE(F64ReinterpretI64) { DISPATCH(); }
    CASE(HandleToI32)       { sp[-1].u64 = sp[-1].handle; DISPATCH(); }
    CASE(HandleFromI32)     { sp[-1].u64 = sp[-1].u32; DISPATCH(); }
    CASE(FuncRefToI32)      { sp[-1].u64 = sp[-1].funcref; DISPATCH(); }
    CASE(FuncRefFromI32)    { sp[-1].u64 = sp[-1].u32; DISPATCH(); }

    // ---- Optrich Memory Lifecycle & Queries ----
    CASE(MemAlloc)      { sp[-1].handle = mem.alloc(sp[-1].u32); REFRESH_MEM_CACHE(); DISPATCH(); }
    CASE(MemFree)       { mem.free((--sp)->handle); DISPATCH(); }
    CASE(MemFrameAlloc) { sp[-1].handle = mem.allocFrame(sp[-1].u32); REFRESH_MEM_CACHE(); DISPATCH(); }
    CASE(MemFrameFree)  { mem.freeFrame((--sp)->handle); DISPATCH(); }
    CASE(MemRealloc) { --sp; sp[-1].handle = mem.realloc(sp[-1].handle, sp[0].u32); DISPATCH(); }
    CASE(MemLen)     { sp[-1].u32 = mem.byteLen(sp[-1].handle); DISPATCH(); }
    CASE(MemIsNull)  { sp[-1].i32 = (sp[-1].handle == kNullHandle) ? 1 : 0; DISPATCH(); }
    CASE(MemEq)      { --sp; sp[-1].i32 = (sp[-1].handle == sp[0].handle) ? 1 : 0; DISPATCH(); }
    CASE(MemData)    { (sp++)->handle = dataHandles[ins.b]; DISPATCH(); }

    // ---- Typed Memory Loads ----
    CASE(MemReadU8)  { --sp; sp[-1].u32 = mem.readPodFast<uint8_t>(blocks, blockCount, sp[-1].handle, sp[0].u32); DISPATCH(); }
    CASE(MemReadI8)  { --sp; sp[-1].i32 = mem.readPodFast<int8_t>(blocks, blockCount, sp[-1].handle, sp[0].u32); DISPATCH(); }
    CASE(MemReadU16) { --sp; sp[-1].u32 = mem.readPodFast<uint16_t>(blocks, blockCount, sp[-1].handle, sp[0].u32); DISPATCH(); }
    CASE(MemReadI16) { --sp; sp[-1].i32 = mem.readPodFast<int16_t>(blocks, blockCount, sp[-1].handle, sp[0].u32); DISPATCH(); }
    CASE(MemReadI32) { --sp; sp[-1].i32 = mem.readPodFast<int32_t>(blocks, blockCount, sp[-1].handle, sp[0].u32); DISPATCH(); }
    CASE(MemReadI64) { --sp; sp[-1].i64 = mem.readPodFast<int64_t>(blocks, blockCount, sp[-1].handle, sp[0].u32); DISPATCH(); }
    CASE(MemReadPtr) {
        uint64_t packed = mem.readPodFast<uint64_t>(blocks, blockCount, sp[-2].handle, sp[-1].u32);
        sp[-2].handle = static_cast<HandleId>(packed >> 32);
        sp[-1].u32    = static_cast<uint32_t>(packed);
        DISPATCH();
    }

    // ---- Typed Memory Stores ----
    CASE(MemWriteU8)  { sp -= 3; mem.writePodFast<uint8_t>(blocks, blockFlags, blockCount, sp[0].handle, sp[1].u32, static_cast<uint8_t>(sp[2].u32)); DISPATCH(); }
    CASE(MemWriteU16) { sp -= 3; mem.writePodFast<uint16_t>(blocks, blockFlags, blockCount, sp[0].handle, sp[1].u32, static_cast<uint16_t>(sp[2].u32)); DISPATCH(); }
    CASE(MemWriteI32) { sp -= 3; mem.writePodFast<int32_t>(blocks, blockFlags, blockCount, sp[0].handle, sp[1].u32, sp[2].i32); DISPATCH(); }
    CASE(MemWriteI64) { sp -= 3; mem.writePodFast<int64_t>(blocks, blockFlags, blockCount, sp[0].handle, sp[1].u32, sp[2].i64); DISPATCH(); }
    CASE(MemWritePtr) {
        sp -= 4;
        uint64_t packed = (static_cast<uint64_t>(sp[2].handle) << 32) | static_cast<uint64_t>(sp[3].u32);
        mem.writePodFast<uint64_t>(blocks, blockFlags, blockCount, sp[0].handle, sp[1].u32, packed);
        DISPATCH();
    }

    // ---- Bulk Memory Ops ----
    CASE(MemCopy) {
        sp -= 5;
        mem.copy(sp[0].handle, sp[1].u32, sp[2].handle, sp[3].u32, sp[4].u32);
        DISPATCH();
    }
    CASE(MemFill) {
        sp -= 4;
        mem.fill(sp[0].handle, sp[1].u32, static_cast<uint8_t>(sp[2].u32), sp[3].u32);
        DISPATCH();
    }
    CASE(MemCmp) {
        sp -= 4;
        sp[-1].i32 = mem.cmp(sp[-1].handle, sp[0].u32, sp[1].handle, sp[2].u32, sp[3].u32);
        DISPATCH();
    }

    // ---- Packed i64 Pointer Ops ----
    CASE(PtrAdd) {
        --sp;
        uint64_t p = sp[-1].u64;
        sp[-1].u64 = (p & 0xFFFFFFFF00000000ULL) | static_cast<uint32_t>(static_cast<uint32_t>(p) + sp[0].u32);
        DISPATCH();
    }
    CASE(PtrAlloc) {
        sp[-1].u64 = static_cast<uint64_t>(mem.alloc(sp[-1].u32)) << 32;
        REFRESH_MEM_CACHE();
        DISPATCH();
    }
    CASE(PtrFree) {
        uint64_t p = (--sp)->u64;
        if (static_cast<uint32_t>(p) != 0) [[unlikely]] throw TrapError("ptr.free: non-zero pointer offset");
        mem.free(static_cast<HandleId>(p >> 32));
        DISPATCH();
    }
    CASE(PtrFrameAlloc) {
        sp[-1].u64 = static_cast<uint64_t>(mem.allocFrame(sp[-1].u32)) << 32;
        REFRESH_MEM_CACHE();
        DISPATCH();
    }
    CASE(PtrFrameFree) {
        uint64_t p = (--sp)->u64;
        if (static_cast<uint32_t>(p) != 0) [[unlikely]] throw TrapError("ptr.frame_free: non-zero pointer offset");
        mem.freeFrame(static_cast<HandleId>(p >> 32));
        DISPATCH();
    }
    CASE(PtrRealloc) {
        --sp;
        uint64_t p = sp[-1].u64;
        if (static_cast<uint32_t>(p) != 0) [[unlikely]] throw TrapError("ptr.realloc: non-zero pointer offset");
        sp[-1].u64 = static_cast<uint64_t>(mem.realloc(static_cast<HandleId>(p >> 32), sp[0].u32)) << 32;
        DISPATCH();
    }
    CASE(PtrLen) {
        sp[-1].u32 = mem.byteLen(static_cast<HandleId>(sp[-1].u64 >> 32));
        DISPATCH();
    }
    CASE(PtrData) {
        (sp++)->u64 = static_cast<uint64_t>(dataHandles[ins.b]) << 32;
        DISPATCH();
    }

    CASE(PtrReadU8)  { --sp; uint64_t p = sp[-1].u64; sp[-1].u32 = mem.readPodFast<uint8_t>(blocks, blockCount, static_cast<HandleId>(p >> 32), static_cast<uint32_t>(p) + sp[0].u32); DISPATCH(); }
    CASE(PtrReadI8)  { --sp; uint64_t p = sp[-1].u64; sp[-1].i32 = mem.readPodFast<int8_t>(blocks, blockCount, static_cast<HandleId>(p >> 32), static_cast<uint32_t>(p) + sp[0].u32); DISPATCH(); }
    CASE(PtrReadU16) { --sp; uint64_t p = sp[-1].u64; sp[-1].u32 = mem.readPodFast<uint16_t>(blocks, blockCount, static_cast<HandleId>(p >> 32), static_cast<uint32_t>(p) + sp[0].u32); DISPATCH(); }
    CASE(PtrReadI16) { --sp; uint64_t p = sp[-1].u64; sp[-1].i32 = mem.readPodFast<int16_t>(blocks, blockCount, static_cast<HandleId>(p >> 32), static_cast<uint32_t>(p) + sp[0].u32); DISPATCH(); }
    CASE(PtrReadI32) { --sp; uint64_t p = sp[-1].u64; sp[-1].i32 = mem.readPodFast<int32_t>(blocks, blockCount, static_cast<HandleId>(p >> 32), static_cast<uint32_t>(p) + sp[0].u32); DISPATCH(); }
    CASE(PtrReadI64) { --sp; uint64_t p = sp[-1].u64; sp[-1].i64 = mem.readPodFast<int64_t>(blocks, blockCount, static_cast<HandleId>(p >> 32), static_cast<uint32_t>(p) + sp[0].u32); DISPATCH(); }

    CASE(PtrWriteU8)  { sp -= 3; uint64_t p = sp[0].u64; mem.writePodFast<uint8_t>(blocks, blockFlags, blockCount, static_cast<HandleId>(p >> 32), static_cast<uint32_t>(p) + sp[1].u32, static_cast<uint8_t>(sp[2].u32)); DISPATCH(); }
    CASE(PtrWriteU16) { sp -= 3; uint64_t p = sp[0].u64; mem.writePodFast<uint16_t>(blocks, blockFlags, blockCount, static_cast<HandleId>(p >> 32), static_cast<uint32_t>(p) + sp[1].u32, static_cast<uint16_t>(sp[2].u32)); DISPATCH(); }
    CASE(PtrWriteI32) { sp -= 3; uint64_t p = sp[0].u64; mem.writePodFast<int32_t>(blocks, blockFlags, blockCount, static_cast<HandleId>(p >> 32), static_cast<uint32_t>(p) + sp[1].u32, sp[2].i32); DISPATCH(); }
    CASE(PtrWriteI64) { sp -= 3; uint64_t p = sp[0].u64; mem.writePodFast<int64_t>(blocks, blockFlags, blockCount, static_cast<HandleId>(p >> 32), static_cast<uint32_t>(p) + sp[1].u32, sp[2].i64); DISPATCH(); }

    CASE(PtrCopy) {
        sp -= 3;
        uint64_t dst = sp[0].u64, src = sp[1].u64;
        mem.copy(static_cast<HandleId>(dst >> 32), static_cast<uint32_t>(dst),
                 static_cast<HandleId>(src >> 32), static_cast<uint32_t>(src), sp[2].u32);
        DISPATCH();
    }
    CASE(PtrFill) {
        sp -= 3;
        uint64_t dst = sp[0].u64;
        mem.fill(static_cast<HandleId>(dst >> 32), static_cast<uint32_t>(dst),
                 static_cast<uint8_t>(sp[1].u32), sp[2].u32);
        DISPATCH();
    }
    CASE(PtrCmp) {
        sp -= 2;
        uint64_t a = sp[-1].u64, b = sp[0].u64;
        sp[-1].i32 = mem.cmp(static_cast<HandleId>(a >> 32), static_cast<uint32_t>(a),
                             static_cast<HandleId>(b >> 32), static_cast<uint32_t>(b), sp[1].u32);
        DISPATCH();
    }

    // ---- Peephole Superinstructions ----
    CASE(LocalIncI32) {
        locals[ins.a].u32 += ins.b;
        DISPATCH();
    }
    CASE(LocalMove) {
        locals[ins.b] = locals[ins.a];
        DISPATCH();
    }
    CASE(LocalSetConstI32) {
        locals[ins.a].u32 = ins.b;
        DISPATCH();
    }
    CASE(LocalGetAddI32) {
        (sp++)->u32 = locals[ins.a].u32 + locals[ins.b].u32;
        DISPATCH();
    }
    CASE(LocalGetConstAddI32) {
        (sp++)->u32 = locals[ins.a].u32 + ins.b;
        DISPATCH();
    }
    CASE(LocalGetLocalLtS) {
        (sp++)->i32 = (locals[ins.a].i32 < locals[ins.b].i32) ? 1 : 0;
        DISPATCH();
    }
    CASE(LocalGetLocalGtS) {
        (sp++)->i32 = (locals[ins.a].i32 > locals[ins.b].i32) ? 1 : 0;
        DISPATCH();
    }
    CASE(LocalGetConstLtS) {
        int32_t imm = 0;
        std::memcpy(&imm, &ins.b, 4);
        (sp++)->i32 = (locals[ins.a].i32 < imm) ? 1 : 0;
        DISPATCH();
    }
    CASE(LocalMemReadI32) {
        (sp++)->i32 = mem.readPodFast<int32_t>(blocks, blockCount, locals[ins.a].handle, locals[ins.b].u32);
        DISPATCH();
    }
    CASE(LocalMemReadI32Imm) {
        (sp++)->i32 = mem.readPodFast<int32_t>(blocks, blockCount, locals[ins.a].handle, ins.b);
        DISPATCH();
    }
    CASE(LocalMemReadI64) {
        (sp++)->i64 = mem.readPodFast<int64_t>(blocks, blockCount, locals[ins.a].handle, locals[ins.b].u32);
        DISPATCH();
    }
    CASE(LocalMemReadI64Imm) {
        (sp++)->i64 = mem.readPodFast<int64_t>(blocks, blockCount, locals[ins.a].handle, ins.b);
        DISPATCH();
    }
    CASE(LocalMemReadU8) {
        (sp++)->u32 = mem.readPodFast<uint8_t>(blocks, blockCount, locals[ins.a].handle, locals[ins.b].u32);
        DISPATCH();
    }
    CASE(LocalMemReadPtr) {
        uint64_t packed = mem.readPodFast<uint64_t>(blocks, blockCount, locals[ins.a].handle, locals[ins.b].u32);
        (sp++)->handle = static_cast<HandleId>(packed >> 32);
        (sp++)->u32    = static_cast<uint32_t>(packed);
        DISPATCH();
    }
    CASE(LocalMemReadPtrImm) {
        uint64_t packed = mem.readPodFast<uint64_t>(blocks, blockCount, locals[ins.a].handle, ins.b);
        (sp++)->handle = static_cast<HandleId>(packed >> 32);
        (sp++)->u32    = static_cast<uint32_t>(packed);
        DISPATCH();
    }
    CASE(LocalMemReadI32ToLocal) {
        locals[ins.b].i32 = mem.readPodFast<int32_t>(blocks, blockCount, locals[ins.a >> 8].handle, locals[ins.a & 0xFFu].u32);
        DISPATCH();
    }
    CASE(LocalMemReadI32ImmToLocal) {
        locals[ins.a & 0xFFu].i32 = mem.readPodFast<int32_t>(blocks, blockCount, locals[ins.a >> 8].handle, ins.b);
        DISPATCH();
    }
    CASE(LocalMemReadI64ImmToLocal) {
        locals[ins.a & 0xFFu].i64 = mem.readPodFast<int64_t>(blocks, blockCount, locals[ins.a >> 8].handle, ins.b);
        DISPATCH();
    }
    CASE(LocalMemReadU8ToLocal) {
        locals[ins.b].u32 = mem.readPodFast<uint8_t>(blocks, blockCount, locals[ins.a >> 8].handle, locals[ins.a & 0xFFu].u32);
        DISPATCH();
    }
    CASE(LocalMemWriteI32) {
        mem.writePodFast<int32_t>(blocks, blockFlags, blockCount, locals[ins.a].handle, locals[ins.b >> 16].u32, locals[ins.b & 0xFFFFu].i32);
        DISPATCH();
    }
    CASE(LocalMemWriteI32Imm) {
        mem.writePodFast<int32_t>(blocks, blockFlags, blockCount, locals[ins.a >> 8].handle, ins.b, locals[ins.a & 0xFFu].i32);
        DISPATCH();
    }
    CASE(LocalMemWriteI64Imm) {
        mem.writePodFast<int64_t>(blocks, blockFlags, blockCount, locals[ins.a >> 8].handle, ins.b, locals[ins.a & 0xFFu].i64);
        DISPATCH();
    }
    CASE(LocalMemWriteU8Imm) {
        mem.writePodFast<uint8_t>(blocks, blockFlags, blockCount, locals[ins.a >> 8].handle, ins.b, static_cast<uint8_t>(locals[ins.a & 0xFFu].u32));
        DISPATCH();
    }
    CASE(LocalPtrReadI32) {
        uint64_t p = locals[ins.a].u64;
        (sp++)->i32 = mem.readPodFast<int32_t>(blocks, blockCount, static_cast<HandleId>(p >> 32), static_cast<uint32_t>(p) + locals[ins.b].u32);
        DISPATCH();
    }
    CASE(LocalPtrReadI32Imm) {
        uint64_t p = locals[ins.a].u64;
        (sp++)->i32 = mem.readPodFast<int32_t>(blocks, blockCount, static_cast<HandleId>(p >> 32), static_cast<uint32_t>(p) + ins.b);
        DISPATCH();
    }
    CASE(LocalPtrReadI64) {
        uint64_t p = locals[ins.a].u64;
        (sp++)->i64 = mem.readPodFast<int64_t>(blocks, blockCount, static_cast<HandleId>(p >> 32), static_cast<uint32_t>(p) + locals[ins.b].u32);
        DISPATCH();
    }
    CASE(LocalPtrReadI64Imm) {
        uint64_t p = locals[ins.a].u64;
        (sp++)->i64 = mem.readPodFast<int64_t>(blocks, blockCount, static_cast<HandleId>(p >> 32), static_cast<uint32_t>(p) + ins.b);
        DISPATCH();
    }
    CASE(LocalPtrReadU8) {
        uint64_t p = locals[ins.a].u64;
        (sp++)->u32 = mem.readPodFast<uint8_t>(blocks, blockCount, static_cast<HandleId>(p >> 32), static_cast<uint32_t>(p) + locals[ins.b].u32);
        DISPATCH();
    }
    CASE(LocalPtrReadU8Imm) {
        uint64_t p = locals[ins.a].u64;
        (sp++)->u32 = mem.readPodFast<uint8_t>(blocks, blockCount, static_cast<HandleId>(p >> 32), static_cast<uint32_t>(p) + ins.b);
        DISPATCH();
    }
    CASE(LocalPtrReadI32ToLocal) {
        uint64_t p = locals[ins.a >> 8].u64;
        locals[ins.b].i32 = mem.readPodFast<int32_t>(blocks, blockCount, static_cast<HandleId>(p >> 32), static_cast<uint32_t>(p) + locals[ins.a & 0xFFu].u32);
        DISPATCH();
    }
    CASE(LocalPtrReadI32ImmToLocal) {
        uint64_t p = locals[ins.a >> 8].u64;
        locals[ins.a & 0xFFu].i32 = mem.readPodFast<int32_t>(blocks, blockCount, static_cast<HandleId>(p >> 32), static_cast<uint32_t>(p) + ins.b);
        DISPATCH();
    }
    CASE(LocalPtrReadI64ImmToLocal) {
        uint64_t p = locals[ins.a >> 8].u64;
        locals[ins.a & 0xFFu].i64 = mem.readPodFast<int64_t>(blocks, blockCount, static_cast<HandleId>(p >> 32), static_cast<uint32_t>(p) + ins.b);
        DISPATCH();
    }
    CASE(LocalPtrReadU8ToLocal) {
        uint64_t p = locals[ins.a >> 8].u64;
        locals[ins.b].u32 = mem.readPodFast<uint8_t>(blocks, blockCount, static_cast<HandleId>(p >> 32), static_cast<uint32_t>(p) + locals[ins.a & 0xFFu].u32);
        DISPATCH();
    }
    CASE(LocalPtrWriteI32Imm) {
        uint64_t p = locals[ins.a >> 8].u64;
        mem.writePodFast<int32_t>(blocks, blockFlags, blockCount, static_cast<HandleId>(p >> 32), static_cast<uint32_t>(p) + ins.b, locals[ins.a & 0xFFu].i32);
        DISPATCH();
    }
    CASE(LocalPtrWriteI64Imm) {
        uint64_t p = locals[ins.a >> 8].u64;
        mem.writePodFast<int64_t>(blocks, blockFlags, blockCount, static_cast<HandleId>(p >> 32), static_cast<uint32_t>(p) + ins.b, locals[ins.a & 0xFFu].i64);
        DISPATCH();
    }
    CASE(LocalPtrWriteU8Imm) {
        uint64_t p = locals[ins.a >> 8].u64;
        mem.writePodFast<uint8_t>(blocks, blockFlags, blockCount, static_cast<HandleId>(p >> 32), static_cast<uint32_t>(p) + ins.b, static_cast<uint8_t>(locals[ins.a & 0xFFu].u32));
        DISPATCH();
    }
    CASE(LocalPtrAddImm) {
        uint64_t p = locals[ins.a].u64;
        (sp++)->u64 = (p & 0xFFFFFFFF00000000ULL) | static_cast<uint32_t>(static_cast<uint32_t>(p) + ins.b);
        DISPATCH();
    }
    CASE(JumpIfLocalGeSmallC) {
        int32_t imm = static_cast<int32_t>(static_cast<int8_t>(ins.a & 0xFFu));
        if (locals[ins.a >> 8].i32 >= imm) pc = fn->code.data() + ins.b;
        DISPATCH();
    }
    CASE(JumpIfLocalGeLocalS) {
        if (locals[ins.a >> 8].i32 >= locals[ins.a & 0xFFu].i32) pc = fn->code.data() + ins.b;
        DISPATCH();
    }
    CASE(JumpIfLocalGeLocalU) {
        if (locals[ins.a >> 8].u32 >= locals[ins.a & 0xFFu].u32) pc = fn->code.data() + ins.b;
        DISPATCH();
    }
    CASE(I32AddC) {
        sp[-1].u32 += ins.b;
        DISPATCH();
    }
    CASE(I32SubC) {
        sp[-1].u32 -= ins.b;
        DISPATCH();
    }
    CASE(I32MulC) {
        sp[-1].u32 *= ins.b;
        DISPATCH();
    }
    CASE(I32ShrUC) {
        sp[-1].u32 >>= ins.b;
        DISPATCH();
    }

#if !OPTRICH_RT_COMPUTED_GOTO
        default:
            throw TrapError("invalid bytecode opcode");
        }
    }
#else
#pragma GCC diagnostic pop
#endif
}

} // namespace optrich
