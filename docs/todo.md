# Optrich VM 03 — TODO & Later Items

This document tracks deferred work and future enhancements beyond the completed Phase 1–4 core.

---

## Later / Deferred

### 1. LLVM IR Coverage Gaps
* **Full `i128` arithmetic, comparison, and shift ops:** `flattenType` currently maps `i128` to `(i64, i64)`, but full 128-bit add/sub/mul/div/rem/shift/icmp lowering is deferred (needed when Rust code pulls in `core::fmt` or heavy 128-bit math).
* **Remaining overflow & math intrinsics:** Cover less-common `llvm.*.with.overflow` variants, `llvm.usub.sat` / `llvm.uadd.sat`, and additional libm intrinsics as real crates encounter them.
* **Small SIMD vector scalarization (`<2 x i32>`, `<4 x i32>`, `<2 x i64>`, etc.):** Lex, parse, and scalarize fixed-width LLVM vector types and `insertelement`/`extractelement`/`shufflevector` so `-O2`/`-O3` auto-vectorized IR compiles without passing `-fno-vectorize -fno-slp-vectorize`.
* **Rust `liballoc` slow-path helpers:** Provide builtin/stub lowering or `rlib` linking for pre-monomorphized `alloc::raw_vec::RawVecInner::grow_one` / `finish_grow` so arbitrary `Vec::push` growth in standalone `--crate-type=lib` Rust crates links without pre-sizing.

### 2. Additional Language Frontends
* **Zig (`zig build-obj -target wasm64-freestanding -femit-llvm-ir`):** Add end-to-end Zig examples with a thin `std.mem.Allocator` backed by `mem.alloc`/`mem.free`, plus Zig ↔ Rust/C zero-copy slice interop.
* **TinyGo (`-gc=leaking -scheduler=none`):** Stretch validation of 64-bit TinyGo LLVM IR lowering.

### 3. Hardening & Fuzzing
* **ASan + UBSan full-suite pass (`make test-asan`):** Extend `test-asan` to cover `test_llvm_rust_golden`, `test_llvm2wat`, and `wasm_binary` encoder/decoder tests.
* **Negative & fuzz tests:** Add malformed `.ll`, `.wat`, and `.wasm` binary corpus tests (truncated LEB128, invalid section sizes, bad `0xF0` sub-opcodes, type mismatches) to verify `CompileError` is always thrown cleanly without host UB.

### 4. Performance / Post-Phase 4
* **Reduce `mem.read_*` / `mem.write_*` interpreter overhead** (see [`docs/memory-access-performance.md`](memory-access-performance.md)):
  * Collapse the 5 hot-path checks in `MemoryStore::readPod`/`writePod` down to 2 (`id >= blockCount` + single 64-bit `uint64_t(off) + sizeof(T) > blk.size`) with a single cold `trapAccess` helper that disambiguates null/UAF/OOB.
  * Cache `blocks_.data()` and `blocks_.size()` in local registers inside `execute()` / `executeGuest()`, refreshing only on `MemAlloc`, `MemFrameAlloc`, and host calls.
  * Expand peephole superinstructions in `src/compiler.cpp` for immediate-offset writes (`LocalMemWrite*Imm`), load-to-local (`LocalMemRead* + LocalSet`), and GEP offset-folded loads/stores.
  * Evaluate a dedicated `mem.frame_alloc` stack-frame fast path (`FrameRead*Imm` / `FrameWrite*Imm`) and benchmark a 1-entry MRU handle cache in the VM loop.
* **Baseline JIT compiler:** Lower validated `CompiledModule` bytecode (including `mem.*` inline fast-paths and loop-invariant handle/bounds hoisting) to native `x86_64` / `aarch64` machine code if interpreter throughput becomes the bottleneck.

### 5. Host Interop & Binary Minification
* **Collision-safe minification of module and function names:** Shorten module names and long mangled function names (such as Rust v0 symbols in `.wat`/`.wasm` import/export tables) to compact IDs for smaller artifacts, using a deterministic whole-graph rename table or collision-free short hash while preserving public entrypoints and host import names.

### 6. Tooling, Examples & Cleanup
* **Real-world Rust reactive signal library example (push-pull hybrid):** Build a multi-module Rust example featuring a typed reactive `signals` library (`Signal<T>`, `Memo<T>`, `Effect` using a push-pull dirty-flag + lazy-recompute mechanism) used by intermediate Rust modules and composed together in `main` over shared memory.
* **LLVM bitcode (`.bc`) input support:** Support reading LLVM bitcode (`.bc`) instead of or alongside textual `.ll` for faster IR ingestion, smaller intermediate artifacts, and reduced sensitivity to `.ll` text-format churn.
* **Clean up legacy `.guessed.wat` files:** Now that `llvm2wat` compiles all 15 Rust examples directly from `.ll` to `.wat` and `.wasm`, evaluate removing the hand-lowered `.guessed.wat` files (and simplifying `test_llvm_rust_golden` / `bench_llvm2wat`) to reduce repo bloat.

---

## Obsolete / Not Planned

* **Direct `LlvmModule` → Optrich `.wasm` binary emitter (bypassing intermediate WAT):**
  * *Why not needed:* Runtime execution (`optrich foo.wasm`) already decodes `.wasm` binaries directly into `CompiledModule` with zero WAT parsing, so cold-start performance already gets the full binary speedup. Meanwhile, AOT compilation (`llvm2wat` → WAT → `encodeWatToWasm` → `.wasm`) takes only a few milliseconds even on 150 KB+ `.ll` modules, and routing through a single lowering pass guarantees exact 1:1 parity between `.wat` and `.wasm` without duplicating ~2,500 lines of LLVM IR lowering logic.
