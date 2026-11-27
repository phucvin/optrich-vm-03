#include "optrich/wasm32_transpiler.hpp"

#include <algorithm>
#include <cstring>
#include <iomanip>
#include <limits>
#include <sstream>
#include <string>
#include <unordered_map>
#include <vector>

namespace optrich {

namespace {

constexpr uint32_t kWasmPageSize = 65536u;
constexpr uint32_t kWasmMaxPages = 65536u;

enum class OptrichIntrinsic : uint8_t {
    None = 0,
    MemReadU8, MemReadI8, MemReadU16, MemReadI16,
    MemReadI32, MemReadI64, MemReadF32, MemReadF64,
    MemReadHandle, MemReadFunc,
    MemWriteU8, MemWriteU16,
    MemWriteI32, MemWriteI64, MemWriteF32, MemWriteF64,
    MemWriteHandle, MemWriteFunc,
    MemCopy, MemFill, MemCmp, MemLen,
    MemAlloc, MemFree, MemRealloc, MemIsNull, MemEq,
    GetSelfMem,
    FnToFuncRef,
    CallRef,
};

OptrichIntrinsic classifyOptrichIntrinsic(const WasmImport& imp) {
    if (imp.kind != WasmExternKind::Func || imp.module != "optrich") {
        return OptrichIntrinsic::None;
    }
    const std::string& f = imp.field;
    if (f == "mem_read_u8")     return OptrichIntrinsic::MemReadU8;
    if (f == "mem_read_i8")     return OptrichIntrinsic::MemReadI8;
    if (f == "mem_read_u16")    return OptrichIntrinsic::MemReadU16;
    if (f == "mem_read_i16")    return OptrichIntrinsic::MemReadI16;
    if (f == "mem_read_i32")    return OptrichIntrinsic::MemReadI32;
    if (f == "mem_read_i64")    return OptrichIntrinsic::MemReadI64;
    if (f == "mem_read_f32")    return OptrichIntrinsic::MemReadF32;
    if (f == "mem_read_f64")    return OptrichIntrinsic::MemReadF64;
    if (f == "mem_read_handle") return OptrichIntrinsic::MemReadHandle;
    if (f == "mem_read_func")   return OptrichIntrinsic::MemReadFunc;

    if (f == "mem_write_u8")     return OptrichIntrinsic::MemWriteU8;
    if (f == "mem_write_u16")    return OptrichIntrinsic::MemWriteU16;
    if (f == "mem_write_i32")    return OptrichIntrinsic::MemWriteI32;
    if (f == "mem_write_i64")    return OptrichIntrinsic::MemWriteI64;
    if (f == "mem_write_f32")    return OptrichIntrinsic::MemWriteF32;
    if (f == "mem_write_f64")    return OptrichIntrinsic::MemWriteF64;
    if (f == "mem_write_handle") return OptrichIntrinsic::MemWriteHandle;
    if (f == "mem_write_func")   return OptrichIntrinsic::MemWriteFunc;

    if (f == "mem_copy")    return OptrichIntrinsic::MemCopy;
    if (f == "mem_fill")    return OptrichIntrinsic::MemFill;
    if (f == "mem_cmp")     return OptrichIntrinsic::MemCmp;
    if (f == "mem_len")     return OptrichIntrinsic::MemLen;
    if (f == "mem_alloc")   return OptrichIntrinsic::MemAlloc;
    if (f == "mem_free")    return OptrichIntrinsic::MemFree;
    if (f == "mem_realloc") return OptrichIntrinsic::MemRealloc;
    if (f == "mem_is_null") return OptrichIntrinsic::MemIsNull;
    if (f == "mem_eq")      return OptrichIntrinsic::MemEq;

    if (f == "get_self_mem")  return OptrichIntrinsic::GetSelfMem;
    if (f == "fn_to_funcref") return OptrichIntrinsic::FnToFuncRef;
    if (f == "call_ref" || f.starts_with("call_ref_")) return OptrichIntrinsic::CallRef;
    return OptrichIntrinsic::None;
}

FuncType convertFuncType(const WasmFuncType& ft) {
    FuncType out;
    out.params.reserve(ft.params.size());
    for (WasmValType t : ft.params) out.params.push_back(toOptrichValType(t));
    out.results.reserve(ft.results.size());
    for (WasmValType t : ft.results) out.results.push_back(toOptrichValType(t));
    return out;
}

uint32_t internType(CompiledModule& cm, const FuncType& sig) {
    for (uint32_t i = 0; i < cm.types.size(); ++i) {
        if (cm.types[i] == sig) return i;
    }
    uint32_t idx = static_cast<uint32_t>(cm.types.size());
    cm.types.push_back(sig);
    return idx;
}

struct TranspileLayout {
    // Function mapping: wasmFuncIdx -> optrichFuncIdx (UINT32_MAX if inlined intrinsic)
    std::vector<uint32_t> funcRemap;
    std::vector<OptrichIntrinsic> importIntrinsics; // indexed by wasm imported func index
    std::vector<uint32_t> callRefTypeIdx;           // for CallRef intrinsics
    uint32_t realImportCount = 0;

    // Global mapping: wasmGlobalIdx -> optrichGlobalIdx
    std::vector<uint32_t> globalRemap;

    // Memory index -> optrichGlobalIdx (holding HandleId) & maxPages
    std::vector<uint32_t> memGlobalIdx;
    std::vector<uint32_t> memMaxPages;
    std::vector<uint32_t> memMinPages;
    std::vector<bool>     memIsImported;

    // Table index -> optrichGlobalIdx (holding HandleId), elemType, min/max
    std::vector<uint32_t>    tableGlobalIdx;
    std::vector<WasmValType> tableElemType;
    std::vector<uint32_t>    tableMin;
    std::vector<uint32_t>    tableMax;
    std::vector<bool>        tableIsImported;

    // Data segment index -> dataSegmentIdx in cm.dataSegments, plus globalIdx for passive/drop
    std::vector<uint32_t> dataSegIdx;
    std::vector<uint32_t> dataGlobalIdx;
    uint32_t emptyDataSegIdx = 0;

    // Elem segment index -> globalIdx (for passive elem segments)
    std::vector<uint32_t> elemGlobalIdx;
};

// Evaluate a simple constant expression for global initialization
CompiledGlobal lowerGlobalInit(const WasmGlobal& wg,
                               const TranspileLayout& layout) {
    CompiledGlobal cg;
    cg.type      = toOptrichValType(wg.type);
    cg.isMutable = wg.isMutable;

    if (wg.initExpr.empty()) {
        throw CompileError("wasm32 transpile error: empty global initializer");
    }
    const WasmInstr& ins = wg.initExpr[0];
    switch (ins.opcode) {
        case 0x41: // i32.const
            cg.initKind = CompiledGlobal::InitKind::ConstSlot;
            cg.initSlot = Slot::fromI32(static_cast<int32_t>(ins.i64_v));
            break;
        case 0x42: // i64.const
            cg.initKind = CompiledGlobal::InitKind::ConstSlot;
            cg.initSlot = Slot::fromI64(ins.i64_v);
            break;
        case 0x43: { // f32.const
            float v = 0.0f;
            uint32_t bits = static_cast<uint32_t>(ins.f_bits);
            std::memcpy(&v, &bits, 4);
            cg.initKind = CompiledGlobal::InitKind::ConstSlot;
            cg.initSlot = Slot::fromF32(v);
            break;
        }
        case 0x44: { // f64.const
            double v = 0.0;
            std::memcpy(&v, &ins.f_bits, 8);
            cg.initKind = CompiledGlobal::InitKind::ConstSlot;
            cg.initSlot = Slot::fromF64(v);
            break;
        }
        case 0xD0: // ref.null
            cg.initKind = CompiledGlobal::InitKind::ConstSlot;
            if (static_cast<WasmValType>(ins.u32_a) == WasmValType::ExternRef) {
                cg.initSlot = Slot::fromHandle(kNullHandle);
            } else {
                cg.initSlot = Slot::fromFuncRef(kNullFuncRef);
            }
            break;
        case 0xD2: // ref.func
            cg.initKind  = CompiledGlobal::InitKind::RefFunc;
            cg.initIndex = layout.funcRemap.at(ins.u32_a);
            break;
        case 0x23: // global.get
            cg.initKind  = CompiledGlobal::InitKind::GlobalGet;
            cg.initIndex = layout.globalRemap.at(ins.u32_a);
            break;
        default:
            throw CompileError("wasm32 transpile error: unsupported global init opcode 0x" +
                               std::to_string(ins.opcode));
    }
    return cg;
}

// ============================================================================
// Direct Bytecode Compiler for Wasm32 Functions
// ============================================================================
class WasmFuncTranspiler {
public:
    WasmFuncTranspiler(const WasmModule& wasm,
                       const CompiledModule& cm,
                       const TranspileLayout& layout,
                       uint32_t defIdx,
                       TranspileOptions opts)
        : wasm_(wasm), cm_(cm), layout_(layout), opts_(opts) {
        uint32_t typeIdx = wasm.funcTypeIndices[defIdx];
        const WasmFuncType& wft = wasm.types.at(typeIdx);
        const WasmFuncBody& body = wasm.codes[defIdx];

        out_.sig         = convertFuncType(wft);
        out_.typeIdx     = typeIdx;
        out_.paramCount  = static_cast<uint32_t>(out_.sig.params.size());
        out_.resultCount = static_cast<uint32_t>(out_.sig.results.size());

        uint32_t wasmFuncIdx = wasm.importedFuncCount() + defIdx;
        auto nit = wasm.funcNames.find(wasmFuncIdx);
        out_.name = (nit != wasm.funcNames.end()) ? nit->second : ("func_" + std::to_string(wasmFuncIdx));

        localTypes_.reserve(out_.paramCount + body.locals.size() + 6);
        for (ValType t : out_.sig.params) localTypes_.push_back(t);
        for (WasmValType wt : body.locals) localTypes_.push_back(toOptrichValType(wt));
        out_.localCount = static_cast<uint32_t>(localTypes_.size());
    }

    CompiledFunc compile(const WasmFuncBody& body) {
        ControlFrame root;
        root.kind        = ControlKind::Function;
        root.results     = out_.sig.results;
        root.stackHeight = 0;
        ctrl_.push_back(root);

        for (size_t i = 0; i < body.code.size(); ++i) {
            const WasmInstr& ins = body.code[i];
            // The final 0x0B closes the function itself
            if (ins.opcode == 0x0B && ctrl_.size() == 1) {
                break;
            }
            emitWasmInstr(ins);
        }

        // Patch any branches targeting function end
        uint32_t endPc = static_cast<uint32_t>(out_.code.size());
        for (uint32_t bIdx : ctrl_.back().endBranches) {
            out_.branches[bIdx].targetPc = endPc;
        }
        for (uint32_t jPc : ctrl_.back().endJumps) {
            out_.code[jPc].b = endPc;
        }
        emit(Op::Return);
        ctrl_.pop_back();

        out_.localCount = static_cast<uint32_t>(localTypes_.size());
        // Add small headroom for synthetic scratch sequences
        out_.maxStack += 8;

        if (opts_.enablePeephole) {
            runPeephole();
        }
        return std::move(out_);
    }

private:
    enum class ControlKind : uint8_t { Function, Block, Loop, If };

    struct ControlFrame {
        ControlKind kind = ControlKind::Block;
        std::vector<ValType> params;
        std::vector<ValType> results;
        size_t stackHeight = 0;
        bool unreachable = false;
        uint32_t loopStartPc = 0;
        uint32_t ifJumpIfZeroPc = 0;
        uint32_t ifThenEndJumpPc = 0;
        bool hasElse = false;
        std::vector<uint32_t> endBranches;
        std::vector<uint32_t> endJumps;
    };

    void emit(Op op, uint16_t a = 0, uint32_t b = 0) {
        out_.code.push_back(Instr{op, a, b});
    }

    uint32_t addConst64(uint64_t bits) {
        uint32_t idx = static_cast<uint32_t>(out_.constPool.size());
        out_.constPool.push_back(bits);
        return idx;
    }

    uint32_t allocScratchLocal(ValType t) {
        uint32_t idx = static_cast<uint32_t>(localTypes_.size());
        localTypes_.push_back(t);
        return idx;
    }

    uint32_t getScratchI32(size_t slot) {
        while (scratchI32_.size() <= slot) {
            scratchI32_.push_back(allocScratchLocal(ValType::I32));
        }
        return scratchI32_[slot];
    }

    uint32_t getScratchSlot(ValType t) {
        auto it = scratchByType_.find(static_cast<uint8_t>(t));
        if (it != scratchByType_.end()) return it->second;
        uint32_t idx = allocScratchLocal(t);
        scratchByType_[static_cast<uint8_t>(t)] = idx;
        return idx;
    }

    void pushType(ValType t) {
        valStack_.push_back(t);
        if (valStack_.size() > out_.maxStack) {
            out_.maxStack = static_cast<uint32_t>(valStack_.size());
        }
    }

    std::optional<ValType> popAny() {
        ControlFrame& cf = ctrl_.back();
        if (valStack_.size() <= cf.stackHeight) {
            return std::nullopt;
        }
        auto top = valStack_.back();
        valStack_.pop_back();
        return top;
    }

    void popN(size_t n) {
        for (size_t i = 0; i < n; ++i) popAny();
    }

    void markUnreachable() {
        ControlFrame& cf = ctrl_.back();
        valStack_.resize(cf.stackHeight);
        cf.unreachable = true;
    }

