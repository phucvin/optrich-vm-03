# Compiling Static-Typed Languages to SegMem VM 01

Architecture and roadmap notes for compiling static-typed languages (**C, C++, Rust, Zig, Go**, etc.) to `segmem-vm-01` WAT/bytecode.

> **Current Plan:**
> `segmem-vm-01` targets **Option 1 (LLVM IR → SegMem WAT)** directly in **Phase 4** so normal, unmodified C, C++, Rust, Zig, and TinyGo code compiles to native per-allocation `ptr` (`0x6E`) pointers with transparent zero-copy cross-module sharing.
> * **Option 2 (`wasm32` → SegMem WAT transpiler, old Phase 4)** is **deprecated / archived** (prototyped and rolled back; preserved in git history through `b5cdfc8`). Hosting linear memory in a single linear-memory segment cannot convert `wasm32` `i32` pointers into per-allocation `ptr` values, preventing normal `&[T]` / `&mut T` references from composing transparently across modules.
> * **Option 3 (Custom C-to-SegMem-WAT compiler, original Phase 4)** remains **superseded**.

---

## Architectural Context

Because `segmem-vm-01` replaces standard WebAssembly linear memory with a **flat-segment `MemoryStore`**, **64-bit `ptr` (`0x6E`) values** packing `(segment_id: u32, offset: u32)`, and **`funcref` / `call_ref`** (with no GC), off-the-shelf `wasm32` toolchains cannot emit SegMem WAT directly.

One key design property of `segmem-vm-01` simplifies multi-language lowering considerably: because segment IDs are **4-byte forgeable IDs with no side tags** (host safety is enforced by `MemoryStore`), a `ptr` value is simply **64 bits** (`(u64(segment_id) << 32) | u64(u32(offset))`), matching native 64-bit `sizeof(void*)` (`wasm64-unknown-unknown`).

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
| `ptr` (opaque pointer) | `ptr` (`0x6E`), packed 64-bit `(segment_id << 32) \| offset` (8 bytes in structs, matching 64-bit targets) |
| `alloca` | Per-function frame segment (`ptr.frame_alloc` on entry, `ptr.frame_free` on return) |
| `getelementptr` (GEP) | `ptr.add` (adds `i32` delta to low 32-bit offset; preserves `segment_id`) |
| `load` / `store` | `ptr.read_*` / `ptr.write_*` |
| `llvm.memcpy` / `memmove` / `memset` | `ptr.copy` / `ptr.fill` |
| `malloc` / `free` / `realloc` | `ptr.alloc` / `ptr.free` / `ptr.realloc` |
| Globals & string constants | `(data $name ...)` + `ptr.data` |
| Indirect calls | `funcref` + `call_ref` |
| `ptrtoint` / `inttoptr` | Zero-cost `ptr.to_i64` / `ptr.from_i64` bitcast (still 100% host-safe) |

### Tradeoffs
* **Pros:** One backend delivers true per-allocation `ptr` memory across C, C++, Rust, Zig, and TinyGo. Low-bit pointer tagging (Rust enum niches, `uintptr_t` bit-packing) works cleanly because `offset` occupies the low 32 bits of the packed 64-bit `ptr`.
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
| **C** | `clang --target=wasm64-unknown-unknown -emit-llvm` | `clang --target=wasm32` | Minimal; VM is designed around C-ABI layouts. |
| **C++** | `clang++ --target=wasm64-unknown-unknown -fno-exceptions -emit-llvm` | `clang++ --target=wasm32` | Exceptions (`-fno-exceptions` recommended), RTTI, `libc++` stubs. |
| **Rust** | `rustc --target wasm64-unknown-unknown --emit=llvm-ir` | `wasm32-unknown-unknown` | `ptrtoint`/`usize` casts & niche optimizations map cleanly to `ptr.to_i64`/`from_i64`; `no_std` + `alloc` (`SegMemAlloc`) is easiest first. |
| **Zig** | `zig -target wasm64-freestanding -femit-llvm-ir` | `wasm32-freestanding` | Very clean fit; explicit `Allocator` maps directly to `ptr.alloc`/`ptr.free`. |
| **Go** | **TinyGo** (`-gc=leaking` / custom allocator, `-scheduler=none`) | Standard Go (`GOOS=wasip1`) or TinyGo `wasm` | Full Go requires GC + goroutines, which do not fit a no-GC segmented heap without a runtime allocator/scheduler. |
