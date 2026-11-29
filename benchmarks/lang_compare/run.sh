#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT_DIR"

SRC_DIR="benchmarks/lang_compare"
OUT_DIR="build/bench_lang"
mkdir -p "$OUT_DIR"

# 1. C -> .ll -> .wasm
clang --target=wasm64-unknown-unknown -O2 -fno-vectorize -fno-slp-vectorize \
    -S -emit-llvm "$SRC_DIR/bench_c.c" -o "$OUT_DIR/bench_c.ll"
./build/llvm2wat "$OUT_DIR/bench_c.ll" --emit-wasm -o "$OUT_DIR/bench_c.wasm"

# 2. Rust -> .ll -> .wasm
WASM64_SYSROOT="${OPTRICH_WASM64_SYSROOT:-$HOME/.local/share/optrich-wasm64-sysroot}"
if [[ -d "$WASM64_SYSROOT/lib/rustlib/wasm64-unknown-unknown/lib" ]] && rustup toolchain list | grep -q '^nightly'; then
    rustc +nightly --target wasm64-unknown-unknown --sysroot "$WASM64_SYSROOT" \
        --edition=2021 -C opt-level=2 -C panic=abort -C overflow-checks=off \
        -C llvm-args=-vectorize-loops=false -C llvm-args=-vectorize-slp=false \
        --crate-type=lib --emit=llvm-ir "$SRC_DIR/bench_rs.rs" -o "$OUT_DIR/bench_rs.ll"
else
    rustc --edition=2021 -C opt-level=2 -C panic=abort -C overflow-checks=off \
        -C llvm-args=-vectorize-loops=false -C llvm-args=-vectorize-slp=false \
        --crate-type=lib --emit=llvm-ir "$SRC_DIR/bench_rs.rs" -o "$OUT_DIR/bench_rs.ll"
fi
./build/llvm2wat "$OUT_DIR/bench_rs.ll" --emit-wasm -o "$OUT_DIR/bench_rs.wasm"

# 3. Embedded Swift (-O and -Osize, standalone and shared swift_rt) -> .ll -> .wasm
swiftc -target wasm64-unknown-none-wasm -enable-experimental-feature Embedded \
    -wmo -O -parse-as-library -emit-ir "$SRC_DIR/bench_swift.swift" -o "$OUT_DIR/bench_swift.ll"
./build/llvm2wat "$OUT_DIR/bench_swift.ll" --emit-wasm -o "$OUT_DIR/bench_swift_standalone.wasm"
./build/llvm2wat examples/llvm_swift/swift_rt.ll --emit-wasm -o "$OUT_DIR/swift_rt.wasm"
./build/llvm2wat "$OUT_DIR/bench_swift.ll" --link-ll swift_rt=examples/llvm_swift/swift_rt.ll \
    --emit-wasm -o "$OUT_DIR/bench_swift_shared_rt.wasm"

swiftc -target wasm64-unknown-none-wasm -enable-experimental-feature Embedded \
    -wmo -Osize -parse-as-library -emit-ir "$SRC_DIR/bench_swift.swift" -o "$OUT_DIR/bench_swift_osize.ll"
./build/llvm2wat "$OUT_DIR/bench_swift_osize.ll" --emit-wasm -o "$OUT_DIR/bench_swift_osize.wasm"
./build/llvm2wat "$OUT_DIR/bench_swift_osize.ll" --link-ll swift_rt=examples/llvm_swift/swift_rt.ll \
    --emit-wasm -o "$OUT_DIR/bench_swift_osize_shared.wasm"

echo "=== Optrich .wasm binary sizes (bytes) ==="
wc -c \
    "$OUT_DIR/bench_c.wasm" \
    "$OUT_DIR/bench_rs.wasm" \
    "$OUT_DIR/bench_swift_osize_shared.wasm" \
    "$OUT_DIR/bench_swift_osize.wasm" \
    "$OUT_DIR/bench_swift_shared_rt.wasm" \
    "$OUT_DIR/bench_swift_standalone.wasm" \
    "$OUT_DIR/swift_rt.wasm"

# 4. Run C++ timing harness (Interpreter + AArch64 Baseline JIT)
./build/bench_lang "$OUT_DIR"
