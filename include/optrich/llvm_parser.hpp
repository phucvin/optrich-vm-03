#pragma once

#include "optrich/llvm_ir.hpp"

#include <cstddef>
#include <cstdint>
#include <string>
#include <string_view>

namespace optrich {

// Returns true if the buffer begins with LLVM bitcode magic ('B','C',0xC0,0xDE)
// or the LLVM bitcode wrapper header (0x0B17C0DE little-endian).
bool isLlvmBitcode(const uint8_t* data, size_t size) noexcept;
bool isLlvmBitcode(std::string_view data) noexcept;

// Disassembles an LLVM bitcode (.bc) buffer into textual LLVM IR (.ll)
// via $OPTRICH_LLVM_DIS, `llvm-dis`, or `clang -x ir -S -emit-llvm`.
// Throws CompileError on malformed bitcode or missing toolchain.
std::string disassembleLlvmBitcode(std::string_view bitcode);

// Parses textual LLVM IR (.ll) or LLVM bitcode (.bc) (LLVM 15-23 opaque pointers)
// into an LlvmModule. Throws CompileError on malformed input.
LlvmModule parseLlvmIr(std::string_view src);

} // namespace optrich
