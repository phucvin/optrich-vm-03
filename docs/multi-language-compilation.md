# Compiling Static-Typed Languages to SegMem VM 01

Architecture and roadmap notes for compiling static-typed languages (**C, C++, Rust, Zig, Go**, etc.) to `segmem-vm-01` WAT/bytecode.

> **Current Plan:**
> `segmem-vm-01` targets **Option 1 (LLVM IR → SegMem WAT)** directly in **Phase 4** so normal, unmodified C, C++, Rust, Zig, and TinyGo code compiles to native per-allocation `ptr` (`0x6E`) pointers with transparent zero-copy cross-module sharing.
> * **Option 2 (`wasm32` → SegMem WAT transpiler, old Phase 4)** is **deprecated / archived** (prototyped and rolled back; preserved in git history through `b5cdfc8`). Hosting linear memory in a single linear-memory segment cannot convert `wasm32` `i32` pointers into per-allocation `ptr` values, preventing normal `&[T]` / `&mut T` references from composing transparently across modules.
> * **Option 3 (Custom C-to-SegMem-WAT compiler, original Phase 4)** remains **superseded**.

---

## Architectural Context

Because `segmem-vm-01` replaces standard WebAssembly linear memory with a **flat-segment `MemoryStore`**, **32-bit `ptr` (`0x6E`) values** backed by pluggable `MemoryMode` backends (`vaddr`, `packed`, `mmap`), and **`funcref` / `call_ref`** (with no GC), off-the-shelf linear-memory `wasm32` binaries cannot be executed directly without lowering from LLVM IR.

One key design property of `segmem-vm-01` simplifies multi-language lowering considerably: because `ptr` is an opaque **32-bit value** (matching standard `wasm32-unknown-unknown` `sizeof(void*) == 4` and 32-bit `usize`/`size_t`), stable Rust Tier 2 (`wasm32-unknown-unknown`) and standard `clang --target=wasm32-unknown-unknown` emit LLVM IR whose struct layouts, fat pointers, and pointer-integer casts match the VM directly.

---

## Option 1: LLVM IR → SegMem WAT *(Phase 4 — Active Plan)*

Most static-typed systems languages share **LLVM IR** as an output format:
* **C / C++:** `clang -emit-llvm` / `clang++ -emit-llvm`
* **Rust:** `rustc --emit=llvm-ir`
* **Zig:** `zig build-exe -femit-llvm-ir`
* **Go (via TinyGo):** `tinygo` uses LLVM (with `-gc=leaking` / custom allocator and `-scheduler=none`)
* Plus Swift, Odin, LDC (D), Crystal, etc.

### Lowering Sketch

| LLVM IR Construct | SegMem VM 01 Lowering |
| :--- | :--- |
| `ptr` (opaque pointer) | `ptr` (`0x6E`), opaque 32-bit segmented pointer (4 bytes in structs, matching `wasm32-unknown-unknown`) |
| `alloca` | Per-function frame segment (`ptr.frame_alloc` on entry, `ptr.frame_free` on return) |
| `getelementptr` (GEP) | `ptr.add` (adds `i32` byte delta to pointer offset) |
| `load` / `store` | `ptr.read_*` / `ptr.write_*` |
| `llvm.memcpy` / `memmove` / `memset` | `ptr.copy` / `ptr.fill` |
| `malloc` / `free` / `realloc` | `ptr.alloc` / `ptr.free` / `ptr.realloc` |
| Globals & string constants | `(data $name ...)` + `ptr.data` |
| Indirect calls | `funcref` + `call_ref` |
| `ptrtoint` / `inttoptr` | Zero-cost `ptr.to_i32` / `ptr.from_i32` bitcast (still 100% host-safe) |

### Tradeoffs
* **Pros:** One backend delivers true per-allocation `ptr` memory across C, C++, Rust, Zig, and TinyGo using standard `wasm32-unknown-unknown` toolchains. Low-bit pointer tagging (Rust enum niches, `uintptr_t` bit-packing) works cleanly because all three `MemoryMode` backends preserve aligned low bits.
* **Cons:** Medium-high engineering effort to cover LLVM's full instruction/intrinsic surface and runtime/libc stubs.
* **Full design & implementation plan:** see [`docs/llvm-ir-backend.md`](llvm-ir-backend.md).

---

## Option 2: Standard `wasm32` → SegMem WAT Transpiler *(Deprecated / Archived)*

Transpiling standard compiled `wasm32` modules by hosting each module's linear memory inside a single flat segment ("Linear-Memory-in-a-Handle") was prototyped and rolled back (preserved in git history through commit `b5cdfc8`). While it enabled basic `wasm32` execution and segment-to-segment copy, it cannot lower `wasm32` `i32` pointers to per-allocation `ptr` values, so unmodified Rust/C `&[T]`/`&mut T` references cannot compose transparently across modules.

* **Archived design notes:** see [`docs/standard-wasm32-transpiler.md`](standard-wasm32-transpiler.md).

---

## Other Options Considered

### Option 3: Custom C Compiler / Compile-to-C *(Old / Superseded Option)*
The original Phase 4 plan proposed a custom C-to-SegMem-WAT compiler, which languages with C backends (**Zig** `-ofmt=c`, **Nim**, **V**, **Vala**, **Nelua**) could also target.
* **Pros:** Native segmented-pointer semantics without LLVM.
* **Cons:** High maintenance for a custom C frontend; weak story for modern C++, Rust, and Go; messy compiler-generated C (especially from `llvm-cbe`). Superseded by **Option 1 (Phase 4)**.

### Option 4: Language-Specific Compiler Backends
Dedicated backends such as `rustc_codegen_*` (MIR/Cranelift) for Rust or a self-hosted Zig AIR backend.
* **Pros:** Most idiomatic lowering (e.g., Rust `&[T]` → `(ptr, len)` directly).
* **Cons:** One backend per language; high maintenance burden.

---

## Language-by-Language Summary

| Language | Phase 4 — Native `ptr` (Option 1) | Archived Option 2 (`wasm32`, deprecated) | Key Gotcha |
| :--- | :--- | :--- | :--- |
| **C** | `clang --target=wasm32-unknown-unknown -emit-llvm` | `clang --target=wasm32` | Minimal; VM is designed around C-ABI layouts. |
| **C++** | `clang++ --target=wasm32-unknown-unknown -fno-exceptions -emit-llvm` | `clang++ --target=wasm32` | Exceptions (`-fno-exceptions` recommended), RTTI, `libc++` stubs. |
| **Rust** | `rustc --target wasm32-unknown-unknown --emit=llvm-ir` | `wasm32-unknown-unknown` | Stable Tier 2 target; `ptrtoint`/`usize` casts & niche optimizations map cleanly to `ptr.to_i32`/`from_i32`; `no_std` + `alloc` (`SegMemAlloc`) is easiest first. |
| **Zig** | `zig -target wasm32-freestanding -femit-llvm-ir` | `wasm32-freestanding` | Very clean fit; explicit `Allocator` maps directly to `ptr.alloc`/`ptr.free`. |
| **Go** | **TinyGo** (`-gc=leaking` / custom allocator, `-scheduler=none`) | Standard Go (`GOOS=wasip1`) or TinyGo `wasm` | Full Go requires GC + goroutines, which do not fit a no-GC segmented heap without a runtime allocator/scheduler. |
