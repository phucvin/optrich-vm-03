# Architecture & Memory Model

`segmem-vm-01` strips the segmented-memory VM model down to its simplest, fastest form that still guarantees **100% host memory safety** and enables **normal C** + **zero-copy multi-module runtime composition**.

---

## 1. Why No GC, No Split Blocks, No Side Tags?

In `optrich-vm-02`, tracing GC drove the **Split Blocks (`bytes` vs. `refs`)** model, which prevented normal C (`malloc(n)`, `sizeof`, `memcpy`, `void*`, unions) from compiling natively to the VM.

For `segmem-vm-01`, our threat model is **host sandboxing + trusted/cooperative guest modules** (guest-to-guest adversarial isolation is *not* a requirement):

| Feature from `optrich-vm-02` | Status in `segmem-vm-01` | Why |
| :--- | :--- | :--- |
| Tracing GC & root scanning | **Removed** | Replaced by manual `ptr.alloc` / `ptr.free` / `ptr.realloc` (matching C). Eliminates pauses and runtime `ValType` tags on the stack. |
| Split Blocks (`bytes` vs. `refs`) | **Removed** | Replaced by flat `uint8_t` byte segments so C structs, `memcpy`, `void*`, and unions work naturally. |
| `ro_handle` vs. `rw_handle` | **Unified → single 32-bit `ptr` (`0x6E`)** | Every pointer is an opaque 32-bit value backed by a runtime-selectable `MemoryMode` (`vaddr`, `packed`, or `mmap`). Matches `wasm32-unknown-unknown` 4-byte `sizeof(void*)` and `usize`. |
| `mem.span` / `kFlagOwner` / `generation` | **Removed** | Avoids span-slot leaks without GC and keeps segment IDs at **4 bytes** (`uint32_t`). Slices are passed C-style as `(ptr, len)`. |
| 1-bit/2-bit side tags | **Removed** | Forgeable segment IDs are fine when host safety is enforced by `MemoryStore` bounds/liveness checks. |

---

## 2. Memory Model & Host-Safety Invariants

### Pluggable 32-Bit `MemoryMode` Backends (`vaddr`, `packed`, `mmap`)

A `ptr` (`0x6E`) is an opaque 32-bit value (`PtrVal = uint32_t`, `0` = `null`; low `0x0000_0000..0x0000_FFFF` reserved for null + `funcref` IDs). All three backends share the exact same `.wasm` bytecode and are selected at runtime via `Runtime(MemoryMode)` / `--mem-mode=vaddr|packed|mmap` (with zero per-access dispatch overhead via templated interpreter loops and compile-time JIT codegen):

* **`SoftVAddr` (`--mem-mode=vaddr`, default):** 32-bit software virtual address space using 4 KiB virtual pages, a lazy 2-level `1024×1024` page table, and a 256-entry L1 direct-mapped Software TLB (`SoftTlbEntry`, 32 B). Preserves full 4 GiB capacity, exact per-allocation OOB/UAF/read-only traps, and zero-copy `attachExternal`.
* **`Packed32` (`--mem-mode=packed`):** Bit-packed `(segment_id: u12 << 20) | (offset: u20)` (4,095 live segments, ~1 MiB max single allocation) with direct O(1) `blocks_[p >> 20]` indexing and `freeList_` recycling.
* **`MmapTlsf` (`--mem-mode=mmap`):** 8 GiB `PROT_NONE | MAP_NORESERVE` guard-paged `mmap` arena with an out-of-band O(1) TLSF allocator in host memory, `PROT_READ` static segments, branchless `*(T*)(base + (uint32_t)(p + off))` loads/stores, and a `SIGSEGV` → `TrapError` guard.

```cpp
using PtrVal   = uint32_t;
using HandleId = uint32_t;
constexpr PtrVal kNullPtr = 0;

struct Block {
    uint8_t* data = nullptr; // nullptr when freed
    uint32_t size = 0;       // 0 when freed
};
```

### Host-Safety Guarantees (Even with Forged Pointers)

Even if guest code overwrites a stored `ptr` in memory with arbitrary integers and reads it back (or constructs one with `ptr.from_i32`), **host memory can never be corrupted**:

1. **ID / page / guard-page checks:** `SoftVAddr` checks the L1 TLB / 2-level page table (rejecting null, unmapped, and freed pages); `Packed32` checks `segId < blocks_.size()` and `off + width <= blk.size`; `MmapTlsf` relies on page-0 / upper `PROT_NONE` guard pages and `PROT_READ` static pages with `SIGSEGV` → `TrapError`.
2. **Overflow-safe access check:** `SoftVAddr` and `Packed32` enforce `static_cast<uint64_t>(off) + width <= blk.size` per allocation (catching both OOB and freed-block accesses).
3. **Safe `ptr.free(p)`:** Validates `p` is a live allocation base with zero offset (trapping on null, non-base interior pointers, external buffers, and double-free).
4. **Safe `ptr.realloc(p, new_size)`:** Reallocates the backing buffer (preserving bytes up to `min(old, new)` and zero-filling growth) and returns the updated `ptr`.
5. **Uniform zero-copy host sharing:** `MemoryStore::allocShared(size)` returns `{PtrVal, uint8_t* data, uint32_t size}` uniformly across all three modes (in addition to `attachExternal` / `attachExternalReadOnly` in `vaddr` and `packed`).

