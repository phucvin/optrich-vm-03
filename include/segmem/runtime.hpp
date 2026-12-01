#pragma once

#include "segmem/bytecode.hpp"
#include "segmem/compiler.hpp"
#include "segmem/jit.hpp"
#include "segmem/memory_store.hpp"
#include "segmem/types.hpp"
#include "segmem/vm.hpp"

#include <functional>
#include <iosfwd>
#include <memory>
#include <string>
#include <string_view>
#include <unordered_map>
#include <unordered_set>
#include <utility>
#include <vector>

namespace segmem {

class Runtime;

// A linked module instance hosted inside a multi-module Runtime.
// Shares MemoryStore, call stack, and flat FuncRef table with sibling instances.
class LinkedInstance {
public:
    std::vector<TypedValue> invoke(std::string_view exportName,
                                   const std::vector<TypedValue>& args = {});
    TypedValue getGlobal(std::string_view exportName) const;
    HandleId   dataHandle(uint32_t dataIdx) const { return dataHandles_.at(dataIdx); }
    FuncRef    exportedFuncRef(std::string_view exportName) const;

    const std::string&    name() const noexcept   { return name_; }
    const CompiledModule& module() const noexcept { return *mod_; }

private:
    friend class Runtime;
    friend struct JitRuntimeBridge;

    std::string                  name_;
    Runtime*                     rt_ = nullptr;
    const CompiledModule*        mod_ = nullptr;
    std::vector<Slot>            globals_;
    std::vector<HandleId>        dataHandles_;
    // Maps module-local function index [0..totalFuncCount) -> global runtime FuncRef (1-based)
    std::vector<FuncRef>         funcRefs_;
    // Maps import index [0..imports.size()) -> global runtime FuncRef (1-based)
    std::vector<FuncRef>         importTargets_;
    // Lazily compiled native JIT code for this instance's defined functions
    JitModuleCode                jitCode_;
    bool                         jitCompiled_ = false;
};

// Unified multi-module Runtime + Linker sharing one MemoryStore and one flat FuncRef registry.
class Runtime {
public:
    static constexpr size_t kDefaultStackSlots = 65536;
    static constexpr size_t kMaxCallDepth      = 4096;

    explicit Runtime(MemoryMode mode = MemoryMode::SoftVAddr,
                     uint32_t maxBlockSize = MemoryStore::kDefaultMaxBlockSize);
    explicit Runtime(uint32_t maxBlockSize)
        : Runtime(MemoryMode::SoftVAddr, maxBlockSize) {}

    // Linker: register a host function callable via (import "mod" "field" ...) or call_ref.
    FuncRef registerHostFunc(std::string_view modName,
                             std::string_view fieldName,
                             FuncType sig,
                             HostFunc fn);

    // Register unified "host" built-in functions:
    //   print_i32, print_i64, print_f64, print_str,
    //   trace_i32, trace_i64, trace_f64, trace_str, trace_handle, trace_mem_stats.
    void registerHostFuncs(std::ostream& out);

    // Phase 8: Register thin host PAL functions under module "std_pal" for full Rust `std`:
    //   write_stdout, write_stderr, fill_random, monotonic_time_ns, system_time_ns, abort.
    // Pass rngSeed == 0 for host random_device entropy, or a non-zero seed for deterministic runs.
    void registerStdPalFuncs(std::ostream& out, std::ostream& err, uint64_t rngSeed = 0x5E63E301ULL);

    // Register the built-in shared Rust runtime module (`rust_alloc`), exporting
    // raw_vec_grow_one, raw_vec_grow_amortized, and raw_vec_finish_grow.
    // No-op if a `rust_alloc` instance is already registered.
    LinkedInstance& registerRustAllocRuntime();

    // Control whether `Runtime` automatically registers the built-in `rust_alloc`
    // module on demand when a loaded module imports from `"rust_alloc"` (default: true).
    void setAutoLoadRustAlloc(bool enabled) noexcept { autoLoadRustAlloc_ = enabled; }
    bool autoLoadRustAlloc() const noexcept          { return autoLoadRustAlloc_; }

    // Compile and instantiate a WAT module, linking its imports and exporting its symbols under `name`.
    LinkedInstance& instantiateWat(std::string_view name,
                                   std::string_view watSrc,
                                   CompileOptions opts = {});

    // Decode and instantiate an SegMem Wasm binary (.wasm) module directly.
    LinkedInstance& instantiateWasm(std::string_view name,
                                    const std::vector<uint8_t>& wasmBytes,
                                    CompileOptions opts = {});

    // Callback used by instantiateWithResolver to load a dependency module on demand.
    using ModuleResolver = std::function<CompiledModule(std::string_view modName)>;

