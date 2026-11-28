# Rust → LLVM IR → Optrich WAT Golden Examples (Milestones 4.2–4.5)

This directory contains **15 real, idiomatic Rust examples** compiled with `rustc --emit=llvm-ir` (`.ll`), along with:
* **`.guessed.wat`** — hand-lowered design-validation WAT (Milestone 4.2), verified via `make test-llvm-rust`.
* **`.wat`** — real compiler-generated WAT emitted by `./build/llvm2wat` from the `.ll` files (Milestones 4.3–4.5), verified via `make test-llvm2wat`.
* **`.expected.txt`** — step-level golden trace + return value.

## Conventions
* Normal, safe, idiomatic Rust (`Vec<T>`, `Box<T>`, `&[T]`, `&mut [T]`, `&dyn Trait`, `pub struct`, `impl`, automatic `Drop`) — **no `extern "C"` / raw-pointer FFI boilerplate** between Rust modules and **no per-module `#[global_allocator]`**.
* Safe, zero-overhead (`#[inline(always)]`) host trace wrappers live in [`optrich_host.rs`](optrich_host.rs) (`trace_i32`, `trace_i64`, `trace_f64`, `trace_str`, `trace_bytes`, `trace_ptr`, `trace_slice_handle`, `trace_mem`). Because they inline directly into the caller's `.ll`, no extra WAT module is needed at runtime.
* Library modules compile with `--crate-type=rlib --emit=link,llvm-ir`; downstream modules link against them with `-L . --extern <dep>=lib<dep>.rlib --emit=llvm-ir`.
* `llvm2wat` lowers `__rustc::__rust_alloc` / `__rust_alloc_zeroed` / `__rust_realloc` / `__rust_dealloc` directly to `mem.alloc` / `mem.realloc` / `mem.free`, and `core::panicking::*` / `alloc::raw_vec::handle_error` to `unreachable`.

## Running the Golden Suites

```bash
make test-llvm-rust   # runs hand-lowered .guessed.wat against .expected.txt
make test-llvm2wat    # compiles all 15 .ll examples via llvm2wat and verifies .expected.txt
```

## Regenerating Real LLVM IR (`.ll`) and `.wat` / `.wasm`

Run `make regen-ll && make regen-wat && make wasm` (powered by [`scripts/regen_ll.sh`](../../scripts/regen_ll.sh)).

* **Recommended (`wasm64-unknown-unknown` via nightly Rust):** Because `wasm64-unknown-unknown` is a Tier 3 Rust target, install nightly + `rust-src` (`rustup toolchain install nightly --profile minimal --component rust-src`), build `core`/`alloc`/`compiler_builtins` once with `cargo +nightly build --release -Z build-std=core,alloc --target wasm64-unknown-unknown`, and copy the `.rlib`/`.rmeta` files into `~/.local/share/optrich-wasm64-sysroot/lib/rustlib/wasm64-unknown-unknown/lib/`. `scripts/regen_ll.sh` automatically detects this sysroot (or `$OPTRICH_WASM64_SYSROOT`) and compiles all Rust examples for `wasm64-unknown-unknown` (matching Clang's `--target=wasm64-unknown-unknown` and enabling `#[link(wasm_import_module = "...")]`).
* **Fallback (host 64-bit `rustc`):** If the `wasm64` sysroot is not present, `scripts/regen_ll.sh` automatically falls back to the host 64-bit `rustc`.
