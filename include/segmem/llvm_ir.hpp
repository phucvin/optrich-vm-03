#pragma once

#include <cstdint>
#include <memory>
#include <optional>
#include <string>
#include <unordered_map>
#include <utility>
#include <vector>

namespace segmem {

struct LlvmType {
    enum class Kind : uint8_t {
        Void,
        Int,
        Float,
        Double,
        Ptr,
        Metadata,
        Array,
        Vector,
        Struct,
        Named,
        Func,
    };

    Kind kind = Kind::Void;
    uint32_t intBits = 0;         // for Int (1, 8, 16, 32, 64, 128)
    uint64_t arrayLen = 0;        // for Array and Vector
    bool packed = false;          // for Struct (<{ ... }>)
    bool vararg = false;          // for Func
    std::string name;             // for Named (%T)
    std::shared_ptr<LlvmType> elem;                 // Array elem or Func return type
    std::vector<std::shared_ptr<LlvmType>> fields;  // Struct fields or Func params

    static std::shared_ptr<LlvmType> makeVoid() {
        auto t = std::make_shared<LlvmType>();
        t->kind = Kind::Void;
        return t;
    }
    static std::shared_ptr<LlvmType> makeInt(uint32_t bits) {
        auto t = std::make_shared<LlvmType>();
        t->kind = Kind::Int;
        t->intBits = bits;
        return t;
    }
    static std::shared_ptr<LlvmType> makeFloat() {
        auto t = std::make_shared<LlvmType>();
        t->kind = Kind::Float;
        return t;
    }
    static std::shared_ptr<LlvmType> makeDouble() {
        auto t = std::make_shared<LlvmType>();
        t->kind = Kind::Double;
        return t;
    }
    static std::shared_ptr<LlvmType> makePtr() {
        auto t = std::make_shared<LlvmType>();
        t->kind = Kind::Ptr;
        return t;
    }
    static std::shared_ptr<LlvmType> makeMetadata() {
        auto t = std::make_shared<LlvmType>();
        t->kind = Kind::Metadata;
        return t;
    }
    static std::shared_ptr<LlvmType> makeArray(uint64_t n, std::shared_ptr<LlvmType> e) {
        auto t = std::make_shared<LlvmType>();
        t->kind = Kind::Array;
        t->arrayLen = n;
        t->elem = std::move(e);
        return t;
    }
    static std::shared_ptr<LlvmType> makeVector(uint64_t n, std::shared_ptr<LlvmType> e) {
        auto t = std::make_shared<LlvmType>();
        t->kind = Kind::Vector;
        t->arrayLen = n;
        t->elem = std::move(e);
        return t;
    }
    static std::shared_ptr<LlvmType> makeStruct(std::vector<std::shared_ptr<LlvmType>> f, bool isPacked) {
        auto t = std::make_shared<LlvmType>();
        t->kind = Kind::Struct;
        t->fields = std::move(f);
        t->packed = isPacked;
        return t;
    }
    static std::shared_ptr<LlvmType> makeNamed(std::string n) {
        auto t = std::make_shared<LlvmType>();
        t->kind = Kind::Named;
        t->name = std::move(n);
        return t;
    }
    static std::shared_ptr<LlvmType> makeFunc(std::shared_ptr<LlvmType> ret,
                                              std::vector<std::shared_ptr<LlvmType>> params,
                                              bool isVararg = false) {
        auto t = std::make_shared<LlvmType>();
        t->kind = Kind::Func;
        t->elem = std::move(ret);
        t->fields = std::move(params);
        t->vararg = isVararg;
        return t;
    }
};

using LlvmTypePtr = std::shared_ptr<LlvmType>;

struct LlvmConst;
using LlvmConstPtr = std::shared_ptr<LlvmConst>;

struct LlvmConst {
    enum class Kind : uint8_t {
        Int,
        Float,
        Null,
        Undef,
        ZeroInit,
        GlobalRef,
        StringBytes,
        Aggregate,      // [ ... ] or { ... } or <{ ... }>
        ConstGep,
        ConstIntToPtr,
        ConstPtrToInt,
        ConstBitCast,
        InlineAsm,
    };

    Kind kind = Kind::Undef;
    LlvmTypePtr type;
    int64_t intVal = 0;
    int64_t intValHi = 0; // high 64 bits for i128 constants
    double floatVal = 0.0;
    std::string strVal;  // GlobalRef name (without '@') or raw bytes for StringBytes
    bool packed = false;
    std::vector<LlvmConstPtr> elems;

