# Compiling Static-Typed Languages to Optrich VM 03

Notes on compiling additional static-typed languages (**Rust, C++, Zig, Go**, etc.) to `optrich-vm-03` WAT/bytecode, beyond the custom C compiler planned in Phase 4.

> **Current Direction:**
> * **Long-term solution:** **Option 1 (LLVM IR → Optrich WAT)** — a single backend giving native `(handle, i32)` per-allocation blocks across C, C++, Rust, Zig, and TinyGo.
> * **Needs a closer look:** **Option 2 (`wasm32` → Optrich WAT translator)** — a small, near-term translator that unlocks virtually every Wasm-targeting language (including full Go with GC) while still supporting zero-copy cross-module buffer sharing.

---

## Architectural Context

Because `optrich-vm-03` replaces standard WebAssembly linear memory with a **flat-block `MemoryStore`**, **4-byte `handle`s**, **8-byte `(handle, i32)` fat pointers**, and **`funcref` / `call_ref`** (with no GC), off-the-shelf `wasm32` toolchains cannot emit Optrich WAT directly.

One key design property of `optrich-vm-03` simplifies multi-language lowering considerably: because handles are **4-byte forgeable IDs with no side tags** (host safety is enforced by `MemoryStore`), a `(handle, i32)` pointer is simply **64 bits** (`(u64(handle) << 32) | u64(u32(offset))`).

---

## Option 1: LLVM IR → Optrich WAT *(Preferred Long-Term Solution)*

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

---

## Option 2: Standard `wasm32` → Optrich WAT Translator *(Needs a Closer Look)*

Translate standard compiled `wasm32` modules into Optrich WAT by hosting each module's linear memory inside a single `handle` ("Linear-Memory-in-a-Handle"):

| Standard `wasm32` | Optrich VM 03 Translation |
| :--- | :--- |
| `(memory 1)` | Module-level `(global $mem (mut handle))` initialized via `mem.alloc` |
| `i32.load offset=K (addr)` | `(mem.read_i32 (global.get $mem) (i32.add addr K))` |
| `i32.store offset=K (addr, val)` | `(mem.write_i32 (global.get $mem) (i32.add addr K) val)` |
| `memory.grow (delta)` | `mem.realloc` on `$mem` by `delta * 65536` |
| `memory.size` | `mem.len($mem) / 65536` |
| `memory.copy` / `memory.fill` | `mem.copy` / `mem.fill` on `$mem` |
| `call_indirect` | `handle` table storing `funcref`s + `call_ref` |

### Zero-Copy Cross-Module Sharing
Even when a module uses a single `$mem` handle internally, it can still compose with zero copying across modules:
* **Exporting a buffer:** Module A (e.g., Rust or Go) passes `(global.get $mem, ptr, len)`—a standard `(handle, off, len)` slice—to Module B (e.g., native C or Zig). Module B reads/writes directly into Module A's block without copying.
* **Consuming a foreign buffer:** Map Wasm `externref` to Optrich `handle` and expose thin imported `mem.read_*` / `mem.write_*` / `mem.copy` intrinsics so a translated `wasm32` module can operate on another module's `handle` directly.

### Tradeoffs
* **Pros:** Very small implementation (~500–1,000 LOC); immediately unlocks **Rust, C++, Zig, full Go (`GOOS=wasip1`), TinyGo, Swift, MoonBit, AssemblyScript** with standard libraries and Go's GC/goroutines working out of the box inside `$mem`.
* **Cons:** Allocations *within* a single translated module share one `$mem` block (losing per-allocation `MemoryStore` bounds/UAF detection inside that module), and foreign `handle`s require helper intrinsics rather than transparent native `*T` dereferencing.

### Questions for a Closer Look
1. **Interop ergonomics with native `(handle, i32)` modules:** How cleanly can a translated `wasm32` module and a native C-compiled `(handle, i32)` module share structs, slices, and `funcref` callbacks inside the same `Runtime`?
2. **`externref` → `handle` ABI:** How well do Rust, Zig, Clang (`-mreference-types`), and TinyGo emit `externref` parameters/returns without awkward wrappers?
3. **Performance:** What is the interpreter overhead of `(global.get $mem)` + `(i32.add addr K)` on every load/store, and can superinstructions (e.g., `GlobalMemReadI32`) make it competitive?
4. **Minimal host/WASI surface:** What small subset of imports (if any) is needed for Rust `no_std`/`alloc`, Zig `wasm32-freestanding`, and TinyGo/Go modules?
5. **Realloc stability:** Since `mem.realloc` updates `Block::data` in place behind the same `HandleId`, `$mem` handles shared with other modules stay valid even after `memory.grow`—verify whether any offset/aliasing assumptions break across modules.

---

## Other Options Considered

### Option 3: Compile-to-C → Phase 4 C Compiler
Languages with C backends (**Zig** `-ofmt=c`, **Nim**, **V**, **Vala**, **Nelua**) can target the Phase 4 C-to-Optrich-WAT compiler directly.
* **Pros:** Zero extra backend work once Phase 4 is built; native `(handle, i32)` semantics.
* **Cons:** Weak story for modern C++, Rust, and Go; requires the custom C compiler to handle messy compiler-generated C (especially from `llvm-cbe`).

### Option 4: Language-Specific Compiler Backends
Dedicated backends such as `rustc_codegen_*` (MIR/Cranelift) for Rust or a self-hosted Zig AIR backend.
* **Pros:** Most idiomatic lowering (e.g., Rust `&[T]` → `(handle, off, len)` directly).
* **Cons:** One backend per language; high maintenance burden.

---

## Language-by-Language Summary

| Language | Long-Term Native `(handle, i32)` Path | Near-Term Path (Option 2) | Key Gotcha |
| :--- | :--- | :--- | :--- |
| **C** | Phase 4 C compiler or Option 1 (Clang → LLVM IR) | `clang --target=wasm32` | Minimal; VM is designed around C. |
| **C++** | Option 1 (`clang++ -emit-llvm`) | `clang++ --target=wasm32` | Exceptions (`-fno-exceptions` recommended), RTTI, `libc++` stubs. |
| **Rust** | Option 1 (`rustc --emit=llvm-ir`) | `wasm32-unknown-unknown` | `ptrtoint`/`usize` casts & niche optimizations need 64-bit `(handle << 32) \| off` packing in Option 1; `no_std` + `alloc` is easiest first. |
| **Zig** | Option 1 (`-femit-llvm-ir`) or Option 3 (`-ofmt=c`) | `wasm32-freestanding` | Very clean fit; explicit `Allocator` maps directly to `mem.alloc`/`mem.free`. |
| **Go** | Option 1 via **TinyGo** (`-gc=leaking` / custom allocator, `-scheduler=none`) | Standard Go (`GOOS=wasip1`) or TinyGo `wasm` | Full Go requires GC + goroutines, which fit naturally inside Option 2's `$mem` handle but not a no-GC multi-handle heap. |
