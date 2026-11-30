#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

WASM64_SYSROOT="${SEGMEM_WASM64_SYSROOT:-$HOME/.local/share/segmem-wasm64-sysroot}"
if [[ ! -d "$WASM64_SYSROOT/lib/rustlib/wasm64-unknown-unknown/lib" && -d "$HOME/.local/share/optrich-wasm64-sysroot/lib/rustlib/wasm64-unknown-unknown/lib" ]]; then
    WASM64_SYSROOT="$HOME/.local/share/optrich-wasm64-sysroot"
fi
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
"${RUSTC[@]}" "${RUST_FLAGS[@]}" --crate-type=rlib --crate-name=host \
    examples/llvm_rust/host.rs -o "$TMP_DIR/libhost.rlib"

for rs in examples/llvm_rust/[0-9][0-9]_*.rs; do
    ll="${rs%.rs}.ll"
    echo "  rustc $rs -> $ll"
    "${RUSTC[@]}" "${RUST_FLAGS[@]}" --crate-type=lib \
        -L "$TMP_DIR" --extern "host=$TMP_DIR/libhost.rlib" \
        --emit=llvm-ir "$rs" -o "$ll"
done

for main_rs in examples/llvm_rust/*/main.rs; do
    dir="$(dirname "$main_rs")"
    dir_tmp="$TMP_DIR/$(basename "$dir")"
    mkdir -p "$dir_tmp"
    externs=(--extern "host=$TMP_DIR/libhost.rlib")

    # Topologically sort sibling *.rs crates (excluding main.rs) by `extern crate <dep>;`
    edges=""
    for rs in "$dir"/*.rs; do
        base="$(basename "$rs" .rs)"
        [[ "$base" == "main" ]] && continue
        edges+="$base $base"$'\n'
        while IFS= read -r dep; do
            if [[ -n "$dep" && "$dep" != "main" && "$dep" != "$base" && -f "$dir/$dep.rs" ]]; then
                edges+="$dep $base"$'\n'
            fi
        done < <(sed -n 's/^[[:space:]]*extern[[:space:]]\+crate[[:space:]]\+\([A-Za-z0-9_]\+\)[[:space:]]*;.*/\1/p' "$rs")
    done

    while IFS= read -r mod; do
        [[ -z "$mod" ]] && continue
        rs="$dir/$mod.rs"
        ll="$dir/$mod.ll"
        echo "  rustc $rs -> $ll"
        "${RUSTC[@]}" "${RUST_FLAGS[@]}" --crate-type=rlib --crate-name="$mod" \
            -L "$TMP_DIR" -L "$dir_tmp" "${externs[@]}" \
            --emit=link,llvm-ir "$rs" --out-dir "$dir_tmp"
        mv "$dir_tmp/$mod.ll" "$ll"
        externs+=(--extern "$mod=$dir_tmp/lib${mod}.rlib")
    done < <(printf '%s' "$edges" | tsort)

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
