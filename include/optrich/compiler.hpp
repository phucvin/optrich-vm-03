#pragma once

#include "optrich/bytecode.hpp"
#include "optrich/wat_parser.hpp"

#include <string_view>

namespace optrich {

struct CompileOptions {
    bool enablePeephole = true;
};

CompiledModule compileModule(const WatModule& wat, CompileOptions opts = {});
CompiledModule compileWat(std::string_view src, CompileOptions opts = {});
void optimizeCompiledFunc(CompiledFunc& fn);

} // namespace optrich
