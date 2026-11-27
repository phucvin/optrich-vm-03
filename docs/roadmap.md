# Optrich VM 03 Roadmap

**Goal:** Build a clean, fast, **no-GC** handle-based VM from scratch so static-typed languages (**C, C++, Rust, Zig, Go**) can compile to its WAT bytecode and compose across multiple module instances with **zero-copy memory sharing**.

---

## Phase 1: Flat Manual-Free `MemoryStore` & Host-Safety Suite
*Build the minimal flat-block memory layer and prove host safety.*

* 4-byte `HandleId` (`uint32_t`, `0` = null), flat `Block { uint8_t* data; uint32_t size; }` table, and `freeList_` recycling.
* Core operations: `alloc`, `free`, `realloc`, `byte_len`, `read_bytes`/`write_bytes`, `copy` (`memmove`), `fill` (`memset`), `cmp` (`memcmp`).
* Unit & negative test suite: bounds checks, integer-overflow offset checks, null/forged handle IDs, double-free traps, access-after-free traps, and `realloc` preservation.

---

## Phase 2: WAT Parser, Bytecode Compiler & Fast Interpreter
*Execute core Wasm + native `mem.*` opcodes at high interpreter speed.*

* Clean-slate WAT S-expression lexer & parser supporting core Wasm types (`i32`, `i64`, `f32`, `f64`), `handle`, `funcref`, `(data ...)`, `(global ...)`, `(func ...)`, `(type ...)`, `(import ...)`, `(export ...)`, and multi-value returns (needed for returning `(handle, i32)` C pointers).
* Pre-resolved bytecode compiler & static type validator (enforcing operand types at compile time so the runtime operand stack uses compact **8-byte untagged slots**).
* Computed-goto interpreter with `CallLocal`, flat call stack, and peephole superinstructions.
* Core Wasm & `mem.*` opcode test suites.

---

## Phase 3: Multi-Module `Runtime`, `Linker` & C-ABI WAT Examples
*Enable zero-copy runtime composition across module instances.*

* Unified `Runtime` and `Linker` sharing one `MemoryStore` and a flat runtime `funcref` registry.
* Direct cross-module calls (zero host boxing) and cross-module `call_ref` (function pointers passed freely in structs or arguments).
* Hand-written WAT examples & benchmarks modeling compiled C:
  * Linked lists & structs with `(handle, i32)` pointers and `funcref` callbacks.
  * `memcpy` / `realloc` over mixed pointer-bearing structs.
  * Multi-module zero-copy pipelines (producer → parser/filter → consumer sharing buffers via `(handle, off, len)`).
  * Benchmark comparison against `optrich-vm-02`.

---

## Phase 4: Standard `wasm32` → Optrich WAT Translator *(Option 2 — Implemented & Tested First)*
*Unlock C, C++, Rust, Zig, and Go immediately via linear-memory-in-a-handle with zero-copy cross-module sharing.*

* **Stage 4.1 (Core Translation):** Translate standard `wasm32` modules by backing `(memory 1)` with a module-level `(global $mem (mut handle))` (`i32.load`/`store` → `mem.read_*`/`write_*`, `memory.grow` → `mem.realloc`, `memory.copy`/`fill` → `mem.copy`/`fill`, `call_indirect` → `funcref` table + `call_ref`, static data segment init).
* **Stage 4.2 (Zero-Copy Interop):** Support zero-copy cross-module buffer passing via `($mem, ptr, len)` slices, `externref` → `handle` lowering, and inlined `"optrich"` `mem.read_*` / `mem.write_*` / `mem.copy` intrinsics (plus optional Wasm Multi-Memory `(global $mem_N)` mapping).
* **Stage 4.3 (Multi-Language Demos & Verification):** End-to-end tests and golden demos composing real `wasm32` modules (Rust, Zig, C/C++, Go/TinyGo) alongside native `(handle, i32)` WAT modules in the same `Runtime`, plus interpreter superinstructions (e.g., `GlobalMemRead*`) if needed.

---

## Phase 5: LLVM IR → Optrich WAT Backend *(Option 1 — Long-Term Native Solution)*
*Compile C, C++, Rust, Zig, and TinyGo directly to native per-allocation `(handle, i32)` Optrich WAT.*

* **VM Support:** Add zero-cost `handle.to_i32` / `handle.from_i32` opcodes so `ptrtoint` / `inttoptr` can pack `(handle, i32)` cleanly into 64-bit `i64` (`(handle << 32) | offset`) while remaining 100% host-safe.
* **LLVM IR Lowering:** Lower opaque `ptr` → `(handle, i32)`, `alloca` → per-function frame blocks, `getelementptr` → offset arithmetic, `load`/`store` → `mem.read_*`/`write_*`, `llvm.memcpy`/`memset` → `mem.copy`/`fill`, globals/constants → `(data ...)` + `mem.data`, and indirect calls → `funcref` + `call_ref` (following [`docs/c-lowering.md`](c-lowering.md)).
* **Multi-Language Native Suite:** Validate end-to-end native `(handle, i32)` builds from `clang -emit-llvm`, `clang++ -emit-llvm`, `rustc --emit=llvm-ir`, `zig -femit-llvm-ir`, and TinyGo.
* *(Future)* Optional scoped/frame arena allocator for faster `alloca` stack frames and optional JIT backend.

---

## Superseded Option (Historical)
* **Custom C-to-Optrich-WAT Compiler (Old Phase 4):** Building a standalone C-only frontend/compiler was the initial Phase 4 plan. It has been superseded by **Phase 4 (Option 2: `wasm32` translator)** and **Phase 5 (Option 1: LLVM IR backend)**, which cover C as well as C++, Rust, Zig, and Go without maintaining a custom C parser/type-checker. [`docs/c-lowering.md`](c-lowering.md) remains the reference ABI/lowering spec for native `(handle, i32)` codegen.

---

## Milestones

1. **Milestone 1:** Phase 1 complete — flat `MemoryStore` + host-safety test suite passing.
2. **Milestone 2:** Phase 2 complete — WAT parser, bytecode compiler, and computed-goto VM with multi-value returns and `(data ...)` segments.
3. **Milestone 3:** Phase 3 complete — multi-module `Runtime` + `Linker` + C-ABI WAT composition demos & benchmarks.
4. **Milestone 4:** Phase 4 complete — Option 2 `wasm32` → Optrich WAT translator implemented and tested with multi-language (Rust, Zig, C/C++, Go) zero-copy composition demos.
5. **Milestone 5:** Phase 5 complete — Option 1 LLVM IR → Optrich WAT backend compiling C, C++, Rust, Zig, and TinyGo to native `(handle, i32)` Optrich WAT.
