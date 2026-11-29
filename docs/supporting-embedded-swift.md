# Supporting Embedded Swift on Optrich VM 03

> **Note (Removed / Archived):** Embedded Swift support (`examples/llvm_swift/`, `swift_rt`, and Swift-specific `llvm2wat` linking hooks) was prototyped and validated, then **removed from `optrich-vm-03`** because Swift itself (the toolchain, ARC/CoW runtime overhead, and compiled `.wasm` binary size) is relatively heavy compared to C/Rust (see [`docs/benchmark-swift-rust-c.md`](benchmark-swift-rust-c.md)). This document is kept for historical reference.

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

## Phased Implementation Plan

### Phase 1: Toolchain Setup & Real IR Reconnaissance
1. **Install Swift 6.x** (`swiftc` with `-enable-experimental-feature Embedded`, e.g., via `swiftly` or an official `aarch64` / `x86_64` Linux Swift 6.x release toolchain).
2. **Select the 64-bit target triple & compiler flags:**
   * Probe `wasm64-unknown-none-wasm` first (if the installed toolchain bundles a 64-bit Wasm embedded stdlib).
   * Otherwise use a 64-bit freestanding/ELF triple (e.g., `aarch64-unknown-none-elf` / `aarch64-unknown-linux-gnu` or `x86_64-unknown-none-elf` with `-enable-experimental-feature Embedded -wmo -O -emit-ir`), passing `-Xllvm -vectorize-loops=false -Xllvm -vectorize-slp=false` to avoid SIMD vector ops.
3. **Inspect real `.ll` output** from minimal Embedded Swift probes (classes + `deinit`, CoW `Array<Int32>`, closures, typed `throws(MyError)`, `@_cdecl`, and two-module `import SharedTypes`) to confirm:
   * Exact `HeapObject` header layout (16 bytes: `[metadata_ptr, refcount]`), refcount bit encoding (strong / unowned / immortal bits), and `HeapMetadata` destructor slot offset for this `swiftc` version.
   * Exact runtime symbols (`swift_allocObject`, `swift_retain`, `swift_release`, `swift_deallocObject`, `swift_isUniquelyReferenced_nonNull_native`, `swift_slowAlloc`, `swift_slowDealloc`, `swift_once`, `posix_memalign`, etc.) and LLVM intrinsics emitted.

### Phase 2: `llvm_parser` & `llvm2wat` Enhancements (Zero VM Changes)
`src/llvm_parser.cpp` already recognizes `swiftcc`, `swiftself`, `swiftasync`, and `swifterror` in `isAttrKeyword()`. Remaining backend additions:

1. **Atomic IR instructions (single-threaded lowering):**
   * Add `LlvmOp::AtomicRMW`, `LlvmOp::CmpXchg`, and `LlvmOp::Fence` to `include/optrich/llvm_ir.hpp`, `src/llvm_parser.cpp`, and `src/llvm2wat.cpp`.
   * Update `load atomic` / `store atomic` parsing in `src/llvm_parser.cpp` to consume `syncscope("...")` and ordering keywords (`monotonic`, `acquire`, `release`, `acq_rel`, `seq_cst`) before `, align N`.
   * Lower `atomicrmw` (`add`, `sub`, `xchg`, `and`, `or`, `xor`, `min`, `max`, `umin`, `umax`) and `cmpxchg` to non-atomic load/modify/store sequences; lower `fence` to a no-op.
2. **Swift-specific IR forms & intrinsics:**
   * Verify `alloca swifterror`, `musttail call swiftcc`, and `swifterror` parameter/call attributes parse and lower cleanly as standard `ptr` (`(handle, i32)`).
   * Add lowering in `src/llvm2wat.cpp` for `posix_memalign` (allocate via `mem.alloc`, write `(handle, 0)` to `*memptr`, return `0`), Swift trap/fatal-error helpers (e.g., `swift_deletedMethodError`, `_assertionFailure`) → `(unreachable)`, and any missing LLVM intrinsics uncovered in Phase 1 (e.g., `llvm.bswap`, `llvm.expect`, saturating/overflow intrinsics).
3. **Cross-module external globals (for Tier 3 `import SharedTypes` & `as?` metadata identity):**
   * Extend `src/llvm2wat.cpp` (which currently skips `g.isExternDecl` globals) to resolve external global addresses across modules with zero VM changes by exporting a synthesized address getter `(func (export "__optrich_global_<sym>") (result handle i32) ...)` from the defining module and importing/calling it in referencing modules (in functions and `__optrich_init` relocations).

### Phase 3: Shared `swift_rt` ARC Runtime Module
Implement a compact (~50–100 LoC) freestanding `swift_rt` module (written in C and compiled via `clang --target=wasm64-unknown-unknown` through `llvm2wat`):

* **ARC lifecycle:** `swift_allocObject`, `swift_retain` / `swift_retain_n`, `swift_release` / `swift_release_n`, `swift_deallocObject`, `swift_deallocClassInstance`, `swift_initStackObject`, `swift_setDeallocating`.
  * `swift_release` decrements the refcount in the 16-byte object header; on reaching `0`, reads the destructor function pointer from the class metadata and invokes it via cross-module `call_ref`, running `deinit` and calling `swift_deallocObject` → `mem.free`.
