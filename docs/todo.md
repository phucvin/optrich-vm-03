# SegMem VM 01 — TODO & Later Items

This document tracks deferred work and future enhancements beyond the completed Phase 1–4 core.

---

## Later / Deferred

### 1. LLVM IR Coverage Gaps
* **Full `i128` arithmetic, comparison, and shift ops:** `flattenType` currently maps `i128` to `(i64, i64)`, but full 128-bit add/sub/mul/div/rem/shift/icmp lowering is deferred (needed when Rust code pulls in `core::fmt` or heavy 128-bit math).
* **Remaining overflow, saturating, bit, & math intrinsics (`src/llvm2wat.cpp` `lowerIntrinsic`):**
  * Signed multiply overflow (`llvm.smul.with.overflow.{i32,i64}`) and narrower integer widths (`.i8`, `.i16`).
  * Saturating integer arithmetic (`llvm.uadd.sat.*`, `llvm.usub.sat.*`, `llvm.sadd.sat.*`, `llvm.ssub.sat.*`).
  * Bit/funnel shifts & byte-swaps (`llvm.bswap.*`, `llvm.bitreverse.*`, `llvm.fshl.*`, `llvm.fshr.*`).
  * Additional float/`libm` intrinsics (`llvm.fma.*`, `llvm.copysign.*`, `llvm.minnum.*`/`maxnum.*`, `llvm.round.*`, `llvm.rint.*`, and host-forwarded transcendentals `sin`/`cos`/`exp`/`log`/`pow`).
* **Small SIMD vector scalarization (`<2 x i32>`, `<4 x i32>`, `<2 x i64>`, etc.):** Lex, parse, and scalarize fixed-width LLVM vector types and `insertelement`/`extractelement`/`shufflevector` so `-O2`/`-O3` auto-vectorized IR compiles without passing `-fno-vectorize -fno-slp-vectorize`.
* **Rust `liballoc` slow-path helpers & shared runtime module** (see [`docs/shared-rust-runtime-module.md`](shared-rust-runtime-module.md) for full context and implementation plan): Standalone `--crate-type=lib` Rust crates either emit external calls to pre-monomorphized `liballoc` symbols (`alloc::raw_vec::RawVecInner::grow_one`, `finish_grow`, `handle_error`/`capacity_overflow`) or duplicate 50+ lines of `RawVec` growth logic (and accidental `grow~*` exports) in every `-O` module. Either:
  * Factor common `alloc`/`core` helpers into a shared `rust_alloc` / `rust_core` Wasm/WAT module imported by user modules (recommended; detailed in [`shared-rust-runtime-module.md`](shared-rust-runtime-module.md)), or
  * Synthesize inline/local WAT helpers in `llvm2wat` or link `liballoc.rlib` bitcode before lowering so arbitrary `Vec::push` growth works without pre-sizing (`Vec::with_capacity`).

### 2. Target & Language Frontends
* **Target `wasm32-unknown-unknown` via 32-bit Segmented Virtual Address Space (Option 2):** Prototype Option 2 in [`docs/targeting-wasm32.md`](targeting-wasm32.md) (32-bit guest virtual address space + page table / software TLB lookup in `MemoryStore`) as the first direction to enable stable Rust (`wasm32-unknown-unknown`) while keeping unrestricted zero-copy cross-module `&[T]`/`&mut T` sharing, and benchmark against the current `wasm64` baseline.
* **Zig (`zig build-obj -target wasm64-freestanding -femit-llvm-ir`):** Add end-to-end Zig examples with a thin `std.mem.Allocator` backed by `ptr.alloc`/`ptr.free`, plus Zig ↔ Rust/C zero-copy slice interop.
* **TinyGo (`-gc=leaking -scheduler=none`):** Stretch validation of 64-bit TinyGo LLVM IR lowering.

### 3. Hardening & Fuzzing
* **ASan + UBSan full-suite pass (`make test-asan`):** Extend `test-asan` to cover `test_llvm2wat` and `wasm_binary` encoder/decoder tests.
* **Negative & fuzz tests:** Add malformed `.ll`, `.wat`, and `.wasm` binary corpus tests (truncated LEB128, invalid section sizes, bad `0xF0` sub-opcodes, type mismatches) to verify `CompileError` is always thrown cleanly without host UB.

### 4. Performance / Post-Phase 4
* **Remaining `ptr.read_*` / `ptr.write_*` interpreter optimizations** (see [`docs/memory-access-performance.md`](memory-access-performance.md); check collapsing, `blocks_` register caching, `ptr.read_ptr`/`ptr.write_ptr`, typed-mem bytecode unification, and immediate write/load-to-local superinstructions are implemented):
  * **GEP offset-folded loads/stores (`src/compiler.cpp`):** Fold `LocalGet(p) + I32Const(off1) + PtrAdd + I32Const(off2) + PtrRead*` (and `+ LocalSet`) directly into the existing `LocalPtrRead*Imm` / `LocalPtrRead*ImmToLocal` with `off1 + off2` (zero new VM opcodes), and similarly fold `LocalGet(p) + I32Const(off1) + PtrAdd + I32Const(off2) + LocalGet(val) + PtrWrite*` into `LocalPtrWrite*Imm` (plus dynamic-index `LocalGet(p) + LocalGet(idx) + PtrAdd + I32Const(0) + PtrRead*` into `LocalPtrRead*`).
  * **Dedicated `ptr.frame_alloc` stack-frame fast path (`src/vm.cpp`, `src/compiler.cpp`):** Cache `(uint8_t* frameBase, uint32_t frameSize)` in the active call frame on `PtrFrameAlloc` and emit `FrameRead*Imm` / `FrameWrite*Imm` for `$__frame` accesses to bypass `blocks_[seg_id]` indirection; statically verify constant-offset bounds when `ptr.frame_alloc (i32.const N)` has a constant size.
  * **1-entry MRU segment cache (benchmark-gated):** Cache `(HandleId lastId, uint8_t* lastData, uint32_t lastSize)` in registers inside `executeGuest` (invalidated on `PtrFree`, `PtrFrameFree`, `PtrRealloc`, and host calls); keep only if `make bench` and `make bench-llvm2wat` show a net win over pointer-chasing overhead.
* **Baseline JIT compiler (x86_64 & loop-invariant hoisting):** AArch64 baseline JIT (`include/segmem/jit.hpp`, `src/jit.cpp`, `segmem --jit`) with inline `ptr.*` bounds-check fast paths is implemented; future work includes an `x86_64` backend and loop-invariant segment/bounds hoisting.

---

## Obsolete / Not Planned

* **Direct `LlvmModule` → SegMem `.wasm` binary emitter (bypassing intermediate WAT):**
  * *Why not needed:* Runtime execution (`segmem foo.wasm`) already decodes `.wasm` binaries directly into `CompiledModule` with zero WAT parsing, so cold-start performance already gets the full binary speedup. Meanwhile, AOT compilation (`llvm2wat` → WAT → `encodeWatToWasm` → `.wasm`) takes only a few milliseconds even on 150 KB+ `.ll` modules, and routing through a single lowering pass guarantees exact 1:1 parity between `.wat` and `.wasm` without duplicating ~2,500 lines of LLVM IR lowering logic.
