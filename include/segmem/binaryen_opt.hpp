#pragma once

#include <string>
#include <string_view>

namespace segmem {

// Native C++ Lower -> wasm-opt -> Lift optimization bridge for SegMem WAT.
// Requires `wasm-opt` (Binaryen) on PATH; no Python dependency.
std::string optimizeWatWithBinaryen(std::string_view watSrc,
                                    std::string_view optLevel = "-O3");

} // namespace segmem
