#pragma once

#include "optrich/bytecode.hpp"
#include "optrich/compiler.hpp"
#include "optrich/wasm32_decoder.hpp"

#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

namespace optrich {

struct TranspileOptions {
    bool enablePeephole = true;
    bool fuseGlobalMem  = true; // emit GlobalMemRead*/GlobalMemWrite* superinstructions
};

// Direct path: transpile a decoded Wasm32 module straight into Optrich CompiledModule bytecode.
CompiledModule transpileWasm32(const WasmModule& wasm, TranspileOptions opts = {});

// Convenience overload: decode + transpile binary .wasm bytes directly to CompiledModule.
CompiledModule transpileWasm32(const uint8_t* wasmBytes, size_t wasmSize, TranspileOptions opts = {});
CompiledModule transpileWasm32(const std::vector<uint8_t>& wasmBytes, TranspileOptions opts = {});

// Text path (--emit-wat): pretty-print equivalent valid Optrich WAT for inspection & golden tests.
std::string transpileWasm32ToWat(const WasmModule& wasm);
std::string transpileWasm32ToWat(const uint8_t* wasmBytes, size_t wasmSize);
std::string transpileWasm32ToWat(const std::vector<uint8_t>& wasmBytes);

} // namespace optrich
