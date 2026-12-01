# SegMem VM 01 Roadmap

**Goal:** Build a clean, fast, **no-GC** segmented-memory VM from scratch so static-typed languages (**C, C++, Rust, Zig, Go**) can compile to its WAT/Wasm bytecode and compose across multiple module instances with **zero-copy memory sharing**.

---

## Phase 1: Flat Manual-Free `MemoryStore` & Host-Safety Suite
*Build the minimal flat-segment memory layer and prove host safety.*

* Flat `MemoryStore` with `Block { uint8_t* data; uint32_t size; }` table and `freeList_` recycling (originally 64-bit `(segment_id << 32) | offset`, later evolved to unified 32-bit `ptr` (`0x6E`) with pluggable `MemoryMode` backends `vaddr` / `packed` / `mmap` targeting `wasm32-unknown-unknown`; see [`docs/targeting-wasm32.md`](targeting-wasm32.md)).
* Core operations: `alloc`, `free`, `realloc`, `byte_len`, `read_bytes`/`write_bytes`, `copy` (`memmove`), `fill` (`memset`), `cmp` (`memcmp`).
* Unit & negative test suite: bounds checks, integer-overflow offset checks, null/forged segment IDs, double-free traps, access-after-free traps, and `realloc` preservation.

---

## Phase 2: WAT Parser, Bytecode Compiler & Fast Interpreter
*Execute core Wasm + native `ptr.*` opcodes at high interpreter speed.*

* Clean-slate WAT S-expression lexer & parser supporting core Wasm types (`i32`, `i64`, `f32`, `f64`), `ptr` (`0x6E`), `funcref`, `(data ...)`, `(global ...)`, `(func ...)`, `(type ...)`, `(import ...)`, `(export ...)`, and multi-value returns.
* Pre-resolved bytecode compiler & static type validator (enforcing operand types at compile time so the runtime operand stack uses compact **8-byte untagged slots**).
* Computed-goto interpreter with `CallLocal`, flat call stack, and peephole superinstructions.
* Core Wasm & `ptr.*` opcode test suites.

---

## Phase 3: Multi-Module `Runtime`, `Linker` & C-ABI WAT Examples
*Enable zero-copy runtime composition across module instances.*

* Unified `Runtime` and `Linker` sharing one `MemoryStore` and a flat runtime `funcref` registry.
* Direct cross-module calls (zero host boxing) and cross-module `call_ref` (function pointers passed freely in structs or arguments).
* Hand-written WAT examples & benchmarks modeling compiled C:
  * Linked lists & structs with `ptr` pointers and `funcref` callbacks.
  * `memcpy` / `realloc` over mixed pointer-bearing structs.
  * Multi-module zero-copy pipelines (producer → parser/filter → consumer sharing buffers via `(ptr, len)`).
  * Benchmark comparison against `optrich-vm-02`.

---

## Phase 4: LLVM IR → SegMem WAT / Wasm Binary Backend *(Complete — Core)*
*Compile normal, unmodified C, C++, and Rust directly to native per-allocation `ptr` SegMem WAT or SegMem `.wasm` binary so `&[T]`, `&mut T`, and structs compose across modules with zero copying.*

* **Design & Implementation Plan:** see [`docs/llvm-ir-backend.md`](llvm-ir-backend.md) (Milestones 4.1–4.7).
* **Golden-Test Workflow (16 Rust Examples + C/C++ Interop + 4-Module Stress App):** Validated on 16 real `rustc --emit=llvm-ir` examples, C/C++ (`clang`/`clang++`) zero-copy Rust ↔ C slice interop, C++ vtables, `"wasm-import-module"` / `"wasm-import-name"` attributes, and a 4-module Rust + C zero-copy log analytics & RLE compression stress test.
* **VM & Memory Additions:** Unified `ptr` (`0x6E`) value type and `ptr.*` opcodes (retiring legacy `handle`/`mem.*`), `funcref.to_i32`/`from_i32`, saturating `trunc_sat`, small-block pool, LIFO stack-frame arena (`ptr.frame_alloc`/`ptr.frame_free`), native C++ Binaryen (`wasm-opt`) optimization bridge, AArch64 baseline JIT, and peephole superinstructions.
* **SegMem Wasm Binary Format (`0xF0` prefix):** Added standard `\0asm` binary encoder/decoder (`include/segmem/wasm_binary.hpp`, `src/wasm_binary.cpp`) so `llvm2wat --emit-wasm` and `compileLlvmToModule` compile directly to `CompiledModule` without WAT text round-tripping at runtime.
* **Stackifier CFG Structurization:** Loop-aware RPO Stackifier lowers reducible CFGs with 0 dispatch loops across the test suite.
* **Deferred / Later:** See [`docs/todo.md`](todo.md) (transcendental `libm` intrinsics, Zig/TinyGo, ASan/fuzzing, x86_64 baseline JIT, optional `--mem-mode=vaddr-tagged`).

---

## Deprecated / Superseded Options (Historical)
* **Standard `wasm32` → SegMem WAT Transpiler (Deprecated Phase 4 / Option 2):** Hosting each `wasm32` module's linear memory inside a single `$mem` handle was prototyped and validated (preserved in git history through commit `b5cdfc8`, design notes in [`docs/standard-wasm32-transpiler.md`](standard-wasm32-transpiler.md)), then rolled back and deprecated. Because `wasm32` erases pointers into `i32` offsets inside per-module linear memory, it cannot lower pointers to per-allocation `(handle, i32)` pairs — preventing normal, unmodified Rust/C `&[T]`/`&mut T` references from composing transparently across modules without wrapper types or copying.
* **Custom C-to-Optrich-WAT Compiler (Original Phase 4):** Building a standalone C-only frontend/compiler was superseded by the LLVM IR backend, which covers C, C++, Rust, Zig, and TinyGo without maintaining a custom C parser/type-checker. [`docs/c-lowering.md`](c-lowering.md) remains the reference ABI/lowering spec for native `(handle, i32)` codegen.
