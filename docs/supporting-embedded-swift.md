# Supporting Embedded Swift on Optrich VM 03

**Embedded Swift** (`swiftc -enable-experimental-feature Embedded`) is one of the strongest near-term candidates for bringing an automatically memory-managed language onto `optrich-vm-03` with **zero VM changes**.

It strips out Swift's heavy dynamic runtime (`libswiftCore`, reflection, witness-table boxing) while keeping **Automatic Reference Counting (ARC)**, `deinit`, Copy-on-Write (CoW) collections, value types, generics, and closures—producing compact, monomorphized LLVM IR that maps cleanly onto `optrich-vm-03`'s flat `(handle, i32)` memory model.

---

## Embedded Swift vs. Normal Swift

| Feature | Normal Swift | Embedded Swift |
|---|---|---|
| **Runtime library** | Links full `libswiftCore` (~5–15 MB) + reflection metadata | No `libswiftCore`; tiny freestanding runtime (~50–100 LoC of ARC + alloc hooks) |
| **Generics** | Runtime witness tables & dynamic type metadata | **Fully monomorphized at compile time** (like Rust / C++ templates) |
| **Existentials (`any Protocol`)** | Full support via runtime existential boxes | Disallowed for value types (use `some Protocol` / generics instead) |
| **Reflection (`Mirror`, dynamic `as?`)** | Supported via runtime metadata tables | Stripped / disallowed |
| **Error handling** | Untyped `any Error` existential boxing | **Typed throws** (`throws(MyError)`) — zero boxing |
| **Strings & Unicode** | Full ICU / Unicode tables | Lightweight UTF-8 / minimal stdlib |
| **Memory management** | ARC (`retain`/`release` + `deinit`) + CoW `Array`/`String`/`Dictionary` | **Same ARC + `deinit` + CoW collections + heap-capturing closures** |
| **LLVM IR output** | Heavy runtime metadata & witness-table glue | Compact, standalone, dead-code-eliminated IR (`swiftc -wmo -O -emit-ir`) — very close to Rust `no_std + alloc` |

---

## How Embedded Swift Maps to `optrich-vm-03`

### 1. Tiny ARC Runtime on `mem.alloc` / `mem.free` (~50 LoC)
Instead of linking `libswiftCore`, Embedded Swift only needs a small shared runtime module (`swift_rt`):

* `swift_allocObject(metadata, size, alignMask)` → `mem.alloc(size)`, write `{ metadata_ptr, refcount = 1 }` into the 16-byte object header, return `(handle, 0)`.
* `swift_retain(obj)` → increment `refcount` in the header (non-atomic in single-threaded Optrich).
* `swift_release(obj)` → decrement `refcount`; when it reaches `0`, invoke the class's destroy `funcref` stored in `metadata` (runs `deinit` and calls `swift_deallocObject`).
* `swift_deallocObject(obj, ...)` → `mem.free(obj.handle)`.
* `posix_memalign` / `malloc` / `free` → `mem.alloc` / `mem.free`.

**Key advantages:** No shadow stack, no safepoints, no stop-the-world pauses, and deterministic destruction (`deinit`). *(As in normal Swift, ARC does not collect reference cycles automatically—use `weak`/`unowned` to break cycles.)*

### 2. Zero-Copy Interop: Swift ↔ Rust ↔ C
* Because ARC objects never move, a Swift class buffer, `UnsafeBufferPointer<T>`, `Span<T>`, or CoW `Array<T>` backing store is directly an Optrich `(handle, off, len)` slice.
* `@_cdecl` and `@_extern(c, ...)` map straight onto `optrich-vm-03`'s cross-module imports/exports so Rust, C, and Swift modules compose with zero copying.

---

## Zero-Copy Interop Between Two Embedded Swift Modules

Because `optrich-vm-03` shares a single `MemoryStore` and a unified `funcref` registry across all modules in a `Runtime`, two independently compiled Embedded Swift modules (**Module A** and **Module B**) that import the same `swift_rt` ARC module get rich zero-copy interop:

### Cross-Module ARC Ownership & `deinit`
* Module A can allocate a `class` instance (or CoW buffer) and pass its `(handle, 0)` pointer to Module B.
* Module B can retain, mutate, store, and later release it—even after Module A drops its own reference.
* When the refcount hits `0`, `swift_release` invokes the destructor `funcref` stored in the object's metadata header via **cross-module `call_ref`**, running Module A's `deinit` and calling `mem.free`.

### True Cross-Module Copy-on-Write (CoW)
* Because both modules read/write the exact same refcount slot in `(handle, 8)`, `isKnownUniquelyReferenced` reflects the true global refcount across *both* modules.
* Uniquely owned buffers mutate in place with zero copies; buffers shared between Module A and Module B automatically copy on write when mutated.

### Three Interop Tiers
1. **Slices & C-layout structs (`@_cdecl` + `UnsafeBufferPointer<T>` / `Span<T>`):** ABI-stable, zero-copy `(handle, off, len)`, also directly compatible with Rust/C/Zig.
2. **ARC class handoff via `Unmanaged<T>` (`@_cdecl`):** Pass `Unmanaged.passRetained(obj).toOpaque()` / `passUnretained` as `(handle, 0)` across modules with full ARC lifetime transfer and cross-module `deinit`.
3. **Direct Swift-to-Swift (`import SharedTypes`):** Pass Swift structs, enums, CoW `Array`/`String`, and classes directly without `@_cdecl` wrappers. Works when both modules are compiled with the same `swiftc` version against a shared `.swiftmodule` interface (Embedded Swift has no resilient/library-evolution ABI).

### Subtlety: Class Metadata Identity
* Reference identity (`===`) compares `(handle, off)` and works across modules automatically.
* Dynamic class downcasting (`as? Subclass`) compares class metadata global addresses—so shared classes used with `as?` must import a single canonical metadata symbol from the defining module rather than duplicating private copies.

---

## Toolchain & `llvm2wat` Prototyping Checklist

* [ ] **Install a Swift 6.x toolchain** (`swiftc` with `-enable-experimental-feature Embedded`).
* [ ] **64-bit pointer target triple:** `llvm2wat` expects 64-bit pointers (`sizeof(void*) == 8` for `(handle << 32) | off`). Official Embedded Swift Wasm builds currently emphasize `wasm32-unknown-none-wasm`; test either `wasm64-unknown-none-wasm` (if bundled in the toolchain's embedded stdlib) or a 64-bit freestanding triple (e.g., `aarch64-unknown-none-elf` / `x86_64-unknown-none-elf` with vectorization disabled).
* [ ] **Swift LLVM IR attributes in `llvm2wat`:** Verify `llvm2wat` cleanly ignores/strips `swiftcc`, `swiftself`, and `swifterror` attributes.
* [ ] **Atomic refcount ops:** Lower `atomicrmw add`/`sub` (if emitted for refcounts) to non-atomic read-modify-write in single-threaded Optrich.
* [ ] **Shared `swift_rt` module:** Implement the ~50 LoC C/WAT runtime shim (`swift_allocObject`, `swift_deallocObject`, `swift_retain`, `swift_release`, `posix_memalign`/`free`).
* [ ] **End-to-end validation:**
  * Single-module Embedded Swift example with classes, `deinit`, and CoW `Array`.
  * Two-module Swift ↔ Swift example demonstrating cross-module ARC ownership transfer, cross-module `deinit`, and CoW.
  * Swift ↔ Rust/C zero-copy slice interop example.
