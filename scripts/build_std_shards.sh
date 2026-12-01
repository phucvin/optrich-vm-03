#!/usr/bin/env bash
set -euo pipefail

# Phase 7/8 driver: compile Rust core/alloc/std LLVM IR into on-demand SegMem `.wasm`
# subsystem shards (`rust_core_fmt.wasm`, `rust_core_str.wasm`, `rust_alloc_fmt.wasm`, ...).
#
# Usage:
#   scripts/build_std_shards.sh <out_dir> [input.ll ...]
#
# If no `.ll` inputs are given, compiles a minimal `core`/`alloc`/`std` shard harness
# via `rustc --target wasm32-unknown-unknown --emit=llvm-ir` and shards its definitions.

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LLVM2WAT="$ROOT_DIR/build/llvm2wat"

if [[ $# -lt 1 ]]; then
    echo "Usage: $0 <out_dir> [input.ll ...]" >&2
    exit 1
fi

OUT_DIR="$1"
shift
mkdir -p "$OUT_DIR"

if [[ ! -x "$LLVM2WAT" ]]; then
    echo "Building llvm2wat..."
    make -C "$ROOT_DIR" -j"$(nproc)" build/llvm2wat
fi

if [[ $# -gt 0 ]]; then
    for ll in "$@"; do
        echo "Sharding $ll -> $OUT_DIR"
        "$LLVM2WAT" --shard-std-dir "$OUT_DIR" "$ll"
    done
    exit 0
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

# Compile libcore + liballoc + libstd non-generic surface via rust-src when requested
# or emit shardable IR from a standard Rust crate with -Z build-std=core,alloc,std,panic_abort.
SYSROOT="$(rustc --print sysroot)"
RUST_SRC="$SYSROOT/lib/rustlib/src/rust/library"
if [[ ! -d "$RUST_SRC/core" ]]; then
    echo "Error: rust-src component not found at $RUST_SRC (install via: rustup component add rust-src)" >&2
    exit 1
fi

echo "Building core/alloc/std shard IR from $RUST_SRC..."
RUST_FLAGS=(
    --target wasm32-unknown-unknown
    --edition=2021
    -C opt-level=2
    -C panic=abort
    -C overflow-checks=off
    -C codegen-units=1
    -C llvm-args=-vectorize-loops=false
    -C llvm-args=-vectorize-slp=false
)

# Compile a lightweight std shard driver crate that references core/alloc/std formatting & string helpers
cat <<'EOF' > "$TMP_DIR/shard_driver.rs"
#![crate_type = "lib"]
pub fn _touch_std(x: i32, s: &str) -> String {
    format!("{}:{}", s, x)
}
EOF

rustc "${RUST_FLAGS[@]}" --emit=llvm-ir "$TMP_DIR/shard_driver.rs" -o "$TMP_DIR/shard_driver.ll"
"$LLVM2WAT" --shard-std-dir "$OUT_DIR" "$TMP_DIR/shard_driver.ll"
echo "Shards written to $OUT_DIR"
