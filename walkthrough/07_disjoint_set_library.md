# Walkthrough: `examples/llvm_rust/07_disjoint_set_library/`

This example demonstrates a **multi-module Rust library and caller** compiled to **SegMem VM WebAssembly** (`.rs` → LLVM IR `.ll` → SegMem WAT `.wat` → `.wasm`) with zero `extern "C"` FFI glue between Rust modules, shared typed `ptr` handles across module boundaries, and automatic `Drop` cleanup verified via live memory statistics.

---

## 1. File Map & Compilation Pipeline

All files live in [`examples/llvm_rust/07_disjoint_set_library/`](../examples/llvm_rust/07_disjoint_set_library/), plus the shared host wrapper [`examples/llvm_rust/host.rs`](../examples/llvm_rust/host.rs).

| File | Role |
| :--- | :--- |
| `dsu.rs` | `#![no_std]` Rust library defining `pub struct Dsu` (Disjoint Set Union with path compression & union-by-rank) using `alloc::vec::Vec`. |
| `main.rs` | `#![no_std]` binary crate importing `dsu::Dsu` and `host::{trace_i32, trace_mem}`. Builds an 8-element DSU, unions 7 edges, queries connectivity, drops `Dsu`, and returns `merged * 10 + comps` (`62`). |
| `../host.rs` | `#[inline(always)]` safe wrappers around `"host"` VM imports (`trace_mem_stats`, `trace_i32`, etc.). Inlined directly into `main.ll`, so no `host.wat` module is needed. |
| `dsu.ll` / `main.ll` | Real `rustc --emit=llvm-ir` output (64-bit `wasm64` / 64-bit pointer model). Contains Rust v0 mangled symbols, `sret` ABI for returning `Dsu`, LLVM intrinsics, and `__rustc::__rust_*` allocator declarations. |
| `dsu.wat` / `main.wat` | SegMem WAT emitted by `./build/llvm2wat` from `dsu.ll` and `main.ll`. Uses SegMem's typed `ptr` value type and `ptr.*` instructions instead of a single flat linear memory. |
| `dsu.wasm` / `main.wasm` | Binary SegMem WASM assembled from `dsu.wat` and `main.wat`. |
| `expected.txt` | Golden runtime trace (memory stats before/after drop, traced values, and return code `62`). |

### End-to-End Pipeline

```text
dsu.rs  ──rustc──► dsu.ll  ──llvm2wat──► dsu.wat  ──► dsu.wasm  ─┐
                                                                 ├──► SegMem VM (+ built-in "host" module) ──► expected.txt
main.rs ──rustc──► main.ll ──llvm2wat──► main.wat ──► main.wasm ─┘
 (+ host.rs inlined)
```

Key lowerings performed by `llvm2wat`:
- **Allocator shims**: `__rustc::__rust_alloc` and `__rust_alloc_zeroed` → `ptr.alloc` (SegMem heap allocations are zero-initialized); `__rust_realloc` → `ptr.realloc`; `__rust_dealloc` → `ptr.free`.
- **Stack frames (`alloca`)**: Lowered to `ptr.frame_alloc` / `ptr.frame_free` (tracked as live memory blocks in `trace_mem_stats`).
- **Panics & OOM**: `core::panicking::panic_bounds_check` and `alloc::raw_vec::handle_error` → `unreachable` (WASM trap).
- **Symbol shortening**: Long Rust v0 mangled names and host FFI names are deterministically shortened (`shortenIdentifier` in `src/minify.cpp`) to `<prefix>~<3-char-hash>` so exports and imports stay compact while matching across modules. The VM runtime (`src/runtime.cpp`) also indexes host functions under their shortened names.

---

## 2. How the Modules Connect

### 2.1 Cross-Module Symbol Table