    const std::vector<ValType>& labelTypes(const ControlFrame& cf) const {
        return (cf.kind == ControlKind::Loop) ? cf.params : cf.results;
    }

    void resolveBlockSig(const WasmBlockType& bt,
                         std::vector<ValType>& params,
                         std::vector<ValType>& results) {
        switch (bt.kind) {
            case WasmBlockType::Kind::Empty:
                break;
            case WasmBlockType::Kind::ValType:
                results.push_back(toOptrichValType(bt.valType));
                break;
            case WasmBlockType::Kind::TypeIdx: {
                const FuncType& sig = cm_.types.at(bt.typeIdx);
                params  = sig.params;
                results = sig.results;
                break;
            }
        }
    }

    uint32_t makeBranchInfo(size_t depth) {
        ControlFrame& target = ctrl_[ctrl_.size() - 1 - depth];
        const auto& ltypes = labelTypes(target);
        uint32_t arity = static_cast<uint32_t>(ltypes.size());
        uint32_t dropCount = ctrl_.back().unreachable
                                 ? 0u
                                 : (valStack_.size() >= target.stackHeight
                                        ? static_cast<uint32_t>(valStack_.size() - target.stackHeight)
                                        : 0u);
        uint32_t bIdx = static_cast<uint32_t>(out_.branches.size());
        BranchInfo bi;
        bi.dropCount = dropCount;
        bi.arity     = arity;
        if (target.kind == ControlKind::Loop) {
            bi.targetPc = target.loopStartPc;
        } else {
            bi.targetPc = 0;
            target.endBranches.push_back(bIdx);
        }
        out_.branches.push_back(bi);
        return bIdx;
    }

    void emitBranch(size_t depth, bool conditional) {
        if (conditional) popAny();
        ControlFrame& target = ctrl_[ctrl_.size() - 1 - depth];
        const auto& ltypes = labelTypes(target);
        popN(ltypes.size());

        if (!conditional && depth == ctrl_.size() - 1) {
            emit(Op::Return);
            markUnreachable();
            return;
        }

        uint32_t dropCheck = ctrl_.back().unreachable
                                 ? 0u
                                 : (valStack_.size() >= target.stackHeight
                                        ? static_cast<uint32_t>(valStack_.size() - target.stackHeight)
                                        : 0u);
        if (dropCheck == 0) {
            uint32_t pc = static_cast<uint32_t>(out_.code.size());
            Op op = conditional ? Op::JumpIfNonZero : Op::Jump;
            if (target.kind == ControlKind::Loop) {
                emit(op, 0, target.loopStartPc);
            } else {
                emit(op, 0, 0);
                target.endJumps.push_back(pc);
            }
        } else {
            uint32_t bIdx = makeBranchInfo(depth);
            emit(conditional ? Op::BrIf : Op::Br, 0, bIdx);
        }

        if (conditional) {
            for (ValType t : ltypes) pushType(t);
        } else {
            markUnreachable();
        }
    }

    // Emit bounds-checked table element read: assumes idx is in local `idxLocal`, pushes FuncRef/Handle
    void emitTableRead(uint32_t tableIdx, uint32_t idxLocal) {
        uint32_t tblG = layout_.tableGlobalIdx.at(tableIdx);
        bool isFunc = (layout_.tableElemType.at(tableIdx) == WasmValType::FuncRef);
        // Bounds check: if (idx >= (mem.len(tbl) >> 2)) unreachable
        emit(Op::LocalGet, 0, idxLocal);
        emit(Op::GlobalGet, 0, tblG);
        emit(Op::MemLen);
        emit(Op::I32Const, 0, 2);
        emit(Op::I32ShrU);
        emit(Op::I32LtU);
        uint32_t okJump = static_cast<uint32_t>(out_.code.size());
        emit(Op::JumpIfNonZero, 0, 0);
        emit(Op::Unreachable);
        out_.code[okJump].b = static_cast<uint32_t>(out_.code.size());

        emit(Op::GlobalGet, 0, tblG);
        emit(Op::LocalGet, 0, idxLocal);
        emit(Op::I32Const, 0, 2);
        emit(Op::I32Shl);
        emit(isFunc ? Op::MemReadFunc : Op::MemReadHandle);
    }

    // Emit bounds-checked table element write: assumes idx in idxLocal and val in valLocal
    void emitTableWrite(uint32_t tableIdx, uint32_t idxLocal, uint32_t valLocal) {
        uint32_t tblG = layout_.tableGlobalIdx.at(tableIdx);
        bool isFunc = (layout_.tableElemType.at(tableIdx) == WasmValType::FuncRef);
        emit(Op::LocalGet, 0, idxLocal);
        emit(Op::GlobalGet, 0, tblG);
        emit(Op::MemLen);
        emit(Op::I32Const, 0, 2);
        emit(Op::I32ShrU);
        emit(Op::I32LtU);
        uint32_t okJump = static_cast<uint32_t>(out_.code.size());
        emit(Op::JumpIfNonZero, 0, 0);
        emit(Op::Unreachable);
        out_.code[okJump].b = static_cast<uint32_t>(out_.code.size());

        emit(Op::GlobalGet, 0, tblG);
        emit(Op::LocalGet, 0, idxLocal);
        emit(Op::I32Const, 0, 2);
        emit(Op::I32Shl);
        emit(Op::LocalGet, 0, valLocal);
        emit(isFunc ? Op::MemWriteFunc : Op::MemWriteHandle);
    }

    void emitMemLoad(Op fusedOp, Op unfusedOp, uint32_t memIdx, uint32_t offset, ValType resType) {
        uint32_t memG = layout_.memGlobalIdx.at(memIdx);
        popAny(); // addr
        if (opts_.fuseGlobalMem && memG <= UINT16_MAX) {
            emit(fusedOp, static_cast<uint16_t>(memG), offset);
        } else {
            uint32_t tmp = getScratchI32(0);
            emit(Op::LocalSet, 0, tmp);
            emit(Op::GlobalGet, 0, memG);
            emit(Op::LocalGet, 0, tmp);
            if (offset != 0) {
                emit(Op::I32Const, 0, offset);
                emit(Op::I32Add);
            }
            emit(unfusedOp);
        }
        pushType(resType);
    }

    void emitMemStore(Op fusedOp, Op unfusedOp, uint32_t memIdx, uint32_t offset, ValType valType) {
        uint32_t memG = layout_.memGlobalIdx.at(memIdx);
        popAny(); // val
        popAny(); // addr
        if (opts_.fuseGlobalMem && memG <= UINT16_MAX) {
            emit(fusedOp, static_cast<uint16_t>(memG), offset);
        } else {
            uint32_t tmpVal  = getScratchSlot(valType);
            uint32_t tmpAddr = getScratchI32(0);
            emit(Op::LocalSet, 0, tmpVal);
            emit(Op::LocalSet, 0, tmpAddr);
            emit(Op::GlobalGet, 0, memG);
            emit(Op::LocalGet, 0, tmpAddr);
            if (offset != 0) {
                emit(Op::I32Const, 0, offset);
                emit(Op::I32Add);
            }
            emit(Op::LocalGet, 0, tmpVal);
            emit(unfusedOp);
        }
    }

    void emitIntrinsic(OptrichIntrinsic intr, uint32_t wasmFuncIdx) {
        switch (intr) {
            case OptrichIntrinsic::MemReadU8:     popN(2); emit(Op::MemReadU8);     pushType(ValType::I32); break;
            case OptrichIntrinsic::MemReadI8:     popN(2); emit(Op::MemReadI8);     pushType(ValType::I32); break;
            case OptrichIntrinsic::MemReadU16:    popN(2); emit(Op::MemReadU16);    pushType(ValType::I32); break;
            case OptrichIntrinsic::MemReadI16:    popN(2); emit(Op::MemReadI16);    pushType(ValType::I32); break;
            case OptrichIntrinsic::MemReadI32:    popN(2); emit(Op::MemReadI32);    pushType(ValType::I32); break;
            case OptrichIntrinsic::MemReadI64:    popN(2); emit(Op::MemReadI64);    pushType(ValType::I64); break;
            case OptrichIntrinsic::MemReadF32:    popN(2); emit(Op::MemReadF32);    pushType(ValType::F32); break;
            case OptrichIntrinsic::MemReadF64:    popN(2); emit(Op::MemReadF64);    pushType(ValType::F64); break;
            case OptrichIntrinsic::MemReadHandle: popN(2); emit(Op::MemReadHandle); pushType(ValType::Handle); break;
            case OptrichIntrinsic::MemReadFunc:   popN(2); emit(Op::MemReadFunc);   pushType(ValType::FuncRef); break;

            case OptrichIntrinsic::MemWriteU8:     popN(3); emit(Op::MemWriteU8);     break;
            case OptrichIntrinsic::MemWriteU16:    popN(3); emit(Op::MemWriteU16);    break;
            case OptrichIntrinsic::MemWriteI32:    popN(3); emit(Op::MemWriteI32);    break;
            case OptrichIntrinsic::MemWriteI64:    popN(3); emit(Op::MemWriteI64);    break;
            case OptrichIntrinsic::MemWriteF32:    popN(3); emit(Op::MemWriteF32);    break;
            case OptrichIntrinsic::MemWriteF64:    popN(3); emit(Op::MemWriteF64);    break;
            case OptrichIntrinsic::MemWriteHandle: popN(3); emit(Op::MemWriteHandle); break;
            case OptrichIntrinsic::MemWriteFunc:   popN(3); emit(Op::MemWriteFunc);   break;

            case OptrichIntrinsic::MemCopy:    popN(5); emit(Op::MemCopy);    break;
            case OptrichIntrinsic::MemFill:    popN(4); emit(Op::MemFill);    break;
            case OptrichIntrinsic::MemCmp:     popN(5); emit(Op::MemCmp);     pushType(ValType::I32); break;
            case OptrichIntrinsic::MemLen:     popN(1); emit(Op::MemLen);     pushType(ValType::I32); break;
            case OptrichIntrinsic::MemAlloc:   popN(1); emit(Op::MemAlloc);   pushType(ValType::Handle); break;
            case OptrichIntrinsic::MemFree:    popN(1); emit(Op::MemFree);    break;
            case OptrichIntrinsic::MemRealloc: popN(2); emit(Op::MemRealloc); pushType(ValType::Handle); break;
            case OptrichIntrinsic::MemIsNull:  popN(1); emit(Op::MemIsNull);  pushType(ValType::I32); break;
            case OptrichIntrinsic::MemEq:      popN(2); emit(Op::MemEq);      pushType(ValType::I32); break;

            case OptrichIntrinsic::GetSelfMem:
                if (layout_.memGlobalIdx.empty()) {
                    throw CompileError("optrich.get_self_mem used in module with no memory");
                }
                emit(Op::GlobalGet, 0, layout_.memGlobalIdx[0]);
                pushType(ValType::Handle);
                break;

            case OptrichIntrinsic::FnToFuncRef: {
                if (layout_.tableGlobalIdx.empty()) {
                    throw CompileError("optrich.fn_to_funcref used in module with no function table");
                }
                popAny(); // fp_idx
                uint32_t tmp = getScratchI32(0);
                emit(Op::LocalSet, 0, tmp);
                emitTableRead(0, tmp);
                pushType(ValType::FuncRef);
                break;
            }

            case OptrichIntrinsic::CallRef: {
                uint32_t sigTypeIdx = layout_.callRefTypeIdx.at(wasmFuncIdx);
                const FuncType& sig = cm_.types.at(sigTypeIdx);
                // Stack has [args..., cb: funcref]
                popN(sig.params.size() + 1);
                emit(Op::CallRef, 0, sigTypeIdx);
                for (ValType r : sig.results) pushType(r);
                break;
            }

            case OptrichIntrinsic::None:
                break;
        }
    }

