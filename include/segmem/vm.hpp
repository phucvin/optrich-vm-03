#pragma once

#include "segmem/bytecode.hpp"
#include "segmem/memory_store.hpp"
#include "segmem/types.hpp"

#include <functional>
#include <string>
#include <string_view>
#include <unordered_map>
#include <vector>

namespace segmem {

using HostFunc = std::function<std::vector<TypedValue>(MemoryStore&, const std::vector<TypedValue>&)>;

struct ImportMap {
    // Keyed by "module.field"
    std::unordered_map<std::string, HostFunc> funcs;

    void add(std::string_view mod, std::string_view field, HostFunc fn) {
        funcs[std::string(mod) + "." + std::string(field)] = std::move(fn);
    }
};

class ModuleInstance {
public:
    static constexpr size_t kDefaultStackSlots = 65536;
    static constexpr size_t kMaxCallDepth      = 4096;

    ModuleInstance(MemoryStore& mem,
                   const CompiledModule& mod,
                   const ImportMap& imports = {});

    // Invoke an exported function by name.
    std::vector<TypedValue> invoke(std::string_view exportName,
                                   const std::vector<TypedValue>& args = {});

    // Invoke a function by module function index.
    std::vector<TypedValue> invokeFunc(uint32_t moduleFuncIdx,
                                       const std::vector<TypedValue>& args = {});

    // Read an exported global.
    TypedValue getGlobal(std::string_view exportName) const;

    // Access allocated handle for a static (data ...) segment.
    HandleId dataHandle(uint32_t dataIdx) const { return dataHandles_.at(dataIdx); }

    MemoryStore& memory() noexcept { return mem_; }
    const CompiledModule& module() const noexcept { return mod_; }

private:
    struct CallFrame {
        const CompiledFunc* fn     = nullptr;
        const Instr*        pc     = nullptr;
        Slot*               locals = nullptr;
    };

    void callHostImport(uint32_t importIdx, Slot*& sp, Slot* stackEnd);
    void execute(uint32_t definedFuncIdx, Slot* argBase);
    template <MemoryMode Mode>
    void executeImpl(uint32_t definedFuncIdx, Slot* argBase);

    MemoryStore&          mem_;
    const CompiledModule& mod_;
    std::vector<Slot>     globals_;
    std::vector<HandleId> dataHandles_;
    std::vector<HostFunc> imports_;

    std::vector<Slot>      stack_;
    std::vector<CallFrame> frames_;
};

} // namespace segmem