    // Instantiate an already-compiled module under `name`.
    LinkedInstance& instantiate(std::string_view name, CompiledModule mod);

    // Instantiate `mod` under `name`, recursively resolving and instantiating any
    // unsatisfied imported modules via `resolver` in topological (post-order) order.
    LinkedInstance& instantiateWithResolver(std::string_view name,
                                            CompiledModule mod,
                                            const ModuleResolver& resolver);

    // Instantiate an unordered batch of compiled modules in topological import order.
    void instantiateGraph(std::vector<std::pair<std::string, CompiledModule>> modules);

    // Query whether a module instance or linked function is already registered.
    bool hasInstance(std::string_view name) const noexcept;
    bool hasLinkedFunc(std::string_view modName, std::string_view fieldName) const noexcept;

    // Lookup an instantiated module by name.
    LinkedInstance& instance(std::string_view name);

    // Invoke an exported function on a named module.
    std::vector<TypedValue> invoke(std::string_view modName,
                                   std::string_view exportName,
                                   const std::vector<TypedValue>& args = {});

    // Invoke any runtime FuncRef directly.
    std::vector<TypedValue> invokeFuncRef(FuncRef fref,
                                          const std::vector<TypedValue>& args = {});

    MemoryStore& memory() noexcept { return mem_; }
    const MemoryStore& memory() const noexcept { return mem_; }
    MemoryMode memoryMode() const noexcept { return mem_.mode(); }
    SharedBuffer allocShared(uint32_t size) { return mem_.allocShared(size); }

    // Enable or disable the native baseline JIT backend (AArch64; falls back to interpreter
    // transparently for unsupported architectures or opcodes).
    void setJitEnabled(bool enabled) noexcept { jitEnabled_ = enabled; }
    bool jitEnabled() const noexcept          { return jitEnabled_; }
    size_t jitCompiledFuncCount(std::string_view modName);

private:
    friend class LinkedInstance;
    friend struct JitRuntimeBridge;

    struct FuncEntry {
        enum class Kind : uint8_t { Null, Guest, Host };
        Kind            kind = Kind::Null;
        FuncType        sig;
        LinkedInstance* inst = nullptr;
        uint32_t        definedFuncIdx = 0;
        HostFunc        hostFn;
    };

    struct CallFrame {
        LinkedInstance*     inst   = nullptr;
        const CompiledFunc* fn     = nullptr;
        const Instr*        pc     = nullptr;
        Slot*               locals = nullptr;
    };

    FuncRef addGuestFunc(LinkedInstance* inst, uint32_t definedFuncIdx, const FuncType& sig);
    LinkedInstance& instantiateBatch(std::vector<std::pair<std::string, CompiledModule>>& batch,
                                     std::string_view rootName);
    void collectDependencies(std::string_view name,
                             CompiledModule mod,
                             const ModuleResolver& resolver,
                             std::unordered_set<std::string>& visited,
                             std::vector<std::pair<std::string, CompiledModule>>& loaded);
    void    callHostEntry(const FuncEntry& entry, Slot*& sp, Slot* stackEnd);
    void    executeGuest(LinkedInstance* startInst, uint32_t definedFuncIdx, Slot* argBase);
    template <MemoryMode Mode>
    void    executeGuestImpl(LinkedInstance* startInst, uint32_t definedFuncIdx, Slot* argBase);
    void    ensureJitCompiled(LinkedInstance* inst);
    bool    executeGuestJit(LinkedInstance* inst, uint32_t definedFuncIdx, Slot* argBase, uint32_t callDepth);

    MemoryStore mem_;
    bool        jitEnabled_        = false;
    bool        autoLoadRustAlloc_ = true;

    // Flat runtime FuncRef table (index 0 = null sentinel; valid FuncRefs are 1..N)
    std::vector<FuncEntry> funcTable_;

    // Linker symbol table: "module.field" -> FuncRef
    std::unordered_map<std::string, FuncRef> linkedFuncs_;

    // Owned modules and instances (stable addresses via unique_ptr)
    std::vector<std::unique_ptr<CompiledModule>> modules_;
    std::vector<std::unique_ptr<LinkedInstance>> instances_;
    std::unordered_map<std::string, LinkedInstance*> instancesByName_;

    // Shared flat operand/local stack and flat call frame stack
    std::vector<Slot>      stack_;
    std::vector<CallFrame> frames_;
};

// Returns the canonical built-in WAT source for the shared `rust_alloc` runtime module
// (matches `runtime/rust_alloc.wat`).
std::string_view rustAllocWatSource() noexcept;

} // namespace segmem
