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
* **ASan + UBSan full-suite pass (`make test-asan`):** Extend `test-asan` to cover `test_llvm2wat` and `wasm_binary` encoder/decoder tests.
* **Negative & fuzz tests:** Add malformed `.ll`, `.wat`, and `.wasm` binary corpus tests (truncated LEB128, invalid section sizes, bad `0xF0` sub-opcodes, type mismatches) to verify `CompileError` is always thrown cleanly without host UB.

### 4. Performance / Post-Phase 4
* **Reduce `mem.read_*` / `mem.write_*` interpreter overhead** (see [`docs/memory-access-performance.md`](memory-access-performance.md); **recommended next steps: #1, #2, and `mem.read_ptr`/`mem.write_ptr`**):
  * *(Next)* Collapse the 5 hot-path checks in `MemoryStore::readPod`/`writePod` down to 2 (`id >= blockCount` + single 64-bit `uint64_t(off) + sizeof(T) > blk.size`) with a single cold `trapAccess` helper that disambiguates null/UAF/OOB.
  * *(Next)* Cache `blocks_.data()` and `blocks_.size()` in local registers inside `execute()` / `executeGuest()`, refreshing only on `MemAlloc`, `MemFrameAlloc`, and host calls.
  * *(Next)* Add `mem.read_ptr` / `mem.write_ptr` for 8-byte `(handle, i32)` pointers so `llvm2wat` pointer loads/stores use 1 lookup, 1 8-byte bounds check, and 1 dispatch instead of 2 memory ops + `i32.add`.
  * Consider unifying `mem.read_handle` / `mem.write_handle` (as well as `mem.read/write_func`, `f32`, and `f64`) to internal bytecode `Op::MemReadI32` / `Op::MemWriteI32` (and `I64`) in `src/compiler.cpp` since they are identical at runtime—shrinking the VM loop I-cache and sharing peephole superinstructions while keeping WAT/`.wasm` statically typed.
  * Expand peephole superinstructions in `src/compiler.cpp` for immediate-offset writes (`LocalMemWrite*Imm`), load-to-local (`LocalMemRead* + LocalSet`), and GEP offset-folded loads/stores.
  * Evaluate a dedicated `mem.frame_alloc` stack-frame fast path (`FrameRead*Imm` / `FrameWrite*Imm`) and benchmark a 1-entry MRU handle cache in the VM loop.
* **Interpreter compute & branch superinstructions (matching/beating `optrich-vm-02` on `fib` and `arith_loop`):**
  * Add 8-byte fused compare-and-branch superinstructions: `JumpIfLocalGeSmallC` (`a = (localIdx << 8) | uint8_t(imm8)`, `b = targetPc`) and `JumpIfLocalGeLocalS` / `JumpIfLocalGeLocalU` (`a = (localA << 8) | localB`, `b = targetPc`) to collapse loop guards and recursive base-case checks to a single dispatch.
  * Add immediate-RHS `i32` ALU superinstructions (`I32AddC`, `I32SubC`, `I32MulC`, `I32ShrUC`) and ensure `src/jit.cpp` lowers all new superinstructions natively without falling back to the interpreter.
* **Baseline JIT compiler (x86_64 & loop-invariant hoisting):** AArch64 baseline JIT (`include/optrich/jit.hpp`, `src/jit.cpp`, `optrich --jit`) with inline `mem.*` bounds-check fast paths is implemented; future work includes an `x86_64` backend and loop-invariant handle/bounds hoisting.

---

## Obsolete / Not Planned

* **Direct `LlvmModule` → Optrich `.wasm` binary emitter (bypassing intermediate WAT):**
  * *Why not needed:* Runtime execution (`optrich foo.wasm`) already decodes `.wasm` binaries directly into `CompiledModule` with zero WAT parsing, so cold-start performance already gets the full binary speedup. Meanwhile, AOT compilation (`llvm2wat` → WAT → `encodeWatToWasm` → `.wasm`) takes only a few milliseconds even on 150 KB+ `.ll` modules, and routing through a single lowering pass guarantees exact 1:1 parity between `.wat` and `.wasm` without duplicating ~2,500 lines of LLVM IR lowering logic.