    void emitWasmInstr(const WasmInstr& ins) {
        switch (ins.opcode) {
            // ---- Control ----
            case 0x00: emit(Op::Unreachable); markUnreachable(); break;
            case 0x01: emit(Op::Nop); break;
            case 0x02: // block
            case 0x03: { // loop
                ControlFrame cf;
                cf.kind = (ins.opcode == 0x02) ? ControlKind::Block : ControlKind::Loop;
                resolveBlockSig(ins.blockType, cf.params, cf.results);
                popN(cf.params.size());
                cf.stackHeight = valStack_.size();
                for (ValType t : cf.params) pushType(t);
                cf.loopStartPc = static_cast<uint32_t>(out_.code.size());
                ctrl_.push_back(std::move(cf));
                break;
            }
            case 0x04: { // if
                popAny(); // cond
                ControlFrame cf;
                cf.kind = ControlKind::If;
                resolveBlockSig(ins.blockType, cf.params, cf.results);
                popN(cf.params.size());
                cf.stackHeight = valStack_.size();
                for (ValType t : cf.params) pushType(t);
                cf.ifJumpIfZeroPc = static_cast<uint32_t>(out_.code.size());
                emit(Op::JumpIfZero, 0, 0);
                ctrl_.push_back(std::move(cf));
                break;
            }
            case 0x05: { // else
                ControlFrame& cf = ctrl_.back();
                cf.ifThenEndJumpPc = static_cast<uint32_t>(out_.code.size());
                emit(Op::Jump, 0, 0);
                out_.code[cf.ifJumpIfZeroPc].b = static_cast<uint32_t>(out_.code.size());
                cf.hasElse = true;
                cf.unreachable = false;
                valStack_.resize(cf.stackHeight);
                for (ValType t : cf.params) pushType(t);
                break;
            }
            case 0x0B: { // end
                ControlFrame cf = ctrl_.back();
                uint32_t endPc = static_cast<uint32_t>(out_.code.size());
                if (cf.kind == ControlKind::If) {
                    if (cf.hasElse) {
                        out_.code[cf.ifThenEndJumpPc].b = endPc;
                    } else {
                        out_.code[cf.ifJumpIfZeroPc].b = endPc;
                    }
                }
                for (uint32_t bIdx : cf.endBranches) out_.branches[bIdx].targetPc = endPc;
                for (uint32_t jPc : cf.endJumps) out_.code[jPc].b = endPc;
                ctrl_.pop_back();
                valStack_.resize(cf.stackHeight);
                for (ValType t : cf.results) pushType(t);
                break;
            }
            case 0x0C: emitBranch(ins.u32_a, false); break;
            case 0x0D: emitBranch(ins.u32_a, true); break;
            case 0x0E: { // br_table
                popAny(); // selector
                const auto& defTypes = labelTypes(ctrl_[ctrl_.size() - 1 - ins.brTableDefault]);
                popN(defTypes.size());
                BrTableInfo tbl;
                for (uint32_t d : ins.brTableTargets) {
                    tbl.branchIndices.push_back(makeBranchInfo(d));
                }
                tbl.defaultBranchIdx = makeBranchInfo(ins.brTableDefault);
                uint32_t tblIdx = static_cast<uint32_t>(out_.brTables.size());
                out_.brTables.push_back(std::move(tbl));
                emit(Op::BrTable, 0, tblIdx);
                markUnreachable();
                break;
            }
            case 0x0F:
                popN(out_.sig.results.size());
                emit(Op::Return);
                markUnreachable();
                break;
            case 0x10: { // call
                uint32_t wIdx = ins.u32_a;
                if (wIdx < layout_.importIntrinsics.size() &&
                    layout_.importIntrinsics[wIdx] != OptrichIntrinsic::None) {
                    emitIntrinsic(layout_.importIntrinsics[wIdx], wIdx);
                    break;
                }
                uint32_t optIdx = layout_.funcRemap.at(wIdx);
                const FuncType& sig = cm_.funcSig(optIdx);
                popN(sig.params.size());
                if (optIdx < cm_.imports.size()) {
                    emit(Op::CallImport, 0, optIdx);
                } else {
                    emit(Op::CallLocal, 0, optIdx - static_cast<uint32_t>(cm_.imports.size()));
                }
                for (ValType r : sig.results) pushType(r);
                break;
            }
            case 0x11: { // call_indirect (typeIdx = u32_a, tableIdx = u32_b)
                const FuncType& sig = cm_.types.at(ins.u32_a);
                popAny(); // table elem idx
                uint32_t tmp = getScratchI32(0);
                emit(Op::LocalSet, 0, tmp);
                emitTableRead(ins.u32_b, tmp);
                popN(sig.params.size());
                emit(Op::CallRef, 0, ins.u32_a);
                for (ValType r : sig.results) pushType(r);
                break;
            }

            // ---- Parametric ----
            case 0x1A: popAny(); emit(Op::Drop); break;
            case 0x1B:
            case 0x1C: {
                popAny(); // cond
                auto t2 = popAny();
                auto t1 = popAny();
                emit(Op::Select);
                if (!ins.selectTypes.empty()) {
                    pushType(toOptrichValType(ins.selectTypes[0]));
                } else if (t1.has_value()) {
                    pushType(*t1);
                } else if (t2.has_value()) {
                    pushType(*t2);
                } else {
                    pushType(ValType::I32);
                }
                break;
            }

            // ---- Locals & Globals ----
            case 0x20: emit(Op::LocalGet, 0, ins.u32_a); pushType(localTypes_.at(ins.u32_a)); break;
            case 0x21: popAny(); emit(Op::LocalSet, 0, ins.u32_a); break;
            case 0x22: emit(Op::LocalTee, 0, ins.u32_a); break;
            case 0x23: {
                uint32_t g = layout_.globalRemap.at(ins.u32_a);
                emit(Op::GlobalGet, 0, g);
                pushType(cm_.globalType(g));
                break;
            }
            case 0x24: {
                uint32_t g = layout_.globalRemap.at(ins.u32_a);
                popAny();
                emit(Op::GlobalSet, 0, g);
                break;
            }

            // ---- Table get/set ----
            case 0x25: { // table.get
                popAny(); // idx
                uint32_t tmp = getScratchI32(0);
                emit(Op::LocalSet, 0, tmp);
                emitTableRead(ins.u32_a, tmp);
                pushType(toOptrichValType(layout_.tableElemType.at(ins.u32_a)));
                break;
            }
            case 0x26: { // table.set
                ValType elemT = toOptrichValType(layout_.tableElemType.at(ins.u32_a));
                popN(2);
                uint32_t tmpVal = getScratchSlot(elemT);
                uint32_t tmpIdx = getScratchI32(0);
                emit(Op::LocalSet, 0, tmpVal);
                emit(Op::LocalSet, 0, tmpIdx);
                emitTableWrite(ins.u32_a, tmpIdx, tmpVal);
                break;
            }

            // ---- Memory Loads ----
            case 0x28: emitMemLoad(Op::GlobalMemReadI32, Op::MemReadI32, ins.u32_c, ins.u32_b, ValType::I32); break;
            case 0x29: emitMemLoad(Op::GlobalMemReadI64, Op::MemReadI64, ins.u32_c, ins.u32_b, ValType::I64); break;
            case 0x2A: emitMemLoad(Op::GlobalMemReadF32, Op::MemReadF32, ins.u32_c, ins.u32_b, ValType::F32); break;
            case 0x2B: emitMemLoad(Op::GlobalMemReadF64, Op::MemReadF64, ins.u32_c, ins.u32_b, ValType::F64); break;
            case 0x2C: emitMemLoad(Op::GlobalMemReadI8,  Op::MemReadI8,  ins.u32_c, ins.u32_b, ValType::I32); break;
            case 0x2D: emitMemLoad(Op::GlobalMemReadU8,  Op::MemReadU8,  ins.u32_c, ins.u32_b, ValType::I32); break;
            case 0x2E: emitMemLoad(Op::GlobalMemReadI16, Op::MemReadI16, ins.u32_c, ins.u32_b, ValType::I32); break;
            case 0x2F: emitMemLoad(Op::GlobalMemReadU16, Op::MemReadU16, ins.u32_c, ins.u32_b, ValType::I32); break;
            case 0x30: emitMemLoad(Op::GlobalMemReadI8,  Op::MemReadI8,  ins.u32_c, ins.u32_b, ValType::I32); popAny(); emit(Op::I64ExtendI32S); pushType(ValType::I64); break;
            case 0x31: emitMemLoad(Op::GlobalMemReadU8,  Op::MemReadU8,  ins.u32_c, ins.u32_b, ValType::I32); popAny(); emit(Op::I64ExtendI32U); pushType(ValType::I64); break;
            case 0x32: emitMemLoad(Op::GlobalMemReadI16, Op::MemReadI16, ins.u32_c, ins.u32_b, ValType::I32); popAny(); emit(Op::I64ExtendI32S); pushType(ValType::I64); break;
            case 0x33: emitMemLoad(Op::GlobalMemReadU16, Op::MemReadU16, ins.u32_c, ins.u32_b, ValType::I32); popAny(); emit(Op::I64ExtendI32U); pushType(ValType::I64); break;
            case 0x34: emitMemLoad(Op::GlobalMemReadI32, Op::MemReadI32, ins.u32_c, ins.u32_b, ValType::I32); popAny(); emit(Op::I64ExtendI32S); pushType(ValType::I64); break;
            case 0x35: emitMemLoad(Op::GlobalMemReadI32, Op::MemReadI32, ins.u32_c, ins.u32_b, ValType::I32); popAny(); emit(Op::I64ExtendI32U); pushType(ValType::I64); break;

            // ---- Memory Stores ----
            case 0x36: emitMemStore(Op::GlobalMemWriteI32, Op::MemWriteI32, ins.u32_c, ins.u32_b, ValType::I32); break;
            case 0x37: emitMemStore(Op::GlobalMemWriteI64, Op::MemWriteI64, ins.u32_c, ins.u32_b, ValType::I64); break;
            case 0x38: emitMemStore(Op::GlobalMemWriteF32, Op::MemWriteF32, ins.u32_c, ins.u32_b, ValType::F32); break;
            case 0x39: emitMemStore(Op::GlobalMemWriteF64, Op::MemWriteF64, ins.u32_c, ins.u32_b, ValType::F64); break;
            case 0x3A: emitMemStore(Op::GlobalMemWriteU8,  Op::MemWriteU8,  ins.u32_c, ins.u32_b, ValType::I32); break;
            case 0x3B: emitMemStore(Op::GlobalMemWriteU16, Op::MemWriteU16, ins.u32_c, ins.u32_b, ValType::I32); break;
            case 0x3C: emit(Op::I32WrapI64); emitMemStore(Op::GlobalMemWriteU8,  Op::MemWriteU8,  ins.u32_c, ins.u32_b, ValType::I32); break;
            case 0x3D: emit(Op::I32WrapI64); emitMemStore(Op::GlobalMemWriteU16, Op::MemWriteU16, ins.u32_c, ins.u32_b, ValType::I32); break;
            case 0x3E: emit(Op::I32WrapI64); emitMemStore(Op::GlobalMemWriteI32, Op::MemWriteI32, ins.u32_c, ins.u32_b, ValType::I32); break;

            // ---- Memory size & grow ----
            case 0x3F: { // memory.size
                uint32_t memG = layout_.memGlobalIdx.at(ins.u32_a);
                emit(Op::GlobalGet, 0, memG);
                emit(Op::MemLen);
                emit(Op::I32Const, 0, 16);
                emit(Op::I32ShrU);
                pushType(ValType::I32);
                break;
            }
            case 0x40: { // memory.grow
                uint32_t memG = layout_.memGlobalIdx.at(ins.u32_a);
                uint32_t maxP = layout_.memMaxPages.at(ins.u32_a);
                popAny();
                emit(Op::GlobalMemGrow, static_cast<uint16_t>(memG), maxP);
                pushType(ValType::I32);
                break;
            }

            // ---- Constants ----
            case 0x41: {
                uint32_t bits = static_cast<uint32_t>(static_cast<int32_t>(ins.i64_v));
                emit(Op::I32Const, 0, bits);
                pushType(ValType::I32);
                break;
            }
            case 0x42: {
                uint64_t bits = static_cast<uint64_t>(ins.i64_v);
                emit(Op::I64Const, 0, addConst64(bits));
                pushType(ValType::I64);
                break;
            }
            case 0x43:
                emit(Op::F32Const, 0, static_cast<uint32_t>(ins.f_bits));
                pushType(ValType::F32);
                break;
            case 0x44:
                emit(Op::F64Const, 0, addConst64(ins.f_bits));
                pushType(ValType::F64);
                break;

            // ---- Reference ops ----
            case 0xD0: { // ref.null
                if (static_cast<WasmValType>(ins.u32_a) == WasmValType::ExternRef) {
                    emit(Op::HandleNull);
                    pushType(ValType::Handle);
                } else {
                    emit(Op::RefNullFunc);
                    pushType(ValType::FuncRef);
                }
                break;
            }
            case 0xD1: { // ref.is_null
                auto top = popAny();
                if (top.has_value() && *top == ValType::Handle) {
                    emit(Op::MemIsNull);
                } else {
                    emit(Op::RefIsNull);
                }
                pushType(ValType::I32);
                break;
            }
            case 0xD2: { // ref.func
                uint32_t optIdx = layout_.funcRemap.at(ins.u32_a);
                emit(Op::RefFunc, 0, optIdx);
                pushType(ValType::FuncRef);
                break;
            }

            // ---- 0xFC Extended Ops ----
            case 0xFC: emitFcOp(ins); break;

            // ---- Numeric Ops (0x45..0xC4) ----
            default: emitNumericOp(ins.opcode); break;
        }
    }

