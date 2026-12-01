# LLVM IR → SegMem WAT Backend (Phase 4 Design & Plan)

> [!NOTE]
> **ISA & Target Update (32-bit `ptr` / `wasm32-unknown-unknown`):** Phase 4 was originally designed and implemented using 64-bit `(handle, i32)` pairs (and then 64-bit `ptr`) targeting `wasm64-unknown-unknown` (preserved in the milestone history below). `segmem-vm-01` now targets **`wasm32-unknown-unknown`** with a unified **32-bit `ptr` (`0x6E`)** value type, pluggable `MemoryMode` backends (`vaddr`, `packed`, `mmap`), and `ptr.*` opcodes (`ptr.alloc`, `ptr.free`, `ptr.add`, `ptr.read_*`, `ptr.write_*`, `ptr.copy`, `ptr.fill`, `ptr.cmp`, `ptr.to_i32`, `ptr.from_i32`). See [`docs/architecture.md`](architecture.md) and [`docs/targeting-wasm32.md`](targeting-wasm32.md) for the current ISA and backends.

This document details the architecture, lowering rules, ABI invariants, and phased implementation plan for compiling **LLVM IR** (from **C, C++, Rust, Zig, TinyGo**, etc.) directly to native per-allocation **`ptr` SegMem VM 01 WAT / Wasm**.

* **Roadmap context:** [`docs/roadmap.md`](roadmap.md) (Phase 4)
* **Multi-language strategy:** [`docs/multi-language-compilation.md`](multi-language-compilation.md) (Option 1 — active plan)
* **Native C-ABI reference:** [`docs/c-lowering.md`](c-lowering.md)
* **VM memory model & opcodes:** [`docs/architecture.md`](architecture.md)

---

## 1. The Core Idea: Why LLVM IR + Native `(handle, i32)`?

Standard WebAssembly (`wasm32`) erases every pointer into a flat 32-bit offset inside a module-private linear memory. When we prototyped hosting each `wasm32` module's linear memory inside a single SegMem `handle` (the deprecated Option 2 transpiler, see [`docs/standard-wasm32-transpiler.md`](standard-wasm32-transpiler.md)), it hit a fundamental wall: **unmodified Rust `&[T]` / `&mut T` or C `T*` pointers could not point to another module's allocations** without wrapper types, handle tables, or copying.

**LLVM IR preserves pointer identity (`ptr`), allocations (`alloca`, `malloc`), and aggregate structure** before linear-memory lowering happens. By lowering LLVM IR directly to SegMem WAT:

1. **Per-allocation handles everywhere:** Every `malloc`, Rust `Box`/`Vec`, Zig `Allocator.alloc`, stack frame (`alloca`), and static global gets its own SegMem `handle`.
2. **Transparent zero-copy cross-module sharing:** A Rust `&mut [i32]` is just `{ ptr, i64 }` → `(handle, i32, i64)`. Passing it to a C function `void scale(int32_t* p, size_t n)` requires **zero wrapper types, zero marshaling, and zero copying**.
3. **Host-safe & intra-module bounds/UAF checks:** Every allocation is bounds-checked and use-after-free checked by `MemoryStore`, even *within* a single module.
4. **One backend for many languages:** `clang`, `clang++`, `rustc`, `zig`, and `tinygo` all emit LLVM IR.

### The Enabling Insight of `segmem-vm-01`

Because `segmem-vm-01` dropped Split Blocks and side tags in favor of **4-byte forgeable `handle` IDs** (with host safety enforced by `MemoryStore`), a native `(handle, i32 offset)` pointer is **exactly 64 bits** (`4 + 4 = 8` bytes).

That matches standard **64-bit LLVM targets (`p:64:64:64`, `sizeof(void*) == sizeof(usize) == 8`)**—which means:
* Struct layouts, `sizeof`, `offsetof`, and pointer arrays computed by `clang`/`rustc`/`zig` for a 64-bit target match SegMem's 8-byte `(handle, i32)` representation **with zero layout rewriting**.
* `ptrtoint` / `inttoptr`, `uintptr_t`, Rust `NonNull<T>` / `Option<Box<T>>` niche optimizations, and low-bit pointer tagging all work cleanly via 64-bit packing.

---

## 2. Target DataLayout & Frontend Invocation

Frontends emit LLVM IR targeting a **32-bit little-endian data layout** (`e-...-p:32:32...`) so that `sizeof(ptr) == 4` and `size_t`/`usize` is `i32`:

| Frontend | Recommended Command | Notes |
| :--- | :--- | :--- |
| **C** | `clang --target=wasm32-unknown-unknown -O2 -fno-vectorize -fno-slp-vectorize -S -emit-llvm foo.c -o foo.ll` | Clean 32-bit little-endian IR; avoids x86_64 SysV struct-register coercion hacks. |
| **C++** | `clang++ --target=wasm32-unknown-unknown -fno-exceptions -fno-rtti -O2 -fno-vectorize -fno-slp-vectorize -S -emit-llvm foo.cpp -o foo.ll` | Disables `invoke`/`landingpad` unwind tables. |
| **Rust** | `rustc --target wasm32-unknown-unknown --crate-type=lib -C opt-level=2 -C panic=abort --emit=llvm-ir foo.rs` | Standard **stable Rust Tier 2** target (prebuilt `core`/`alloc` rlibs—no nightly or `-Z build-std` required); supports `#[link(wasm_import_module = "...")]`. See `scripts/regen_ll.sh` (`make regen-ll`). |
| **Zig** | `zig build-obj -target wasm32-freestanding -O ReleaseSmall -femit-llvm-ir foo.zig` | Explicit `std.mem.Allocator` maps directly to `ptr.alloc`/`ptr.free`. |
| **TinyGo** | `tinygo build -target=wasm -gc=leaking -scheduler=none -o foo.ll ...` | Uses LLVM backend; targets 32-bit WebAssembly natively. |