> **Known guest-level tradeoff (ABA):** If segment `5` is freed and later recycled for a new allocation, a stale pointer to segment `5` will silently access the new guest block (within its valid bounds)—identical to native C `malloc`/`free`, and still 100% host-safe.

---

## 3. Value Types & 8-Byte Operand Stack

Because there is no GC root scanning and `ptr` is 64 bits, every VM value fits in a single **8-byte** untagged stack slot (with all operand types statically verified at compile time):

| Type | Width | Representation |
| :--- | :---: | :--- |
| `i32` | 4 B | 32-bit integer |
| `i64` | 8 B | 64-bit integer |
| `f32` | 4 B | IEEE-754 single |
| `f64` | 8 B | IEEE-754 double |
| `ptr` (`0x6E`) | 4 B | Opaque 32-bit pointer (`0` = null; low 64 KiB reserved for `funcref` IDs) |
| `funcref` | 4 B | `uint32_t` flat runtime function ID (`0` = null) |

---

## 4. Core `ptr.*` & Runtime Opcodes (`0xF0` Prefix)

### Memory Lifecycle, Arena & Queries
* `ptr.alloc (size: i32) -> ptr` — Allocate zero-initialized flat segment of `size` bytes.
* `ptr.free (p: ptr)` — Free segment and recycle ID/pages (traps on null/invalid/non-base/double-free).
* `ptr.realloc (p: ptr, new_size: i32) -> ptr` — Resize segment (preserves existing bytes up to `min(old, new)`, zero-fills growth).
* `ptr.frame_alloc (size: i32) -> ptr` / `ptr.frame_free (p: ptr)` — Fast LIFO stack-frame arena allocation/deallocation for function-local `alloca`s.
* `ptr.len (p: ptr) -> i32` — Current byte size of segment (traps on invalid/freed).
* `ptr.add (p: ptr, delta: i32) -> ptr` — Add byte offset `delta` (wrapping low 20 bits in `packed`; plain 32-bit add in `vaddr`/`mmap`).
* `ptr.null -> ptr` — Pushes `0`.
* `ptr.is_null (p: ptr) -> i32` — Returns `1` if `p == 0`, else `0`.
* `ptr.eq (a: ptr, b: ptr) -> i32` / `ptr.ne (a: ptr, b: ptr) -> i32` — Pointer equality / inequality.
* `ptr.to_i32 (p: ptr) -> i32` / `ptr.from_i32 (v: i32) -> ptr` — Zero-cost bitcast between `ptr` and `i32`.

### Typed Loads & Stores
* `ptr.read_u8`, `ptr.read_i8`, `ptr.read_u16`, `ptr.read_i16`, `ptr.read_i32`, `ptr.read_i64`, `ptr.read_f32`, `ptr.read_f64`, `ptr.read_ptr` — `(p: ptr, off: i32) -> T`
* `ptr.write_u8`, `ptr.write_u16`, `ptr.write_i32`, `ptr.write_i64`, `ptr.write_f32`, `ptr.write_f64`, `ptr.write_ptr` — `(p: ptr, off: i32, val: T)`

### Bulk Operations
* `ptr.copy (dst: ptr, src: ptr, len: i32)` — Overlapping-safe byte copy (`std::memmove`).
* `ptr.fill (dst: ptr, val: i32, len: i32)` — Byte fill (`std::memset`).
* `ptr.cmp (a: ptr, b: ptr, len: i32) -> i32` — Lexicographical byte comparison (`std::memcmp`).

### Static Data & Cross-Module Calls
* `(data $name "...")` — Static binary data segments (`.rodata` / `.data`) allocated in `MemoryStore` at module instantiation and accessible via `ptr.data $name -> ptr`.
* `ref.func $fn -> funcref`, `ref.null func -> funcref`, `ref.is_null`, `funcref.to_i32`, `funcref.from_i32` — First-class function references backed by `Runtime`'s flat function registry.
* `call_ref (type $sig)` — Validates the `funcref` ID and signature, switches `ModuleInstance*`, and pushes a `CallFrame` directly onto the shared call stack.

---

## 5. Multi-Module Runtime Composition

Multiple `ModuleInstance`s run inside a single `Runtime` + `Linker` sharing one `MemoryStore`:
* **Zero-copy sharing:** Module A allocates a segment (`ptr.alloc`) and passes `(ptr, len)` directly to Module B via an imported function or `call_ref` callback.
* **Direct cross-module calls:** Calling an imported function pushes a `CallFrame` directly onto the shared call stack with zero marshaling or copying.
* **Dynamic composition:** Instances can be loaded, linked by export/import name, and wired together at runtime—including passing function pointers (`funcref`) and data pointers (`ptr`) freely between modules.
