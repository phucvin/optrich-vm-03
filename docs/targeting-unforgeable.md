# Targeting Unforgeable `ptr` Capabilities

> [!NOTE]
> **Status:** Design exploration / future option. `segmem-vm-01`'s current threat model is **host memory safety + cooperative multi-module composition** (guest-to-guest adversarial isolation is currently a non-goal; see [`docs/architecture.md`](architecture.md)). This document analyzes how `ptr` (`0x6E`) could be made **unforgeable** if stronger intra-runtime isolation is desired in the future.

---

## 1. The Four Forgery Vectors Today

`segmem-vm-01` already has a major advantage over linear-memory Wasm: **`ptr` (`0x6E`) is a distinct, statically typed Wasm value type** on the operand stack, in locals, and across function signatures. However, four forgery vectors remain today:

1. **`ptr.from_i32` (`inttoptr`):** Any `i32` can be cast to a `ptr`. Today this is used legitimately by Rust's `NonNull::dangling()` (e.g., `4`), `Option<fn()>` niches, `funcref` ID packing (`1..65535`), and C `uintptr_t` casts—but a malicious guest can also fabricate any live address.
2. **In-memory type punning:** Because segments are flat `uint8_t[]` byte arrays with no side metadata, guest code can execute `ptr.write_i32(buf, 0, <guessed_addr>)` followed by `ptr.read_ptr(buf, 0)` to manufacture a valid `ptr`.
3. **Cross-allocation arithmetic:** Already blocked in `vaddr` and `packed` modes via per-allocation bounds checks, but possible in `mmap` mode where allocations share a contiguous 8 GiB virtual arena.
4. **Temporal forgery (ABA reuse):** Even if pointers cannot be fabricated from scratch, freeing a segment and recycling its virtual address / `HandleId` allows a stale `ptr` to alias a newly allocated block belonging to another module.

---

## 2. Design Options

| Option | Mechanism | `wasm32` 4-Byte `ptr`? | Flat C/Rust Layouts & `memcpy`? | Write Overhead | Main Tradeoff |
| :--- | :--- | :---: | :---: | :---: | :--- |
| **A. CHERI-Style 1-Bit Shadow Tags *(Preferred)*** | 1 validity bit per 4-byte aligned word in `MemoryStore` + restricted `ptr.from_i32` over `vaddr` | **Yes** | **Yes** (aligned `ptr.copy`) | Low–medium (clear/set tag bit on writes) | Incompatible with branchless `mmap`; bytewise/unaligned pointer copies & arbitrary `inttoptr` lose provenance. |
| **B. Sparse / Cryptographic Capabilities** | 64-bit or 128-bit random/MAC-tagged `ptr` (e.g., SipHash or ARM PAC) | **No** (8–16 B) | **Yes** (even bytewise copy) | Low | Breaks `wasm32-unknown-unknown` ABI; 64-bit has limited entropy unless first invalid deref kills instance; 128-bit breaks 8-byte VM stack slots. |
| **C. Split Blocks / Typed Structs** | Separate `bytes` vs. `refs` storage (as in `optrich-vm-02` / WasmGC) | N/A | **No** | None on scalar writes | Breaks normal C/Rust layouts (`sizeof`, `offsetof`, unions, `void*`, raw `memcpy`). |

---

## 3. Preferred Design: Option A — CHERI-Style 1-Bit Shadow Tags

**Option A** is the strongest fit for `segmem-vm-01` because it preserves **`wasm32-unknown-unknown` 4-byte pointers**, **flat C/Rust struct layouts**, **unions**, and **zero ISA changes** to `0x6E` / `0xF0` bytecode—making it implementable as an opt-in fourth `MemoryMode` (e.g., `--mem-mode=vaddr-tagged`).

### 3.1 Shadow Tag Bitmap in `MemoryStore`

Each live allocation in `SoftVAddr` (`vaddr`) gets a parallel **1-bit validity tag per 4-byte aligned word** (`(size + 31) / 32` bytes of shadow bitmap, ~3.125% memory overhead; zero-initialized on `ptr.alloc` and `ptr.frame_alloc`):