* **CoW & allocation hooks:** `swift_isUniquelyReferenced_nonNull_native`, `swift_slowAlloc`, `swift_slowDealloc`, `posix_memalign`, `malloc` / `free`.
* **Single-threaded runtime hooks:** `swift_once`, `swift_beginAccess` / `swift_endAccess` (no-ops).
* Route `swift_*` declarations in `llvm2wat` to import from `"swift_rt"` (via `registerModuleExports` / sibling `swift_rt.ll` resolution).

### Phase 4: End-to-End Validation Suite & Build Integration
Create `examples/llvm_swift/` following the repo's golden-test convention (`.swift` + checked-in `.ll` + `.wat` snapshot + `.expected.txt`):

1. **`01_classes_arc_and_cow` (single-module + `swift_rt`):**
   * Classes with `deinit` trace hooks, generics, closures, typed `throws(MyError)`, and CoW `Array<Int32>` mutation.
   * Verify deterministic `deinit` order and `live_blocks=0` via `host::trace_mem_stats`.
2. **`02_swift_swift_arc_cow` (two Swift modules + shared `swift_rt`):**
   * Cross-module ARC ownership transfer (`Unmanaged.passRetained` → `takeRetainedValue`) with `deinit` triggered from Module B invoking Module A's destructor via cross-module `call_ref`.
   * Cross-module CoW (`isKnownUniquelyReferenced` false while shared, true when uniquely owned).
   * Direct Swift-to-Swift (`import SharedTypes`) including `===` identity and `as? Subclass` downcasting against canonical imported class metadata.
3. **`03_swift_rust_c_slice_interop` (Swift ↔ Rust ↔ C):**
   * Zero-copy `(handle, off, len)` slice passing via `@_cdecl` + `UnsafeMutableBufferPointer<Int32>`, verified with `host::trace_handle` (same handle ID across all 3 languages) and `live_blocks=0`.
4. **Test & script integration:**
   * Register `examples/llvm_swift` in `tests/test_llvm2wat.cpp` so `make test-llvm2wat` validates both WAT and Optrich `.wasm` binary execution (using checked-in `.ll` files even when `swiftc` is not installed).
   * Add an optional Embedded Swift regeneration block to `scripts/regen_ll.sh` (guarded by `command -v swiftc`).

---

## Toolchain & `llvm2wat` Prototyping Checklist

* [x] **Install a Swift 6.x toolchain** (`swift-6.2-RELEASE` with `-enable-experimental-feature Embedded -enable-experimental-feature Extern`).
* [x] **64-bit pointer target triple:** Verified `wasm64-unknown-none-wasm` is bundled in Swift 6.2's embedded stdlib (`lib/swift/embedded/Swift.swiftmodule`) and emits clean 64-bit little-endian LLVM IR (`p:64:64`).
* [x] **Swift LLVM IR attributes & forms in `llvm2wat`:** Verified `swiftcc`, `swiftself`, and `swifterror` handling; added empty inline `asm` trap-barrier support, quoted `$"..." = comdat` parsing, `posix_memalign` lowering, and cross-module canonical Swift class metadata getters (`__optrich_global_$e...CN`).
* [x] **Atomic refcount ops:** Added single-threaded lowering for `atomicrmw`, `cmpxchg`, `fence`, and `load`/`store atomic` ordering keywords in `src/llvm_parser.cpp` and `src/llvm2wat.cpp`.
* [x] **Shared `swift_rt` module:** Implemented `examples/llvm_swift/swift_rt.c` (~125 LoC C compiled to `swift_rt.ll` / `.wat`) providing `swift_allocObject`, `swift_retain`/`_n`, `swift_release`/`_n`, `swift_deallocObject`/`ClassInstance`, `swift_isUniquelyReferenced_*`, `swift_dynamicCastClass`, `swift_slowAlloc`/`Dealloc`, `swift_once`, and `swift_beginAccess`/`endAccess`.
* [x] **End-to-end validation (`examples/llvm_swift/`, integrated into `make test-llvm2wat`):**
  * `01_classes_arc_and_cow`: Single-module Embedded Swift with classes, `deinit`, monomorphized generics, closures, typed `throws(CalcError)`, CoW `Array<Int32>`, and 0 leaked heap blocks.
  * `02_swift_swift_arc_cow`: Two-module Swift ↔ Swift (`producer` + `main` + shared `swift_rt`) demonstrating cross-module ARC ownership transfer, cross-module `deinit` via `call_ref`, canonical `as? SpecialItem` downcasting, cross-module CoW (`isKnownUniquelyReferenced`), and 0 leaked blocks.
  * `03_swift_rust_c_slice_interop`: Three-language Swift ↔ C ↔ Rust zero-copy slice interop with identical `handle` IDs across all three languages and 0 leaked blocks.