| Rust Source | LLVM IR Symbol (`.ll`) | WAT Export / Import Name | WAT Internal Func |
| :--- | :--- | :--- | :--- |
| `Dsu::new` (`dsu.rs:15`) | `@_RNvMCs1Sn1r6UvZN2_3dsuNtB2_3Dsu3new` | `"dsu" "new~UIs"` | `$fn_new_UIs` |
| `Dsu::union_batch` (`dsu.rs:64`) | `@_RNvMCs1Sn1r6UvZN2_3dsuNtB2_3Dsu11union_batch` | `"dsu" "unio~yPK"` | `$fn_unio_yPK` |
| `Dsu::components` (`dsu.rs:75`) | `@_RNvMCs1Sn1r6UvZN2_3dsuNtB2_3Dsu10components` | `"dsu" "comp~JW1"` | `$fn_comp_JW1` |
| `Dsu::find` (`dsu.rs:30`) | `@_RNvMCs1Sn1r6UvZN2_3dsuNtB2_3Dsu4find` | `"dsu" "find~QXR"` | `$fn_find_QXR` |
| `Dsu::union` (`dsu.rs:45`) | `@_RNvMCs1Sn1r6UvZN2_3dsuNtB2_3Dsu5union` | `"dsu" "unio~LSp"` (exported, called internally by `union_batch`) | `$fn_unio_LSp` |
| `RawVec<u32>::grow_one` (from `alloc`) | `@_RNvMs7_NtCs...6RawVecmE8grow_one...` | `"dsu" "grow~5Sx"` (exported, called internally by `new`) | `$fn_grow_5Sx` |
| `host::trace_mem` → `ffi::trace_mem_stats` | `@_RNvNtCs...4host3ffi15trace_mem_stats` | `"host" "trac~3aU"` | `$fn_trac_iUK` |
| `host::trace_i32` → `ffi::trace_i32` | `@_RNvNtCs...4host3ffi9trace_i32` | `"host" "trac~GTg"` | `$fn_trac_Lgl` |
| `main` (`main.rs:11`, `#[no_mangle]`) | `@main` | `"main"` | `$fn_main` |

> **Why `$fn_trac_iUK` vs `"trac~3aU"`?** In `main.ll`, the host function's import name is `"trace_mem_stats"` (from `host.rs`), which hashes to `"trac~3aU"`, while its internal LLVM symbol is the full Rust-mangled path `@_RNvNt...trace_mem_stats`, which hashes to `$fn_trac_iUK`.

### 2.2 Shared Memory Layouts

Because `dsu.wat` and `main.wat` share raw `ptr` handles to `Dsu` and `edges`, both modules agree on the exact struct and frame byte layouts produced by `rustc`:

#### `struct Dsu` (56 bytes, 8-byte aligned)
```text
Offset   Size   Field             WAT Type   Description
──────   ────   ───────────────   ────────   ─────────────────────────────
 0..8     8     parent.cap        i64        Vec<u32> capacity (elements)
 8..16    8     parent.ptr        ptr        Pointer to heap u32 buffer
16..24    8     parent.len        i64        Vec<u32> length (elements)
24..32    8     rank.cap          i64        Vec<u32> capacity (elements)
32..40    8     rank.ptr          ptr        Pointer to heap u32 buffer
40..48    8     rank.len          i64        Vec<u32> length (elements)
48..52    4     components        i32        Number of disjoint sets (u32)
52..56    4     (padding)         —          Struct alignment padding
```

#### `main.wat` Stack Frame (`$0`, 168 bytes)
```text
Offset    Size   Variable                 Details
───────   ────   ──────────────────────   ──────────────────────────────────────
  0..112  112    edges: [(usize,usize);7] 7 pairs × 16 bytes (u: i64, v: i64)
112..168   56    d: Dsu                   Passed as $1 = (ptr.add $0 112) to dsu
  ├─ 112          d.parent.cap
  ├─ 120          d.parent.ptr            Freed by main.wat Drop at line 62
  ├─ 128          d.parent.len
  ├─ 136          d.rank.cap
  ├─ 144          d.rank.ptr              Freed by main.wat Drop at line 71
  ├─ 152          d.rank.len
  └─ 160          d.components
```

### 2.3 SegMem `ptr` Instruction Quick Reference