> [!NOTE]
> **Why `wasm32-unknown-unknown` as the default frontend target?**
> 1. **32-bit pointers (`p:32:32`) & little-endian (`e`)** matching SegMem's 4-byte `ptr` (`0x6E`) layout, shrinking guest heap footprints ~30% and eliminating `i32.wrap_i64` index conversions.
> 2. **Stable Tier 2 toolchain:** Works out of the box with standard stable `rustc --target wasm32-unknown-unknown` and `clang --target=wasm32-unknown-unknown` without custom sysroots.
> 3. **Clean calling convention:** Keeps scalar/pointer parameters clean and preserves `"wasm-import-module"` / `"wasm-import-name"` function attributes.

---

## 3. Pointer Representation & Opaque `ptr` Unification

Modern LLVM (LLVM 15+) uses **opaque pointers (`ptr`)**: data pointers, slice pointers, `void*`, and function pointers all have the exact same IR type `ptr`. The backend unifies all of them cleanly under a single 64-bit representation.

### 3.1 Dual View of a Data Pointer

Every LLVM `ptr` SSA value lowers to a pair of VM values: `(h: handle, off: i32)`.

* **In SSA / locals / params / returns:**
  * Function parameter `ptr %p` → `(param $p_h handle) (param $p_off i32)`
  * Function return `ptr` → multi-value `(result handle i32)`
* **In memory (structs, arrays, globals) — 8 bytes, little-endian:**
  * Bytes `[+0 .. +3]`: `off: u32` (low 32 bits)
  * Bytes `[+4 .. +7]`: `h: handle` (high 32 bits)
* **Packed integer view (`ptrtoint` / `inttoptr`):**
  ```
  packed_i64 = (u64(handle.to_i32(h)) << 32) | u64(u32(off))
  ```

> [!IMPORTANT]
> **Bit-Identity Between Memory and `ptrtoint`:**
> Storing `off` at bytes `[+0..+3]` and `handle` at bytes `[+4..+7]` (little-endian) makes an in-memory `ptr` **bit-identical** to its `ptrtoint -> i64` value. This guarantees that:
> * `store ptr` followed by `load i64` (or `union { void* p; uint64_t u; }`, or `memcpy` + `load i64`) produces the exact same `i64` as `ptrtoint`.
> * **Low-bit pointer tagging** (`ptr | 1`, `ptr & ~7`) modifies only the low bits of `off`, preserving `handle` in the high 32 bits.
> * **Rust enum niches (`Option<Box<T>>`, `Option<&T>`, `NonNull<T>`):** `null` is `(0, 0)` → `0i64`. Every valid allocation has `handle >= 1`, so packed `(handle << 32) | off` is **guaranteed non-zero** even when `off == 0`.
> * **Pointer ordering (`icmp ult/ugt/...`):** Comparing packed `u64`s gives a **total, consistent ordering** across allocations (needed by Rust `BTreeMap<*const T, _>` and C `qsort`), while matching `off` ordering within the same block.

### 3.2 Function Pointers Inside Opaque `ptr`

Because LLVM 15+ gives function pointers the same `ptr` type as data pointers, a function pointer can be stored inside a struct, placed in a C++/Rust vtable, copied via `memcpy`, passed through `phi`/`select`, or cast via `ptrtoint`.

Rather than attempting fragile whole-program pointer-type reconstruction, we encode function pointers directly inside the same `(handle, i32)` pair:

* **Function pointer `@foo` as `ptr`:** `(handle.null, funcref.to_i32 (ref.func $foo))`
  * `handle == 0` (`kNullHandle`)
  * `off == funcref_id` (1-based runtime-global `FuncRef` ID from `Runtime`'s flat function registry)
* **Null pointer `(0, 0)`:** Works identically as both a null data pointer and a null function pointer.
* **Non-null guarantee:** Every valid function has `funcref_id >= 1`, so packed `i64` is non-zero (preserving Rust `Option<fn()>` niches).
* **Safety:** Attempting to dereference a function pointer as data traps immediately because `handle == 0` is rejected by `MemoryStore`.
* **Indirect call (`call %ret %fn_ptr(args...)`):**
  * Converts `fn_off` to `funcref` via `funcref.from_i32` and invokes `(call_ref (type $sig) args... (funcref.from_i32 $fn_off))`.
  * `call_ref` validates both `funcref` bounds and exact signature match—remaining **100% host-safe** even if `fn_off` was forged.
  * **Zero-copy cross-module vtables:** Because `FuncRef` IDs are runtime-global across all linked `ModuleInstance`s, a Rust `&dyn Trait` vtable or C callback struct built in Module A can be invoked directly by Module B via `call_ref` with zero translation.

---

## 4. Required VM Additions

Before implementing the backend, `segmem-vm-01` needs **3 small, host-safe opcode groups** (~100–150 LOC across `bytecode.hpp`, `wat_parser.cpp`, `compiler.cpp`, `vm.cpp`):

1. **Zero-cost handle/integer bit-casts (for `ptrtoint` / `inttoptr`):**
   * `handle.to_i32 (h: handle) -> i32`
   * `handle.from_i32 (id: i32) -> handle`
   * Both are runtime no-ops on the 8-byte `Slot` (just type-checker casts). Host safety is completely preserved because `MemoryStore` validates every handle ID on access/free.
2. **Zero-cost funcref/integer bit-casts (for opaque `ptr` function pointers):**
   * `funcref.to_i32 (f: funcref) -> i32`
   * `funcref.from_i32 (id: i32) -> funcref`
   * Runtime no-ops on `Slot`. Host safety is preserved because `call_ref` validates `funcref` ID bounds and exact signature match.
3. **Saturating float-to-int conversions (Wasm `0xFC 0x00..0x07`):**
   * `i32.trunc_sat_f32_s`, `i32.trunc_sat_f32_u`, `i32.trunc_sat_f64_s`, `i32.trunc_sat_f64_u`
   * `i64.trunc_sat_f32_s`, `i64.trunc_sat_f32_u`, `i64.trunc_sat_f64_s`, `i64.trunc_sat_f64_u`
   * Emitted by default by Rust (`x as i32`), Zig, and `llvm.fptosi.sat` / `llvm.fptoui.sat`.

*(Note: polymorphic `select` already supports `handle` and `funcref` in `src/compiler.cpp`.)*

---

## 5. Complete LLVM IR Lowering Specification

### 5.1 Types

| LLVM Type | SegMem VM Lowering | Notes |
| :--- | :--- | :--- |
| `void` | `()` | Empty result list. |
| `i1` | `i32` (`0` or `1`) | Mask `& 1` on truncation; `sext i1 -> i32` is `0 - v`. |
| `i8`, `i16` | `i32` | Sign-extend (`i32.extend8_s`/`16_s`) or mask (`& 0xFF`/`0xFFFF`) before signed/unsigned ops (`sdiv`, `udiv`, `ashr`, `lshr`, `icmp`). |
| `i32`, `i64`, `f32`, `f64` | Native `i32`, `i64`, `f32`, `f64` | 1:1 mapping. |
| `ptr` | `(handle, i32)` pair | 2 VM slots in SSA/params/returns; 8 bytes `[off: u32, handle: u32]` in memory. |
| `{ T1, T2, ... }` / `[N x T]` | Flattened tuple in SSA; flat bytes in memory | E.g. Rust `&[T]` (`{ ptr, i64 }`) flattens to `(handle, i32, i64)` in params & multi-value returns. |
| `i128` *(Milestone 4.7)* | `(i64, i64)` pair (`lo`, `hi`) | Emitted occasionally by Rust (`core::fmt`, 128-bit math); lowered via inline ops / helper funcs. |

### 5.2 Instructions & Memory Operations

| LLVM IR Construct | SegMem WAT Lowering |
| :--- | :--- |
| `alloca T` (static, entry block) | Packed into a single per-function frame block: `(local.set $frame (mem.alloc <size>))` on entry, `(mem.free $frame)` before every `ret`. `alloca` evaluates to `($frame, <offset>)`. |
| `alloca T, i64 %n` (dynamic) | Individual `(mem.alloc (i32.mul (i32.wrap_i64 %n) <sizeof(T)>))` tracked in a frame cleanup list freed on `ret`. |
| `getelementptr` (GEP) | `i32` offset arithmetic on `off` using `DataLayout` strides/field offsets; `handle` passes through unchanged. Constant offsets fold at compile time. |
| `load T, ptr (h, off)` | `mem.read_{u8,u16,i32,i64,f32,f64}(h, off)`. For `ptr`: `(mem.read_handle h (off + 4))` and `(mem.read_i32 h off)`. For aggregates: field-by-field loads. |
| `store T val, ptr (h, off)` | `mem.write_{u8,u16,i32,i64,f32,f64}(h, off, val)`. For `ptr`: `mem.write_i32(h, off, val_off)` + `mem.write_handle(h, off + 4, val_h)`. |
| `ptrtoint ptr -> i64` | `(i64.or (i64.shl (i64.extend_i32_u (handle.to_i32 h)) (i64.const 32)) (i64.extend_i32_u off))` |
| `inttoptr i64 -> ptr` | `h = (handle.from_i32 (i32.wrap_i64 (i64.shr_u v (i64.const 32))))`, `off = (i32.wrap_i64 v)` |
| `icmp eq/ne ptr` | `(i32.and (mem.eq h1 h2) (i32.eq off1 off2))` (or `i64.eq` on packed `i64`) |
| `icmp ult/ule/ugt/uge ptr` | Unsigned `i64` comparison on packed `(h << 32) \| off` (total order, matches `off` within a block) |
| `select i1 %c, ptr %a, ptr %b` | Two `select`s: `(select $a_h $b_h %c)` and `(select $a_off $b_off %c)` |
| `extractvalue` / `insertvalue` | Direct local read/copy on flattened aggregate slots |
| `call @direct(...)` | `(call $direct ...)` (imported or defined) |
| `call %fn_ptr(...)` | `(call_ref (type $sig) ... (funcref.from_i32 $fn_off))` |

### 5.3 Globals, Constants & Static Relocations

* **Plain globals & string literals** (no embedded pointers):
  Emit `(data $g "...")`. Taking `@g` evaluates to `((mem.data $g), 0)`.
* **Relocated globals** (globals whose initializers contain pointers to other globals or functions—e.g. `static const char* names[]`, C++ vtables, Rust `&dyn Trait` vtables, `&'static [&'static str]`):
  1. Emit `(data $g ...)` with zeroed 8-byte placeholders at each pointer field offset.
  2. Synthesize a module init function `(func $__segmem_init ...)` wired to `(start $__segmem_init)`.
  3. For each static relocation `(global $g, byte_offset K, target)`:
     * Data target `@other + addend`:
       ```wat
       (mem.write_i32    (mem.data $g) (i32.const K)       (i32.const addend))
       (mem.write_handle (mem.data $g) (i32.const (+ K 4)) (mem.data $other))
       ```
     * Function target `@fn`:
       ```wat
       (mem.write_i32    (mem.data $g) (i32.const K)       (funcref.to_i32 (ref.func $fn)))
       (mem.write_handle (mem.data $g) (i32.const (+ K 4)) (handle.null))
       ```

Because `Runtime::instantiate` runs `(start $__segmem_init)` automatically, vtables and static pointer tables are ready before any exported function is called.

### 5.4 Control Flow: SSA & CFG → Structured SegMem WAT

LLVM IR functions are arbitrary Control Flow Graphs (basic blocks, `br`, `switch`, `phi`), while SegMem WAT requires structured control flow (`block`, `loop`, `if`, `br`, `br_if`, `br_table`).

1. **Out-of-SSA (PHI elimination):**
   For each `phi` node, allocate a VM local (or pair of locals for `ptr`). Along each incoming edge `pred -> succ`, emit parallel copies into the `phi` locals before branching (breaking cyclic swaps like `a, b = b, a` with a temporary local).
2. **CFG Structurization (two-stage plan):**
   * **Stage A (Milestone 4.3 — Universal Dispatcher, ~100 LOC):**
     Assign each basic block an integer ID and wrap the function body in a single `(loop $dispatch (block $bb_N ... (br_table ... (local.get $__bb))))`. This handles **100% of CFGs** (including irreducible loops and `switch`) with zero edge-case bugs, letting us validate memory, structs, Rust, and C early.
   * **Stage B (Milestone 4.7 — Stackifier / Relooper):**
     Order blocks in RPO with natural loops kept contiguous; emit direct `(loop $L ...)` and `(block $B ...)` structures for reducible CFGs (99%+ of real code) so tight loops run with zero `$__bb` dispatch overhead, falling back to the dispatcher only for irreducible subgraphs.

### 5.5 Intrinsics & Standard Allocators

| LLVM Intrinsic / Runtime Call | SegMem WAT Lowering |
| :--- | :--- |
| `llvm.memcpy.*` / `llvm.memmove.*` | `(mem.copy dst_h dst_off src_h src_off (i32.wrap_i64 len))` |
| `llvm.memset.*` | `(mem.fill dst_h dst_off val (i32.wrap_i64 len))` |
| `llvm.ctlz` / `cttz` / `ctpop` | `i32`/`i64.clz`, `ctz`, `popcnt` |
| `llvm.fshl` / `fshr` (identical args) | `i32`/`i64.rotl`, `rotr` (general case: shift+or) |
| `llvm.abs`, `smin`/`smax`/`umin`/`umax` | Short compare + `select` sequence |
| `llvm.sadd/uadd/ssub/usub/smul.with.overflow` | Inline arithmetic + overflow check returning `(val, i32)` (heavily used by Rust) |
| `llvm.fptosi.sat` / `llvm.fptoui.sat` | `i32`/`i64.trunc_sat_f32`/`f64_{s,u}` |
| `llvm.sqrt`, `fabs`, `floor`, `ceil`, `trunc`, `copysign`, `minnum`, `maxnum` | Native `f32`/`f64` opcodes |
| `llvm.lifetime.start` / `end`, `llvm.assume`, `llvm.dbg.*` | No-op (erased) |
| `llvm.trap` / `llvm.ubsantrap` | `unreachable` |
| `malloc(n)` / `calloc(cnt, sz)` | `((mem.alloc (i32.wrap_i64 n)), 0)` *(blocks are already zero-initialized)* |
| `realloc(p, n)` | If `p_h == 0`, `(mem.alloc n, 0)`; else `((mem.realloc p_h n), 0)` |
| `free(p)` | If `p_h != 0`, `(mem.free p_h)` |
| `memcmp(a, b, n)` | `(mem.cmp a_h a_off b_h b_off (i32.wrap_i64 n))` |

---

## 6. End-to-End Composition Example: Rust `Vec<i32>` → C `scale_slice` (Zero Copy)

This example shows the core payoff of Phase 4: **unmodified Rust and C** sharing a mutable slice across modules with zero wrapper types and zero copying.

### 1. C Consumer (`scale.c`)
```c
#include <stdint.h>
#include <stddef.h>

void scale_slice(int32_t *ptr, size_t len, int32_t factor) {
    for (size_t i = 0; i < len; i++) {
        ptr[i] *= factor;
    }
}
```

### 2. Rust Producer (`producer.rs`, `no_std` + `alloc`)
```rust
extern crate alloc;
use alloc::vec;

extern "C" {
    fn scale_slice(ptr: *mut i32, len: usize, factor: i32);
}

#[no_mangle]
pub extern "C" fn run() -> i32 {
    let mut v = vec![10, 20, 30]; // allocated via SegMemAlloc -> mem.alloc
    unsafe { scale_slice(v.as_mut_ptr(), v.len(), 3); }
    v[0] + v[1] + v[2] // returns 180
}
```

### 3. Lowered SegMem WAT (C Module & Rust Module)
```wat
;; scale.wat (lowered from scale.ll)
(module
  (func (export "scale_slice")
    (param $ptr_h handle) (param $ptr_off i32) (param $len i64) (param $factor i32)
    (local $i i64)
    (local $addr i32)
    (block $exit
      (loop $hdr
        (br_if $exit (i64.ge_u (local.get $i) (local.get $len)))
        (local.set $addr
          (i32.add (local.get $ptr_off)
                   (i32.shl (i32.wrap_i64 (local.get $i)) (i32.const 2))))
        (mem.write_i32 (local.get $ptr_h) (local.get $addr)
          (i32.mul (mem.read_i32 (local.get $ptr_h) (local.get $addr))
                   (local.get $factor)))
        (local.set $i (i64.add (local.get $i) (i64.const 1)))
        (br $hdr)
      )
    )
  )
)
```

```wat
;; producer.wat (lowered from producer.ll)
(module
  (import "scale" "scale_slice"
    (func $scale_slice (param handle i32 i64 i32)))

  (func (export "run") (result i32)
    (local $buf_h handle)
    (local.set $buf_h (mem.alloc (i32.const 12)))
    (mem.write_i32 (local.get $buf_h) (i32.const 0) (i32.const 10))
    (mem.write_i32 (local.get $buf_h) (i32.const 4) (i32.const 20))
    (mem.write_i32 (local.get $buf_h) (i32.const 8) (i32.const 30))

    ;; Zero-copy cross-module call: Rust's Vec backing handle passed directly to C
    (call $scale_slice (local.get $buf_h) (i32.const 0) (i64.const 3) (i32.const 3))

    ;; Read mutated values back and free Vec
    (i32.add
      (i32.add (mem.read_i32 (local.get $buf_h) (i32.const 0))
               (mem.read_i32 (local.get $buf_h) (i32.const 4)))
      (mem.read_i32 (local.get $buf_h) (i32.const 8)))
    (mem.free (local.get $buf_h))
  )
)
```

Notice that both `scale_slice` and `run` have matching SegMem ABI signatures `(param handle i32 i64 i32)` **automatically**—no IDL, no bindgen, no handle-table shim, and no buffer copying.

---

## 7. Backend Tool Architecture & Parser Choice

```
  C / C++ / Rust / Zig / TinyGo
               │  (-emit-llvm / --emit=llvm-ir / -femit-llvm-ir)
               ▼
         LLVM IR (.ll / .bc)
               │
               ▼
   ┌───────────────────────────┐
   │   segmem-llvm / llvm2wat │
   │  1. IR Reader & DataLayout│
   │  2. Pass: PHI Elimination │
   │  3. Pass: Frame Layout    │
   │  4. Pass: CFG Structurizer│
   │  5. WAT Emitter           │
   └───────────┬───────────────┘
               │
               ▼
       SegMem WAT (.wat)  ──►  segmem CLI / Runtime::instantiateWat
```

**Emitting SegMem `.wat` first** gives human-readable output for debugging, diffing, and golden-file tests (`foo.ll` → `foo.wat` → `segmem` execution → `.expected.txt`). Direct `CompiledModule` emission can be added later as an optimization.

### Choosing the LLVM IR Front-End Parser

There are two viable implementation strategies for Step 1 (IR Reader):

| Approach | Pros | Cons |
| :--- | :--- | :--- |
| **Option A: LLVM C API (`llvm-c/Core.h`, `IRReader.h`, `Target.h`)** *(Recommended)* | Official parser for both `.ll` and `.bc`; exact `LLVMOffsetOfElement` / `LLVMABISizeOfType` from `DataLayout`; immune to `.ll` syntax/attribute churn; can optionally invoke `mem2reg`/`sroa` passes. | Requires `llvm-dev` headers/libs installed on the build machine (e.g., `libllvm19` + `llvm-19-dev`). |
| **Option B: Self-Contained `.ll` Text Parser in C++** | Zero external LLVM library dependency; keeps `Makefile` build purely C++20. | Must track LLVM `.ll` grammar, constant expressions, attributes, metadata, and re-implement `DataLayout` struct/alignment calculations. |

**Decision (Implemented):** We went with **Option B (Self-Contained C++20 `.ll` Parser + 64-bit `DataLayout`)** in `src/llvm_parser.cpp` and `src/llvm2wat.cpp`. Because modern `rustc` (`1.100.0`) emits LLVM 23 IR while host distros often ship older `libllvm19`, a self-contained C++20 parser avoids LLVM version-skew breakage, keeps the entire `segmem-vm-01` build 100% dependency-free, and cleanly ignores unknown optimizer metadata/attributes.

---

## 8. Pre-Implementation Design & Golden-Test Workflow (Real Rust LLVM IR → `.guessed.wat`)

Before implementing the automated `llvm2wat` compiler, we validate every lowering rule **lowering-first** using real `rustc --emit=llvm-ir` output and runnable golden tests on `segmem-vm-01` (following the same iterative workflow used in [`optrich-vm-02/docs/optic-design-workflow.md`](https://github.com/phucvin/optrich-vm-02/blob/main/docs/optic-design-workflow.md)).

### 8.1 Iterative Loop & Idiomatic Rust Convention

1. **Write normal, idiomatic Rust crates** (`examples/llvm_rust/<NN>_<name>.rs` or subdirectory for multi-module examples):
   * Use standard Rust types (`Vec<T>`, `Box<T>`, `&[T]`, `&mut [T]`, `Option<T>`, `&dyn Trait`, `pub struct`, `impl`, automatic `Drop`) — **avoid `extern "C"` / raw-pointer FFI boilerplate** between Rust modules.
   * **No per-module `#[global_allocator]` required:** Compile library modules with `--crate-type=rlib --emit=link,llvm-ir` and downstream modules with `--crate-type=lib -L . --extern <dep>=lib<dep>.rlib --emit=llvm-ir`. `rustc` emits calls to `__rustc::__rust_alloc`, `__rust_alloc_zeroed`, `__rust_realloc`, and `__rust_dealloc`, which `llvm2wat` lowers directly to `mem.alloc` / `mem.realloc` / `mem.free`.
   * **Panic/OOM helpers under `-C panic=abort`:** `core::panicking::*` and `alloc::raw_vec::handle_error` lower directly to `unreachable` (deterministic VM trap).
   * Restrict `unsafe` to thin `host::trace_*` wrappers or intentionally low-level examples (e.g., `04` `ptrtoint` bit-tagging, `15` trap guards).
2. **Generate real 64-bit LLVM IR (`.ll`):** Run `rustc --emit=llvm-ir` targeting a 64-bit little-endian layout (`wasm64-unknown-unknown` when available, or the host 64-bit target such as `aarch64-unknown-linux-gnu` with `-C opt-level=2 -C panic=abort -C overflow-checks=off`—both use 64-bit little-endian `p:64:64:64` pointers). Check the `.ll` into the example directory so every lowering decision is grounded in real compiler output.
3. **Hand-lower to `.guessed.wat`:** Translate the real `.ll` into the exact SegMem WAT that `llvm2wat` *should* emit according to §3–§5 (using the exact mangled Rust symbols, `sret` structs, native `&[T]` → `(handle, i32, i64)` slices, and inlined `Drop` glue).
4. **Run & verify against `.expected.txt`:** Execute the `.guessed.wat` (single-module or linked multi-module via `Runtime` + `Linker`) on `segmem-vm-01` and verify **step-level trace output + final return value** against `.expected.txt`.
5. **Refine spec & VM primitives:** Whenever real `.ll` exposes an unexpected LLVM construct, intrinsic, or ABI subtlety, update §3–§5 (or add a small VM primitive in Milestone 4.1) before writing `llvm2wat`.
6. **Build `llvm2wat` against the exact same golden suite:** Once all 15 examples pass as `.guessed.wat`, implement `llvm2wat` so its generated `.wat` passes the exact same `.ll` → `.expected.txt` golden suite.

### 8.2 File Layout & Step-Level Trace Harness

```text
examples/llvm_rust/
  01_scalars_cfg_and_phi.rs
  01_scalars_cfg_and_phi.ll             # Real rustc --emit=llvm-ir output
  01_scalars_cfg_and_phi.guessed.wat    # Hand-lowered SegMem WAT per §3–§5
  01_scalars_cfg_and_phi.expected.txt   # Step-level trace + final return value
  ...
  07_disjoint_set_library/              # Multi-module example directory
    dsu.rs / dsu.ll / dsu.guessed.wat
    main.rs / main.ll / main.guessed.wat
    expected.txt                        # Golden trace + return value
```

To verify intermediate steps, zero-copy handle identity, and memory cleanup (not just a single final integer), the golden runner registers lightweight `"host"` trace imports:

| Host Import (`module` `"host"`) | WAT Signature | Golden Output Format |
| :--- | :--- | :--- |
| `trace_i32` | `(param handle i32 i32 i32)` *(label_h, label_off, label_len, val)* | `<label>: <i32>` |
| `trace_i64` | `(param handle i32 i32 i64)` | `<label>: <i64>` |
| `trace_f64` | `(param handle i32 i32 f64)` | `<label>: <f64>` |
| `trace_str` | `(param handle i32 i32 handle i32 i32)` *(label slice, str slice)* | `<label>: "<utf8>"` |
| `trace_handle` | `(param handle i32 i32 handle i32)` *(label slice, h, off)* | `<label>: h=<id> off=<off> len=<block_len>` *(proves zero-copy same-handle sharing)* |
| `trace_mem_stats` | `(param handle i32 i32)` *(label slice)* | `<label>: live_blocks=<N>` *(proves no leaked allocations after `Drop`/`free`)* |

#### Automatic Multi-Module Resolution (No Manifest Needed)

Multi-module directories do **not** require a `modules.txt` manifest—dependencies are inferred directly from the modules themselves:

* **Runtime import-graph auto-loading (`Runtime::instantiateWithResolver` / `Runtime::instantiateGraph`):** Every `.wat` and `.wasm` module already declares its dependencies in `(import "<mod>" "<field>" ...)`. `segmem <dir>/main.{wat,wasm,ll}` automatically searches the entrypoint's directory (and any `-L <dir>` paths), recursively resolves imported modules by stem (`<mod>.wasm` / `<mod>.wat` / `<mod>.ll`), detects cycles, and instantiates them in topological post-order. Explicit `--link <name>=<file>` overrides remain supported.
* **Two-pass LLVM IR export indexing (`registerDirectoryLlvmExports` / `llvm2wat -L <dir>`):** For idiomatic Rust crates (`examples/llvm_rust/07`–`14`) whose cross-crate calls don't carry `wasm-import-module` attributes, Pass 1 scans sibling `*.ll` files in any order to populate `importMap` (`symbol -> module_stem`), and Pass 2 lowers each `.ll` with exact `(import "<mod>" "<sym>" ...)` declarations. Multi-language LLVM IR (`examples/llvm_multilang/`) uses explicit `#[link(wasm_import_module = "...")]` / `__attribute__((import_module("...")))` attributes directly.
* **Rust `rlib` build order (`scripts/regen_ll.sh`):** Topologically sorts sibling `*.rs` crates via their `extern crate <dep>;` declarations using `tsort` before invoking `rustc --emit=link,llvm-ir`.

### 8.3 The 15 Validation Examples

#### Part A — Single-Module LLVM IR Lowering Foundations (01–06)

| # | Example | Modules | Rust / LLVM IR Features Exercised |
| :-: | :--- | :--- | :--- |
| **01** | `01_scalars_cfg_and_phi` | 1 (`main`) | `i8`/`i16`/`i32`/`i64`/`f32`/`f64`/`bool`, loops, `match` (`switch`), recursion, `phi` nodes, overflow-checked math, saturating `as i32` (`trunc_sat`). |
| **02** | `02_stack_alloca_and_structs` | 1 (`main`) | Stack structs (`Point`, `Rect`), nested aggregates, `[i32; 8]`, `&mut s.field`, per-function `alloca` frame block (`mem.alloc`/`mem.free`), `getelementptr`. |
| **03** | `03_heap_vec_and_box` | 1 (`main`) | `no_std` + `alloc` with `SegMemAlloc`, `Box<Node>` linked list, `Vec<i32>` growth via `mem.realloc`, `llvm.memcpy`, `Drop` verified with `trace_mem_stats`. |
| **04** | `04_enums_niches_and_ptrtoint` | 1 (`main`) | `Option<Box<T>>`, `Option<&T>`, `Result<T, E>`, `NonNull<T>`, low-bit pointer tagging (`ptr as usize \| 1`), `handle.to_i32`/`handle.from_i32`, `ptrtoint`/`inttoptr`, pointer `icmp`. |
| **05** | `05_static_globals_and_slices` | 1 (`main`) | `static` lookup tables, `&'static str`, `&'static [&'static str]` relocated pointer tables (`(data ...)` + `(start $__segmem_init)`), flattened `{ ptr, i64 }` slices. |
| **06** | `06_fn_pointers_and_dyn_trait` | 1 (`main`) | `fn(i32) -> i32`, `Option<fn(...)>` niche, function-pointer tables, `&dyn Trait` vtables, opaque `ptr` `(handle.null, funcref_id)` + `funcref.to_i32`/`from_i32` + `call_ref`. |

#### Part B — Multi-Module Runtime Composition via Shared Memory (07–14)

| # | Example | Modules | Runtime Composition Pattern & Shared-Memory Proof |
| :-: | :--- | :--- | :--- |
| **07** | `07_disjoint_set_library` *(Required)* | 2 (`dsu`, `main`) | **Stateful library + zero-copy batch slice:** `dsu` implements Disjoint Set (Union-Find with path compression & union-by-rank) backed by `Vec<u32>`. `main` holds an opaque `*mut Dsu` (`(handle, i32)`), passes a borrowed edge-list slice `&[(u32, u32)]` zero-copy into `dsu::union_batch`, queries connectivity, and cleanly destroys the DSU (`trace_mem_stats` verifies 0 leaks). |
| **08** | `08_in_place_slice_pipeline` | 3 (`producer`, `transform`, `checksum`) | **3-stage zero-copy slice pipeline:** `producer` allocates a `Vec<i32>`, passes `&mut [i32]` to `transform::normalize_and_scale`, then `&[i32]` to `checksum::hash`. `trace_handle` proves all 3 modules operate on the exact same `handle` ID. |
| **09** | `09_zero_copy_kv_parser` | 2 (`parser`, `main`) | **Borrowed sub-slices into caller buffer:** `main` passes a raw `&[u8]` config buffer and output `&mut [KvEntry]` to `parser::parse_kv`. Returned `KvEntry { key: &[u8], val: &[u8] }` structs point directly into `main`'s original buffer handle with zero string allocation. |
| **10** | `10_shared_ring_buffer` | 4 (`ringbuf`, `writer`, `reader`, `main`) | **Shared mutable IPC queue:** `main` allocates a `RingBuf` (backing handle + `head`/`tail`/`cap`) and shares `&mut RingBuf` with independent `writer` and `reader` modules that interleave framed messages directly in shared memory. |
| **11** | `11_cross_module_callbacks_and_closures` | 2 (`sorter`, `main`) | **Higher-order library + stateful `call_ref` callback:** `main` passes `&mut [Record]` plus a comparator `(fn_ptr, *mut Ctx)` to `sorter::quicksort_by`. `sorter` calls back into `main` via `call_ref` (updating `Ctx` comparison counters in `main`'s stack frame) while sorting the slice in place. |
| **12** | `12_cross_module_dyn_trait_plugins` | 3 (`plugin_add`, `plugin_mul`, `engine`) | **Cross-module `&dyn Trait` plugins:** Two plugin modules each return a `&dyn Filter` fat pointer `(data_ptr, vtable_ptr)` backed by their own state and relocated vtables. `engine` runs a shared `&mut [i32]` buffer through both plugins via cross-module `call_ref`. |
| **13** | `13_shared_arena_ast_eval` | 4 (`arena`, `builder`, `evaluator`, `main`) | **Shared bump-arena pointer graph:** `arena` manages a shared flat block; `builder` constructs a pointer-linked expression AST (`*const Expr` children) inside that arena; `evaluator` walks the AST pointers zero-copy; `main` frees the entire arena in one `mem.free`. |
| **14** | `14_cross_module_graph_bfs` | 3 (`graph`, `bfs`, `main`) | **Multi-slice read view + heap ownership transfer:** `graph` exposes a zero-copy CSR `GraphView { offsets: &[u32], edges: &[u32] }` to `bfs`; `bfs` computes shortest paths into a newly allocated `Vec<i32>` and transfers ownership `(handle, len, cap)` to `main`, which reads results and frees it. |

#### Part C — Host-Safety & Negative Trap Verification (15)

| # | Example | Modules | Safety Invariant Verified |
| :-: | :--- | :--- | :--- |
| **15** | `15_host_safety_and_trap_guards` | 1–2 (`.trap.guessed.wat`) | **Deterministic runtime traps:** Verifies OOB slice indexing, forged handle dereference via `inttoptr` / `handle.from_i32`, forged or wrong-signature `call_ref` via `funcref.from_i32`, and double-free all trap cleanly without corrupting host memory. |

---

## 9. Phased Implementation Plan

### Milestone 4.1 — VM Primitives & Golden-Test Harness *(Complete)*
* Added `handle.to_i32`, `handle.from_i32`, `funcref.to_i32`, `funcref.from_i32`, and saturating float-to-int `trunc_sat` opcodes to `bytecode.hpp`, `compiler.cpp`, `vm.cpp`, and `runtime.cpp`.
* Added `Runtime::registerTraceHostFuncs` (`host::trace_i32/i64/f64/str/handle/mem_stats`) and `tests/test_llvm_rust_golden.cpp` (`make test-llvm-rust`), including host-safety trap tests for forged handles and funcrefs.

### Milestone 4.2 — Real Rust LLVM IR → `.guessed.wat` Design Validation (15 Examples) *(Complete)*
* Generated real 64-bit `.ll` files with `rustc --emit=llvm-ir`, hand-lowered all **15 examples** (§8.3) to `.guessed.wat`, and verified every single-module, multi-module, and negative trap case against `.expected.txt` via `make test-llvm-rust`.
* **Key findings from real `rustc` LLVM IR validated by the suite:**
  1. `llvm.fptosi.sat.i32.f64` / `llvm.fptoui.sat.i32.f64` map 1:1 to `i32.trunc_sat_f64_{s,u}` (`01_scalars_cfg_and_phi.ll`).
  2. `Option<Box<Node>>` and `Option<&Cell>` compile to nullable opaque `ptr`s (`icmp eq ptr %0, null`) with recursive `drop_glue` (`03_heap_vec_and_box.ll`, `04_enums_niches_and_ptrtoint.ll`).
  3. Rust's `Result<i32, i32>` and `extern "C"` slice coercions (`[2 x i64]` with `ptrtoint`/`inttoptr` constant GEPs in `05_static_globals_and_slices.ll`) work seamlessly with 64-bit `(handle << 32) | off` packing.
  4. Rust `&dyn Trait` vtables emit `<{ [24 x i8], ptr }>` with the first trait method at byte offset `+24` (`06_fn_pointers_and_dyn_trait.ll`, `12_cross_module_dyn_trait_plugins/*.ll`), lowered cleanly via `(data ...)` + `(start $__segmem_init)` relocation patching and cross-module `call_ref`.
  5. Multi-module shared-memory patterns (`07`–`14`)—including the **Disjoint Set library (`07`)**, zero-copy slice pipelines (`08`), zero-copy KV sub-slices (`09`), shared ring buffer (`10`), cross-module `call_ref` comparator (`11`), `&dyn Trait` plugins (`12`), shared bump-arena AST (`13`), and CSR graph BFS ownership transfer (`14`)—compose with zero copying and zero leaked blocks.

### Milestone 4.3 — `llvm2wat` Skeleton, Scalars & Control Flow *(Complete)*
* Implemented self-contained C++20 `.ll` lexer/parser (`include/segmem/llvm_ir.hpp`, `src/llvm_parser.cpp`), `llvm2wat` compiler (`src/llvm2wat.cpp`), and standalone CLI (`build/llvm2wat`, `src/llvm2wat_main.cpp`).
* Implemented type lowering (`i1`/`i8`/`i16`/`i32`/`i64`/`f32`/`f64`, flattened aggregates), arithmetic/comparison/conversion instructions, direct function calls, PHI elimination (parallel edge copies with cycle-breaking temps), and Stage A CFG dispatcher (`loop` + `br_table`).
* Verified against `01_scalars_cfg_and_phi.ll` → `.expected.txt`.

### Milestone 4.4 — Native `(handle, i32)` Memory, Structs & Globals *(Complete)*
* Implemented 64-bit little-endian `DataLayout` size/alignment/field-offset computation, static entry-block `alloca` frame packing (`mem.alloc` on entry, `mem.free` before every `ret`), and dynamic `alloca` fallback.
* Implemented `getelementptr` (constant & dynamic indices), typed `load`/`store` (including 8-byte little-endian `[off, handle]` pointers and flattened aggregates), `ptrtoint`/`inttoptr`, and pointer `icmp`.
* Implemented dead-global elimination, deterministic `(data ...)` emission, and `(start $__segmem_init)` relocation patching for pointer-bearing globals/vtables.
* Lowered `llvm.memcpy`/`memmove`/`memset`, Rust allocator shims (`___rust_alloc`/`_zeroed`/`_realloc`/`_dealloc`) + C `malloc`/`calloc`/`realloc`/`free`/`memcmp`, panic/OOM helpers (`unreachable`), and `host::trace_*` wrappers.
* Verified against `02`–`05` `.ll` → `.expected.txt` (with 0 leaked blocks).

### Milestone 4.5 — Indirect Calls, Vtables & Full 15-Example Rust Suite *(Complete)*
* Lowered function pointer values to `(handle.null, funcref.to_i32 (ref.func $fn))` and indirect `call`s to `funcref.from_i32` + `call_ref` with deduplicated `(type ...)` signatures.
* Mapped LLVM external declarations (`declare`) to SegMem `(import "<mod>" "<name>" ...)` (with automatic cross-module export→import resolution via `--link-ll` / `registerModuleExports`) and external `define`s to `(export ...)`.
* Added `tests/test_llvm2wat.cpp` (`make test-llvm2wat`), compiling all **15 Rust `.ll` examples** (single-module `01`–`06`, multi-module `07`–`14`, and all 4 negative traps in `15`) directly through `llvm2wat` and verifying parity with every `.expected.txt`.

### Milestone 4.6 — Additional Frontends (C, C++) & Cross-Language Interop *(Complete — C/C++/Rust)*
* Added `"wasm-import-module"` / `"wasm-import-name"` attribute group parsing in `src/llvm_parser.cpp` & `src/llvm2wat.cpp` (supporting Clang `__attribute__((import_module(...), import_name(...)))`).
* Added C++ `comdat`, `getelementptr ... inrange(...)`, and `operator new`/`delete` (`_Znwm`, `_Znam`, `_ZdlPv`, `_ZdlPvm`, `_ZdaPv`, `_ZdaPvm`) lowering.
* Validated end-to-end native `(handle, i32)` builds in `examples/llvm_multilang/`:
  * `01_rust_c_slice_interop`: Rust `Vec<i32>` ↔ C `scale_slice` / `dot_product` zero-copy interop (verified same handle ID across languages and 0 leaked blocks).
  * `02_cpp_shapes_vtable`: C++ virtual methods and vtable relocations (`clang++ -fno-exceptions -fno-rtti`).
  * `03_c_import_attrs`: Clang `import_module` / `import_name` attribute resolution.
  * `04_log_analytics_stress`: 4-module Rust + C zero-copy log parser, PackBits RLE codec, FNV-1a hasher, and Rust `Vec::sort_unstable` analytics pipeline.
* *(Zig & TinyGo deferred to [`docs/todo.md`](todo.md).)*

### Milestone 4.7 — Optimization, Arena & Wasm Binary Pipeline *(Complete — Core)*
* Upgraded CFG structurization to **Stackifier** with loop-aware RPO (0 dispatch loops across the suite), plus constant folding, temp/copy elimination, and single-use inlining.
* Added VM peephole superinstructions, `MemoryStore` small-block pool, and **LIFO stack-frame arena** (`mem.frame_alloc` / `mem.frame_free`, preserving full bounds/UAF/double-free safety).
* Added **SegMem Wasm Binary Format (`.wasm`)** (`include/segmem/wasm_binary.hpp`, `src/wasm_binary.cpp`) using standard `\0asm` sections + `0x6E` (`handle`) valtype + `0xF0 <subop>` SegMem opcodes, `compileLlvmToWasm` / `compileLlvmToModule`, `llvm2wat --emit-wasm`, and automatic `.wat`/`.wasm`/`.ll` loading in `segmem`.
* Added `benchmarks/bench_llvm2wat.cpp` (`make bench-llvm2wat`) comparing compiled output against hand-lowered `.guessed.wat` baselines.
* *(Deferred items — `i128` full ops, SIMD scalarization, ASan/fuzzing, baseline JIT — tracked in [`docs/todo.md`](todo.md).)*

---

## 10. Known Limitations & Open Questions

1. **Cross-block pointer subtraction (`p1 - p2`):** Subtracting pointers from the same allocation works cleanly via `p1 - p2` (`ptr.to_i32`). Subtracting pointers from *different* allocations is UB in C/LLVM; subtracting their 32-bit `ptr` values is host-safe and deterministic.
2. **Vector types (`<4 x i32>`, etc.):** Auto-vectorization (`-O2`) can emit LLVM SIMD vector ops. Either pass `-fno-vectorize` / `-C target-feature=-simd128` to frontends initially, or scalarize small vectors in `llvm2wat`.
3. **Exceptions & unwinding:** C++ exceptions (`invoke`/`landingpad`) and Rust unwinding are out of scope for Phase 4; use `-fno-exceptions` and `panic = "abort"`.
4. **Varargs (`va_list` / `printf`):** Not supported in MVP; fixed-arity imports/host logging functions cover diagnostics.
5. **Cross-module import naming:** LLVM IR `declare` only has a symbol name (`@scale_slice`), not a `(module, field)` pair like Wasm. Clang's `__attribute__((import_module("scale"), import_name("scale_slice")))` and Rust's `#[link(wasm_import_module = "...")]` (preserved as `"wasm-import-module"` / `"wasm-import-name"` function attributes on `wasm32`) handle this cleanly, falling back to a CLI `--import-module` map or `"env"`.
6. **Sub-word / unaligned pointer copies:** Because pointers are stored as 4 flat bytes with no side tags, byte-by-byte copies (`for (i=0; i<4; i++) dst[i] = src[i]`) and `memcpy` preserve pointers automatically without special handling.
