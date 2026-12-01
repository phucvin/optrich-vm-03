# Rust → LLVM IR → SegMem WAT Golden Examples (Milestones 4.2–4.5)

This directory contains **16 real, idiomatic Rust examples** compiled with `rustc --emit=llvm-ir` (`.ll`), along with:
* **`.wat`** — real compiler-generated WAT emitted by `./build/llvm2wat` from the `.ll` files (Milestones 4.3–4.5), verified via `make test-llvm2wat`.
* **`.expected.txt`** — step-level golden trace (including full 7-field `trace_mem_stats`) + return value.

## Conventions
* Normal, safe, idiomatic Rust (`Vec<T>`, `Box<T>`, `&[T]`, `&mut [T]`, `&dyn Trait`, `pub struct`, `impl`, automatic `Drop`) — **no `extern "C"` / raw-pointer FFI boilerplate** between Rust modules and **no per-module `#[global_allocator]`**.
* Safe, zero-overhead (`#[inline(always)]`) host trace wrappers live in [`host.rs`](host.rs) (`trace_i32`, `trace_i64`, `trace_f64`, `trace_str`, `trace_bytes`, `trace_ptr`, `trace_slice_handle`, `trace_mem`). Because they inline directly into the caller's `.ll`, no extra WAT module is needed at runtime.
* Library modules compile with `--crate-type=rlib --emit=link,llvm-ir`; downstream modules link against them with `-L . --extern <dep>=lib<dep>.rlib --emit=llvm-ir`.
* `llvm2wat` lowers `__rustc::__rust_alloc` / `__rust_alloc_zeroed` / `__rust_realloc` / `__rust_dealloc` directly to `mem.alloc` / `mem.realloc` / `mem.free`, and `core::panicking::*` / `alloc::raw_vec::handle_error` to `unreachable`.

## Running the Golden Suite

```bash
make test-llvm2wat    # compiles all 16 .ll examples via llvm2wat and verifies .expected.txt
```

## Regenerating Real LLVM IR (`.ll`) and `.wat` / `.wasm`

Run `make regen-ll && make regen-wat && make wasm` (powered by [`scripts/regen_ll.sh`](../../scripts/regen_ll.sh)).

* **Target (`wasm32-unknown-unknown` on standard Rust):** Install the Tier 2 target once with `rustup target add wasm32-unknown-unknown` (works on stable or nightly `rustc`, no custom sysroot required). `scripts/regen_ll.sh` compiles all Rust examples with `rustc --target wasm32-unknown-unknown` and all C/C++ examples with `clang --target=wasm32-unknown-unknown`.
