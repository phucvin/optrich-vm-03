#pragma once

#include "segmem/bytecode.hpp"
#include "segmem/wat_parser.hpp"

#include <string_view>

namespace segmem {

struct CompileOptions {
    bool enablePeephole = true;
};

CompiledModule compileModule(const WatModule& wat, CompileOptions opts = {});
CompiledModule compileWat(std::string_view src, CompileOptions opts = {});
void optimizeCompiledFunc(CompiledFunc& fn);

} // namespace segmem
