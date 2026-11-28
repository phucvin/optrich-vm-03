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

## Regenerating Real LLVM IR (`.ll`)

Build the shared `optrich_host` rlib once, then compile examples against it:
```bash
FLAGS="--edition=2021 -C opt-level=2 -C panic=abort -C overflow-checks=off -C llvm-args=-vectorize-loops=false -C llvm-args=-vectorize-slp=false"
rustc $FLAGS --crate-type=rlib --crate-name=optrich_host optrich_host.rs
rustc $FLAGS --crate-type=lib -L . --extern optrich_host=liboptrich_host.rlib --emit=llvm-ir <file.rs> -o <file.ll>
rm -f lib*.rlib
```