| Instruction | Meaning |
| :--- | :--- |
| `ptr.frame_alloc (size)` / `ptr.frame_free (p)` | Allocate / free a function's stack frame block in segmented memory. |
| `ptr.alloc (size)` / `ptr.realloc (p, size)` / `ptr.free (p)` | Heap allocate (zero-initialized), resize, or free a segmented memory block. |
| `ptr.data $id` | Materialize a `ptr` handle to a static `(data $id "...")` block. |
| `ptr.add (p, byte_offset)` | Derive an interior pointer at `p + byte_offset` (preserving block provenance). |
| `ptr.read_i32 (p, off)` / `ptr.read_i64 (p, off)` / `ptr.read_ptr (p, off)` | Bounds-checked load of an `i32`, `i64`, or `ptr` at `p + off`. |
| `ptr.write_i32 (p, off, val)` / `ptr.write_i64` / `ptr.write_ptr` | Bounds-checked store at `p + off`. |
| `ptr.copy (dst, src, len)` | Copy `len` bytes (including tagged `ptr` values) from `src` to `dst`. |
| `ptr.is_null (p)` / `ptr.ne (a, b)` | Null check and pointer inequality. |
| `ptr.to_i64 (p)` / `ptr.from_i64 (v)` | Lossless conversion between `ptr` and `i64` (used for Rust's `NonNull` / `Result` niches and `NonNull::dangling() = 4`). |

---

## 3. Line-by-Line Walkthrough of `dsu.wat`

### Lines 1–7: Module Header & Exports
```wat
1: (module
2:   (export "comp~JW1" (func $fn_comp_JW1))
3:   (export "unio~yPK" (func $fn_unio_yPK))
4:   (export "new~UIs" (func $fn_new_UIs))
5:   (export "find~QXR" (func $fn_find_QXR))
6:   (export "unio~LSp" (func $fn_unio_LSp))
7:   (export "grow~5Sx" (func $fn_grow_5Sx))
```
- `dsu.wat` has **no imports** and **no `(data)` segments** — all memory operations use built-in `ptr.*` instructions.
- Exports the 5 public `Dsu` methods plus `RawVec<u32>::grow_one` (`grow~5Sx`), which `rustc` emitted as a non-inlined cold function in `dsu.ll`.

---

### Lines 8–10: `$fn_comp_JW1` — `Dsu::components(&self) -> u32`
Corresponds to `dsu.rs:75–77`.
```wat
8:   (func $fn_comp_JW1 (param $0 ptr) (result i32)
9:     (ptr.read_i32 (local.get $0) (i32.const 48))
10:  )
```
- `$0`: `&self` (`ptr` to `Dsu`).
- Line 9: Reads the `u32` at byte offset `48` (`self.components`) and returns it directly.

---

### Lines 11–33: `$fn_unio_yPK` — `Dsu::union_batch(&mut self, edges: &[(usize, usize)]) -> usize`
Corresponds to `dsu.rs:64–72`.
- **Params**: `$0` = `&mut self`, `$1` = `edges.as_ptr()` (`ptr`), `$2` = `edges.len()` (`i64`). Notice Rust's fat slice `&[(usize, usize)]` is passed as two scalars: `(ptr, i64)`.
- **Locals**: `$3` = `merged` accumulator (`i64`, starts at `0`), `$4` = `end` pointer (`ptr`).

| Lines | Explanation |
| :--- | :--- |
| **14–20** | Empty-slice fast path: if `$2 == 0` (`i64.eqz`), set `$2 = 0` and break out of `$__blk_2` to line 32, returning `0`. |
| **21** | Compute `end = edges_ptr + (len << 4)` (each `(usize, usize)` is `16` bytes = `1 << 4`), stored in `$4`. |
| **22–30** | Loop `$__loop_1` over pointer `$1` until `$1 == $4`: |
| **23** | Read `u = ptr.read_i64($1, 0)` and `v = ptr.read_i64($1, 8)`. Call `$fn_unio_LSp($0, u, v)` (`self.union(u, v)`), mask to 1-bit bool (`i32.and ... 1`), zero-extend to `i64`, and add to `$3` (`merged`), storing the new sum in `$2`. |
| **24–29** | Advance `$1 = ptr.add($1, 16)` (`local.tee $1`). If `$1 != $4`, copy `$2` into `$3` and `br $__loop_1`. |
| **32** | Return `$2` (final `merged` count). |

---

### Lines 34–109: `$fn_new_UIs` — `Dsu::new(n: usize) -> Self`
Corresponds to `dsu.rs:15–27`. Because `Dsu` is 56 bytes, Rust uses the **`sret` (struct return) convention**: the caller allocates 56 bytes and passes a pointer to it in `$0`.

- **Params**: `$0` = `sret` destination (`ptr` to caller's `Dsu`), `$1` = `n` (`i64`).
- **Locals**:
  - `$2`: heap buffer `ptr` (for `parent`, then `rank`)
  - `$3`: 48-byte temporary stack frame (`$3 + 0..24` = saved `parent` `Vec`, `$3 + 24..48` = working `parent` `Vec`)
  - `$4`: multipurpose `i64` — holds pointer-as-`i64` (including `4` for `NonNull::dangling()`), and serves as `parent.len` inside the push loop
  - `$5`: `cap` (`i64`) — first `parent.cap`, then `rank.cap`
  - `$6`: `byte_size = n * 4` (`i64`)
  - `$7`: loop counter `i` (`i64`, starts at `0`)
  - `$8`: `is_zero = (byte_size == 0)` (`i32`)
  - `$9`: `i as u32` (`i32`)

| Lines | Explanation |
| :--- | :--- |
| **43** | `$3 = ptr.frame_alloc(48)` — allocates a 48-byte local stack frame for building `parent: Vec<u32>`. |
| **44–45** | **Allocation overflow guard** (`Vec::with_capacity(n)`): computes `$6 = n << 2` (`n * 4` bytes) and verifies `n < 2^62` (`4611686018427387904`) and `byte_size < isize::MAX - 3` (`9223372036854775805`). If either fails, jumps to `$__blk_14` → line 108 `unreachable` (lowered from `alloc::raw_vec::handle_error`). |
| **47–57** | **Allocate `parent` buffer** (`$__blk_4`):<br>• Lines 48–52: if `byte_size == 0` (`$8 = 1`), set `$4 = 4` (`NonNull::<u32>::dangling()`, alignment 4) and yield `cap = 0`.<br>• Line 54: otherwise call `$2 = ptr.alloc(byte_size)`. If null (OOM), jump to `$__blk_14` (`unreachable`).<br>• Lines 55–56: stash `$4 = ptr.to_i64($2)` and yield `cap = n` (`$1`).<br>• Line 47 writes `cap` to `$3 + 24` (`parent.cap`) and saves it in `$5`. |
| **58–59** | Write `parent.ptr = ptr.from_i64($4)` to `$3 + 32` and `parent.len = 0` to `$3 + 40`. |
| **60–95** | **If `n != 0`**: |
| **62–79** | **Push loop `$__loop_5`** (`while i < n { parent.push(i as u32); i += 1; }`):<br>• Line 64: `$9 = i as u32`.<br>• Lines 65–76: checks `if len == cap` (`$4 == $5`); if so, calls `$fn_grow_5Sx($3 + 24)` and reloads `$5 = parent.cap` and `$2 = parent.ptr` (never taken here since `with_capacity(n)` pre-allocated `n`, but `rustc` keeps the cold check). Writes `$9` to `parent.ptr + (len * 4)`.<br>• Line 77: increments `len` (`$4 += 1`) and stores it at `$3 + 40`.<br>• Line 78: increments `i` (`$7 += 1`) and loops while `i != n`. |
| **80** | Copies the finished 24-byte `parent` `Vec` from `$3 + 24` to `$3 + 0`. |
| **81–93** | **Allocate `rank` buffer (`vec![0; n]`)**:<br>• Lines 81–86: if `$8` (`byte_size == 0`), set `$4 = 4` (dangling) and yield `rank.cap = 0` from `$__blk_13`.<br>• Lines 87–92: otherwise call `$2 = ptr.alloc(byte_size)`. (In `dsu.ll` this was `__rust_alloc_zeroed`, which lowers to `ptr.alloc` because SegMem's allocator zeroes memory.) If non-null, set `$4 = ptr.to_i64($2)` and yield `rank.cap = n` (`$1`) from `$__blk_13`.<br>• Line 93: OOM → `unreachable`. |
| **96–98** | **`n == 0` fallthrough**: copies empty `parent` to `$3 + 0`, sets `$4 = 4` (dangling `rank.ptr`), yields `rank.cap = 0` from `$__blk_13` into `$5`. |
| **100–104** | **Write final `Dsu` into caller's `sret` pointer `$0`**:<br>• Line 100: `ptr.copy($0, $3, 24)` → writes `parent` (`cap, ptr, len`) at `$0 + 0..24`.<br>• Line 101: `$0 + 24` ← `$5` (`rank.cap`).<br>• Line 102: `$0 + 32` ← `ptr.from_i64($4)` (`rank.ptr`).<br>• Line 103: `$0 + 40` ← `$1` (`rank.len = n`).<br>• Line 104: `$0 + 48` ← `i32.wrap_i64($1)` (`components = n as u32`). |
| **105–106** | `ptr.frame_free($3)` releases the 48-byte temporary frame and returns. |
| **108** | Overflow/OOM trap (`unreachable`). |

---

### Lines 110–146: `$fn_find_QXR` — `Dsu::find(&mut self, mut x: usize) -> usize`
Corresponds to `dsu.rs:30–42`.
- **Params**: `$0` = `&mut self` (reused on line 117 to hold `self.parent.ptr`), `$1` = `x` (`i64`).
- **Locals**: `$2` = `root` (`i64`), `$3` = `parent[root]` (`i64`), `$4` = `parent.len` (`i64`), `$5` = `root as u32` (`i32`), `$6` = `&mut parent[x]` (`ptr`).

| Lines | Explanation |
| :--- | :--- |
| **116–118** | Load `$4 = self.parent.len` (offset `16`), overwrite `$0 = self.parent.ptr` (offset `8`), and set `root = x` (`$2 = $1`). |
| **120–128** | **Pass 1 — Find root (`$__loop_1`)**:<br>• Line 121: Rust slice bounds check — if `root >= len`, branch to `$__blk_9` → line 145 `unreachable`.<br>• Line 122: Read `$3 = parent[root]` (`ptr.read_i32($0, root << 2)` zero-extended to `i64`).<br>• Lines 123–126: If `$3 != root`, set `root = $3` and continue `$__loop_1`. Otherwise fall through with `$2 = root`. |
| **129–143** | **Pass 2 — Path compression (`$__loop_5`)**:<br>• Line 130: Bounds check `if x >= len` → `$__blk_8` → line 143 `unreachable`.<br>• Line 131: Cache `$5 = root as u32`.<br>• Line 133: Compute element address `$6 = ptr.add($0, x << 2)`, read `next = parent[x]` into `$1`, and check `if root != next`:<br>• Line 135: Overwrite `parent[x] = root as u32` (`ptr.write_i32($6, 0, $5)`).<br>• Lines 136–137: Bounds-check `next < len`; if true, loop `$__loop_5` (now with `$1 = next`), else branch to `$__blk_8` (`unreachable`). |
| **141** | Return `$2` (`root`). |

---

### Lines 147–204: `$fn_unio_LSp` — `Dsu::union(&mut self, a: usize, b: usize) -> bool`
Corresponds to `dsu.rs:45–61`.
- **Params**: `$0` = `&mut self`, `$1` = `a` (overwritten with `ra = find(a)`), `$2` = `b` (overwritten with `rb = find(b)`).
- **Locals**: `$3` = `rank.ptr`, `$4` = `&mut rank[ra]`, `$5` = `rank[ra]`, `$6` = `rb < parent.len` (bounds flag), `$7` = `ra != rb` (return value `bool` as `i32`), `$8` = `rank.len`, `$9` = `ra as i32`, `$10` = `rb << 2` (byte offset), `$11` = `rank[rb]`.

| Lines | Explanation |
| :--- | :--- |
| **157–159** | Three nested trap blocks (`$__blk_17`, `$__blk_16`, `$__blk_15`) corresponding to distinct Rust `panic_bounds_check` sites (lines 199, 201, 203 all trap with `unreachable`). |
| **160** | Calls `$1 = find($0, a)` and `$2 = find($0, b)`. Computes `$7 = (ra != rb)`. If `ra == rb`, skips the `then` body and returns `0` (`false`) at line 197. |
| **162–165** | Load `$3 = rank.ptr` (offset `32`) and `$8 = rank.len` (offset `40`). Bounds-check `ra < rank.len` (line 163), compute `$4 = &rank[ra]` and load `$5 = rank[ra]` (line 164), then bounds-check `rb < rank.len` (line 165). |
| **167** | Load `$11 = rank[rb]` (saving byte offset `$10 = rb << 2`). Compare `rank[ra] >= rank[rb]`: |
| **168–189** | **Branch `rank[ra] >= rank[rb]`**:<br>• Line 169: Check `$6 = (rb < parent.len)` (offset `16`).<br>• **Lines 170–181 (`rank[ra] == rank[rb]`, since `>=` and `<=`)**: if `$6` is true, set `parent[rb] = ra` (line 174), increment `rank[ra] += 1` via `$4` (line 175), and break out of `$__blk_13` (line 176). Else trap (line 179).<br>• **Lines 182–188 (`rank[ra] > rank[rb]`)**: if `$6` is true, set `parent[rb] = ra` (line 184) and break out of `$__blk_13` (line 185). Else trap (line 188). |
| **191–192** | **Branch `rank[ra] < rank[rb]`**: bounds-check `ra < parent.len` (line 191, else trap at `$__blk_15`), then set `parent[ra] = rb` (line 192). |
| **194** | Decrement `self.components` at offset `48` (`components -= 1`). |
| **197** | Return `$7` (`1` = `true` if merged, `0` = `false` if already in same set). |

---

### Lines 205–250: `$fn_grow_5Sx` — `RawVec<u32>::grow_one(&mut self)`
Corresponds to Rust's `alloc::raw_vec::RawVec::grow_one` (with `finish_grow` inlined by LLVM).
- **Param**: `$0` = `&mut RawVec<u32>` (`cap` at offset `0`, `ptr` at offset `8`).
- **Locals**: `$1` = new capacity / new byte size, `$2` = saved byte size, `$3` = old/new heap `ptr`, `$4` = new element capacity, `$5` = new `ptr` as `i64`.

| Lines | Explanation |
| :--- | :--- |
| **211–217** | Computes `new_cap = max(old_cap * 2, 4)` (Rust's `MIN_NON_ZERO_CAP` for 4-byte `u32` is `4`), stores it in `$4`, and checks `new_cap < 2^62` and `new_bytes = new_cap * 4 < isize::MAX - 3`. On overflow, yields `1` (error) from `$__blk_8`. |
| **218–232** | Allocates or reallocates (`$__blk_5`):<br>• If `old_cap != 0` (line 219), reads `old_ptr` at `$0 + 8` (line 221). If null, calls `ptr.alloc(new_bytes)`; otherwise calls `ptr.realloc(old_ptr, new_bytes)` (line 226).<br>• If `old_cap == 0`, calls `ptr.alloc(new_bytes)` (line 231). |
| **233–241** | If the returned pointer `$3` is non-null, stores `$5 = ptr.to_i64($3)` and yields `0` (Ok) from `$__blk_8`; otherwise yields `1` (OOM error). |
| **242–249** | If result bit is `0` (Ok), updates `self.ptr` (`$0 + 8`) and `self.cap` (`$0 + 0`) and returns. Otherwise traps with `unreachable` (line 249). |

---

## 4. Line-by-Line Walkthrough of `main.wat`

### Lines 1–8: Static String Data Segments
```wat
1: (module
2:   (data $g_alloc_e49a8dce3195009b64f9549143de050b "before")      ;;  6 bytes
3:   (data $g_alloc_05c169b89fdc8e7a56d01ab7a1ceaaad "merged")      ;;  6 bytes
4:   (data $g_alloc_cd881d37be0a6f926aef82c8a72940a1 "components")  ;; 10 bytes
5:   (data $g_alloc_4ebc4e7c3c90d0151605fdcc3bcd1b7c "same_0_2")    ;;  8 bytes
6:   (data $g_alloc_8c3f3bf869f4e6981e9f1f1491fc0b58 "same_3_7")    ;;  8 bytes
7:   (data $g_alloc_31061329f090c30a8cf28fa05dea7763 "same_0_7")    ;;  8 bytes
8:   (data $g_alloc_1b2f10f69ce73648616295f18da675ee "after_drop")  ;; 10 bytes
```
- Each Rust `&str` literal from `main.rs` becomes its own immutable segmented memory block (7 blocks totaling **56 bytes**). They are materialized on demand via `ptr.data $g_alloc_...` and counted in SegMem's live memory stats from startup.

### Lines 9–15: Imports & Export
```wat
9:  (import "host" "trac~3aU" (func $fn_trac_iUK (param ptr i32)))
10: (import "dsu" "new~UIs" (func $fn_new_UIs (param ptr i64)))
11: (import "dsu" "unio~yPK" (func $fn_unio_yPK (param ptr ptr i64) (result i64)))
12: (import "dsu" "comp~JW1" (func $fn_comp_JW1 (param ptr) (result i32)))
13: (import "dsu" "find~QXR" (func $fn_find_QXR (param ptr i64) (result i64)))
14: (import "host" "trac~GTg" (func $fn_trac_Lgl (param ptr i32 i32)))
15: (export "main" (func $fn_main))
```
- Connects `main.wat` directly to `dsu.wat`'s exports (`new~UIs`, `unio~yPK`, `comp~JW1`, `find~QXR`) and the VM's built-in `"host"` functions (`trace_mem_stats`, `trace_i32`).

### Lines 16–80: `$fn_main` — `pub extern "C" fn main() -> i32`
Corresponds to `main.rs:11–41`.

| Lines | Rust Equivalent (`main.rs`) | What the WAT Does |
| :--- | :--- | :--- |
| **28** | Stack locals `edges` + `d` | `$0 = ptr.frame_alloc(168)` — 112 bytes for `edges` (`0..112`) + 56 bytes for `d: Dsu` (`112..168`). |
| **29** | `trace_mem("before");` | Calls `$fn_trac_iUK(ptr.data("before"), 6)`. At this point: 7 data blocks (56 B) + 1 frame (168 B) = **8 blocks, 224 bytes**. |
| **30** | `let mut d = Dsu::new(8);` | Computes `$1 = ptr.add($0, 112)` (`&mut d`) and calls `$fn_new_UIs($1, 8)`. `dsu.wat` writes the initialized `Dsu` directly into `main.wat`'s stack frame. |
| **31–44** | `let edges = [(0,1), (1,2), (2,0), (3,4), (5,6), (6,7), (4,5)];` | Stores the 14 `i64` values (7 pairs × 16 bytes) at `$0 + 0` through `$0 + 104`. |
| **45** | `let merged = d.union_batch(&edges);` | Calls `$fn_unio_yPK($1, $0, 7)` → returns `$3 = 6` (`(2,0)` is redundant). |
| **46** | `let comps = d.components();` | Calls `$fn_comp_JW1($1)` → returns `$2 = 2` (`{0,1,2}` and `{3,4,5,6,7}`). |
| **47–52** | `d.find(0)`, `find(2)`, `find(3)`, `find(7)`, `find(0)`, `find(7)` | Six cross-module calls to `$fn_find_QXR($1, idx)`, storing roots in `$4..$9`. |
| **53–57** | `trace_i32(...)` × 5 | Calls `$fn_trac_Lgl` for `"merged"` (caching `$10 = merged as i32`), `"components"` (`$2`), `"same_0_2"` (`$4 == $5` → `1`), `"same_3_7"` (`$6 == $7` → `1`), and `"same_0_7"` (`$8 == $9` → `0`). |
| **58–66** | `drop(d.parent)` (implicit at `}`) | Reads `d.parent.cap` at `$0 + 112`; if `!= 0`, reads `d.parent.ptr` at `$0 + 120`; if non-null, calls `ptr.free($1)` — freeing the 32-byte buffer allocated inside `dsu.wat`! |
| **67–75** | `drop(d.rank)` (implicit at `}`) | Reads `d.rank.cap` at `$0 + 136`; if `!= 0`, reads `d.rank.ptr` at `$0 + 144`; if non-null, calls `ptr.free($1)` — freeing the second 32-byte buffer. |
| **76** | `trace_mem("after_drop");` | Calls `$fn_trac_iUK(ptr.data("after_drop"), 10)`. Both `Vec` buffers are freed, so live memory is back to **8 blocks, 224 bytes**. |
| **77–78** | Return `merged * 10 + comps` | `ptr.frame_free($0)` frees `main`'s 168-byte frame, then evaluates `($10 * 10) + $2 = 6 * 10 + 2 = 62`. |

---

## 5. Exact Memory & Output Trace (`expected.txt`)

Every number in `expected.txt` maps 1-to-1 to the allocations and frees in `main.wat` and `dsu.wat`:

| Step | Event | Live Blocks | Live Bytes | Total Allocs | Total Frees | Peak Blocks / Bytes |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: |
| Module load | 7 `(data)` strings in `main.wat` | 7 | 56 | 7 | 0 | 7 / 56 |
| `main.wat:28` | `ptr.frame_alloc(168)` (`edges` + `d`) | 8 | 224 | 8 | 0 | 8 / 224 |
| `main.wat:29` | **`trace_mem("before")`** | **8** | **224** | **8** | **0** | **8 / 224** |
| `dsu.wat:43` | `ptr.frame_alloc(48)` in `Dsu::new` | 9 | 272 | 9 | 0 | 9 / 272 |
| `dsu.wat:54` | `ptr.alloc(32)` for `parent` (`8 × 4` B) | 10 | 304 | 10 | 0 | 10 / 304 |
| `dsu.wat:87` | `ptr.alloc(32)` for `rank` (`8 × 4` B) | **11** | **336** | **11** | 0 | **11 / 336** |
| `dsu.wat:105` | `ptr.frame_free` (48 B) in `Dsu::new` | 10 | 288 | 11 | 1 | 11 / 336 |
| `main.wat:62` | `ptr.free` `d.parent.ptr` (32 B) | 9 | 256 | 11 | 2 | 11 / 336 |
| `main.wat:71` | `ptr.free` `d.rank.ptr` (32 B) | 8 | 224 | 11 | 3 | 11 / 336 |
| `main.wat:76` | **`trace_mem("after_drop")`** | **8** | **224** | **11** | **3** | **11 / 336** |
| `main.wat:77–78` | `ptr.frame_free` (168 B), return **`62`** | 7 | 56 | 11 | 4 | 11 / 336 |

Matching `expected.txt` verbatim:
```text
before: live_blocks=8 live_bytes=224 total_allocs=8 total_frees=0 peak_blocks=8 peak_bytes=224 total_bytes=224
merged: 6
components: 2
same_0_2: 1
same_3_7: 1
same_0_7: 0
after_drop: live_blocks=8 live_bytes=224 total_allocs=11 total_frees=3 peak_blocks=11 peak_bytes=336 total_bytes=336
return: 62
```
