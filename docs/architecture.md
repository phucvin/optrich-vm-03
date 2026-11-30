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
| `ro_handle` vs. `rw_handle` | **Unified → single `ptr` (`0x6E`)** | Every pointer is a 64-bit packed `(segment_id: u32, offset: u32)` value. Simplifies the type system, C/Rust lowering, and VM stack slots. |
| `mem.span` / `kFlagOwner` / `generation` | **Removed** | Avoids span-slot leaks without GC and keeps segment IDs at **4 bytes** (`uint32_t`). Slices are passed C-style as `(ptr, len)`. |
| 1-bit/2-bit side tags | **Removed** | Forgeable segment IDs are fine when host safety is enforced by `MemoryStore` bounds/liveness checks. |

---

## 2. Memory Model & Host-Safety Invariants

### Compact `Block` Table & Packed 64-Bit `ptr`

A `ptr` (`0x6E`) packs a 32-bit `segment_id` in the upper 32 bits and a 32-bit byte `offset` in the lower 32 bits (`(uint64_t(segment_id) << 32) | offset`; `0` = `null`). `MemoryStore` owns a flat vector of 16-byte block descriptors and a `freeList_` for ID recycling:

```cpp
using HandleId = uint32_t;
constexpr HandleId kNullHandle = 0;

struct Block {
    uint8_t* data = nullptr; // nullptr when freed
    uint32_t size = 0;       // 0 when freed
};
```

### Host-Safety Guarantees (Even with Forged Pointers)

Even if guest code overwrites a stored `ptr` in memory with arbitrary integers and reads it back (or constructs one with `ptr.from_i64`), **host memory can never be corrupted**:

1. **ID bounds check:** `id > 0 && id < blocks_.size()` rejects `null` and out-of-range forged IDs.
2. **Overflow-safe access check:** `off <= blk.size && width <= blk.size - off`. Because freed blocks have `size == 0`, this single check catches both out-of-bounds accesses *and* accesses to freed slots (`width > 0`).
3. **Safe `ptr.free(p)`:** Extracts `segment_id`, checks `id > 0 && id < blocks_.size() && blocks_[id].data != nullptr` before freeing, then sets `{ nullptr, 0 }` and pushes `id` to `freeList_`. Double-free traps deterministically.
4. **Safe `ptr.realloc(p, new_size)`:** Reallocates the backing buffer in place and updates `blocks_[id].data` and `blocks_[id].size`. Because guests hold segment IDs rather than raw host pointers, existing aliases never become dangling host pointers.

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
| `ptr` (`0x6E`) | 8 B | Packed `(segment_id: u32 << 32) \| offset: u32` (`0` = null) |
| `funcref` | 4 B | `uint32_t` flat runtime function ID (`0` = null) |

---

## 4. Core `ptr.*` & Runtime Opcodes (`0xF0` Prefix)

### Memory Lifecycle, Arena & Queries
* `ptr.alloc (size: i32) -> ptr` — Allocate zero-initialized flat segment of `size` bytes (returns `(id << 32) | 0`).
* `ptr.free (p: ptr)` — Free segment and recycle ID (traps on null/invalid/double-free).
* `ptr.realloc (p: ptr, new_size: i32) -> ptr` — Resize segment in place (preserves existing bytes up to `min(old, new)`, zero-fills growth).
* `ptr.frame_alloc (size: i32) -> ptr` / `ptr.frame_free (p: ptr)` — Fast LIFO stack-frame arena allocation/deallocation for function-local `alloca`s.
* `ptr.len (p: ptr) -> i32` — Current byte size of segment (traps on invalid/freed).
* `ptr.add (p: ptr, delta: i32) -> ptr` — Add byte offset `delta` to `p`'s low 32-bit offset, preserving `segment_id`.
* `ptr.null -> ptr` — Pushes `0`.
* `ptr.is_null (p: ptr) -> i32` — Returns `1` if `p == 0`, else `0`.
* `ptr.eq (a: ptr, b: ptr) -> i32` / `ptr.ne (a: ptr, b: ptr) -> i32` — Pointer equality / inequality.
* `ptr.to_i64 (p: ptr) -> i64` / `ptr.from_i64 (v: i64) -> ptr` — Zero-cost bitcast between `ptr` and `i64`.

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
