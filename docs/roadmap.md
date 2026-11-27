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

## Phase 4: LLVM IR → Optrich WAT Backend *(Primary Multi-Language Solution — Option 1)*
*Compile normal, unmodified C, C++, Rust, Zig, and TinyGo directly to native per-allocation `(handle, i32)` Optrich WAT so `&[T]`, `&mut T`, and structs compose across modules with zero copying.*

* **Design & Implementation Plan:** see [`docs/llvm-ir-backend.md`](llvm-ir-backend.md) (Milestones 4.1–4.7).
* **Pre-Implementation Golden-Test Workflow (15 Rust Examples):** Before building `llvm2wat`, validate the lowering spec on **15 real `rustc --emit=llvm-ir` (`.ll`) → `.guessed.wat` → VM golden-test examples** (including a **Disjoint Set library** used by `main` and 7 more multi-module shared-memory composition examples).
* **VM Support:** Add zero-cost `handle.to_i32` / `handle.from_i32` and `funcref.to_i32` / `funcref.from_i32` opcodes (plus saturating float-to-int `trunc_sat`) so `ptrtoint` / `inttoptr` and opaque `ptr` function pointers pack cleanly into 64-bit `(handle << 32) | offset` while remaining 100% host-safe.
* **LLVM IR Lowering:** Lower opaque `ptr` → `(handle, i32)` (8-byte little-endian `[off, handle]` in memory), `alloca` → per-function frame blocks, `getelementptr` → offset arithmetic, `load`/`store` → `mem.read_*`/`write_*`, `llvm.memcpy`/`memset` → `mem.copy`/`fill`, globals/vtables → `(data ...)` + `(start $__optrich_init)` relocations, and indirect calls → `funcref` + `call_ref` (following [`docs/c-lowering.md`](c-lowering.md)).
* **Multi-Language Native Suite:** Validate end-to-end native `(handle, i32)` builds from `clang -emit-llvm`, `clang++ -emit-llvm`, `rustc --emit=llvm-ir`, `zig -femit-llvm-ir`, and TinyGo.
* *(Future)* Stackifier CFG structurization, optional scoped/frame arena allocator for faster `alloca` stack frames, and optional JIT backend.

---

## Deprecated / Superseded Options (Historical)
* **Standard `wasm32` → Optrich WAT Transpiler (Deprecated Phase 4 / Option 2):** Hosting each `wasm32` module's linear memory inside a single `$mem` handle was prototyped and validated (preserved in git history through commit `b5cdfc8`, design notes in [`docs/standard-wasm32-transpiler.md`](standard-wasm32-transpiler.md)), then rolled back and deprecated. Because `wasm32` erases pointers into `i32` offsets inside per-module linear memory, it cannot lower pointers to per-allocation `(handle, i32)` pairs — preventing normal, unmodified Rust/C `&[T]`/`&mut T` references from composing transparently across modules without wrapper types or copying.
* **Custom C-to-Optrich-WAT Compiler (Original Phase 4):** Building a standalone C-only frontend/compiler was superseded by the LLVM IR backend, which covers C, C++, Rust, Zig, and TinyGo without maintaining a custom C parser/type-checker. [`docs/c-lowering.md`](c-lowering.md) remains the reference ABI/lowering spec for native `(handle, i32)` codegen.