    // For ConstGep
    LlvmTypePtr gepBaseType;
    LlvmConstPtr gepBase;
    std::vector<LlvmConstPtr> gepIndices;

    // For ConstIntToPtr / ConstPtrToInt / ConstBitCast
    LlvmConstPtr inner;
};

struct LlvmValue {
    bool isLocal = false;
    std::string localName;  // without '%'
    LlvmConstPtr constant;
    LlvmTypePtr type;
};

enum class LlvmOp : uint8_t {
    // Terminators
    Ret,
    Br,
    Switch,
    Unreachable,

    // Binary integer
    Add,
    Sub,
    Mul,
    UDiv,
    SDiv,
    URem,
    SRem,
    Shl,
    LShr,
    AShr,
    And,
    Or,
    Xor,

    // Binary float
    FAdd,
    FSub,
    FMul,
    FDiv,
    FRem,
    FNeg,

    // Memory
    Alloca,
    Load,
    Store,
    GetElementPtr,
    AtomicRMW,
    CmpXchg,
    Fence,

    // Casts
    Trunc,
    ZExt,
    SExt,
    FPToUI,
    FPToSI,
    UIToFP,
    SIToFP,
    FPTrunc,
    FPExt,
    PtrToInt,
    IntToPtr,
    BitCast,

    // Other
    ICmp,
    FCmp,
    Phi,
    Select,
    Call,
    ExtractValue,
    InsertValue,
    ExtractElement,
    InsertElement,
    ShuffleVector,
    Freeze,
};

struct LlvmInst {
    LlvmOp op = LlvmOp::Unreachable;
    std::string result;  // empty if void/no-result; otherwise name without '%'
    LlvmTypePtr resultType;
    std::string pred;    // icmp/fcmp predicate
    LlvmTypePtr auxType; // alloca elem type, GEP source elem type, load/store type, cast target type
    uint32_t align = 0;

    std::vector<LlvmValue> operands;
    std::vector<uint32_t> aggIndices;  // extractvalue / insertvalue
    std::vector<int32_t> shuffleMask;  // shufflevector (-1 = undef/poison)

    // PHI incoming: (value, pred_label)
    std::vector<std::pair<LlvmValue, std::string>> phiIncoming;

    // Branches / Switch
    std::string trueLabel;   // br unconditional target, or conditional true target, or switch default
    std::string falseLabel;  // conditional false target
    std::vector<std::pair<int64_t, std::string>> switchCases;

    // Call
    LlvmValue callee;
    std::vector<LlvmValue> callArgs;
    std::vector<bool> callArgNonNull;
};

struct LlvmBasicBlock {
    std::string label;
    std::vector<LlvmInst> insts;
};

struct LlvmParam {
    LlvmTypePtr type;
    std::string name;  // without '%', or generated ("0", "1", ...)
};

struct LlvmFunction {
    std::string name;  // without '@'
    bool isDecl = false;
    bool isInternal = false;  // internal or private linkage
    std::string importModule; // from "wasm-import-module" attribute if present
    std::string importName;   // from "wasm-import-name" attribute if present
    LlvmTypePtr retType;
    std::vector<LlvmParam> params;
    std::vector<LlvmBasicBlock> blocks;
};

struct LlvmGlobal {
    std::string name;  // without '@'
    bool isConstant = false;
    bool isInternal = false;
    bool isExternDecl = false;
    LlvmTypePtr type;
    LlvmConstPtr init;
    uint32_t align = 0;
};

struct LlvmAlias {
    std::string name;    // without '@'
    std::string target;  // without '@'
    bool isInternal = false;
};

struct LlvmModule {
    std::string targetDataLayout;
    std::string targetTriple;
    std::unordered_map<std::string, LlvmTypePtr> namedTypes;
    std::vector<LlvmGlobal> globals;
    std::vector<LlvmAlias> aliases;
    std::vector<LlvmFunction> functions;

    // 64-bit little-endian DataLayout helpers
    const LlvmType& resolveType(const LlvmType& ty) const;
    uint32_t typeAlign(const LlvmType& ty) const;
    uint32_t typeSize(const LlvmType& ty) const;
    uint32_t structFieldOffset(const LlvmType& structTy, uint32_t fieldIdx) const;
};

} // namespace segmem