* **Word index:** For a 4-byte-aligned offset `off`, the tag bit is `tags[off >> 5] & (1u << ((off >> 2) & 7))`.
* **Stack & locals:** Already statically typed as `ptr` (`0x6E`) by the Wasm validator, so register/stack values carry unforgeable provenance at zero runtime cost—*provided* `ptr.from_i32` and `ptr.read_ptr` enforce provenance on entry into `ptr` values.

### 3.2 Opcode Semantics in Tagged Mode

| Opcode | Behavior in `vaddr-tagged` Mode |
| :--- | :--- |
| `ptr.alloc` / `ptr.frame_alloc` | Allocates flat byte segment + zeroed shadow tag bitmap (all tags = `0`). |
| `ptr.write_ptr (p, off, v)` | Requires 4-byte alignment (`(off & 3) == 0`). Writes 4 bytes of `v` and sets the word's tag bit to `1` iff `v` is a live data pointer (or `0` for null/sentinel). |
| `ptr.write_{u8,u16,i32,i64,f32,f64}` | Writes scalar bytes and **clears (`0`)** all overlapping 4-byte word tag bits. |
| `ptr.read_ptr (p, off)` | Loads 4 bytes. If `val == 0` or `val < 0x10000` (null, `NonNull::dangling()`, or `funcref` ID), returns `val` as a non-dereferenceable sentinel. Otherwise, checks `(off & 3) == 0` and `tag_bit == 1`; if the tag bit is `0`, **traps** (`forged pointer read`). |
| `ptr.copy (dst, src, len)` | Copies bytes (`memmove`). For every 4-byte-aligned word copied from a 4-byte-aligned source offset (`(dst_off & 3) == 0 && (src_off & 3) == 0`), copies the corresponding tag bit; clears tags on any partial/unaligned boundary words. |
| `ptr.fill (dst, val, len)` | Fills bytes (`memset`) and clears all overlapping tag bits to `0`. |
| `ptr.realloc (p, new_size)` | Preserves both data bytes and tag bits up to `min(old, new)`; zeroes newly grown bytes and tag bits. |
| `ptr.add (p, delta)` | Computes `p + delta` while enforcing segment provenance (traps or invalidates if arithmetic leaves the owning allocation's `[base, base + size]` range, or relies on `SoftVAddr`'s per-allocation check). |
| `ptr.from_i32 (v)` | **Restricted:** Only permitted to materialize **non-dereferenceable sentinels** (`0..0xFFFF`—covering `null`, Rust `NonNull::dangling()` alignments, and `funcref` IDs). Passing `v >= 0x10000` either traps immediately or returns a poisoned/untagged value that traps on any `ptr.read_*`/`ptr.write_*`/`ptr.free`. |
| `ptr.to_i32 (p)` | Allowed (extracts the 32-bit address for hashing, alignment checks, or `Option` niches); cannot be cast back to a dereferenceable `ptr` via `ptr.from_i32`. |
| `(start $__segmem_init)` | Relocations for static pointers (`ptr.data`) use `ptr.write_ptr` (setting tag bits `1`), while static `funcref` vtable slots use `ptr.write_i32` / sentinel IDs (`1..0xFFFF`) which remain callable via `funcref.from_i32` + `call_ref`. |

### 3.3 Language & LLVM IR Compatibility

* **Works out of the box:**
  * Normal Rust `&T`, `&mut T`, `&[T]`, `Box<T>`, `Vec<T>`, `String`, `Rc<T>`, `&dyn Trait` vtables, `Option<NonNull<T>>` / `NonNull::dangling()` (`1..4096`), and `core::ptr::copy` (`ptr.copy`).
  * Normal C/C++ structs, unions, `offsetof`, aligned `memcpy` of pointer-bearing structs, and C++ vtables.
  * Rust **Strict Provenance** APIs (`ptr::with_addr`, `ptr::map_addr`), which derive new pointers from a live base `ptr` via `ptr.add` rather than `inttoptr`.
