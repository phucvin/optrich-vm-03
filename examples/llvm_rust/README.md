# Rust → LLVM IR → Optrich WAT Golden Examples (Milestone 4.2)

This directory contains **15 real Rust examples** compiled with `rustc --emit=llvm-ir` (`.ll`), hand-lowered to `.guessed.wat` following [`docs/llvm-ir-backend.md`](../../docs/llvm-ir-backend.md), and verified on `optrich-vm-03` via `make test-llvm-rust`.

## Running the Golden Suite

```bash
make test-llvm-rust
```

## Regenerating Real LLVM IR (`.ll`)

```bash
rustc --edition=2021 -C opt-level=2 -C panic=abort -C overflow-checks=off \
  -C llvm-args=-vectorize-loops=false -C llvm-args=-vectorize-slp=false \
  --emit=llvm-ir <file.rs> -o <file.ll>
```
