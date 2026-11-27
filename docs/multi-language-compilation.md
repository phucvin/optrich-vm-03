# Compiling Static-Typed Languages to Optrich VM 03

Architecture and roadmap notes for compiling static-typed languages (**C, C++, Rust, Zig, Go**, etc.) to `optrich-vm-03` WAT/bytecode.

> **Current Plan:**
> `optrich-vm-03` targets **Option 1 (LLVM IR → Optrich WAT)** directly in **Phase 4** so normal, unmodified C, C++, Rust, Zig, and TinyGo code compiles to native per-allocation `(handle, i32)` pointers with transparent zero-copy cross-module sharing.
> * **Option 2 (`wasm32` → Optrich WAT transpiler, old Phase 4)** is **deprecated / archived** (prototyped and rolled back; preserved in git history through `b5cdfc8`). Hosting linear memory in a single `$mem` handle cannot convert `wasm32` `i32` pointers into per-allocation `(handle, i32)` pairs, preventing normal `&[T]` / `&mut T` references from composing transparently across modules.
> * **Option 3 (Custom C-to-Optrich-WAT compiler, original Phase 4)** remains **superseded**.

---

## Architectural Context

Because `optrich-vm-03` replaces standard WebAssembly linear memory with a **flat-block `MemoryStore`**, **4-byte `handle`s**, **8-byte `(handle, i32)` fat pointers**, and **`funcref` / `call_ref`** (with no GC), off-the-shelf `wasm32` toolchains cannot emit Optrich WAT directly.

One key design property of `optrich-vm-03` simplifies multi-language lowering considerably: because handles are **4-byte forgeable IDs with no side tags** (host safety is enforced by `MemoryStore`), a `(handle, i32)` pointer is simply **64 bits** (`(u64(handle) << 32) | u64(u32(offset))`).

---

## Option 1: LLVM IR → Optrich WAT *(Phase 4 — Active Plan)*

Most static-typed systems languages share **LLVM IR** as an output format:
* **C / C++:** `clang -emit-llvm` / `clang++ -emit-llvm`
* **Rust:** `rustc --emit=llvm-ir`
* **Zig:** `zig build-exe -femit-llvm-ir`
* **Go (via TinyGo):** `tinygo` uses LLVM (with `-gc=leaking` / custom allocator and `-scheduler=none`)
* Plus Swift, Odin, LDC (D), Crystal, etc.

### Lowering Sketch

| LLVM IR Construct | Optrich VM 03 Lowering |
| :--- | :--- |
| `ptr` (opaque pointer) | `(handle, i32)` pair (8 bytes in structs, matching 64-bit targets) |
| `alloca` | Per-function frame block (`mem.alloc` on entry, `mem.free` on return; same as `c-lowering.md` §4) |
| `getelementptr` (GEP) | Offset arithmetic on the `i32` component; preserves `handle` |
| `load` / `store` | `mem.read_*` / `mem.write_*` |
| `llvm.memcpy` / `memmove` / `memset` | `mem.copy` / `mem.fill` |
| `malloc` / `free` / `realloc` | `mem.alloc` / `mem.free` / `mem.realloc` |
| Globals & string constants | `(data $name ...)` + `mem.data` |
| Indirect calls | `funcref` + `call_ref` |
| `ptrtoint` / `inttoptr` | 64-bit packing `(i64(handle) << 32) \| u32(off)` using zero-cost `handle.to_i32` / `handle.from_i32` opcodes (still 100% host-safe) |

### Tradeoffs
* **Pros:** One backend delivers true per-allocation `(handle, i32)` memory across C, C++, Rust, Zig, and TinyGo. Low-bit pointer tagging (Rust enum niches, `uintptr_t` bit-packing) works cleanly because `offset` occupies the low 32 bits of the packed `i64`.
* **Cons:** Medium-high engineering effort to cover LLVM's full instruction/intrinsic surface and runtime/libc stubs.
* **Full design & implementation plan:** see [`docs/llvm-ir-backend.md`](llvm-ir-backend.md).

---

## Option 2: Standard `wasm32` → Optrich WAT Transpiler *(Deprecated / Archived)*

Transpiling standard compiled `wasm32` modules by hosting each module's linear memory inside a single flat `(global $mem (mut handle))` ("Linear-Memory-in-a-Handle") was prototyped and rolled back (preserved in git history through commit `b5cdfc8`). While it enabled basic `wasm32` execution and handle-to-handle `mem.copy`, it cannot lower `wasm32` `i32` pointers to per-allocation `(handle, i32)` pairs, so unmodified Rust/C `&[T]`/`&mut T` references cannot compose transparently across modules.

* **Archived design notes:** see [`docs/standard-wasm32-transpiler.md`](standard-wasm32-transpiler.md).

---

## Other Options Considered

### Option 3: Custom C Compiler / Compile-to-C *(Old / Superseded Option)*
The original Phase 4 plan proposed a custom C-to-Optrich-WAT compiler, which languages with C backends (**Zig** `-ofmt=c`, **Nim**, **V**, **Vala**, **Nelua**) could also target.
* **Pros:** Native `(handle, i32)` semantics without LLVM.
* **Cons:** High maintenance for a custom C frontend; weak story for modern C++, Rust, and Go; messy compiler-generated C (especially from `llvm-cbe`). Superseded by **Option 1 (Phase 4)**.

### Option 4: Language-Specific Compiler Backends
Dedicated backends such as `rustc_codegen_*` (MIR/Cranelift) for Rust or a self-hosted Zig AIR backend.
* **Pros:** Most idiomatic lowering (e.g., Rust `&[T]` → `(handle, off, len)` directly).
* **Cons:** One backend per language; high maintenance burden.

---

## Language-by-Language Summary

| Language | Phase 4 — Native `(handle, i32)` (Option 1) | Archived Option 2 (`wasm32`, deprecated) | Key Gotcha |
| :--- | :--- | :--- | :--- |
| **C** | `clang --target=wasm64-unknown-unknown -emit-llvm` | `clang --target=wasm32` | Minimal; VM is designed around C-ABI layouts. |
| **C++** | `clang++ --target=wasm64-unknown-unknown -fno-exceptions -emit-llvm` | `clang++ --target=wasm32` | Exceptions (`-fno-exceptions` recommended), RTTI, `libc++` stubs. |
| **Rust** | `rustc --target wasm64-unknown-unknown --emit=llvm-ir` | `wasm32-unknown-unknown` | `ptrtoint`/`usize` casts & niche optimizations need 64-bit `(handle << 32) \| off` packing; `no_std` + `alloc` (`OptrichAlloc`) is easiest first. |
| **Zig** | `zig -target wasm64-freestanding -femit-llvm-ir` | `wasm32-freestanding` | Very clean fit; explicit `Allocator` maps directly to `mem.alloc`/`mem.free`. |
| **Go** | **TinyGo** (`-gc=leaking` / custom allocator, `-scheduler=none`) | Standard Go (`GOOS=wasip1`) or TinyGo `wasm` | Full Go requires GC + goroutines, which do not fit a no-GC multi-handle heap without a runtime allocator/scheduler. |