    void emitFcOp(const WasmInstr& ins) {
        switch (ins.fcSubOp) {
            case 0: popAny(); emit(Op::I32TruncSatF32S); pushType(ValType::I32); break;
            case 1: popAny(); emit(Op::I32TruncSatF32U); pushType(ValType::I32); break;
            case 2: popAny(); emit(Op::I32TruncSatF64S); pushType(ValType::I32); break;
            case 3: popAny(); emit(Op::I32TruncSatF64U); pushType(ValType::I32); break;
            case 4: popAny(); emit(Op::I64TruncSatF32S); pushType(ValType::I64); break;
            case 5: popAny(); emit(Op::I64TruncSatF32U); pushType(ValType::I64); break;
            case 6: popAny(); emit(Op::I64TruncSatF64S); pushType(ValType::I64); break;
            case 7: popAny(); emit(Op::I64TruncSatF64U); pushType(ValType::I64); break;

            case 8: { // memory.init dataIdx memIdx: [dst, src, len]
                popN(3);
                uint32_t tLen = getScratchI32(0), tSrc = getScratchI32(1), tDst = getScratchI32(2);
                emit(Op::LocalSet, 0, tLen);
                emit(Op::LocalSet, 0, tSrc);
                emit(Op::LocalSet, 0, tDst);
                emit(Op::GlobalGet, 0, layout_.memGlobalIdx.at(ins.u32_b));
                emit(Op::LocalGet, 0, tDst);
                emit(Op::GlobalGet, 0, layout_.dataGlobalIdx.at(ins.u32_a));
                emit(Op::LocalGet, 0, tSrc);
                emit(Op::LocalGet, 0, tLen);
                emit(Op::MemCopy);
                break;
            }
            case 9: { // data.drop dataIdx
                emit(Op::MemData, 0, layout_.emptyDataSegIdx);
                emit(Op::GlobalSet, 0, layout_.dataGlobalIdx.at(ins.u32_a));
                break;
            }
            case 10: { // memory.copy dstMem srcMem: [dst, src, len]
                popN(3);
                uint32_t tLen = getScratchI32(0), tSrc = getScratchI32(1), tDst = getScratchI32(2);
                emit(Op::LocalSet, 0, tLen);
                emit(Op::LocalSet, 0, tSrc);
                emit(Op::LocalSet, 0, tDst);
                emit(Op::GlobalGet, 0, layout_.memGlobalIdx.at(ins.u32_a));
                emit(Op::LocalGet, 0, tDst);
                emit(Op::GlobalGet, 0, layout_.memGlobalIdx.at(ins.u32_b));
                emit(Op::LocalGet, 0, tSrc);
                emit(Op::LocalGet, 0, tLen);
                emit(Op::MemCopy);
                break;
            }
            case 11: { // memory.fill memIdx: [dst, val, len]
                popN(3);
                uint32_t tLen = getScratchI32(0), tVal = getScratchI32(1), tDst = getScratchI32(2);
                emit(Op::LocalSet, 0, tLen);
                emit(Op::LocalSet, 0, tVal);
                emit(Op::LocalSet, 0, tDst);
                emit(Op::GlobalGet, 0, layout_.memGlobalIdx.at(ins.u32_a));
                emit(Op::LocalGet, 0, tDst);
                emit(Op::LocalGet, 0, tVal);
                emit(Op::LocalGet, 0, tLen);
                emit(Op::MemFill);
                break;
            }
            case 12: { // table.init elemIdx tableIdx: [d, s, n]
                popN(3);
                uint32_t tN = getScratchI32(0), tS = getScratchI32(1), tD = getScratchI32(2);
                emit(Op::LocalSet, 0, tN);
                emit(Op::LocalSet, 0, tS);
                emit(Op::LocalSet, 0, tD);
                emit(Op::GlobalGet, 0, layout_.tableGlobalIdx.at(ins.u32_b));
                emit(Op::LocalGet, 0, tD); emit(Op::I32Const, 0, 2); emit(Op::I32Shl);
                emit(Op::GlobalGet, 0, layout_.elemGlobalIdx.at(ins.u32_a));
                emit(Op::LocalGet, 0, tS); emit(Op::I32Const, 0, 2); emit(Op::I32Shl);
                emit(Op::LocalGet, 0, tN); emit(Op::I32Const, 0, 2); emit(Op::I32Shl);
                emit(Op::MemCopy);
                break;
            }
            case 13: { // elem.drop elemIdx
                emit(Op::MemData, 0, layout_.emptyDataSegIdx);
                emit(Op::GlobalSet, 0, layout_.elemGlobalIdx.at(ins.u32_a));
                break;
            }
            case 14: { // table.copy dstTable srcTable: [d, s, n]
                popN(3);
                uint32_t tN = getScratchI32(0), tS = getScratchI32(1), tD = getScratchI32(2);
                emit(Op::LocalSet, 0, tN);
                emit(Op::LocalSet, 0, tS);
                emit(Op::LocalSet, 0, tD);
                emit(Op::GlobalGet, 0, layout_.tableGlobalIdx.at(ins.u32_a));
                emit(Op::LocalGet, 0, tD); emit(Op::I32Const, 0, 2); emit(Op::I32Shl);
                emit(Op::GlobalGet, 0, layout_.tableGlobalIdx.at(ins.u32_b));
                emit(Op::LocalGet, 0, tS); emit(Op::I32Const, 0, 2); emit(Op::I32Shl);
                emit(Op::LocalGet, 0, tN); emit(Op::I32Const, 0, 2); emit(Op::I32Shl);
                emit(Op::MemCopy);
                break;
            }
            case 15: { // table.grow tableIdx: [initVal, delta] -> oldSize or -1
                uint32_t tblIdx = ins.u32_a;
                uint32_t tblG   = layout_.tableGlobalIdx.at(tblIdx);
                uint32_t maxSz  = layout_.tableMax.at(tblIdx);
                ValType elemT   = toOptrichValType(layout_.tableElemType.at(tblIdx));
                popN(2);
                uint32_t tDelta = getScratchI32(0);
                uint32_t tOld   = getScratchI32(1);
                uint32_t tNew   = getScratchI32(2);
                uint32_t tI     = getScratchI32(3);
                uint32_t tVal   = getScratchSlot(elemT);
                emit(Op::LocalSet, 0, tDelta);
                emit(Op::LocalSet, 0, tVal);

                // old = mem.len(tbl) >> 2
                emit(Op::GlobalGet, 0, tblG);
                emit(Op::MemLen);
                emit(Op::I32Const, 0, 2);
                emit(Op::I32ShrU);
                emit(Op::LocalTee, 0, tOld);
                emit(Op::LocalGet, 0, tDelta);
                emit(Op::I32Add);
                emit(Op::LocalTee, 0, tNew);
                // if new < old (wrap) || new > maxSz -> return -1
                emit(Op::LocalGet, 0, tOld);
                emit(Op::I32LtU);
                emit(Op::LocalGet, 0, tNew);
                emit(Op::I32Const, 0, maxSz);
                emit(Op::I32GtU);
                emit(Op::I32Or);
                uint32_t okJump = static_cast<uint32_t>(out_.code.size());
                emit(Op::JumpIfZero, 0, 0);
                emit(Op::I32Const, 0, static_cast<uint32_t>(-1));
                uint32_t endJump = static_cast<uint32_t>(out_.code.size());
                emit(Op::Jump, 0, 0);

                out_.code[okJump].b = static_cast<uint32_t>(out_.code.size());
                emit(Op::GlobalGet, 0, tblG);
                emit(Op::LocalGet, 0, tNew);
                emit(Op::I32Const, 0, 2);
                emit(Op::I32Shl);
                emit(Op::MemRealloc);
                emit(Op::GlobalSet, 0, tblG);

                // Fill [tOld .. tNew) with tVal
                emit(Op::LocalGet, 0, tOld);
                emit(Op::LocalSet, 0, tI);
                uint32_t loopStart = static_cast<uint32_t>(out_.code.size());
                emit(Op::LocalGet, 0, tI);
                emit(Op::LocalGet, 0, tNew);
                emit(Op::I32GeU);
                uint32_t loopExit = static_cast<uint32_t>(out_.code.size());
                emit(Op::JumpIfNonZero, 0, 0);
                emit(Op::GlobalGet, 0, tblG);
                emit(Op::LocalGet, 0, tI);
                emit(Op::I32Const, 0, 2);
                emit(Op::I32Shl);
                emit(Op::LocalGet, 0, tVal);
                emit(elemT == ValType::FuncRef ? Op::MemWriteFunc : Op::MemWriteHandle);
                emit(Op::LocalGet, 0, tI);
                emit(Op::I32Const, 0, 1);
                emit(Op::I32Add);
                emit(Op::LocalSet, 0, tI);
                emit(Op::Jump, 0, loopStart);
                out_.code[loopExit].b = static_cast<uint32_t>(out_.code.size());

                emit(Op::LocalGet, 0, tOld);
                out_.code[endJump].b = static_cast<uint32_t>(out_.code.size());
                pushType(ValType::I32);
                break;
            }
            case 16: { // table.size tableIdx
                emit(Op::GlobalGet, 0, layout_.tableGlobalIdx.at(ins.u32_a));
                emit(Op::MemLen);
                emit(Op::I32Const, 0, 2);
                emit(Op::I32ShrU);
                pushType(ValType::I32);
                break;
            }
            case 17: { // table.fill tableIdx: [i, val, n]
                uint32_t tblIdx = ins.u32_a;
                ValType elemT   = toOptrichValType(layout_.tableElemType.at(tblIdx));
                popN(3);
                uint32_t tN   = getScratchI32(0);
                uint32_t tI   = getScratchI32(1);
                uint32_t tEnd = getScratchI32(2);
                uint32_t tVal = getScratchSlot(elemT);
                emit(Op::LocalSet, 0, tN);
                emit(Op::LocalSet, 0, tVal);
                emit(Op::LocalSet, 0, tI);
                emit(Op::LocalGet, 0, tI);
                emit(Op::LocalGet, 0, tN);
                emit(Op::I32Add);
                emit(Op::LocalSet, 0, tEnd);
                uint32_t loopStart = static_cast<uint32_t>(out_.code.size());
                emit(Op::LocalGet, 0, tI);
                emit(Op::LocalGet, 0, tEnd);
                emit(Op::I32GeU);
                uint32_t loopExit = static_cast<uint32_t>(out_.code.size());
                emit(Op::JumpIfNonZero, 0, 0);
                emitTableWrite(tblIdx, tI, tVal);
                emit(Op::LocalGet, 0, tI);
                emit(Op::I32Const, 0, 1);
                emit(Op::I32Add);
                emit(Op::LocalSet, 0, tI);
                emit(Op::Jump, 0, loopStart);
                out_.code[loopExit].b = static_cast<uint32_t>(out_.code.size());
                break;
            }
            default:
                throw CompileError("wasm32 transpile error: unsupported 0xFC sub-opcode " +
                                   std::to_string(ins.fcSubOp));
        }
    }