* **Breaks / Requires Source Changes:**
  * Arbitrary C `uintptr_t` → `void*` roundtrips (`ptr.to_i32` → arithmetic → `ptr.from_i32`), including XOR-linked lists or tagged pointers reconstructed via `inttoptr` instead of `ptr.add(base, masked - base)`.
  * Byte-by-byte pointer copies (`for (int i = 0; i < 4; i++) dst[i] = src[i]`) and `#pragma pack(1)` unaligned pointer fields (identical to real CHERI hardware constraints).
  * `llvm2wat` would need to ensure LLVM `store ptr` / `load ptr` always emit `ptr.write_ptr` / `ptr.read_ptr` (already true today) and that static pointer relocations in `$__segmem_init` emit `ptr.write_ptr` rather than `ptr.write_i32` (for data pointers).

---

## 4. Orthogonal Security Properties (Beyond Unforgeability)

Making `ptr` unforgeable stops **spatial forgery**, but two additional properties are needed for full adversarial guest-to-guest isolation:

1. **Temporal Safety (Preventing ABA Reuse):**
   * Unforgeable tags do not stop a stale `ptr` from aliasing a newly allocated block if the VM recycles its virtual address after `ptr.free`.
   * *Mitigations:* Quarantine freed virtual address ranges (never reuse within a short-lived runtime, or sweep/revoke tags on reuse—feasible in 64-bit `vaddr`, tighter in 32-bit 4 GiB space) or add a generation counter (which requires wider pointers than 32 bits).
2. **Capability Attenuation (Read-Only & Sub-Slice Views):**
   * Today, passing a slice `(ptr, len)` still hands the callee a `ptr` whose segment bounds cover the entire underlying allocation (e.g., an untrusted parser given `&buf[12..28]` could read `buf[0..12]` via negative `ptr.add`).
   * *Mitigations:* Either fat capabilities (CHERI-style per-pointer `[base, len, perms]` carried in a 64-bit/128-bit `ptr`) or a sub-capability handle table (similar to `optrich-vm-02`'s `mem.span`, with explicit revoke/free).

---

## 5. Implementation Sketch (Option A as `--mem-mode=vaddr-tagged`)

If pursued in the future, Option A can be added incrementally without regressing `vaddr`, `packed`, or `mmap`:

1. **Add `MemoryMode::TaggedVAddr` (`include/segmem/memory_store.hpp`, `src/memory_store.cpp`):**
   * Extend `SoftVAddr` blocks/pages with a `uint8_t* tags` shadow bitmap (`(size + 31) / 32` bytes).
   * Implement tag-clearing scalar writes, tag-setting `writePtr`, tag-checking `readPtr`, tag-preserving aligned `copy`, and restricted `ptr.from_i32` (`v < 0x10000`).
2. **Audit `llvm2wat` static relocations & `ptr.from_i32` uses (`src/llvm2wat.cpp`):**
   * Verify all data-pointer static relocations in `$__segmem_init` use `ptr.write_ptr` (leaving `funcref` vtable slots in `1..0xFFFF`).
   * Verify `RawVec` / `NonNull::dangling()` sentinel patterns (`ptr.from_i32 (i32.const 4)`) pass cleanly without triggering traps.
3. **Interpreter & JIT specialization (`src/vm.cpp`, `src/jit.cpp`):**
   * Instantiate `execLoop<MemoryMode::TaggedVAddr>()` and add CLI flag `--mem-mode=vaddr-tagged`.
4. **Negative & Security Test Suite (`tests/test_memory_store.cpp`, `tests/test_runtime.cpp`):**
   * Verify traps on `ptr.from_i32(live_addr)` deref, `ptr.write_i32` → `ptr.read_ptr` type punning, partial byte overwrite invalidating a stored `ptr`, and unaligned `ptr.read_ptr`.
   * Run the full `examples/llvm_rust/` and `examples/llvm_multilang/` suites under `--mem-mode=vaddr-tagged` to verify compatibility with idiomatic Rust and C/C++ code.
