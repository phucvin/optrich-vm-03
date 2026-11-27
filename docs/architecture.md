# Architecture & Memory Model

`optrich-vm-03` strips the handle-based VM model down to its simplest, fastest form that still guarantees **100% host memory safety** and enables **normal C** + **zero-copy multi-module runtime composition**.

---

## 1. Why No GC, No Split Blocks, No Side Tags?

In `optrich-vm-02`, tracing GC drove the **Split Blocks (`bytes` vs. `refs`)** model, which prevented normal C (`malloc(n)`, `sizeof`, `memcpy`, `void*`, unions) from compiling natively to the VM.

For `optrich-vm-03`, our threat model is **host sandboxing + trusted/cooperative guest modules** (guest-to-guest adversarial isolation is *not* a requirement):

| Feature from `optrich-vm-02` | Status in `optrich-vm-03` | Why |
| :--- | :--- | :--- |
| Tracing GC & root scanning | **Removed** | Replaced by manual `mem.alloc` / `mem.free` / `mem.realloc` (matching C). Eliminates pauses and runtime `ValType` tags on the stack. |
| Split Blocks (`bytes` vs. `refs`) | **Removed** | Replaced by flat `uint8_t` byte buffers so C structs, `memcpy`, `void*`, and unions work naturally. |
| `ro_handle` vs. `rw_handle` | **Unified → single `handle`** | Any handle is read-write. Simplifies the type system and C lowering. |
| `mem.span` / `kFlagOwner` / `generation` | **Removed** | Avoids span-slot leaks without GC and keeps handles at **4 bytes** (`uint32_t`). Slices are passed C-style as `(handle, off, len)`. |
| 1-bit/2-bit side tags | **Removed** | Forgeable handles are fine when host safety is enforced by `MemoryStore` bounds/liveness checks. |

---

## 2. Memory Model & Host-Safety Invariants

### Compact `Block` Table & 4-Byte `handle`

A `handle` is a 4-byte `uint32_t` block ID (`0` = `null`). `MemoryStore` owns a flat vector of 16-byte block descriptors and a `freeList_` for ID recycling:

```cpp
using HandleId = uint32_t;
constexpr HandleId kNullHandle = 0;

struct Block {
    uint8_t* data = nullptr; // nullptr when freed
    uint32_t size = 0;       // 0 when freed
};
```

### Host-Safety Guarantees (Even with Forged Handles)

Even if guest code overwrites a stored handle in memory with arbitrary integers and reads it back, **host memory can never be corrupted**:

1. **ID bounds check:** `id > 0 && id < blocks_.size()` rejects `null` and out-of-range forged IDs.
2. **Overflow-safe access check:** `off <= blk.size && width <= blk.size - off`. Because freed blocks have `size == 0`, this single check catches both out-of-bounds accesses *and* accesses to freed slots (`width > 0`).
3. **Safe `mem.free(id)`:** Checks `id > 0 && id < blocks_.size() && blocks_[id].data != nullptr` before freeing, then sets `{ nullptr, 0 }` and pushes `id` to `freeList_`. Double-free traps deterministically.
4. **Safe `mem.realloc(id, new_size)`:** Reallocates the backing buffer in place and updates `blocks_[id].data` and `blocks_[id].size`. Because guests hold block IDs rather than raw host pointers, existing aliases never become dangling host pointers.

> **Known guest-level tradeoff (ABA):** If block `5` is freed and later recycled for a new allocation, a stale handle `5` will silently access the new guest block (within its valid bounds)—identical to native C `malloc`/`free`, and still 100% host-safe.

---

## 3. Value Types & 8-Byte Operand Stack

Because there is no GC root scanning and handles are 4 bytes, every VM value fits in a single **8-byte** untagged stack slot (with all operand types statically verified at compile time):

| Type | Width | Representation |
| :--- | :---: | :--- |
| `i32` | 4 B | 32-bit integer |
| `i64` | 8 B | 64-bit integer |
| `f32` | 4 B | IEEE-754 single |
| `f64` | 8 B | IEEE-754 double |
| `handle` | 4 B | `uint32_t` block ID (`0` = null) |
| `funcref` | 4 B | `uint32_t` flat runtime function ID (`0` = null) |

---

## 4. Core `mem.*` & Runtime Opcodes

### Memory Lifecycle & Queries
* `mem.alloc (size: i32) -> handle` — Allocate zero-initialized flat block of `size` bytes.
* `mem.free (h: handle)` — Free block and recycle ID (traps on null/invalid/double-free).
* `mem.realloc (h: handle, new_size: i32) -> handle` — Resize block in place (preserves existing bytes up to `min(old, new)`, zero-fills growth).
* `mem.len (h: handle) -> i32` — Current byte size of block (traps on invalid/freed).
* `mem.is_null (h: handle) -> i32` — Returns `1` if `h == 0`, else `0`.
* `mem.eq (a: handle, b: handle) -> i32` — Returns `1` if `a == b`, else `0`.
* `handle.null -> handle` — Pushes `0`.

### Typed Loads & Stores
* `mem.read_u8`, `mem.read_i8`, `mem.read_u16`, `mem.read_i16`, `mem.read_i32`, `mem.read_i64`, `mem.read_f32`, `mem.read_f64` — `(h: handle, off: i32) -> T`
* `mem.write_u8`, `mem.write_u16`, `mem.write_i32`, `mem.write_i64`, `mem.write_f32`, `mem.write_f64` — `(h: handle, off: i32, val: T)`
* `mem.read_handle (h: handle, off: i32) -> handle` / `mem.write_handle (h: handle, off: i32, val: handle)` — 4-byte raw load/store of a `handle` ID.
* `mem.read_func (h: handle, off: i32) -> funcref` / `mem.write_func (h: handle, off: i32, val: funcref)` — 4-byte raw load/store of a `funcref` ID.

### Bulk Operations
* `mem.copy (dst: handle, dst_off: i32, src: handle, src_off: i32, len: i32)` — Overlapping-safe byte copy (`std::memmove`).
* `mem.fill (dst: handle, dst_off: i32, val: i32, len: i32)` — Byte fill (`std::memset`).
* `mem.cmp (a: handle, a_off: i32, b: handle, b_off: i32, len: i32) -> i32` — Lexicographical byte comparison (`std::memcmp`).

### Static Data & Cross-Module Calls
* `(data $name "...")` — Static binary data blocks (`.rodata` / `.data`) allocated in `MemoryStore` at module instantiation and accessible via `mem.data $name -> handle`.
* `ref.func $fn -> funcref`, `ref.null func -> funcref`, `ref.is_null` — First-class function references backed by `Runtime`'s flat function registry.
* `call_ref (type $sig)` — Validates the `funcref` ID and signature, switches `ModuleInstance*`, and pushes a `CallFrame` directly onto the shared call stack.

---

## 5. Multi-Module Runtime Composition

Multiple `ModuleInstance`s run inside a single `Runtime` + `Linker` sharing one `MemoryStore`:
* **Zero-copy sharing:** Module A allocates a block (`mem.alloc`) and passes `(handle, offset, len)` directly to Module B via an imported function or `call_ref` callback.
* **Direct cross-module calls:** Calling an imported function pushes a `CallFrame` directly onto the shared call stack with zero marshaling or copying.
* **Dynamic composition:** Instances can be loaded, linked by export/import name, and wired together at runtime—including passing function pointers (`funcref`) and data handles freely between modules.
