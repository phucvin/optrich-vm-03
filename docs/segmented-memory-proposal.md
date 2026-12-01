# WebAssembly Segmented Memory Proposal (Draft)

> **Status:** Early prototype specification implemented by **`segmem-vm-01`**.

## 1. Motivation

WebAssembly currently offers two memory models:

| Memory Model | Granularity | Lifetime | Best Fit |
| :--- | :--- | :--- | :--- |
| **Linear Memory** (MVP / Multi-Memory) | Monolithic byte array | Module-scoped | Isolated single modules |
| **Wasm GC** | Fine-grained typed structs/arrays | Garbage collected | Managed languages (Java, Kotlin, Dart) |
| **Segmented Memory** *(this proposal)* | Fine-grained flat byte segments | Manual (`alloc`/`free`) | Unmodified C/C++/Rust/Zig + zero-copy multi-module composition |

Linear memory makes zero-copy cross-module sharing difficult because every pointer is an untyped offset into a module-private byte array; sharing data across module boundaries requires copying through a canonical ABI or sharing a monolithic address space. Wasm GC provides fine-grained cross-module sharing, but imposes garbage collection and rigid typed layouts that do not match C, C++, Rust, or Zig (`sizeof`, `offsetof`, unions, interior pointers, raw byte buffers).

**WebAssembly Segmented Memory** fills the gap: every allocation is an independent, bounds-checked flat byte segment addressed by a **32-bit `ptr` value** (`0x6E`), matching standard `wasm32-unknown-unknown` pointer width (`sizeof(void*) == 4`) and runnable across pluggable runtime backends (`vaddr`, `packed`, `mmap`).

---

## 2. Threat Model & Safety Guarantees

* **Host memory safety (guaranteed):** Every `ptr.read_*`, `ptr.write_*`, `ptr.copy`, `ptr.fill`, and `ptr.cmp` is sandboxed so guest code can never read or corrupt host memory. In `vaddr` (default) and `packed` modes, every access checks that the segment is live and `offset + width <= segment.size` (with overflow checking), trapping deterministically on out-of-bounds, use-after-free, read-only, and double-free; in `mmap` mode, accesses are confined to an 8 GiB guard-paged `mmap` reservation (`SIGSEGV` → trap) with `PROT_READ` static data and out-of-band TLSF double-free traps.
* **Cooperative multi-module composition:** Modules hosted in the same `Runtime` share a unified `MemoryStore` and can pass `ptr` values directly across module boundaries with zero copying. Adversarial guest-to-guest isolation is explicitly outside the scope of this model (and remains the domain of separate Linear Memory / Component Model sandboxes).

---

## 3. Value Type & Binary Encoding

* **Value type:** `ptr` — binary encoding **`0x6E`** (opaque 32-bit segmented pointer).
* **Opcode prefix:** **`0xF0 <subop>`**.

### 3.1 Opcode Summary

| Group | Opcodes |
| :--- | :--- |
| **Lifecycle & Arena** | `ptr.alloc`, `ptr.free`, `ptr.realloc`, `ptr.frame_alloc`, `ptr.frame_free`, `ptr.len`, `ptr.data <dataIdx>` |
| **Pointer Arithmetic & Comparisons** | `ptr.add`, `ptr.null`, `ptr.is_null`, `ptr.eq`, `ptr.ne`, `ptr.to_i32`, `ptr.from_i32` |
| **Typed Loads** | `ptr.read_u8`, `ptr.read_i8`, `ptr.read_u16`, `ptr.read_i16`, `ptr.read_i32`, `ptr.read_i64`, `ptr.read_f32`, `ptr.read_f64`, `ptr.read_ptr` |
| **Typed Stores** | `ptr.write_u8`, `ptr.write_u16`, `ptr.write_i32`, `ptr.write_i64`, `ptr.write_f32`, `ptr.write_f64`, `ptr.write_ptr` |
| **Bulk Operations** | `ptr.copy`, `ptr.fill`, `ptr.cmp` |
| **Function Pointer Interop** | `funcref.to_i32`, `funcref.from_i32` |

---

## 4. Interaction with Existing Wasm Proposals

* **Linear Memory & Multi-Memory:** Segmented Memory is orthogonal and can coexist with linear memory in engines that support both, or replace linear memory entirely in zero-copy multi-module runtimes.
* **Wasm GC:** Complementary — GC languages can target Wasm GC (or run a guest allocator/RC over `ptr.alloc`/`ptr.free`), while systems languages target Segmented Memory with zero GC overhead.
* **Reference Types & Typed Function References:** `funcref` / `call_ref` work directly alongside `ptr` for callbacks, vtables, and `dyn Trait` dispatch across modules.
* **Stock Tooling (`wasm-opt`):** Because `ptr` is a distinct 32-bit value type and `ptr.*` ops have regular stack signatures, modules can be lowered to typed shim imports (`"__segmem"`, `"__segmem_pdata"`, `"__segmem_call_ref"`), optimized with stock Binaryen `wasm-opt -O3`, and lifted back losslessly (see [`docs/binaryen-optimization.md`](binaryen-optimization.md)).

---

## 5. Prototype Implementation

See **`segmem-vm-01`** ([`README.md`](../README.md)) for the full prototype VM, baseline JIT, unified multi-module `Runtime` + `Linker`, and `llvm2wat` backend targeting `wasm32-unknown-unknown` LLVM IR from unmodified C, C++, and Rust.
