#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT_DIR"

SRC_DIR="benchmarks/lang_compare"
OUT_DIR="build/bench_lang_out"
mkdir -p "$OUT_DIR"

# 1. C -> .ll -> .wasm
clang --target=wasm64-unknown-unknown -O2 -fno-vectorize -fno-slp-vectorize \
    -S -emit-llvm "$SRC_DIR/bench_c.c" -o "$OUT_DIR/bench_c.ll"
./build/llvm2wat "$OUT_DIR/bench_c.ll" --emit-wasm -o "$OUT_DIR/bench_c.wasm"

# 2. Rust -> .ll -> .wasm
WASM64_SYSROOT="${SEGMEM_WASM64_SYSROOT:-$HOME/.local/share/segmem-wasm64-sysroot}"
if [[ ! -d "$WASM64_SYSROOT/lib/rustlib/wasm64-unknown-unknown/lib" && -d "$HOME/.local/share/optrich-wasm64-sysroot/lib/rustlib/wasm64-unknown-unknown/lib" ]]; then
    WASM64_SYSROOT="$HOME/.local/share/optrich-wasm64-sysroot"
fi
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

echo "=== SegMem .wasm binary sizes (bytes) ==="
wc -c \
    "$OUT_DIR/bench_c.wasm" \
    "$OUT_DIR/bench_rs.wasm"

# 3. Run C++ timing harness (Interpreter + AArch64 Baseline JIT)
./build/bench_lang "$OUT_DIR"
