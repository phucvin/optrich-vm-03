# Rust → LLVM IR → Optrich WAT Golden Examples (Milestone 4.2)

This directory contains **15 real, idiomatic Rust examples** compiled with `rustc --emit=llvm-ir` (`.ll`), hand-lowered to `.guessed.wat` following [`docs/llvm-ir-backend.md`](../../docs/llvm-ir-backend.md), and verified on `optrich-vm-03` via `make test-llvm-rust`.

## Conventions
* Normal, safe, idiomatic Rust (`Vec<T>`, `Box<T>`, `&[T]`, `&mut [T]`, `&dyn Trait`, `pub struct`, `impl`, automatic `Drop`) — **no `extern "C"` / raw-pointer FFI boilerplate** between Rust modules and **no per-module `#[global_allocator]`**.
* Library modules compile with `--crate-type=rlib --emit=link,llvm-ir`; downstream modules link against them with `-L . --extern <dep>=lib<dep>.rlib --emit=llvm-ir`.
* `llvm2wat` lowers `__rustc::__rust_alloc` / `__rust_alloc_zeroed` / `__rust_realloc` / `__rust_dealloc` directly to `mem.alloc` / `mem.realloc` / `mem.free`, and `core::panicking::*` / `alloc::raw_vec::handle_error` to `unreachable`.

## Running the Golden Suite

```bash
make test-llvm-rust
```

## Regenerating Real LLVM IR (`.ll`)

Single-module:
```bash
rustc --edition=2021 --crate-type=lib -C opt-level=2 -C panic=abort -C overflow-checks=off \
  -C llvm-args=-vectorize-loops=false -C llvm-args=-vectorize-slp=false \
  --emit=llvm-ir <file.rs> -o <file.ll>
```

Multi-module crate (dependency + main):
```bash
rustc --edition=2021 --crate-type=rlib --crate-name=dsu -C opt-level=2 -C panic=abort -C overflow-checks=off \
  -C llvm-args=-vectorize-loops=false -C llvm-args=-vectorize-slp=false \
  --emit=link,llvm-ir dsu.rs
rustc --edition=2021 --crate-type=lib --crate-name=main -L . --extern dsu=libdsu.rlib \
  -C opt-level=2 -C panic=abort -C overflow-checks=off \
  -C llvm-args=-vectorize-loops=false -C llvm-args=-vectorize-slp=false \
  --emit=llvm-ir main.rs
rm -f lib*.rlib
```
