#pragma once

#include "optrich/bytecode.hpp"
#include "optrich/compiler.hpp"
#include "optrich/wat_parser.hpp"

#include <cstddef>
#include <cstdint>
#include <string_view>
#include <vector>

namespace optrich {

// Optrich Wasm Binary Format (.wasm)
// ----------------------------------
// Standard WebAssembly 1.0 binary header (\0asm, v1) and sections
// (Type=1, Import=2, Function=3, Global=6, Export=7, Start=8, Code=10, Data=11)
// extended with:
//   - Value type 0x6E = `handle`
//   - Prefix 0xF0 <subop> for Optrich flat-block memory, handle/funcref cast,
//     and LIFO stack-frame arena opcodes.

namespace wasm_bin {

inline constexpr uint8_t kValTypeI32     = 0x7F;
inline constexpr uint8_t kValTypeI64     = 0x7E;
inline constexpr uint8_t kValTypeF32     = 0x7D;
inline constexpr uint8_t kValTypeF64     = 0x7C;
inline constexpr uint8_t kValTypeFuncRef = 0x70;
inline constexpr uint8_t kValTypePtr     = 0x6E;

inline constexpr uint8_t kOptrichPrefix = 0xF0;

// 0xF0 sub-opcodes
enum class OptrichSubOp : uint8_t {
    FuncRefToI32   = 0x03,
    FuncRefFromI32 = 0x04,

    // Packed i64 pointer ops
    PtrAdd        = 0x50,
    PtrAlloc      = 0x51,
    PtrFree       = 0x52,
    PtrFrameAlloc = 0x53,
    PtrFrameFree  = 0x54,
    PtrRealloc    = 0x55,
    PtrLen        = 0x56,
    PtrData       = 0x57, // immediate: u32 dataIdx
    PtrNull       = 0x58,
    PtrIsNull     = 0x59,
    PtrEq         = 0x5A,
    PtrNe         = 0x5B,
    PtrToI64      = 0x5C,
    PtrFromI64    = 0x5D,

    PtrReadU8     = 0x60,
    PtrReadI8     = 0x61,
    PtrReadU16    = 0x62,
    PtrReadI16    = 0x63,
    PtrReadI32    = 0x64,
    PtrReadI64    = 0x65,
    PtrReadF32    = 0x66,
    PtrReadF64    = 0x67,
    PtrReadPtr    = 0x68,

    PtrWriteU8    = 0x70,
    PtrWriteU16   = 0x71,
    PtrWriteI32   = 0x72,
    PtrWriteI64   = 0x73,
    PtrWriteF32   = 0x74,
    PtrWriteF64   = 0x75,
    PtrWritePtr   = 0x76,

    PtrCopy       = 0x78,
    PtrFill       = 0x79,
    PtrCmp        = 0x7A,
};

} // namespace wasm_bin

// Returns true if the buffer begins with the 4-byte Wasm magic header "\0asm".
bool isWasmBinary(const uint8_t* data, size_t size) noexcept;
bool isWasmBinary(std::string_view bytes) noexcept;

// Encodes a parsed WatModule into Optrich Wasm binary format.
std::vector<uint8_t> encodeWatModuleToWasm(const WatModule& wat);

// Convenience wrapper: parses WAT text and encodes to Optrich Wasm binary format.
std::vector<uint8_t> encodeWatToWasm(std::string_view watSrc);

// Decodes and statically validates an Optrich Wasm binary directly into a CompiledModule.
CompiledModule compileWasmBinary(const uint8_t* data, size_t size, CompileOptions opts = {});
CompiledModule compileWasmBinary(const std::vector<uint8_t>& bytes, CompileOptions opts = {});

} // namespace optrich
