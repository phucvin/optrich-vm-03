#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

WASM64_SYSROOT="${OPTRICH_WASM64_SYSROOT:-$HOME/.local/share/optrich-wasm64-sysroot}"
if [[ -d "$WASM64_SYSROOT/lib/rustlib/wasm64-unknown-unknown/lib" ]] && rustup toolchain list | grep -q '^nightly'; then
    RUSTC=(rustc +nightly)
    RUST_FLAGS=(
        --target wasm64-unknown-unknown
        --sysroot "$WASM64_SYSROOT"
        --edition=2021
        -C opt-level=2
        -C panic=abort
        -C overflow-checks=off
        -C llvm-args=-vectorize-loops=false
        -C llvm-args=-vectorize-slp=false
    )
    echo "Using Rust wasm64-unknown-unknown sysroot: $WASM64_SYSROOT"
else
    RUSTC=(rustc)
    RUST_FLAGS=(
        --edition=2021
        -C opt-level=2
        -C panic=abort
        -C overflow-checks=off
        -C llvm-args=-vectorize-loops=false
        -C llvm-args=-vectorize-slp=false
    )
    echo "Using host rustc (wasm64 sysroot not found at $WASM64_SYSROOT)"
fi

CLANG_C_FLAGS=(
    --target=wasm64-unknown-unknown
    -O2
    -fno-vectorize
    -fno-slp-vectorize
    -S
    -emit-llvm
)

CLANG_CXX_FLAGS=(
    --target=wasm64-unknown-unknown
    -fno-exceptions
    -fno-rtti
    -O2
    -fno-vectorize
    -fno-slp-vectorize
    -S
    -emit-llvm
)

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "=== Regenerating examples/llvm_rust/*.ll ==="
"${RUSTC[@]}" "${RUST_FLAGS[@]}" --crate-type=rlib --crate-name=optrich_host \
    examples/llvm_rust/optrich_host.rs -o "$TMP_DIR/liboptrich_host.rlib"

for rs in examples/llvm_rust/[0-9][0-9]_*.rs; do
    ll="${rs%.rs}.ll"
    echo "  rustc $rs -> $ll"
    "${RUSTC[@]}" "${RUST_FLAGS[@]}" --crate-type=lib \
        -L "$TMP_DIR" --extern "optrich_host=$TMP_DIR/liboptrich_host.rlib" \
        --emit=llvm-ir "$rs" -o "$ll"
done

for modlist in examples/llvm_rust/*/modules.txt; do
    dir="$(dirname "$modlist")"
    dir_tmp="$TMP_DIR/$(basename "$dir")"
    mkdir -p "$dir_tmp"
    externs=(--extern "optrich_host=$TMP_DIR/liboptrich_host.rlib")

    # Build any shared trait/API helper crates (e.g., filter_api.rs) not listed in modules.txt
    for helper in "$dir"/*.rs; do
        base="$(basename "$helper" .rs)"
        [[ "$base" == "main" ]] && continue
        if ! grep -q "^${base}=" "$modlist"; then
            echo "  rustc (helper rlib) $helper"
            "${RUSTC[@]}" "${RUST_FLAGS[@]}" --crate-type=rlib --crate-name="$base" \
                -L "$TMP_DIR" -L "$dir_tmp" "${externs[@]}" \
                "$helper" -o "$dir_tmp/lib${base}.rlib"
            externs+=(--extern "$base=$dir_tmp/lib${base}.rlib")
        fi
    done

    while IFS= read -r line; do
        [[ -z "$line" || "$line" == \#* ]] && continue
        mod="${line%%=*}"
        rs="$dir/$mod.rs"
        ll="$dir/$mod.ll"
        echo "  rustc $rs -> $ll"
        "${RUSTC[@]}" "${RUST_FLAGS[@]}" --crate-type=rlib --crate-name="$mod" \
            -L "$TMP_DIR" -L "$dir_tmp" "${externs[@]}" \
            --emit=link,llvm-ir "$rs" --out-dir "$dir_tmp"
        mv "$dir_tmp/$mod.ll" "$ll"
        externs+=(--extern "$mod=$dir_tmp/lib${mod}.rlib")
    done < "$modlist"

    echo "  rustc $dir/main.rs -> $dir/main.ll"
    "${RUSTC[@]}" "${RUST_FLAGS[@]}" --crate-type=lib \
        -L "$TMP_DIR" -L "$dir_tmp" "${externs[@]}" \
        --emit=llvm-ir "$dir/main.rs" -o "$dir/main.ll"
done

if [[ -f examples/llvm_rust/15_host_safety_and_trap_guards/traps.rs ]]; then
    echo "  rustc examples/llvm_rust/15_host_safety_and_trap_guards/traps.rs -> traps.ll"
    "${RUSTC[@]}" "${RUST_FLAGS[@]}" --crate-type=lib \
        --emit=llvm-ir examples/llvm_rust/15_host_safety_and_trap_guards/traps.rs \
        -o examples/llvm_rust/15_host_safety_and_trap_guards/traps.ll
fi

echo "=== Regenerating examples/llvm_multilang/**/*.ll ==="
while IFS= read -r -d '' f; do
    ll="${f%.c}.ll"
    echo "  clang $f -> $ll"
    clang "${CLANG_C_FLAGS[@]}" "$f" -o "$ll"
done < <(find examples/llvm_multilang -name '*.c' -print0 | sort -z)

while IFS= read -r -d '' f; do
    ll="${f%.cpp}.ll"
    echo "  clang++ $f -> $ll"
    clang++ "${CLANG_CXX_FLAGS[@]}" "$f" -o "$ll"
done < <(find examples/llvm_multilang -name '*.cpp' -print0 | sort -z)

while IFS= read -r -d '' f; do
    ll="${f%.rs}.ll"
    echo "  rustc $f -> $ll"
    "${RUSTC[@]}" "${RUST_FLAGS[@]}" --crate-type=lib --emit=llvm-ir "$f" -o "$ll"
done < <(find examples/llvm_multilang -name '*.rs' -print0 | sort -z)

echo "Done regenerating all .ll files."
