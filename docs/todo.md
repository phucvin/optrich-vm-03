# SegMem VM 01 — TODO & Later Items

This document tracks deferred work and future enhancements beyond the completed Phase 1–4 core.

---

## Later / Deferred

### 1. LLVM IR Coverage Gaps
*(Full `i128` arithmetic/shifts/comparisons, overflow/saturating/bit/funnel-shift/float intrinsics, `<N x T>` SIMD vector scalarization, cyclic module linking, `--mono-cache-dir`, `--shard-std-dir`, and `std_pal` are implemented; see [`docs/shared-rust-runtime-module.md`](shared-rust-runtime-module.md).)*
* **Host-forwarded transcendental `libm` intrinsics (`src/llvm2wat.cpp` `lowerIntrinsic`):** `llvm.sin.*`, `llvm.cos.*`, `llvm.exp.*`, `llvm.log.*`, `llvm.pow.*` (currently only core Wasm float ops + `fma`/`copysign`/`minnum`/`maxnum`/`round`/`rint`/`nearbyint` are lowered).

### 2. Target & Language Frontends
* **Zig (`zig build-obj -target wasm32-freestanding -femit-llvm-ir`):** Add end-to-end Zig examples with a thin `std.mem.Allocator` backed by `ptr.alloc`/`ptr.free`, plus Zig ↔ Rust/C zero-copy slice interop.
* **TinyGo (`-gc=leaking -scheduler=none`):** Stretch validation of TinyGo LLVM IR lowering.

### 3. Hardening & Fuzzing
* **ASan + UBSan full-suite pass (`make test-asan`):** Extend `test-asan` to cover `test_llvm2wat` and `wasm_binary` encoder/decoder tests.
* **Negative & fuzz tests:** Add malformed `.ll`, `.wat`, and `.wasm` binary corpus tests (truncated LEB128, invalid section sizes, bad `0xF0` sub-opcodes, type mismatches) to verify `CompileError` is always thrown cleanly without host UB.

### 4. Performance / Post-Phase 4
* **Remaining `ptr.read_*` / `ptr.write_*` interpreter optimizations** (see [`docs/memory-access-performance.md`](memory-access-performance.md); check collapsing, `blocks_` register caching, `ptr.read_ptr`/`ptr.write_ptr`, typed-mem bytecode unification, and immediate write/load-to-local superinstructions are implemented):
  * **GEP offset-folded loads/stores (`src/compiler.cpp`):** Fold `LocalGet(p) + I32Const(off1) + PtrAdd + I32Const(off2) + PtrRead*` (and `+ LocalSet`) directly into the existing `LocalPtrRead*Imm` / `LocalPtrRead*ImmToLocal` with `off1 + off2` (zero new VM opcodes), and similarly fold `LocalGet(p) + I32Const(off1) + PtrAdd + I32Const(off2) + LocalGet(val) + PtrWrite*` into `LocalPtrWrite*Imm` (plus dynamic-index `LocalGet(p) + LocalGet(idx) + PtrAdd + I32Const(0) + PtrRead*` into `LocalPtrRead*`).
  * **Dedicated `ptr.frame_alloc` stack-frame fast path (`src/vm.cpp`, `src/compiler.cpp`):** Cache `(uint8_t* frameBase, uint32_t frameSize)` in the active call frame on `PtrFrameAlloc` and emit `FrameRead*Imm` / `FrameWrite*Imm` for `$__frame` accesses to bypass `blocks_[seg_id]` indirection; statically verify constant-offset bounds when `ptr.frame_alloc (i32.const N)` has a constant size.
  * **1-entry MRU segment cache (benchmark-gated):** Cache `(HandleId lastId, uint8_t* lastData, uint32_t lastSize)` in registers inside `executeGuest` (invalidated on `PtrFree`, `PtrFrameFree`, `PtrRealloc`, and host calls); keep only if `make bench` and `make bench-llvm2wat` show a net win over pointer-chasing overhead.
* **Baseline JIT compiler (x86_64 & loop-invariant hoisting):** AArch64 baseline JIT (`include/segmem/jit.hpp`, `src/jit.cpp`, `segmem --jit`) with inline `ptr.*` bounds-check fast paths is implemented; future work includes an `x86_64` backend and loop-invariant segment/bounds hoisting.

### 5. Security / Unforgeable `ptr` (Optional)
* **CHERI-style 1-bit shadow tags (`--mem-mode=vaddr-tagged`):** Add `MemoryMode::TaggedVAddr` with a 1-bit validity bitmap per 4-byte word in `MemoryStore` and restricted `ptr.from_i32` (`v < 0x10000`) for stronger intra-runtime isolation; see [`docs/targeting-unforgeable.md`](targeting-unforgeable.md).

---

## Obsolete / Not Planned

* **Direct `LlvmModule` → SegMem `.wasm` binary emitter (bypassing intermediate WAT):**
  * *Why not needed:* Runtime execution (`segmem foo.wasm`) already decodes `.wasm` binaries directly into `CompiledModule` with zero WAT parsing, so cold-start performance already gets the full binary speedup. Meanwhile, AOT compilation (`llvm2wat` → WAT → `encodeWatToWasm` → `.wasm`) takes only a few milliseconds even on 150 KB+ `.ll` modules, and routing through a single lowering pass guarantees exact 1:1 parity between `.wat` and `.wasm` without duplicating ~2,500 lines of LLVM IR lowering logic.
