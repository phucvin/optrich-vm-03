#pragma once

#include "optrich/types.hpp"

#include <cstdint>
#include <optional>
#include <string>
#include <unordered_map>
#include <vector>

namespace optrich {

enum class Op : uint16_t {
    // Control flow
    Nop = 0,
    Unreachable,
    Jump,           // b = targetPc
    JumpIfZero,     // pops i32; if 0 -> pc = b
    JumpIfNonZero,  // pops i32; if != 0 -> pc = b
    Br,             // b = branchIdx
    BrIf,           // pops i32; if != 0 -> branch b
    BrTable,        // pops i32; b = brTableIdx
    Return,
    CallLocal,      // b = definedFuncIdx (index into CompiledModule::funcs)
    CallImport,     // b = importIdx (index into CompiledModule::imports)
    CallRef,        // b = expectedTypeIdx (index into CompiledModule::types)

    // Stack / Parametric
    Drop,
    Select,

    // Constants
    I32Const,       // b = raw uint32_t bits
    I64Const,       // b = constPoolIdx
    F32Const,       // b = raw uint32_t bits
    F64Const,       // b = constPoolIdx
    HandleNull,     // pushes 0
    RefNullFunc,    // pushes 0
    RefFunc,        // b = moduleFuncIdx (0-based; VM maps to 1-based FuncRef)
    RefIsNull,      // pops funcref, pushes i32 (f == 0)

    // Locals & Globals
    LocalGet,       // b = localIdx
    LocalSet,       // b = localIdx
    LocalTee,       // b = localIdx
    GlobalGet,      // b = globalIdx
    GlobalSet,      // b = globalIdx

    // i32 comparisons & unary
    I32Eqz,
    I32Eq, I32Ne, I32LtS, I32LtU, I32GtS, I32GtU, I32LeS, I32LeU, I32GeS, I32GeU,
    I32Clz, I32Ctz, I32Popcnt,
    // i32 binary
    I32Add, I32Sub, I32Mul, I32DivS, I32DivU, I32RemS, I32RemU,
    I32And, I32Or, I32Xor, I32Shl, I32ShrS, I32ShrU, I32Rotl, I32Rotr,

    // i64 comparisons & unary
    I64Eqz,
    I64Eq, I64Ne, I64LtS, I64LtU, I64GtS, I64GtU, I64LeS, I64LeU, I64GeS, I64GeU,
    I64Clz, I64Ctz, I64Popcnt,
    // i64 binary
    I64Add, I64Sub, I64Mul, I64DivS, I64DivU, I64RemS, I64RemU,
    I64And, I64Or, I64Xor, I64Shl, I64ShrS, I64ShrU, I64Rotl, I64Rotr,

    // f32
    F32Eq, F32Ne, F32Lt, F32Gt, F32Le, F32Ge,
    F32Abs, F32Neg, F32Ceil, F32Floor, F32Trunc, F32Nearest, F32Sqrt,
    F32Add, F32Sub, F32Mul, F32Div, F32Min, F32Max, F32Copysign,

    // f64
    F64Eq, F64Ne, F64Lt, F64Gt, F64Le, F64Ge,
    F64Abs, F64Neg, F64Ceil, F64Floor, F64Trunc, F64Nearest, F64Sqrt,
    F64Add, F64Sub, F64Mul, F64Div, F64Min, F64Max, F64Copysign,

    // Conversions
    I32WrapI64,
    I64ExtendI32S, I64ExtendI32U,
    I32Extend8S, I32Extend16S,
    I64Extend8S, I64Extend16S, I64Extend32S,
    I32TruncF32S, I32TruncF32U, I32TruncF64S, I32TruncF64U,
    I64TruncF32S, I64TruncF32U, I64TruncF64S, I64TruncF64U,
    I32TruncSatF32S, I32TruncSatF32U, I32TruncSatF64S, I32TruncSatF64U,
    I64TruncSatF32S, I64TruncSatF32U, I64TruncSatF64S, I64TruncSatF64U,
    F32ConvertI32S, F32ConvertI32U, F32ConvertI64S, F32ConvertI64U,
    F32DemoteF64,
    F64ConvertI32S, F64ConvertI32U, F64ConvertI64S, F64ConvertI64U,
    F64PromoteF32,
    I32ReinterpretF32, I64ReinterpretF64, F32ReinterpretI32, F64ReinterpretI64,
    HandleToI32, HandleFromI32, FuncRefToI32, FuncRefFromI32,

    // Optrich flat-block memory ops
    MemAlloc,       // (size: i32) -> handle
    MemFree,        // (h: handle) -> ()
    MemFrameAlloc,  // (size: i32) -> handle (LIFO stack-frame arena)
    MemFrameFree,   // (h: handle) -> ()
    MemRealloc,     // (h: handle, new_size: i32) -> handle
    MemLen,         // (h: handle) -> i32
    MemIsNull,      // (h: handle) -> i32
    MemEq,          // (a: handle, b: handle) -> i32
    MemData,        // b = dataSegmentIdx -> handle

