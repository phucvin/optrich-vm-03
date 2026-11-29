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

for main_rs in examples/llvm_rust/*/main.rs; do
    dir="$(dirname "$main_rs")"
    dir_tmp="$TMP_DIR/$(basename "$dir")"
    mkdir -p "$dir_tmp"
    externs=(--extern "optrich_host=$TMP_DIR/liboptrich_host.rlib")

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

if [[ -d examples/llvm_swift ]]; then
    echo "=== Regenerating examples/llvm_swift/**/*.ll ==="
    if [[ -f examples/llvm_swift/swift_rt.c ]]; then
        echo "  clang examples/llvm_swift/swift_rt.c -> swift_rt.ll"
        clang "${CLANG_C_FLAGS[@]}" examples/llvm_swift/swift_rt.c -o examples/llvm_swift/swift_rt.ll
    fi
    while IFS= read -r -d '' f; do
        [[ "$f" == "examples/llvm_swift/swift_rt.c" ]] && continue
        ll="${f%.c}.ll"
        echo "  clang $f -> $ll"
        clang "${CLANG_C_FLAGS[@]}" "$f" -o "$ll"
    done < <(find examples/llvm_swift -name '*.c' -print0 | sort -z)
    while IFS= read -r -d '' f; do
        ll="${f%.rs}.ll"
        echo "  rustc $f -> $ll"
        "${RUSTC[@]}" "${RUST_FLAGS[@]}" --crate-type=lib --emit=llvm-ir "$f" -o "$ll"
    done < <(find examples/llvm_swift -name '*.rs' -print0 | sort -z)

    if command -v swiftc >/dev/null 2>&1; then
        SWIFTC_FLAGS=(
            -target wasm64-unknown-none-wasm
            -enable-experimental-feature Embedded
            -enable-experimental-feature Extern
            -wmo
            -O
            -parse-as-library
        )
        for sw in examples/llvm_swift/[0-9][0-9]_*.swift; do
            [[ -f "$sw" ]] || continue
            ll="${sw%.swift}.ll"
            echo "  swiftc $sw -> $ll"
            swiftc "${SWIFTC_FLAGS[@]}" -emit-ir "$sw" -o "$ll"
        done
        for main_sw in examples/llvm_swift/*/main.swift; do
            [[ -f "$main_sw" ]] || continue
            dir="$(dirname "$main_sw")"
            dir_tmp="$TMP_DIR/swift_$(basename "$dir")"
            mkdir -p "$dir_tmp"
            if [[ -f examples/llvm_swift/swift_rt.ll ]]; then
                cp examples/llvm_swift/swift_rt.ll "$dir/swift_rt.ll"
            fi
            for dep in "$dir"/*.swift; do
                base="$(basename "$dep" .swift)"
                [[ "$base" == "main" ]] && continue
                mod_name="$(tr '[:lower:]' '[:upper:]' <<< "${base:0:1}")${base:1}"
                echo "  swiftc $dep (module $mod_name) -> $dir/$base.ll"
                swiftc "${SWIFTC_FLAGS[@]}" -module-name "$mod_name" \
                    -emit-module -emit-module-path "$dir_tmp/${mod_name}.swiftmodule" \
                    -emit-ir "$dep" -o "$dir/$base.ll"
            done
            echo "  swiftc $main_sw -> $dir/main.ll"
            swiftc "${SWIFTC_FLAGS[@]}" -module-name Main -I "$dir_tmp" \
                -emit-ir "$main_sw" -o "$dir/main.ll"
        done
    else
        echo "  Skipping Embedded Swift .ll regeneration (swiftc not found on PATH)"
    fi
fi

echo "Done regenerating all .ll files."
