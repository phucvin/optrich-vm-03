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
inline constexpr uint8_t kValTypeHandle  = 0x6E;

inline constexpr uint8_t kOptrichPrefix = 0xF0;

// 0xF0 sub-opcodes
enum class OptrichSubOp : uint8_t {
    HandleNull    = 0x00,
    HandleToI32   = 0x01,
    HandleFromI32 = 0x02,
    FuncRefToI32  = 0x03,
    FuncRefFromI32 = 0x04,

    MemAlloc      = 0x10,
    MemFree       = 0x11,
    MemRealloc    = 0x12,
    MemLen        = 0x13,
    MemIsNull     = 0x14,
    MemEq         = 0x15,
    MemData       = 0x16, // immediate: u32 dataIdx
    MemFrameAlloc = 0x17,
    MemFrameFree  = 0x18,

    MemReadU8     = 0x20,
    MemReadI8     = 0x21,
    MemReadU16    = 0x22,
    MemReadI16    = 0x23,
    MemReadI32    = 0x24,
    MemReadI64    = 0x25,
    MemReadF32    = 0x26,
    MemReadF64    = 0x27,
    MemReadHandle = 0x28,
    MemReadFunc   = 0x29,
    MemReadPtr    = 0x2A,

    MemWriteU8     = 0x30,
    MemWriteU16    = 0x31,
    MemWriteI32    = 0x32,
    MemWriteI64    = 0x33,
    MemWriteF32    = 0x34,
    MemWriteF64    = 0x35,
    MemWriteHandle = 0x36,
    MemWriteFunc   = 0x37,
    MemWritePtr    = 0x38,

    MemCopy       = 0x40,
    MemFill       = 0x41,
    MemCmp        = 0x42,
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
