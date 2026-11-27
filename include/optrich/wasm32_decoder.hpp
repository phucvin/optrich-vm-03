#pragma once

#include "optrich/types.hpp"

#include <cstddef>
#include <cstdint>
#include <optional>
#include <string>
#include <unordered_map>
#include <vector>

namespace optrich {

enum class WasmValType : uint8_t {
    I32       = 0x7F,
    I64       = 0x7E,
    F32       = 0x7D,
    F64       = 0x7C,
    FuncRef   = 0x70,
    ExternRef = 0x6F,
};

inline ValType toOptrichValType(WasmValType t) {
    switch (t) {
        case WasmValType::I32:       return ValType::I32;
        case WasmValType::I64:       return ValType::I64;
        case WasmValType::F32:       return ValType::F32;
        case WasmValType::F64:       return ValType::F64;
        case WasmValType::FuncRef:   return ValType::FuncRef;
        case WasmValType::ExternRef: return ValType::Handle;
    }
    throw CompileError("unsupported Wasm value type");
}

struct WasmLimits {
    uint32_t min = 0;
    std::optional<uint32_t> max;
};

struct WasmFuncType {
    std::vector<WasmValType> params;
    std::vector<WasmValType> results;
};

enum class WasmExternKind : uint8_t {
    Func   = 0x00,
    Table  = 0x01,
    Memory = 0x02,
    Global = 0x03,
};

struct WasmImport {
    std::string module;
    std::string field;
    WasmExternKind kind = WasmExternKind::Func;
    uint32_t typeIdx = 0;                 // Func
    WasmValType elemType = WasmValType::FuncRef; // Table
    WasmLimits limits{};                  // Table / Memory
    WasmValType globalType = WasmValType::I32;   // Global
    bool globalMutable = false;           // Global
};

struct WasmTable {
    WasmValType elemType = WasmValType::FuncRef;
    WasmLimits limits{};
};

struct WasmMemory {
    WasmLimits limits{};
};

struct WasmExport {
    std::string name;
    WasmExternKind kind = WasmExternKind::Func;
    uint32_t index = 0;
};

struct WasmBlockType {
    enum class Kind : uint8_t { Empty, ValType, TypeIdx };
    Kind kind = Kind::Empty;
    WasmValType valType = WasmValType::I32;
    uint32_t typeIdx = 0;
};

struct WasmInstr {
    uint8_t  opcode   = 0;   // primary opcode (0xFC for extended)
    uint32_t fcSubOp  = 0;   // sub-opcode when opcode == 0xFC

    // Immediates (used selectively depending on opcode)
    uint32_t u32_a = 0;      // idx / typeIdx / dstIdx / align
    uint32_t u32_b = 0;      // offset / tableIdx / srcIdx / memIdx
    uint32_t u32_c = 0;      // extra memIdx (for memarg multi-memory)
    int64_t  i64_v = 0;      // i32.const / i64.const
    uint64_t f_bits = 0;     // f32.const (low 32 bits) / f64.const (64 bits)

    WasmBlockType blockType{};
    std::vector<uint32_t> brTableTargets;
    uint32_t brTableDefault = 0;
    std::vector<WasmValType> selectTypes;
};

struct WasmGlobal {
    WasmValType type = WasmValType::I32;
    bool isMutable = false;
    std::vector<WasmInstr> initExpr;
};

struct WasmElemSegment {
    enum class Mode : uint8_t { Active, Passive, Declarative };
    Mode mode = Mode::Active;
    uint32_t tableIdx = 0;
    WasmValType elemType = WasmValType::FuncRef;
    std::vector<WasmInstr> offsetExpr;
    // Either direct func indices (if useExprs == false) or per-element init exprs
    bool useExprs = false;
    std::vector<uint32_t> funcIndices;
    std::vector<std::vector<WasmInstr>> elemExprs;
};

struct WasmDataSegment {
    bool isPassive = false;
    uint32_t memIdx = 0;
    std::vector<WasmInstr> offsetExpr;
    std::vector<uint8_t> bytes;
};

struct WasmFuncBody {
    std::vector<WasmValType> locals; // non-param locals expanded
    std::vector<WasmInstr>   code;   // includes terminating 0x0B end
};

struct WasmModule {
    std::vector<WasmFuncType>    types;
    std::vector<WasmImport>      imports;
    std::vector<uint32_t>        funcTypeIndices; // defined funcs only
    std::vector<WasmTable>       tables;
    std::vector<WasmMemory>      memories;
    std::vector<WasmGlobal>      globals;
    std::vector<WasmExport>      exports;
    std::optional<uint32_t>      startFunc;
    std::vector<WasmElemSegment> elemSegments;
    std::optional<uint32_t>      dataCount;
    std::vector<WasmFuncBody>    codes;
    std::vector<WasmDataSegment> dataSegments;

    // Optional debug names from "name" custom section
    std::unordered_map<uint32_t, std::string> funcNames;
    std::unordered_map<uint32_t, std::string> globalNames;
    std::unordered_map<uint32_t, std::string> dataNames;

    // Helpers
    uint32_t importedFuncCount() const noexcept {
        uint32_t n = 0;
        for (const auto& im : imports) if (im.kind == WasmExternKind::Func) ++n;
        return n;
    }
    uint32_t importedGlobalCount() const noexcept {
        uint32_t n = 0;
        for (const auto& im : imports) if (im.kind == WasmExternKind::Global) ++n;
        return n;
    }
    uint32_t importedMemoryCount() const noexcept {
        uint32_t n = 0;
        for (const auto& im : imports) if (im.kind == WasmExternKind::Memory) ++n;
        return n;
    }
    uint32_t importedTableCount() const noexcept {
        uint32_t n = 0;
        for (const auto& im : imports) if (im.kind == WasmExternKind::Table) ++n;
        return n;
    }
};

// Returns true if the buffer starts with the 4-byte Wasm binary magic "\0asm".
inline bool isWasmBinary(const uint8_t* data, size_t size) noexcept {
    return size >= 4 && data[0] == 0x00 && data[1] == 0x61 && data[2] == 0x73 && data[3] == 0x6D;
}

// Decode a standard wasm32 binary into a WasmModule AST. Throws CompileError on malformed input.
WasmModule decodeWasm32(const uint8_t* data, size_t size);
WasmModule decodeWasm32(const std::vector<uint8_t>& bytes);

} // namespace optrich