    // Typed loads: (h: handle, off: i32) -> T
    // Note: mem.read_{f32,handle,func} lower to MemReadI32; mem.read_f64 lowers to MemReadI64.
    MemReadU8, MemReadI8, MemReadU16, MemReadI16,
    MemReadI32, MemReadI64,
    MemReadPtr,     // (h: handle, off: i32) -> (handle, i32)

    // Typed stores: (h: handle, off: i32, val: T) -> ()
    // Note: mem.write_{f32,handle,func} lower to MemWriteI32; mem.write_f64 lowers to MemWriteI64.
    MemWriteU8, MemWriteU16,
    MemWriteI32, MemWriteI64,
    MemWritePtr,    // (h: handle, off: i32, vh: handle, voff: i32) -> ()

    // Bulk memory ops
    MemCopy,        // (dst, dst_off, src, src_off, len) -> ()
    MemFill,        // (dst, dst_off, val, len) -> ()
    MemCmp,         // (a, a_off, b, b_off, len) -> i32

    // Packed i64 pointer ops: p = (u64(handle) << 32) | u64(u32(off))
    PtrAdd,         // (p: i64, delta: i32) -> i64 (32-bit wrap on low half)
    PtrAlloc,       // (size: i32) -> i64
    PtrFree,        // (p: i64) -> () (traps if low 32 bits != 0)
    PtrFrameAlloc,  // (size: i32) -> i64
    PtrFrameFree,   // (p: i64) -> () (traps if low 32 bits != 0)
    PtrRealloc,     // (p: i64, new_size: i32) -> i64 (traps if low 32 bits != 0)
    PtrLen,         // (p: i64) -> i32
    PtrData,        // b = dataSegmentIdx -> i64

    // Packed pointer typed loads: (p: i64, off: i32) -> T
    // Note: ptr.read_f32 lowers to PtrReadI32; ptr.read_f64 lowers to PtrReadI64.
    PtrReadU8, PtrReadI8, PtrReadU16, PtrReadI16,
    PtrReadI32, PtrReadI64,

    // Packed pointer typed stores: (p: i64, off: i32, val: T) -> ()
    // Note: ptr.write_f32 lowers to PtrWriteI32; ptr.write_f64 lowers to PtrWriteI64.
    PtrWriteU8, PtrWriteU16,
    PtrWriteI32, PtrWriteI64,

    // Packed pointer bulk memory ops
    PtrCopy,        // (dst: i64, src: i64, len: i32) -> ()
    PtrFill,        // (dst: i64, val: i32, len: i32) -> ()
    PtrCmp,         // (a: i64, b: i64, len: i32) -> i32

    // Peephole superinstructions
    LocalIncI32,          // locals[a].i32 += (int32_t)b
    LocalMove,            // locals[b] = locals[a]
    LocalSetConstI32,     // locals[a].u32 = b
    LocalGetAddI32,       // push(locals[a].i32 + locals[b].i32)
    LocalGetConstAddI32,  // push(locals[a].i32 + (int32_t)b)
    LocalGetLocalLtS,     // push(locals[a].i32 < locals[b].i32)
    LocalGetLocalGtS,     // push(locals[a].i32 > locals[b].i32)
    LocalGetConstLtS,     // push(locals[a].i32 < (int32_t)b)
    LocalMemReadI32,      // push(mem.readI32(locals[a].handle, locals[b].u32))
    LocalMemReadI32Imm,   // push(mem.readI32(locals[a].handle, b))
    LocalMemReadI64,      // push(mem.readI64(locals[a].handle, locals[b].u32))
    LocalMemReadI64Imm,   // push(mem.readI64(locals[a].handle, b))
    LocalMemReadU8,       // push(mem.readU8(locals[a].handle, locals[b].u32))
    LocalMemReadPtr,      // push(mem.readPtr(locals[a].handle, locals[b].u32)) -> (vh, voff)
    LocalMemReadPtrImm,   // push(mem.readPtr(locals[a].handle, b)) -> (vh, voff)
    LocalMemReadI32ToLocal,    // locals[b].i32 = mem.readI32(locals[a>>8].handle, locals[a&0xFF].u32)
    LocalMemReadI32ImmToLocal, // locals[a&0xFF].i32 = mem.readI32(locals[a>>8].handle, b)
    LocalMemReadI64ImmToLocal, // locals[a&0xFF].i64 = mem.readI64(locals[a>>8].handle, b)
    LocalMemReadU8ToLocal,     // locals[b].u32 = mem.readU8(locals[a>>8].handle, locals[a&0xFF].u32)
    LocalMemWriteI32,     // mem.writeI32(locals[a].handle, locals[b>>16].u32, locals[b&0xFFFF].i32)
    LocalMemWriteI32Imm,  // mem.writeI32(locals[a>>8].handle, b, locals[a&0xFF].i32)
    LocalMemWriteI64Imm,  // mem.writeI64(locals[a>>8].handle, b, locals[a&0xFF].i64)
    LocalMemWriteU8Imm,   // mem.writeU8(locals[a>>8].handle, b, (uint8_t)locals[a&0xFF].u32)
    LocalPtrReadI32,          // push(ptr.readI32(locals[a].u64, locals[b].u32))
    LocalPtrReadI32Imm,       // push(ptr.readI32(locals[a].u64, b))
    LocalPtrReadI64,          // push(ptr.readI64(locals[a].u64, locals[b].u32))
    LocalPtrReadI64Imm,       // push(ptr.readI64(locals[a].u64, b))
    LocalPtrReadU8,           // push(ptr.readU8(locals[a].u64, locals[b].u32))
    LocalPtrReadU8Imm,        // push(ptr.readU8(locals[a].u64, b))
    LocalPtrReadI32ToLocal,    // locals[b].i32 = ptr.readI32(locals[a>>8].u64, locals[a&0xFF].u32)
    LocalPtrReadI32ImmToLocal, // locals[a&0xFF].i32 = ptr.readI32(locals[a>>8].u64, b)
    LocalPtrReadI64ImmToLocal, // locals[a&0xFF].i64 = ptr.readI64(locals[a>>8].u64, b)
    LocalPtrReadU8ToLocal,     // locals[b].u32 = ptr.readU8(locals[a>>8].u64, locals[a&0xFF].u32)
    LocalPtrWriteI32Imm,      // ptr.writeI32(locals[a>>8].u64, b, locals[a&0xFF].i32)
    LocalPtrWriteI64Imm,      // ptr.writeI64(locals[a>>8].u64, b, locals[a&0xFF].i64)
    LocalPtrWriteU8Imm,       // ptr.writeU8(locals[a>>8].u64, b, (uint8_t)locals[a&0xFF].u32)
    LocalPtrAddImm,           // push(ptr.add(locals[a].u64, b))
    JumpIfLocalGeSmallC,  // if (locals[a>>8].i32 >= (int8_t)(a&0xFF)) pc = b
    JumpIfLocalGeLocalS,  // if (locals[a>>8].i32 >= locals[a&0xFF].i32) pc = b
    JumpIfLocalGeLocalU,  // if (locals[a>>8].u32 >= locals[a&0xFF].u32) pc = b
    I32AddC,              // sp[-1].u32 += b
    I32SubC,              // sp[-1].u32 -= b
    I32MulC,              // sp[-1].u32 *= b
    I32ShrUC,             // sp[-1].u32 >>= (b & 31)

