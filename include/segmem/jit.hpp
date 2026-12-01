#pragma once

#include "segmem/bytecode.hpp"
#include "segmem/memory_store.hpp"
#include "segmem/types.hpp"

#include <cstddef>
#include <cstdint>
#include <exception>
#include <memory>
#include <vector>

namespace segmem {

class Runtime;
class LinkedInstance;

struct JitContext;

// Uniform native JIT calling convention:
//   int fn(JitContext* ctx, Slot* locals)
// Returns 0 on normal return (results written to locals[0..resultCount-1]),
// or non-zero if a TrapError was captured in ctx->pendingTrap.
using JitFuncPtr = int (*)(JitContext* ctx, Slot* locals);

struct JitHelpers {
    int (*callImport)(JitContext* ctx, uint32_t importIdx, Slot* sp);
    int (*callRef)(JitContext* ctx, uint32_t typeIdx, Slot* sp);
    int (*callLocalInterp)(JitContext* ctx, uint32_t definedFuncIdx, Slot* calleeLocals);
    int (*memAlloc)(JitContext* ctx, uint32_t size, HandleId* out);
    int (*memFree)(JitContext* ctx, HandleId h);
    int (*memFrameAlloc)(JitContext* ctx, uint32_t size, HandleId* out);
    int (*memFrameFree)(JitContext* ctx, HandleId h);
    int (*memRealloc)(JitContext* ctx, HandleId h, uint32_t newSize, HandleId* out);
    int (*memLen)(JitContext* ctx, HandleId h, uint32_t* out);
    int (*memCopy)(JitContext* ctx, HandleId dst, uint32_t dstOff, HandleId src, uint32_t srcOff, uint32_t len);
    int (*memFill)(JitContext* ctx, HandleId dst, uint32_t dstOff, uint8_t val, uint32_t len);
    int (*memCmp)(JitContext* ctx, HandleId a, uint32_t aOff, HandleId b, uint32_t bOff, uint32_t len, int32_t* out);
    int (*trapMemRead)(JitContext* ctx, HandleId h, uint32_t off, uint32_t len);
    int (*trapMemWrite)(JitContext* ctx, HandleId h, uint32_t off, uint32_t len);
    uint8_t* (*softVAddrMiss)(JitContext* ctx, PtrVal p, uint32_t off, uint32_t len, uint32_t isWrite);
    int (*trapMsg)(JitContext* ctx, const char* msg);
    uint32_t (*popcnt32)(uint32_t x);
    uint64_t (*popcnt64)(uint64_t x);
};

// Hot execution context passed in x19 to every JIT-compiled function.
// Field offsets are fixed and validated by static_assert in src/jit.cpp.
struct JitContext {
    const Block*      blocksPtr      = nullptr; // +0
    const uint8_t*    blockFlagsPtr  = nullptr; // +8
    uint32_t          blocksLen      = 0;       // +16
    uint32_t          callDepth      = 0;       // +20
    Slot*             globalsPtr     = nullptr; // +24
    const HandleId*   dataHandlesPtr = nullptr; // +32
    const FuncRef*    funcRefsPtr    = nullptr; // +40
    const JitFuncPtr* jitFuncsPtr    = nullptr; // +48
    const JitHelpers* helpers        = nullptr; // +56
    Slot*             stackEnd       = nullptr; // +64
    MemoryStore*      mem            = nullptr; // +72
    Runtime*          rt             = nullptr; // +80
    LinkedInstance*   inst           = nullptr; // +88
    uint32_t          maxCallDepth   = 4096;    // +96
    uint32_t          _pad           = 0;       // +100
    SoftTlbEntry*     softTlbPtr     = nullptr; // +104
    uint8_t*          mmapBasePtr    = nullptr; // +112
    std::exception_ptr pendingTrap;

    void syncMemory() noexcept {
        if (mem) {
            blocksPtr     = mem->blocksData();
            blockFlagsPtr = mem->blockFlagsData();
            blocksLen     = mem->blocksCount();
            softTlbPtr    = mem->softTlbData();
            mmapBasePtr   = mem->mmapBase();
        }
    }
};

struct JitCodeChunk {
    void*  mem  = nullptr;
    size_t size = 0;

    JitCodeChunk() = default;
    ~JitCodeChunk();
    JitCodeChunk(const JitCodeChunk&) = delete;
    JitCodeChunk& operator=(const JitCodeChunk&) = delete;
    JitCodeChunk(JitCodeChunk&& other) noexcept;
    JitCodeChunk& operator=(JitCodeChunk&& other) noexcept;
};

struct JitModuleCode {
    std::vector<JitFuncPtr> funcs; // indexed by definedFuncIdx; nullptr = interpreter fallback
    std::vector<JitCodeChunk> chunks;
    size_t compiledCount = 0;
};

// Returns true if this host architecture has a native baseline JIT backend.
bool isJitSupported() noexcept;

// Compiles all supported functions in `mod` into native executable machine code,
// specialized at JIT compile time for the given MemoryMode.
// Functions using unsupported opcodes get nullptr in `funcs[i]` (transparent interpreter fallback).
JitModuleCode compileModuleJit(const CompiledModule& mod, MemoryMode mode = MemoryMode::SoftVAddr);

} // namespace segmem
