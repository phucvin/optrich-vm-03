#pragma once

#include <string>
#include <string_view>

namespace segmem {

// Native C++ Lower -> Binaryen -> Lift optimization bridge for SegMem WAT.
// Uses in-process libbinaryen when built with SEGMEM_USE_LIBBINARYEN
// (`make binaryen`), otherwise falls back to `wasm-opt` on PATH.
std::string optimizeWatWithBinaryen(std::string_view watSrc,
                                    std::string_view optLevel = "-O3");

} // namespace segmem
