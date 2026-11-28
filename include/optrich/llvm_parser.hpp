#pragma once

#include "optrich/llvm_ir.hpp"

#include <string_view>

namespace optrich {

// Parses textual LLVM IR (.ll) (LLVM 15-23 opaque pointers) into an LlvmModule.
// Throws CompileError on malformed input.
LlvmModule parseLlvmIr(std::string_view src);

} // namespace optrich
