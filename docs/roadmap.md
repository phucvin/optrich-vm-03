# Optrich VM 03 Roadmap

**Goal:** Build a clean, fast, **no-GC** handle-based VM from scratch so **normal C** can compile directly to its WAT bytecode and compose across multiple module instances with **zero-copy memory sharing**.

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

## Phase 4: Custom C-to-Optrich-WAT Compiler
*Compile normal C directly to `optrich-vm-03` WAT.*

* **Stage 4.1 (Core C):** Lexer, parser, type checker, and WAT emitter for primitives, expressions, control flow, functions, globals, and static strings/data.
* **Stage 4.2 (Memory & Aggregates):** `(handle, i32)` pointers, pointer arithmetic, structs, unions, arrays, `sizeof`/`offsetof`, `&local` frame blocks, `malloc`/`free`/`realloc`, `memcpy`/`memmove`/`memset`.
* **Stage 4.3 (Function Pointers & Composition):** `funcref` + `call_ref` function pointers, multi-module `import`/`export` syntax, and end-to-end multi-module C composition demos with golden tests.
* *(Future)* Optional scoped/frame arena allocator for faster `&local` stack frames and optional JIT backend.

---

## Milestones

1. **Milestone 1:** Phase 1 complete — flat `MemoryStore` + host-safety test suite passing.
2. **Milestone 2:** Phase 2 complete — WAT parser, bytecode compiler, and computed-goto VM with multi-value returns and `(data ...)` segments.
3. **Milestone 3:** Phase 3 complete — multi-module `Runtime` + `Linker` + C-ABI WAT composition demos & benchmarks.
4. **Milestone 4:** Phase 4 complete — custom C compiler compiling multi-module C programs to `optrich-vm-03` WAT and running them with zero-copy shared memory.