    void emitNumericOp(uint8_t op) {
        auto u1 = [&](Op mop, ValType res) { popAny(); emit(mop); pushType(res); };
        auto b2 = [&](Op mop, ValType res) { popN(2);  emit(mop); pushType(res); };
        switch (op) {
            // i32 comparisons
            case 0x45: u1(Op::I32Eqz, ValType::I32); break;
            case 0x46: b2(Op::I32Eq,  ValType::I32); break;
            case 0x47: b2(Op::I32Ne,  ValType::I32); break;
            case 0x48: b2(Op::I32LtS, ValType::I32); break;
            case 0x49: b2(Op::I32LtU, ValType::I32); break;
            case 0x4A: b2(Op::I32GtS, ValType::I32); break;
            case 0x4B: b2(Op::I32GtU, ValType::I32); break;
            case 0x4C: b2(Op::I32LeS, ValType::I32); break;
            case 0x4D: b2(Op::I32LeU, ValType::I32); break;
            case 0x4E: b2(Op::I32GeS, ValType::I32); break;
            case 0x4F: b2(Op::I32GeU, ValType::I32); break;

            // i64 comparisons
            case 0x50: u1(Op::I64Eqz, ValType::I32); break;
            case 0x51: b2(Op::I64Eq,  ValType::I32); break;
            case 0x52: b2(Op::I64Ne,  ValType::I32); break;
            case 0x53: b2(Op::I64LtS, ValType::I32); break;
            case 0x54: b2(Op::I64LtU, ValType::I32); break;
            case 0x55: b2(Op::I64GtS, ValType::I32); break;
            case 0x56: b2(Op::I64GtU, ValType::I32); break;
            case 0x57: b2(Op::I64LeS, ValType::I32); break;
            case 0x58: b2(Op::I64LeU, ValType::I32); break;
            case 0x59: b2(Op::I64GeS, ValType::I32); break;
            case 0x5A: b2(Op::I64GeU, ValType::I32); break;

            // f32 comparisons
            case 0x5B: b2(Op::F32Eq, ValType::I32); break;
            case 0x5C: b2(Op::F32Ne, ValType::I32); break;
            case 0x5D: b2(Op::F32Lt, ValType::I32); break;
            case 0x5E: b2(Op::F32Gt, ValType::I32); break;
            case 0x5F: b2(Op::F32Le, ValType::I32); break;
            case 0x60: b2(Op::F32Ge, ValType::I32); break;

            // f64 comparisons
            case 0x61: b2(Op::F64Eq, ValType::I32); break;
            case 0x62: b2(Op::F64Ne, ValType::I32); break;
            case 0x63: b2(Op::F64Lt, ValType::I32); break;
            case 0x64: b2(Op::F64Gt, ValType::I32); break;
            case 0x65: b2(Op::F64Le, ValType::I32); break;
            case 0x66: b2(Op::F64Ge, ValType::I32); break;

            // i32 arithmetic & bitwise
            case 0x67: u1(Op::I32Clz,    ValType::I32); break;
            case 0x68: u1(Op::I32Ctz,    ValType::I32); break;
            case 0x69: u1(Op::I32Popcnt, ValType::I32); break;
            case 0x6A: b2(Op::I32Add,    ValType::I32); break;
            case 0x6B: b2(Op::I32Sub,    ValType::I32); break;
            case 0x6C: b2(Op::I32Mul,    ValType::I32); break;
            case 0x6D: b2(Op::I32DivS,   ValType::I32); break;
            case 0x6E: b2(Op::I32DivU,   ValType::I32); break;
            case 0x6F: b2(Op::I32RemS,   ValType::I32); break;
            case 0x70: b2(Op::I32RemU,   ValType::I32); break;
            case 0x71: b2(Op::I32And,    ValType::I32); break;
            case 0x72: b2(Op::I32Or,     ValType::I32); break;
            case 0x73: b2(Op::I32Xor,    ValType::I32); break;
            case 0x74: b2(Op::I32Shl,    ValType::I32); break;
            case 0x75: b2(Op::I32ShrS,   ValType::I32); break;
            case 0x76: b2(Op::I32ShrU,   ValType::I32); break;
            case 0x77: b2(Op::I32Rotl,   ValType::I32); break;
            case 0x78: b2(Op::I32Rotr,   ValType::I32); break;

            // i64 arithmetic & bitwise
            case 0x79: u1(Op::I64Clz,    ValType::I64); break;
            case 0x7A: u1(Op::I64Ctz,    ValType::I64); break;
            case 0x7B: u1(Op::I64Popcnt, ValType::I64); break;
            case 0x7C: b2(Op::I64Add,    ValType::I64); break;
            case 0x7D: b2(Op::I64Sub,    ValType::I64); break;
            case 0x7E: b2(Op::I64Mul,    ValType::I64); break;
            case 0x7F: b2(Op::I64DivS,   ValType::I64); break;
            case 0x80: b2(Op::I64DivU,   ValType::I64); break;
            case 0x81: b2(Op::I64RemS,   ValType::I64); break;
            case 0x82: b2(Op::I64RemU,   ValType::I64); break;
            case 0x83: b2(Op::I64And,    ValType::I64); break;
            case 0x84: b2(Op::I64Or,     ValType::I64); break;
            case 0x85: b2(Op::I64Xor,    ValType::I64); break;
            case 0x86: b2(Op::I64Shl,    ValType::I64); break;
            case 0x87: b2(Op::I64ShrS,   ValType::I64); break;
            case 0x88: b2(Op::I64ShrU,   ValType::I64); break;
            case 0x89: b2(Op::I64Rotl,   ValType::I64); break;
            case 0x8A: b2(Op::I64Rotr,   ValType::I64); break;

            // f32
            case 0x8B: u1(Op::F32Abs,      ValType::F32); break;
            case 0x8C: u1(Op::F32Neg,      ValType::F32); break;
            case 0x8D: u1(Op::F32Ceil,     ValType::F32); break;
            case 0x8E: u1(Op::F32Floor,    ValType::F32); break;
            case 0x8F: u1(Op::F32Trunc,    ValType::F32); break;
            case 0x90: u1(Op::F32Nearest,  ValType::F32); break;
            case 0x91: u1(Op::F32Sqrt,     ValType::F32); break;
            case 0x92: b2(Op::F32Add,      ValType::F32); break;
            case 0x93: b2(Op::F32Sub,      ValType::F32); break;
            case 0x94: b2(Op::F32Mul,      ValType::F32); break;
            case 0x95: b2(Op::F32Div,      ValType::F32); break;
            case 0x96: b2(Op::F32Min,      ValType::F32); break;
            case 0x97: b2(Op::F32Max,      ValType::F32); break;
            case 0x98: b2(Op::F32Copysign, ValType::F32); break;

            // f64
            case 0x99: u1(Op::F64Abs,      ValType::F64); break;
            case 0x9A: u1(Op::F64Neg,      ValType::F64); break;
            case 0x9B: u1(Op::F64Ceil,     ValType::F64); break;
            case 0x9C: u1(Op::F64Floor,    ValType::F64); break;
            case 0x9D: u1(Op::F64Trunc,    ValType::F64); break;
            case 0x9E: u1(Op::F64Nearest,  ValType::F64); break;
            case 0x9F: u1(Op::F64Sqrt,     ValType::F64); break;
            case 0xA0: b2(Op::F64Add,      ValType::F64); break;
            case 0xA1: b2(Op::F64Sub,      ValType::F64); break;
            case 0xA2: b2(Op::F64Mul,      ValType::F64); break;
            case 0xA3: b2(Op::F64Div,      ValType::F64); break;
            case 0xA4: b2(Op::F64Min,      ValType::F64); break;
            case 0xA5: b2(Op::F64Max,      ValType::F64); break;
            case 0xA6: b2(Op::F64Copysign, ValType::F64); break;

            // Conversions
            case 0xA7: u1(Op::I32WrapI64,        ValType::I32); break;
            case 0xA8: u1(Op::I32TruncF32S,      ValType::I32); break;
            case 0xA9: u1(Op::I32TruncF32U,      ValType::I32); break;
            case 0xAA: u1(Op::I32TruncF64S,      ValType::I32); break;
            case 0xAB: u1(Op::I32TruncF64U,      ValType::I32); break;
            case 0xAC: u1(Op::I64ExtendI32S,     ValType::I64); break;
            case 0xAD: u1(Op::I64ExtendI32U,     ValType::I64); break;
            case 0xAE: u1(Op::I64TruncF32S,      ValType::I64); break;
            case 0xAF: u1(Op::I64TruncF32U,      ValType::I64); break;
            case 0xB0: u1(Op::I64TruncF64S,      ValType::I64); break;
            case 0xB1: u1(Op::I64TruncF64U,      ValType::I64); break;
            case 0xB2: u1(Op::F32ConvertI32S,    ValType::F32); break;
            case 0xB3: u1(Op::F32ConvertI32U,    ValType::F32); break;
            case 0xB4: u1(Op::F32ConvertI64S,    ValType::F32); break;
            case 0xB5: u1(Op::F32ConvertI64U,    ValType::F32); break;
            case 0xB6: u1(Op::F32DemoteF64,      ValType::F32); break;
            case 0xB7: u1(Op::F64ConvertI32S,    ValType::F64); break;
            case 0xB8: u1(Op::F64ConvertI32U,    ValType::F64); break;
            case 0xB9: u1(Op::F64ConvertI64S,    ValType::F64); break;
            case 0xBA: u1(Op::F64ConvertI64U,    ValType::F64); break;
            case 0xBB: u1(Op::F64PromoteF32,     ValType::F64); break;
            case 0xBC: u1(Op::I32ReinterpretF32, ValType::I32); break;
            case 0xBD: u1(Op::I64ReinterpretF64, ValType::I64); break;
            case 0xBE: u1(Op::F32ReinterpretI32, ValType::F32); break;
            case 0xBF: u1(Op::F64ReinterpretI64, ValType::F64); break;

            // Sign extensions
            case 0xC0: u1(Op::I32Extend8S,  ValType::I32); break;
            case 0xC1: u1(Op::I32Extend16S, ValType::I32); break;
            case 0xC2: u1(Op::I64Extend8S,  ValType::I64); break;
            case 0xC3: u1(Op::I64Extend16S, ValType::I64); break;
            case 0xC4: u1(Op::I64Extend32S, ValType::I64); break;

            default:
                throw CompileError("wasm32 transpile error: unsupported opcode 0x" + std::to_string(op));
        }
    }

    void runPeephole() {
        const size_t n = out_.code.size();
        if (n < 2) return;

        std::vector<uint8_t> isTarget(n + 1, 0);
        for (const Instr& ins : out_.code) {
            if (ins.op == Op::Jump || ins.op == Op::JumpIfZero || ins.op == Op::JumpIfNonZero) {
                if (ins.b <= n) isTarget[ins.b] = 1;
            }
        }
        for (const BranchInfo& bi : out_.branches) {
            if (bi.targetPc <= n) isTarget[bi.targetPc] = 1;
        }
        auto noInnerTarget = [&](size_t start, size_t len) -> bool {
            for (size_t k = 1; k < len; ++k) if (isTarget[start + k]) return false;
            return true;
        };

        std::vector<Instr> fused;
        fused.reserve(n);
        std::vector<uint32_t> remap(n + 1, 0);

        size_t i = 0;
        while (i < n) {
            uint32_t newPc = static_cast<uint32_t>(fused.size());
            remap[i] = newPc;

            if (i + 4 <= n && noInnerTarget(i, 4) &&
                out_.code[i].op == Op::LocalGet &&
                out_.code[i + 1].op == Op::I32Const &&
                out_.code[i + 2].op == Op::I32Add &&
                out_.code[i + 3].op == Op::LocalSet &&
                out_.code[i].b == out_.code[i + 3].b &&
                out_.code[i].b <= UINT16_MAX) {
                fused.push_back(Instr{Op::LocalIncI32, static_cast<uint16_t>(out_.code[i].b), out_.code[i + 1].b});
                remap[i + 1] = remap[i + 2] = remap[i + 3] = newPc;
                i += 4;
                continue;
            }
            if (i + 3 <= n && noInnerTarget(i, 3) &&
                out_.code[i].op == Op::LocalGet &&
                out_.code[i + 1].op == Op::LocalGet &&
                out_.code[i].b <= UINT16_MAX) {
                Op op2 = out_.code[i + 2].op;
                if (op2 == Op::I32Add || op2 == Op::I32LtS) {
                    fused.push_back(Instr{op2 == Op::I32Add ? Op::LocalGetAddI32 : Op::LocalGetLocalLtS,
                                          static_cast<uint16_t>(out_.code[i].b), out_.code[i + 1].b});
                    remap[i + 1] = remap[i + 2] = newPc;
                    i += 3;
                    continue;
                }
            }
            if (i + 3 <= n && noInnerTarget(i, 3) &&
                out_.code[i].op == Op::LocalGet &&
                out_.code[i + 1].op == Op::I32Const &&
                out_.code[i].b <= UINT16_MAX) {
                Op op2 = out_.code[i + 2].op;
                if (op2 == Op::I32Add || op2 == Op::I32LtS) {
                    fused.push_back(Instr{op2 == Op::I32Add ? Op::LocalGetConstAddI32 : Op::LocalGetConstLtS,
                                          static_cast<uint16_t>(out_.code[i].b), out_.code[i + 1].b});
                    remap[i + 1] = remap[i + 2] = newPc;
                    i += 3;
                    continue;
                }
            }
            fused.push_back(out_.code[i]);
            ++i;
        }
        remap[n] = static_cast<uint32_t>(fused.size());

        for (Instr& ins : fused) {
            if (ins.op == Op::Jump || ins.op == Op::JumpIfZero || ins.op == Op::JumpIfNonZero) {
                ins.b = remap[ins.b];
            }
        }
        for (BranchInfo& bi : out_.branches) {
            bi.targetPc = remap[bi.targetPc];
        }
        out_.code = std::move(fused);
    }

    const WasmModule&      wasm_;
    const CompiledModule&  cm_;
    const TranspileLayout& layout_;
    TranspileOptions       opts_;
    CompiledFunc           out_;