    Count_
};

struct Instr {
    Op       op = Op::Nop;
    uint16_t a  = 0;
    uint32_t b  = 0;
};

static_assert(sizeof(Instr) == 8, "Instr must be 8 bytes");

struct BranchInfo {
    uint32_t targetPc  = 0;
    uint32_t dropCount = 0;
    uint32_t arity     = 0;
};

struct BrTableInfo {
    std::vector<uint32_t> branchIndices;
    uint32_t defaultBranchIdx = 0;
};

struct CompiledFunc {
    std::string name;
    FuncType sig;
    uint32_t typeIdx    = 0;
    uint32_t paramCount = 0;
    uint32_t localCount = 0; // params + non-param locals
    uint32_t resultCount = 0;
    uint32_t maxStack   = 0;

    std::vector<Instr>       code;
    std::vector<uint64_t>    constPool;
    std::vector<BranchInfo>  branches;
    std::vector<BrTableInfo> brTables;
};

struct CompiledImport {
    std::string module;
    std::string field;
    std::string name;
    FuncType sig;
    uint32_t typeIdx = 0;
};

struct CompiledGlobal {
    enum class InitKind : uint8_t {
        ConstSlot,
        RefFunc,
        MemData,
        PtrData,
    };
    std::string name;
    ValType type = ValType::I32;
    bool isMutable = false;
    InitKind initKind = InitKind::ConstSlot;
    Slot initSlot{};
    uint32_t initIndex = 0; // moduleFuncIdx or dataIdx
};

struct CompiledData {
    std::string name;
    std::vector<uint8_t> bytes;
};

struct CompiledModule {
    std::vector<FuncType>       types;
    std::vector<CompiledImport> imports;
    std::vector<CompiledFunc>   funcs;
    std::vector<CompiledGlobal> globals;
    std::vector<CompiledData>   dataSegments;

    std::unordered_map<std::string, uint32_t> exportedFuncs;   // name -> moduleFuncIdx
    std::unordered_map<std::string, uint32_t> exportedGlobals; // name -> globalIdx
    std::optional<uint32_t> startFunc; // moduleFuncIdx

    uint32_t totalFuncCount() const noexcept {
        return static_cast<uint32_t>(imports.size() + funcs.size());
    }

    const FuncType& funcSig(uint32_t moduleFuncIdx) const {
        if (moduleFuncIdx < imports.size()) return imports[moduleFuncIdx].sig;
        return funcs[moduleFuncIdx - imports.size()].sig;
    }

    uint32_t funcTypeIdx(uint32_t moduleFuncIdx) const {
        if (moduleFuncIdx < imports.size()) return imports[moduleFuncIdx].typeIdx;
        return funcs[moduleFuncIdx - imports.size()].typeIdx;
    }
};

} // namespace optrich