    std::vector<ValType>   localTypes_;
    std::vector<uint32_t>  scratchI32_;
    std::unordered_map<uint8_t, uint32_t> scratchByType_;
    std::vector<ValType>   valStack_;
    std::vector<ControlFrame> ctrl_;
};

// Emit a constant expression into a CompiledFunc (for active data/elem offsets and elem init exprs)
void emitConstExpr(CompiledFunc& fn,
                   const std::vector<WasmInstr>& expr,
                   const TranspileLayout& layout) {
    for (const WasmInstr& ins : expr) {
        if (ins.opcode == 0x0B) break;
        switch (ins.opcode) {
            case 0x41:
                fn.code.push_back(Instr{Op::I32Const, 0, static_cast<uint32_t>(static_cast<int32_t>(ins.i64_v))});
                break;
            case 0x23:
                fn.code.push_back(Instr{Op::GlobalGet, 0, layout.globalRemap.at(ins.u32_a)});
                break;
            case 0xD0:
                if (static_cast<WasmValType>(ins.u32_a) == WasmValType::ExternRef) {
                    fn.code.push_back(Instr{Op::HandleNull, 0, 0});
                } else {
                    fn.code.push_back(Instr{Op::RefNullFunc, 0, 0});
                }
                break;
            case 0xD2:
                fn.code.push_back(Instr{Op::RefFunc, 0, layout.funcRemap.at(ins.u32_a)});
                break;
            default:
                throw CompileError("wasm32 transpile error: unsupported const expr opcode 0x" +
                                   std::to_string(ins.opcode));
        }
    }
}

CompiledFunc buildWasmInitFunc(const WasmModule& wasm,
                               CompiledModule& cm,
                               const TranspileLayout& layout) {
    CompiledFunc fn;
    fn.name        = "$__wasm_init";
    fn.sig         = FuncType{{}, {}};
    fn.typeIdx     = internType(cm, fn.sig);
    fn.paramCount  = 0;
    fn.localCount  = 1; // local 0: i32 temp offset
    fn.resultCount = 0;
    fn.maxStack    = 16;

    // 1. Allocate defined linear memories
    for (size_t i = 0; i < layout.memGlobalIdx.size(); ++i) {
        if (layout.memIsImported[i]) continue;
        uint32_t bytes = layout.memMinPages[i] * kWasmPageSize;
        fn.code.push_back(Instr{Op::I32Const, 0, bytes});
        fn.code.push_back(Instr{Op::MemAlloc, 0, 0});
        fn.code.push_back(Instr{Op::GlobalSet, 0, layout.memGlobalIdx[i]});
    }

    // 2. Allocate defined tables (4 bytes per element, zero-initialized = null)
    for (size_t i = 0; i < layout.tableGlobalIdx.size(); ++i) {
        if (layout.tableIsImported[i]) continue;
        uint32_t bytes = layout.tableMin[i] * 4u;
        fn.code.push_back(Instr{Op::I32Const, 0, bytes});
        fn.code.push_back(Instr{Op::MemAlloc, 0, 0});
        fn.code.push_back(Instr{Op::GlobalSet, 0, layout.tableGlobalIdx[i]});
    }

    // 3. Copy active data segments into their target memory
    for (size_t i = 0; i < wasm.dataSegments.size(); ++i) {
        const WasmDataSegment& seg = wasm.dataSegments[i];
        if (seg.isPassive) continue;
        uint32_t memG = layout.memGlobalIdx.at(seg.memIdx);
        fn.code.push_back(Instr{Op::GlobalGet, 0, memG});
        emitConstExpr(fn, seg.offsetExpr, layout);
        fn.code.push_back(Instr{Op::MemData, 0, layout.dataSegIdx[i]});
        fn.code.push_back(Instr{Op::I32Const, 0, 0});
        fn.code.push_back(Instr{Op::I32Const, 0, static_cast<uint32_t>(seg.bytes.size())});
        fn.code.push_back(Instr{Op::MemCopy, 0, 0});
    }

    // 4. Populate active and passive element segments
    for (size_t i = 0; i < wasm.elemSegments.size(); ++i) {
        const WasmElemSegment& seg = wasm.elemSegments[i];
        if (seg.mode == WasmElemSegment::Mode::Declarative) continue;

        uint32_t count = seg.useExprs
                             ? static_cast<uint32_t>(seg.elemExprs.size())
                             : static_cast<uint32_t>(seg.funcIndices.size());
        bool isFunc = (seg.elemType == WasmValType::FuncRef);
        Op writeOp  = isFunc ? Op::MemWriteFunc : Op::MemWriteHandle;

        if (seg.mode == WasmElemSegment::Mode::Active) {
            uint32_t tblG = layout.tableGlobalIdx.at(seg.tableIdx);
            emitConstExpr(fn, seg.offsetExpr, layout);
            fn.code.push_back(Instr{Op::LocalSet, 0, 0}); // local 0 = base elem offset

            for (uint32_t k = 0; k < count; ++k) {
                fn.code.push_back(Instr{Op::GlobalGet, 0, tblG});
                fn.code.push_back(Instr{Op::LocalGet, 0, 0});
                if (k > 0) {
                    fn.code.push_back(Instr{Op::I32Const, 0, k});
                    fn.code.push_back(Instr{Op::I32Add, 0, 0});
                }
                fn.code.push_back(Instr{Op::I32Const, 0, 2});
                fn.code.push_back(Instr{Op::I32Shl, 0, 0});
                if (seg.useExprs) {
                    emitConstExpr(fn, seg.elemExprs[k], layout);
                } else {
                    fn.code.push_back(Instr{Op::RefFunc, 0, layout.funcRemap.at(seg.funcIndices[k])});
                }
                fn.code.push_back(Instr{writeOp, 0, 0});
            }
        } else {
            // Passive: allocate $elem_i handle block and populate it
            uint32_t elemG = layout.elemGlobalIdx[i];
            fn.code.push_back(Instr{Op::I32Const, 0, count * 4u});
            fn.code.push_back(Instr{Op::MemAlloc, 0, 0});
            fn.code.push_back(Instr{Op::GlobalSet, 0, elemG});

            for (uint32_t k = 0; k < count; ++k) {
                fn.code.push_back(Instr{Op::GlobalGet, 0, elemG});
                fn.code.push_back(Instr{Op::I32Const, 0, k * 4u});
                if (seg.useExprs) {
                    emitConstExpr(fn, seg.elemExprs[k], layout);
                } else {
                    fn.code.push_back(Instr{Op::RefFunc, 0, layout.funcRemap.at(seg.funcIndices[k])});
                }
                fn.code.push_back(Instr{writeOp, 0, 0});
            }
        }
    }

    // 5. Invoke module's original (start $fn) if present
    if (wasm.startFunc.has_value()) {
        uint32_t optIdx = layout.funcRemap.at(*wasm.startFunc);
        if (optIdx < cm.imports.size()) {
            fn.code.push_back(Instr{Op::CallImport, 0, optIdx});
        } else {
            fn.code.push_back(Instr{Op::CallLocal, 0, optIdx - static_cast<uint32_t>(cm.imports.size())});
        }
    }

    fn.code.push_back(Instr{Op::Return, 0, 0});
    return fn;
}

} // namespace

CompiledModule transpileWasm32(const WasmModule& wasm, TranspileOptions opts) {
    CompiledModule cm;
    TranspileLayout layout;

    // 1. Copy & convert types
    cm.types.reserve(wasm.types.size() + 4);
    for (const WasmFuncType& wt : wasm.types) {
        cm.types.push_back(convertFuncType(wt));
    }

    // 2. Process imports (functions, globals, memories, tables)
    uint32_t wasmFuncIdx = 0;
    uint32_t wasmGlobalIdx = 0;
    for (const WasmImport& imp : wasm.imports) {
        switch (imp.kind) {
            case WasmExternKind::Func: {
                OptrichIntrinsic intr = classifyOptrichIntrinsic(imp);
                layout.importIntrinsics.push_back(intr);
                layout.callRefTypeIdx.push_back(0);
                if (intr != OptrichIntrinsic::None) {
                    if (intr == OptrichIntrinsic::CallRef) {
                        // Intrinsic sig is (args..., cb: funcref) -> results; extract target sig (args...) -> results
                        const FuncType& fullSig = cm.types.at(imp.typeIdx);
                        if (fullSig.params.empty() || fullSig.params.back() != ValType::FuncRef) {
                            throw CompileError("optrich.call_ref last parameter must be funcref");
                        }
                        FuncType targetSig;
                        targetSig.params.assign(fullSig.params.begin(), fullSig.params.end() - 1);
                        targetSig.results = fullSig.results;
                        layout.callRefTypeIdx.back() = internType(cm, targetSig);
                    }
                    layout.funcRemap.push_back(UINT32_MAX);
                } else {
                    uint32_t optIdx = static_cast<uint32_t>(cm.imports.size());
                    cm.imports.push_back(CompiledImport{
                        imp.module, imp.field, "", cm.types.at(imp.typeIdx), imp.typeIdx
                    });
                    layout.funcRemap.push_back(optIdx);
                }
                ++wasmFuncIdx;
                break;
            }
            case WasmExternKind::Global: {
                uint32_t optG = static_cast<uint32_t>(cm.globalImports.size());
                cm.globalImports.push_back(CompiledGlobalImport{
                    imp.module, imp.field, "", toOptrichValType(imp.globalType), imp.globalMutable
                });
                layout.globalRemap.push_back(optG);
                ++wasmGlobalIdx;
                break;
            }
            case WasmExternKind::Memory: {
                uint32_t optG = static_cast<uint32_t>(cm.globalImports.size());
                cm.globalImports.push_back(CompiledGlobalImport{
                    imp.module, imp.field, "", ValType::Handle, true
                });
                layout.memGlobalIdx.push_back(optG);
                layout.memMinPages.push_back(imp.limits.min);
                layout.memMaxPages.push_back(imp.limits.max.value_or(kWasmMaxPages));
                layout.memIsImported.push_back(true);
                break;
            }
            case WasmExternKind::Table: {
                uint32_t optG = static_cast<uint32_t>(cm.globalImports.size());
                cm.globalImports.push_back(CompiledGlobalImport{
                    imp.module, imp.field, "", ValType::Handle, true
                });
                layout.tableGlobalIdx.push_back(optG);
                layout.tableElemType.push_back(imp.elemType);
                layout.tableMin.push_back(imp.limits.min);
                layout.tableMax.push_back(imp.limits.max.value_or(UINT32_MAX));
                layout.tableIsImported.push_back(true);
                break;
            }
        }
    }
    layout.realImportCount = static_cast<uint32_t>(cm.imports.size());

    // Map defined wasm functions to Optrich func indices [realImportCount ..)
    for (size_t i = 0; i < wasm.funcTypeIndices.size(); ++i) {
        layout.funcRemap.push_back(layout.realImportCount + static_cast<uint32_t>(i));
    }

    // 3. Static data segments (+ 1 empty segment for data.drop / elem.drop)
    layout.dataSegIdx.reserve(wasm.dataSegments.size());
    for (size_t i = 0; i < wasm.dataSegments.size(); ++i) {
        uint32_t idx = static_cast<uint32_t>(cm.dataSegments.size());
        cm.dataSegments.push_back(CompiledData{"$data_" + std::to_string(i), wasm.dataSegments[i].bytes});
        layout.dataSegIdx.push_back(idx);
    }
    layout.emptyDataSegIdx = static_cast<uint32_t>(cm.dataSegments.size());
    cm.dataSegments.push_back(CompiledData{"$__empty", {}});

    // 4. Defined globals
    const uint32_t gImportCount = static_cast<uint32_t>(cm.globalImports.size());
    for (size_t i = 0; i < wasm.globals.size(); ++i) {
        uint32_t optG = gImportCount + static_cast<uint32_t>(cm.globals.size());
        layout.globalRemap.push_back(optG);
        cm.globals.push_back(lowerGlobalInit(wasm.globals[i], layout));
    }

    // 5. Synthesized memory globals ($mem_N)
    for (size_t i = 0; i < wasm.memories.size(); ++i) {
        uint32_t optG = gImportCount + static_cast<uint32_t>(cm.globals.size());
        CompiledGlobal g;
        g.name      = "$mem_" + std::to_string(layout.memGlobalIdx.size());
        g.type      = ValType::Handle;
        g.isMutable = true;
        g.initKind  = CompiledGlobal::InitKind::ConstSlot;
        g.initSlot  = Slot::fromHandle(kNullHandle);
        cm.globals.push_back(std::move(g));

        layout.memGlobalIdx.push_back(optG);
        layout.memMinPages.push_back(wasm.memories[i].limits.min);
        layout.memMaxPages.push_back(wasm.memories[i].limits.max.value_or(kWasmMaxPages));
        layout.memIsImported.push_back(false);
    }

    // 6. Synthesized table globals ($table_N)
    for (size_t i = 0; i < wasm.tables.size(); ++i) {
        uint32_t optG = gImportCount + static_cast<uint32_t>(cm.globals.size());
        CompiledGlobal g;
        g.name      = "$table_" + std::to_string(layout.tableGlobalIdx.size());
        g.type      = ValType::Handle;
        g.isMutable = true;
        g.initKind  = CompiledGlobal::InitKind::ConstSlot;
        g.initSlot  = Slot::fromHandle(kNullHandle);
        cm.globals.push_back(std::move(g));

        layout.tableGlobalIdx.push_back(optG);
        layout.tableElemType.push_back(wasm.tables[i].elemType);
        layout.tableMin.push_back(wasm.tables[i].limits.min);
        layout.tableMax.push_back(wasm.tables[i].limits.max.value_or(UINT32_MAX));
        layout.tableIsImported.push_back(false);
    }

    // 7. Synthesized data segment handle globals ($data_N) for memory.init / data.drop
    layout.dataGlobalIdx.reserve(wasm.dataSegments.size());
    for (size_t i = 0; i < wasm.dataSegments.size(); ++i) {
        uint32_t optG = gImportCount + static_cast<uint32_t>(cm.globals.size());
        CompiledGlobal g;
        g.name      = "$data_h_" + std::to_string(i);
        g.type      = ValType::Handle;
        g.isMutable = true;
        g.initKind  = CompiledGlobal::InitKind::MemData;
        g.initIndex = layout.dataSegIdx[i];
        cm.globals.push_back(std::move(g));
        layout.dataGlobalIdx.push_back(optG);
    }

    // 8. Synthesized passive elem handle globals ($elem_N)
    layout.elemGlobalIdx.resize(wasm.elemSegments.size(), 0);
    for (size_t i = 0; i < wasm.elemSegments.size(); ++i) {
        if (wasm.elemSegments[i].mode == WasmElemSegment::Mode::Passive) {
            uint32_t optG = gImportCount + static_cast<uint32_t>(cm.globals.size());
            CompiledGlobal g;
            g.name      = "$elem_h_" + std::to_string(i);
            g.type      = ValType::Handle;
            g.isMutable = true;
            g.initKind  = CompiledGlobal::InitKind::ConstSlot;
            g.initSlot  = Slot::fromHandle(kNullHandle);
            cm.globals.push_back(std::move(g));
            layout.elemGlobalIdx[i] = optG;
        }
    }

    // 9. Compile all defined functions
    cm.funcs.reserve(wasm.codes.size() + 1);
    for (uint32_t i = 0; i < wasm.codes.size(); ++i) {
        WasmFuncTranspiler ft(wasm, cm, layout, i, opts);
        cm.funcs.push_back(ft.compile(wasm.codes[i]));
    }

    // 10. Synthesize $__wasm_init and wire as (start $__wasm_init)
    bool needsInit = !wasm.memories.empty() || !wasm.tables.empty() ||
                     !wasm.dataSegments.empty() || !wasm.elemSegments.empty() ||
                     wasm.startFunc.has_value();
    if (needsInit) {
        uint32_t initModFuncIdx = layout.realImportCount + static_cast<uint32_t>(cm.funcs.size());
        cm.funcs.push_back(buildWasmInitFunc(wasm, cm, layout));
        cm.startFunc = initModFuncIdx;
    }

    // 11. Exports (functions, globals, memories -> global, tables -> global)
    for (const WasmExport& ex : wasm.exports) {
        switch (ex.kind) {
            case WasmExternKind::Func: {
                uint32_t optIdx = layout.funcRemap.at(ex.index);
                if (optIdx != UINT32_MAX) {
                    cm.exportedFuncs[ex.name] = optIdx;
                }
                break;
            }
            case WasmExternKind::Global:
                cm.exportedGlobals[ex.name] = layout.globalRemap.at(ex.index);
                break;
            case WasmExternKind::Memory:
                cm.exportedGlobals[ex.name] = layout.memGlobalIdx.at(ex.index);
                break;
            case WasmExternKind::Table:
                cm.exportedGlobals[ex.name] = layout.tableGlobalIdx.at(ex.index);
                break;
        }
    }

    return cm;
}

CompiledModule transpileWasm32(const uint8_t* wasmBytes, size_t wasmSize, TranspileOptions opts) {
    return transpileWasm32(decodeWasm32(wasmBytes, wasmSize), opts);
}

CompiledModule transpileWasm32(const std::vector<uint8_t>& wasmBytes, TranspileOptions opts) {
    return transpileWasm32(wasmBytes.data(), wasmBytes.size(), opts);
}

// ============================================================================
// Text WAT Pretty-Printer (--emit-wat)
// ============================================================================
namespace {

std::string watValType(WasmValType t) {
    return valTypeName(toOptrichValType(t));
}

std::string watEscapeBytes(const std::vector<uint8_t>& bytes) {
    static const char kHex[] = "0123456789abcdef";
    std::string out;
    out.reserve(bytes.size() * 2 + 2);
    out.push_back('"');
    for (uint8_t b : bytes) {
        if (b >= 32 && b < 127 && b != '"' && b != '\\') {
            out.push_back(static_cast<char>(b));
        } else {
            out.push_back('\\');
            out.push_back(kHex[b >> 4]);
            out.push_back(kHex[b & 0x0F]);
        }
    }
    out.push_back('"');
    return out;
}

std::string watConstExpr(const std::vector<WasmInstr>& expr) {
    if (expr.empty()) return "(i32.const 0)";
    const WasmInstr& ins = expr[0];
    switch (ins.opcode) {
        case 0x41: return "(i32.const " + std::to_string(static_cast<int32_t>(ins.i64_v)) + ")";
        case 0x42: return "(i64.const " + std::to_string(ins.i64_v) + ")";
        case 0x43: {
            float v = 0.0f;
            uint32_t bits = static_cast<uint32_t>(ins.f_bits);
            std::memcpy(&v, &bits, 4);
            std::ostringstream ss; ss << "(f32.const " << v << ")"; return ss.str();
        }
        case 0x44: {
            double v = 0.0;
            std::memcpy(&v, &ins.f_bits, 8);
            std::ostringstream ss; ss << "(f64.const " << v << ")"; return ss.str();
        }
        case 0x23: return "(global.get $g" + std::to_string(ins.u32_a) + ")";
        case 0xD0:
            return (static_cast<WasmValType>(ins.u32_a) == WasmValType::ExternRef)
                       ? "(handle.null)"
                       : "(ref.null func)";
        case 0xD2: return "(ref.func $f" + std::to_string(ins.u32_a) + ")";
        default:   return "(i32.const 0)";
    }
}

const char* numericOpcodeName(uint8_t op) {
    switch (op) {
        case 0x45: return "i32.eqz"; case 0x46: return "i32.eq"; case 0x47: return "i32.ne";
        case 0x48: return "i32.lt_s"; case 0x49: return "i32.lt_u"; case 0x4A: return "i32.gt_s";
        case 0x4B: return "i32.gt_u"; case 0x4C: return "i32.le_s"; case 0x4D: return "i32.le_u";
        case 0x4E: return "i32.ge_s"; case 0x4F: return "i32.ge_u";
        case 0x50: return "i64.eqz"; case 0x51: return "i64.eq"; case 0x52: return "i64.ne";
        case 0x53: return "i64.lt_s"; case 0x54: return "i64.lt_u"; case 0x55: return "i64.gt_s";
        case 0x56: return "i64.gt_u"; case 0x57: return "i64.le_s"; case 0x58: return "i64.le_u";
        case 0x59: return "i64.ge_s"; case 0x5A: return "i64.ge_u";
        case 0x5B: return "f32.eq"; case 0x5C: return "f32.ne"; case 0x5D: return "f32.lt";
        case 0x5E: return "f32.gt"; case 0x5F: return "f32.le"; case 0x60: return "f32.ge";
        case 0x61: return "f64.eq"; case 0x62: return "f64.ne"; case 0x63: return "f64.lt";
        case 0x64: return "f64.gt"; case 0x65: return "f64.le"; case 0x66: return "f64.ge";
        case 0x67: return "i32.clz"; case 0x68: return "i32.ctz"; case 0x69: return "i32.popcnt";
        case 0x6A: return "i32.add"; case 0x6B: return "i32.sub"; case 0x6C: return "i32.mul";
        case 0x6D: return "i32.div_s"; case 0x6E: return "i32.div_u"; case 0x6F: return "i32.rem_s";
        case 0x70: return "i32.rem_u"; case 0x71: return "i32.and"; case 0x72: return "i32.or";
        case 0x73: return "i32.xor"; case 0x74: return "i32.shl"; case 0x75: return "i32.shr_s";
        case 0x76: return "i32.shr_u"; case 0x77: return "i32.rotl"; case 0x78: return "i32.rotr";
        case 0x79: return "i64.clz"; case 0x7A: return "i64.ctz"; case 0x7B: return "i64.popcnt";
        case 0x7C: return "i64.add"; case 0x7D: return "i64.sub"; case 0x7E: return "i64.mul";
        case 0x7F: return "i64.div_s"; case 0x80: return "i64.div_u"; case 0x81: return "i64.rem_s";
        case 0x82: return "i64.rem_u"; case 0x83: return "i64.and"; case 0x84: return "i64.or";
        case 0x85: return "i64.xor"; case 0x86: return "i64.shl"; case 0x87: return "i64.shr_s";
        case 0x88: return "i64.shr_u"; case 0x89: return "i64.rotl"; case 0x8A: return "i64.rotr";
        case 0x8B: return "f32.abs"; case 0x8C: return "f32.neg"; case 0x8D: return "f32.ceil";
        case 0x8E: return "f32.floor"; case 0x8F: return "f32.trunc"; case 0x90: return "f32.nearest";
        case 0x91: return "f32.sqrt"; case 0x92: return "f32.add"; case 0x93: return "f32.sub";
        case 0x94: return "f32.mul"; case 0x95: return "f32.div"; case 0x96: return "f32.min";
        case 0x97: return "f32.max"; case 0x98: return "f32.copysign";
        case 0x99: return "f64.abs"; case 0x9A: return "f64.neg"; case 0x9B: return "f64.ceil";
        case 0x9C: return "f64.floor"; case 0x9D: return "f64.trunc"; case 0x9E: return "f64.nearest";
        case 0x9F: return "f64.sqrt"; case 0xA0: return "f64.add"; case 0xA1: return "f64.sub";
        case 0xA2: return "f64.mul"; case 0xA3: return "f64.div"; case 0xA4: return "f64.min";
        case 0xA5: return "f64.max"; case 0xA6: return "f64.copysign";
        case 0xA7: return "i32.wrap_i64"; case 0xA8: return "i32.trunc_f32_s"; case 0xA9: return "i32.trunc_f32_u";
        case 0xAA: return "i32.trunc_f64_s"; case 0xAB: return "i32.trunc_f64_u"; case 0xAC: return "i64.extend_i32_s";
        case 0xAD: return "i64.extend_i32_u"; case 0xAE: return "i64.trunc_f32_s"; case 0xAF: return "i64.trunc_f32_u";
        case 0xB0: return "i64.trunc_f64_s"; case 0xB1: return "i64.trunc_f64_u"; case 0xB2: return "f32.convert_i32_s";
        case 0xB3: return "f32.convert_i32_u"; case 0xB4: return "f32.convert_i64_s"; case 0xB5: return "f32.convert_i64_u";
        case 0xB6: return "f32.demote_f64"; case 0xB7: return "f64.convert_i32_s"; case 0xB8: return "f64.convert_i32_u";
        case 0xB9: return "f64.convert_i64_s"; case 0xBA: return "f64.convert_i64_u"; case 0xBB: return "f64.promote_f32";
        case 0xBC: return "i32.reinterpret_f32"; case 0xBD: return "i64.reinterpret_f64";
        case 0xBE: return "f32.reinterpret_i32"; case 0xBF: return "f64.reinterpret_i64";
        case 0xC0: return "i32.extend8_s"; case 0xC1: return "i32.extend16_s";
        case 0xC2: return "i64.extend8_s"; case 0xC3: return "i64.extend16_s"; case 0xC4: return "i64.extend32_s";
        default: return "nop";
    }
}

} // namespace

std::string transpileWasm32ToWat(const WasmModule& wasm) {
    std::ostringstream out;
    out << ";; Transpiled from wasm32 binary by optrich-vm-03\n";
    out << "(module\n";

    // Types
    for (size_t i = 0; i < wasm.types.size(); ++i) {
        const auto& ft = wasm.types[i];
        out << "  (type $t" << i << " (func";
        if (!ft.params.empty()) {
            out << " (param";
            for (auto p : ft.params) out << " " << watValType(p);
            out << ")";
        }
        if (!ft.results.empty()) {
            out << " (result";
            for (auto r : ft.results) out << " " << watValType(r);
            out << ")";
        }
        out << "))\n";
    }

    // Track intrinsics for call lowering
    std::vector<OptrichIntrinsic> importIntrinsics;
    uint32_t fIdx = 0, gIdx = 0, mIdx = 0, tblIdx = 0;

    for (const auto& imp : wasm.imports) {
        if (imp.kind == WasmExternKind::Func) {
            OptrichIntrinsic intr = classifyOptrichIntrinsic(imp);
            importIntrinsics.push_back(intr);
            if (intr == OptrichIntrinsic::None) {
                out << "  (import \"" << imp.module << "\" \"" << imp.field
                    << "\" (func $f" << fIdx << " (type $t" << imp.typeIdx << ")))\n";
            } else {
                out << "  ;; inlined optrich intrinsic: " << imp.module << "." << imp.field << "\n";
            }
            ++fIdx;
        } else if (imp.kind == WasmExternKind::Global) {
            out << "  (import \"" << imp.module << "\" \"" << imp.field << "\" (global $g" << gIdx << " ";
            if (imp.globalMutable) out << "(mut " << watValType(imp.globalType) << ")";
            else out << watValType(imp.globalType);
            out << "))\n";
            ++gIdx;
        } else if (imp.kind == WasmExternKind::Memory) {
            out << "  (import \"" << imp.module << "\" \"" << imp.field
                << "\" (global $mem_" << mIdx << " (mut handle)))\n";
            ++mIdx;
        } else if (imp.kind == WasmExternKind::Table) {
            out << "  (import \"" << imp.module << "\" \"" << imp.field
                << "\" (global $table_" << tblIdx << " (mut handle)))\n";
            ++tblIdx;
        }
    }

    // Defined globals
    for (size_t i = 0; i < wasm.globals.size(); ++i) {
        const auto& g = wasm.globals[i];
        out << "  (global $g" << (gIdx + i) << " ";
        if (g.isMutable) out << "(mut " << watValType(g.type) << ")";
        else out << watValType(g.type);
        out << " " << watConstExpr(g.initExpr) << ")\n";
    }

    // Defined memory globals
    for (size_t i = 0; i < wasm.memories.size(); ++i) {
        out << "  (global $mem_" << (mIdx + i) << " (mut handle) (handle.null))\n";
    }
    // Defined table globals
    for (size_t i = 0; i < wasm.tables.size(); ++i) {
        out << "  (global $table_" << (tblIdx + i) << " (mut handle) (handle.null))\n";
    }
    // Data segments
    for (size_t i = 0; i < wasm.dataSegments.size(); ++i) {
        out << "  (data $data_" << i << " " << watEscapeBytes(wasm.dataSegments[i].bytes) << ")\n";
    }

    // Synthesized $__wasm_init
    bool needsInit = !wasm.memories.empty() || !wasm.tables.empty() ||
                     !wasm.dataSegments.empty() || !wasm.elemSegments.empty() ||
                     wasm.startFunc.has_value();
    if (needsInit) {
        out << "\n  (func $__wasm_init\n";
        for (size_t i = 0; i < wasm.memories.size(); ++i) {
            out << "    (global.set $mem_" << (mIdx + i) << " (mem.alloc (i32.const "
                << (wasm.memories[i].limits.min * kWasmPageSize) << ")))\n";
        }
        for (size_t i = 0; i < wasm.tables.size(); ++i) {
            out << "    (global.set $table_" << (tblIdx + i) << " (mem.alloc (i32.const "
                << (wasm.tables[i].limits.min * 4u) << ")))\n";
        }
        for (size_t i = 0; i < wasm.dataSegments.size(); ++i) {
            const auto& seg = wasm.dataSegments[i];
            if (seg.isPassive) continue;
            out << "    (mem.copy (global.get $mem_" << seg.memIdx << ") "
                << watConstExpr(seg.offsetExpr) << " (mem.data $data_" << i
                << ") (i32.const 0) (i32.const " << seg.bytes.size() << "))\n";
        }
        for (size_t i = 0; i < wasm.elemSegments.size(); ++i) {
            const auto& seg = wasm.elemSegments[i];
            if (seg.mode != WasmElemSegment::Mode::Active) continue;
            uint32_t count = seg.useExprs ? static_cast<uint32_t>(seg.elemExprs.size())
                                          : static_cast<uint32_t>(seg.funcIndices.size());
            const char* wop = (seg.elemType == WasmValType::FuncRef) ? "mem.write_func" : "mem.write_handle";
            for (uint32_t k = 0; k < count; ++k) {
                out << "    (" << wop << " (global.get $table_" << seg.tableIdx << ") (i32.shl (i32.add "
                    << watConstExpr(seg.offsetExpr) << " (i32.const " << k << ")) (i32.const 2)) ";
                if (seg.useExprs) out << watConstExpr(seg.elemExprs[k]);
                else out << "(ref.func $f" << seg.funcIndices[k] << ")";
                out << ")\n";
            }
        }
        if (wasm.startFunc.has_value()) {
            out << "    (call $f" << *wasm.startFunc << ")\n";
        }
        out << "  )\n  (start $__wasm_init)\n";
    }

    // Synthesize non-trapping $__wasm_grow_N helpers for memory.grow in WAT output
    for (size_t i = 0; i < wasm.memories.size(); ++i) {
        uint32_t memNum = mIdx + static_cast<uint32_t>(i);
        uint32_t maxP   = wasm.memories[i].limits.max.value_or(kWasmMaxPages);
        out << "\n  (func $__wasm_grow_" << memNum << " (param $delta i32) (result i32)\n"
            << "    (local $old_bytes i32) (local $old_pages i32) (local $new_pages i32) (local $new_bytes i32)\n"
            << "    (local.set $old_bytes (mem.len (global.get $mem_" << memNum << ")))\n"
            << "    (local.set $old_pages (i32.shr_u (local.get $old_bytes) (i32.const 16)))\n"
            << "    (local.set $new_pages (i32.add (local.get $old_pages) (local.get $delta)))\n"
            << "    (if (i32.or (i32.lt_u (local.get $new_pages) (local.get $old_pages))\n"
            << "                (i32.gt_u (local.get $new_pages) (i32.const " << maxP << ")))\n"
            << "      (then (return (i32.const -1))))\n"
            << "    (if (i32.eqz (local.get $delta))\n"
            << "      (then (return (local.get $old_pages))))\n"
            << "    (local.set $new_bytes (i32.shl (local.get $new_pages) (i32.const 16)))\n"
            << "    (global.set $mem_" << memNum << " (mem.realloc (global.get $mem_" << memNum << ") (local.get $new_bytes)))\n"
            << "    (mem.fill (global.get $mem_" << memNum << ") (local.get $old_bytes) (i32.const 0)\n"
            << "              (i32.sub (local.get $new_bytes) (local.get $old_bytes)))\n"
            << "    (local.get $old_pages)\n"
            << "  )\n";
    }

    // Defined functions (flat stack-machine WAT)
    for (size_t i = 0; i < wasm.codes.size(); ++i) {
        uint32_t wfIdx = fIdx + static_cast<uint32_t>(i);
        uint32_t tIdx  = wasm.funcTypeIndices[i];
        const auto& ft = wasm.types[tIdx];
        const auto& body = wasm.codes[i];

        out << "\n  (func $f" << wfIdx << " (type $t" << tIdx << ")";
        if (auto nit = wasm.funcNames.find(wfIdx); nit != wasm.funcNames.end()) {
            out << " ;; " << nit->second;
        }
        out << "\n";
        if (!body.locals.empty()) {
            out << "    (local";
            for (auto lt : body.locals) out << " " << watValType(lt);
            out << ")\n";
        }
        out << "    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32)"
            << " (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)\n";

        int indent = 4;
        auto pad = [&]() { for (int k = 0; k < indent; ++k) out << ' '; };
        size_t depth = 1;
        for (const WasmInstr& ins : body.code) {
            if (ins.opcode == 0x0B) {
                --depth;
                if (depth == 0) break;
                indent -= 2;
                pad(); out << "end\n";
                continue;
            }
            if (ins.opcode == 0x05) {
                indent -= 2;
                pad(); out << "else\n";
                indent += 2;
                continue;
            }
            pad();
            switch (ins.opcode) {
                case 0x00: out << "unreachable\n"; break;
                case 0x01: out << "nop\n"; break;
                case 0x02:
                case 0x03:
                case 0x04: {
                    out << (ins.opcode == 0x02 ? "block" : (ins.opcode == 0x03 ? "loop" : "if"));
                    if (ins.blockType.kind == WasmBlockType::Kind::ValType) {
                        out << " (result " << watValType(ins.blockType.valType) << ")";
                    } else if (ins.blockType.kind == WasmBlockType::Kind::TypeIdx) {
                        out << " (type $t" << ins.blockType.typeIdx << ")";
                    }
                    out << "\n";
                    ++depth;
                    indent += 2;
                    break;
                }
                case 0x0C: out << "br " << ins.u32_a << "\n"; break;
                case 0x0D: out << "br_if " << ins.u32_a << "\n"; break;
                case 0x0E:
                    out << "br_table";
                    for (uint32_t d : ins.brTableTargets) out << " " << d;
                    out << " " << ins.brTableDefault << "\n";
                    break;
                case 0x0F: out << "return\n"; break;
                case 0x10:
                    if (ins.u32_a < importIntrinsics.size() &&
                        importIntrinsics[ins.u32_a] != OptrichIntrinsic::None) {
                        out << ";; inlined optrich." << wasm.imports[ins.u32_a].field << "\n";
                    } else {
                        out << "call $f" << ins.u32_a << "\n";
                    }
                    break;
                case 0x11:
                    out << "local.set $__t0 global.get $table_" << ins.u32_b
                        << " local.get $__t0 i32.const 2 i32.shl mem.read_func call_ref (type $t"
                        << ins.u32_a << ")\n";
                    break;
                case 0x1A: out << "drop\n"; break;
                case 0x1B: out << "select\n"; break;
                case 0x1C:
                    out << "select";
                    if (!ins.selectTypes.empty()) out << " (result " << watValType(ins.selectTypes[0]) << ")";
                    out << "\n";
                    break;
                case 0x20: out << "local.get " << ins.u32_a << "\n"; break;
                case 0x21: out << "local.set " << ins.u32_a << "\n"; break;
                case 0x22: out << "local.tee " << ins.u32_a << "\n"; break;
                case 0x23: out << "global.get $g" << ins.u32_a << "\n"; break;
                case 0x24: out << "global.set $g" << ins.u32_a << "\n"; break;
                case 0x28: case 0x29: case 0x2A: case 0x2B:
                case 0x2C: case 0x2D: case 0x2E: case 0x2F:
                case 0x30: case 0x31: case 0x32: case 0x33: case 0x34: case 0x35: {
                    const char* rop = "mem.read_i32";
                    const char* ext = "";
                    switch (ins.opcode) {
                        case 0x28: rop = "mem.read_i32"; break;
                        case 0x29: rop = "mem.read_i64"; break;
                        case 0x2A: rop = "mem.read_f32"; break;
                        case 0x2B: rop = "mem.read_f64"; break;
                        case 0x2C: rop = "mem.read_i8";  break;
                        case 0x2D: rop = "mem.read_u8";  break;
                        case 0x2E: rop = "mem.read_i16"; break;
                        case 0x2F: rop = "mem.read_u16"; break;
                        case 0x30: rop = "mem.read_i8";  ext = " i64.extend_i32_s"; break;
                        case 0x31: rop = "mem.read_u8";  ext = " i64.extend_i32_u"; break;
                        case 0x32: rop = "mem.read_i16"; ext = " i64.extend_i32_s"; break;
                        case 0x33: rop = "mem.read_u16"; ext = " i64.extend_i32_u"; break;
                        case 0x34: rop = "mem.read_i32"; ext = " i64.extend_i32_s"; break;
                        case 0x35: rop = "mem.read_i32"; ext = " i64.extend_i32_u"; break;
                    }
                    out << "local.set $__t0 global.get $mem_" << ins.u32_c << " local.get $__t0";
                    if (ins.u32_b != 0) out << " i32.const " << ins.u32_b << " i32.add";
                    out << " " << rop << ext << "\n";
                    break;
                }
                case 0x36: case 0x37: case 0x38: case 0x39:
                case 0x3A: case 0x3B: case 0x3C: case 0x3D: case 0x3E: {
                    const char* wop = "mem.write_i32";
                    const char* tmp = "$__t1";
                    const char* pre = "";
                    switch (ins.opcode) {
                        case 0x36: wop = "mem.write_i32"; tmp = "$__t1"; break;
                        case 0x37: wop = "mem.write_i64"; tmp = "$__t64"; break;
                        case 0x38: wop = "mem.write_f32"; tmp = "$__tf32"; break;
                        case 0x39: wop = "mem.write_f64"; tmp = "$__tf64"; break;
                        case 0x3A: wop = "mem.write_u8";  tmp = "$__t1"; break;
                        case 0x3B: wop = "mem.write_u16"; tmp = "$__t1"; break;
                        case 0x3C: pre = "i32.wrap_i64 "; wop = "mem.write_u8";  tmp = "$__t1"; break;
                        case 0x3D: pre = "i32.wrap_i64 "; wop = "mem.write_u16"; tmp = "$__t1"; break;
                        case 0x3E: pre = "i32.wrap_i64 "; wop = "mem.write_i32"; tmp = "$__t1"; break;
                    }
                    out << pre << "local.set " << tmp << " local.set $__t0 global.get $mem_" << ins.u32_c
                        << " local.get $__t0";
                    if (ins.u32_b != 0) out << " i32.const " << ins.u32_b << " i32.add";
                    out << " local.get " << tmp << " " << wop << "\n";
                    break;
                }
                case 0x3F:
                    out << "global.get $mem_" << ins.u32_a << " mem.len i32.const 16 i32.shr_u\n";
                    break;
                case 0x40:
                    out << "call $__wasm_grow_" << ins.u32_a << "\n";
                    break;
                case 0x41: out << "i32.const " << static_cast<int32_t>(ins.i64_v) << "\n"; break;
                case 0x42: out << "i64.const " << ins.i64_v << "\n"; break;
                case 0x43: {
                    float v = 0.0f; uint32_t bits = static_cast<uint32_t>(ins.f_bits);
                    std::memcpy(&v, &bits, 4);
                    out << "f32.const " << v << "\n";
                    break;
                }
                case 0x44: {
                    double v = 0.0; std::memcpy(&v, &ins.f_bits, 8);
                    out << "f64.const " << v << "\n";
                    break;
                }
                case 0xD0:
                    out << (static_cast<WasmValType>(ins.u32_a) == WasmValType::ExternRef
                                ? "handle.null\n" : "ref.null func\n");
                    break;
                case 0xD1: out << "ref.is_null\n"; break;
                case 0xD2: out << "ref.func $f" << ins.u32_a << "\n"; break;
                case 0xFC: {
                    static const char* kSatNames[8] = {
                        "i32.trunc_sat_f32_s", "i32.trunc_sat_f32_u",
                        "i32.trunc_sat_f64_s", "i32.trunc_sat_f64_u",
                        "i64.trunc_sat_f32_s", "i64.trunc_sat_f32_u",
                        "i64.trunc_sat_f64_s", "i64.trunc_sat_f64_u",
                    };
                    if (ins.fcSubOp < 8) {
                        out << kSatNames[ins.fcSubOp] << "\n";
                    } else if (ins.fcSubOp == 10) {
                        out << "local.set $__t2 local.set $__t1 local.set $__t0 global.get $mem_"
                            << ins.u32_a << " local.get $__t0 global.get $mem_" << ins.u32_b
                            << " local.get $__t1 local.get $__t2 mem.copy\n";
                    } else if (ins.fcSubOp == 11) {
                        out << "local.set $__t2 local.set $__t1 local.set $__t0 global.get $mem_"
                            << ins.u32_a << " local.get $__t0 local.get $__t1 local.get $__t2 mem.fill\n";
                    } else {
                        out << ";; 0xFC subop " << ins.fcSubOp << "\n";
                    }
                    break;
                }
                default:
                    out << numericOpcodeName(ins.opcode) << "\n";
                    break;
            }
        }
        (void)ft;
        out << "  )\n";
    }

    // Exports
    out << "\n";
    for (const auto& ex : wasm.exports) {
        if (ex.kind == WasmExternKind::Func) {
            out << "  (export \"" << ex.name << "\" (func $f" << ex.index << "))\n";
        } else if (ex.kind == WasmExternKind::Global) {
            out << "  (export \"" << ex.name << "\" (global $g" << ex.index << "))\n";
        } else if (ex.kind == WasmExternKind::Memory) {
            out << "  (export \"" << ex.name << "\" (global $mem_" << ex.index << "))\n";
        } else if (ex.kind == WasmExternKind::Table) {
            out << "  (export \"" << ex.name << "\" (global $table_" << ex.index << "))\n";
        }
    }

    out << ")\n";
    return out.str();
}

std::string transpileWasm32ToWat(const uint8_t* wasmBytes, size_t wasmSize) {
    return transpileWasm32ToWat(decodeWasm32(wasmBytes, wasmSize));
}

std::string transpileWasm32ToWat(const std::vector<uint8_t>& wasmBytes) {
    return transpileWasm32ToWat(wasmBytes.data(), wasmBytes.size());
}

} // namespace optrich
