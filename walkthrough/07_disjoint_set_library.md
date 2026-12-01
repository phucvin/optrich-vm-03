# Walkthrough: `examples/llvm_rust/07_disjoint_set_library/`

This example demonstrates a **multi-module Rust library and caller** compiled to **SegMem VM WebAssembly** (`.rs` → LLVM IR `.ll` → SegMem WAT `.wat` → `.wasm`) with zero `extern "C"` FFI glue between Rust modules, shared typed 32-bit `ptr` handles across module boundaries, shared `rust_alloc` growth helpers, and automatic `Drop` cleanup verified via live memory statistics.

---

## 1. File Map & Compilation Pipeline

All files live in [`examples/llvm_rust/07_disjoint_set_library/`](../examples/llvm_rust/07_disjoint_set_library/), plus the shared host wrapper [`examples/llvm_rust/host.rs`](../examples/llvm_rust/host.rs).

| File | Role |
| :--- | :--- |
| `dsu.rs` | `#![no_std]` Rust library defining `pub struct Dsu` (Disjoint Set Union with path compression & union-by-rank) using `alloc::vec::Vec`. |
| `main.rs` | `#![no_std]` binary crate importing `dsu::Dsu` and `host::{trace_i32, trace_mem}`. Builds an 8-element DSU, unions 7 edges, queries connectivity, drops `Dsu`, and returns `merged * 10 + comps` (`62`). |
| `../host.rs` | `#[inline(always)]` safe wrappers around `"host"` VM imports (`trace_mem_stats`, `trace_i32`, etc.). Inlined directly into `main.ll`, so no `host.wat` module is needed. |
| `dsu.ll` / `main.ll` | Real `rustc --target wasm32-unknown-unknown --emit=llvm-ir` output (32-bit `usize`/pointer model). Contains Rust v0 mangled symbols, `sret` ABI for returning `Dsu`, LLVM intrinsics, and `__rustc::__rust_*` allocator declarations. |
| `dsu.wat` / `main.wat` | SegMem WAT emitted by `./build/llvm2wat` from `dsu.ll` and `main.ll`. Uses SegMem's typed 32-bit `ptr` (`0x6E`) value type and `ptr.*` instructions instead of a single flat linear memory. |
| `dsu.wasm` / `main.wasm` | Binary SegMem WASM assembled from `dsu.wat` and `main.wat`. |
| `expected.txt` | Golden runtime trace (memory stats before/after drop, traced values, and return code `62`). |

### End-to-End Pipeline

```text
dsu.rs  ──rustc (wasm32)──► dsu.ll  ──llvm2wat──► dsu.wat  ──► dsu.wasm  ─┐
                                                                          ├──► SegMem VM (+ "host" & "rust_alloc") ──► expected.txt
main.rs ──rustc (wasm32)──► main.ll ──llvm2wat──► main.wat ──► main.wasm ─┘
 (+ host.rs inlined)
```

Key lowerings performed by `llvm2wat`:
- **Allocator shims**: `__rustc::__rust_alloc` and `__rust_alloc_zeroed` → `ptr.alloc` (SegMem heap allocations are zero-initialized); `__rust_realloc` → `ptr.realloc`; `__rust_dealloc` → `ptr.free` (direct, with no redundant `ptr.is_null` guard thanks to Rust's `nonnull` contract).
- **Shared `rust_alloc` runtime**: `RawVec::grow_one` is imported from the built-in shared `rust_alloc` module (`"rust~vjr" "raw~iTt"`) instead of duplicating 50+ lines of growth logic in `dsu.wat`.
- **Stack frames (`alloca`)**: Lowered to `ptr.frame_alloc` / `ptr.frame_free` (tracked as live memory blocks in `trace_mem_stats`).
- **Panics & OOM**: `core::panicking::panic_bounds_check` and `alloc::raw_vec::handle_error` → `unreachable` (WASM trap).
- **Symbol shortening**: Long Rust v0 mangled names, host FFI names, and `rust_alloc` imports are deterministically shortened (`shortenIdentifier` in `src/minify.cpp`) to `<prefix>~<3-char-hash>` so exports and imports stay compact while matching across modules.

---

## 2. How the Modules Connect

### 2.1 Cross-Module Symbol Table

| Rust Source | LLVM IR Symbol (`.ll`) | WAT Export / Import Name | WAT Internal Func |
| :--- | :--- | :--- | :--- |
| `Dsu::new` (`dsu.rs:15`) | `@_RNvMCs...3dsuNtB2_3Dsu3new` | `"dsu" "new~UIs"` | `$fn_new_UIs` |
| `Dsu::union_batch` (`dsu.rs:64`) | `@_RNvMCs...3dsuNtB2_3Dsu11union_batch` | `"dsu" "unio~yPK"` | `$fn_unio_yPK` |
| `Dsu::components` (`dsu.rs:75`) | `@_RNvMCs...3dsuNtB2_3Dsu10components` | `"dsu" "comp~JW1"` | `$fn_comp_JW1` |
| `Dsu::find` (`dsu.rs:30`) | `@_RNvMCs...3dsuNtB2_3Dsu4find` | `"dsu" "find~QXR"` | `$fn_find_QXR` |
| `Dsu::union` (`dsu.rs:45`) | `@_RNvMCs...3dsuNtB2_3Dsu5union` | `"dsu" "unio~LSp"` (exported, called internally by `union_batch`) | `$fn_unio_LSp` |
| `RawVec::grow_one` (shared runtime) | `@_RNvMs...6RawVec...grow_one` | `"rust~vjr" "raw~iTt"` (imported from built-in `rust_alloc`) | `$__rust_alloc_grow_one` |
| `host::trace_mem` → `ffi::trace_mem_stats` | `@_RNvNtCs...4host3ffi15trace_mem_stats` | `"host" "trac~3aU"` | `$fn_trac_iUK` |
| `host::trace_i32` → `ffi::trace_i32` | `@_RNvNtCs...4host3ffi9trace_i32` | `"host" "trac~GTg"` | `$fn_trac_Lgl` |
| `main` (`main.rs:11`, `#[no_mangle]`) | `@main` | `"main"` | `$fn_main` |

> **Why `$fn_trac_iUK` vs `"trac~3aU"`?** In `main.ll`, the host function's import name is `"trace_mem_stats"` (from `host.rs`), which hashes to `"trac~3aU"`, while its internal LLVM symbol is the full Rust-mangled path `@_RNvNt...trace_mem_stats`, which hashes to `$fn_trac_iUK`.

### 2.2 Shared Memory Layouts (`wasm32`, 4-byte `ptr` & `usize`)

Because `dsu.wat` and `main.wat` share raw 32-bit `ptr` handles to `Dsu` and `edges`, both modules agree on the exact struct and frame byte layouts produced by `rustc --target wasm32-unknown-unknown`:

#### `struct Dsu` (28 bytes, 4-byte aligned)
```text
Offset   Size   Field             WAT Type   Description
──────   ────   ───────────────   ────────   ─────────────────────────────
 0..4     4     parent.cap        i32        Vec<u32> capacity (elements)
 4..8     4     parent.ptr        ptr        Pointer to heap u32 buffer
 8..12    4     parent.len        i32        Vec<u32> length (elements)
12..16    4     rank.cap          i32        Vec<u32> capacity (elements)
16..20    4     rank.ptr          ptr        Pointer to heap u32 buffer
20..24    4     rank.len          i32        Vec<u32> length (elements)
24..28    4     components        i32        Number of disjoint sets (u32)
```

#### `main.wat` Stack Frame (`$0`, 84 bytes)
```text
Offset   Size   Variable                 Details
──────   ────   ──────────────────────   ──────────────────────────────────────
 0..56    56    edges: [(usize,usize);7] 7 pairs × 8 bytes (u: i32, v: i32)
56..84    28    d: Dsu                   Passed as $1 = (ptr.add $0 56) to dsu
  ├─ 56          d.parent.cap
  ├─ 60          d.parent.ptr            Freed by main.wat Drop at line 59
  ├─ 64          d.parent.len
  ├─ 68          d.rank.cap
  ├─ 72          d.rank.ptr              Freed by main.wat Drop at line 64
  ├─ 76          d.rank.len
  └─ 80          d.components
```

### 2.3 SegMem `ptr` Instruction Quick Reference

| Instruction | Meaning |
| :--- | :--- |
| `ptr.frame_alloc (size)` / `ptr.frame_free (p)` | Allocate / free a function's stack frame block in segmented memory. |
| `ptr.alloc (size)` / `ptr.realloc (p, size)` / `ptr.free (p)` | Heap allocate (zero-initialized), resize, or free a segmented memory block. |
| `ptr.data $id` | Materialize a `ptr` handle to a static `(data $id "...")` block. |
| `ptr.add (p, byte_offset)` | Derive an interior pointer at `p + byte_offset` (preserving block provenance). |
| `ptr.read_i32 (p, off)` / `ptr.read_ptr (p, off)` | Bounds-checked load of an `i32` or 32-bit `ptr` at `p + off`. |
| `ptr.write_i32 (p, off, val)` / `ptr.write_ptr (p, off, val)` | Bounds-checked store at `p + off`. |
| `ptr.copy (dst, src, len)` | Copy `len` bytes from `src` to `dst`. |
| `ptr.is_null (p)` / `ptr.ne (a, b)` | Null check and pointer inequality. |
| `ptr.to_i32 (p)` / `ptr.from_i32 (v)` | Lossless conversion between 32-bit `ptr` and `i32` (used for Rust's `NonNull` / `Result` niches and `NonNull::dangling() = 4`). |

---

## 3. Line-by-Line Walkthrough of `dsu.wat`

### Lines 1–7: Module Header, Import & Exports
```wat
1: (module
2:   (import "rust~vjr" "raw~iTt" (func $__rust_alloc_grow_one (param ptr i32)))
3:   (export "comp~JW1" (func $fn_comp_JW1))
4:   (export "unio~yPK" (func $fn_unio_yPK))
5:   (export "new~UIs" (func $fn_new_UIs))
6:   (export "find~QXR" (func $fn_find_QXR))
7:   (export "unio~LSp" (func $fn_unio_LSp))
```
- `dsu.wat` has **no `(data)` segments** and only one import: `$__rust_alloc_grow_one` from the built-in shared `rust_alloc` module (`"rust~vjr"`).
- Exports the 5 public `Dsu` methods.

---

### Lines 8–10: `$fn_comp_JW1` — `Dsu::components(&self) -> u32`
Corresponds to `dsu.rs:75–77`.
```wat
8:   (func $fn_comp_JW1 (param $0 ptr) (result i32)
9:     (ptr.read_i32 (local.get $0) (i32.const 24))
10:  )
```
- `$0`: `&self` (`ptr` to `Dsu`).
- Line 9: Reads the `u32` at byte offset `24` (`self.components`) and returns it directly.

---

### Lines 11–33: `$fn_unio_yPK` — `Dsu::union_batch(&mut self, edges: &[(usize, usize)]) -> usize`
Corresponds to `dsu.rs:64–72`.
- **Params**: `$0` = `&mut self`, `$1` = `edges.as_ptr()` (`ptr`), `$2` = `edges.len()` (`i32`). Notice Rust's fat slice `&[(usize, usize)]` is passed as two scalars: `(ptr, i32)`.
- **Locals**: `$3` = `merged` accumulator (`i32`, starts at `0`), `$4` = `end` pointer (`ptr`).

| Lines | Explanation |
| :--- | :--- |
| **14–20** | Empty-slice fast path: if `$2 == 0` (`i32.eqz`), set `$2 = 0` and break out of `$__blk_2` to line 32, returning `0`. |
| **21** | Compute `end = edges_ptr + (len << 3)` (each `(usize, usize)` is `8` bytes = `1 << 3`), stored in `$4`. |
| **22–30** | Loop `$__loop_1` over pointer `$1` until `$1 == $4`: |
| **23** | Read `u = ptr.read_i32($1, 0)` and `v = ptr.read_i32($1, 4)`. Call `$fn_unio_LSp($0, u, v)` (`self.union(u, v)`), mask to 1-bit bool (`i32.and ... 1`), and add to `$3` (`merged`), storing the new sum in `$2`. |
| **24–29** | Advance `$1 = ptr.add($1, 8)` (`local.tee $1`). If `$1 != $4`, copy `$2` into `$3` and `br $__loop_1`. |
| **32** | Return `$2` (final `merged` count). |

---

### Lines 34–107: `$fn_new_UIs` — `Dsu::new(n: usize) -> Self`
Corresponds to `dsu.rs:15–27`. Because `Dsu` is 28 bytes, Rust uses the **`sret` (struct return) convention**: the caller allocates 28 bytes and passes a pointer to it in `$0`.

- **Params**: `$0` = `sret` destination (`ptr` to caller's `Dsu`), `$1` = `n` (`i32`).
- **Locals**:
  - `$2`: heap buffer `ptr` (for `parent`, then `rank`)
  - `$3`: 24-byte temporary stack frame (`$3 + 0..12` = saved `parent` `Vec`, `$3 + 12..24` = working `parent` `Vec`)
  - `$4`: multipurpose `i32` — holds pointer-as-`i32` (including `4` for `NonNull::dangling()`), and serves as `parent.len` inside the push loop
  - `$5`: `cap` (`i32`) — first `parent.cap`, then `rank.cap`
  - `$6`: `byte_size = n * 4` (`i32`)
  - `$7`: loop counter `i` (`i32`, starts at `0`)
  - `$8`: `is_zero = (byte_size == 0)` (`i32`)

| Lines | Explanation |
| :--- | :--- |
| **42** | `$3 = ptr.frame_alloc(24)` — allocates a 24-byte local stack frame for building `parent: Vec<u32>`. |
| **43–44** | **Allocation overflow guard** (`Vec::with_capacity(n)`): computes `$6 = n << 2` (`n * 4` bytes) and verifies `n < 2^30` (`1073741824`) and `byte_size < isize::MAX - 3` (`2147483645`). If either fails, jumps to `$__blk_14` → line 106 `unreachable` (lowered from `alloc::raw_vec::handle_error`). |
| **46–56** | **Allocate `parent` buffer** (`$__blk_4`):<br>• Lines 47–51: if `byte_size == 0` (`$8 = 1`), set `$4 = 4` (`NonNull::<u32>::dangling()`, alignment 4) and yield `cap = 0`.<br>• Line 53: otherwise call `$2 = ptr.alloc(byte_size)`. If null (OOM), jump to `$__blk_14` (`unreachable`).<br>• Lines 54–55: stash `$4 = ptr.to_i32($2)` and yield `cap = n` (`$1`).<br>• Line 46 writes `cap` to `$3 + 12` (`parent.cap`) and saves it in `$5`. |
| **57–58** | Write `parent.ptr = ptr.from_i32($4)` to `$3 + 16` and `parent.len = 0` to `$3 + 20`. |
| **59–93** | **If `n != 0`**: |
| **62–77** | **Push loop `$__loop_5`** (`while i < n { parent.push(i as u32); i += 1; }`):<br>• Lines 64–72: checks `if len == cap` (`$4 == $5`); if so, calls shared `$__rust_alloc_grow_one($3 + 12, 4)` and reloads `$5 = parent.cap` and `$2 = parent.ptr` (never taken here since `with_capacity(n)` pre-allocated `n`, but `rustc` keeps the cold check). Writes `$7` (`i`) to `parent.ptr + (len * 4)`.<br>• Line 75: increments `len` (`$4 += 1`) and stores it at `$3 + 20`.<br>• Line 76: increments `i` (`$7 += 1`) and loops while `i != n`. |
| **78** | Copies the finished 12-byte `parent` `Vec` from `$3 + 12` to `$3 + 0`. |
| **79–91** | **Allocate `rank` buffer (`vec![0; n]`)**:<br>• Lines 79–84: if `$8` (`byte_size == 0`), set `$4 = 4` (dangling) and yield `rank.cap = 0` from `$__blk_13`.<br>• Lines 85–90: otherwise call `$2 = ptr.alloc(byte_size)`. (In `dsu.ll` this was `__rust_alloc_zeroed`, which lowers to `ptr.alloc` because SegMem's allocator zeroes memory.) If non-null, set `$4 = ptr.to_i32($2)` and yield `rank.cap = n` (`$1`) from `$__blk_13`.<br>• Line 91: OOM → `unreachable`. |
| **94–96** | **`n == 0` fallthrough**: copies empty `parent` to `$3 + 0`, sets `$4 = 4` (dangling `rank.ptr`), yields `rank.cap = 0` from `$__blk_13` into `$5`. |
| **98–102** | **Write final `Dsu` into caller's `sret` pointer `$0`**:<br>• Line 98: `ptr.copy($0, $3, 12)` → writes `parent` (`cap, ptr, len`) at `$0 + 0..12`.<br>• Line 99: `$0 + 12` ← `$5` (`rank.cap`).<br>• Line 100: `$0 + 16` ← `ptr.from_i32($4)` (`rank.ptr`).<br>• Line 101: `$0 + 20` ← `$1` (`rank.len = n`).<br>• Line 102: `$0 + 24` ← `$1` (`components = n as u32`). |
| **103–104** | `ptr.frame_free($3)` releases the 24-byte temporary frame and returns. |
| **106** | Overflow/OOM trap (`unreachable`). |

---

### Lines 108–142: `$fn_find_QXR` — `Dsu::find(&mut self, mut x: usize) -> usize`
Corresponds to `dsu.rs:30–42`. Notice how with 32-bit `usize`, all `i64.extend_i32_u` / `i32.wrap_i64` casts are gone!
- **Params**: `$0` = `&mut self` (reused on line 114 to hold `self.parent.ptr`), `$1` = `x` (`i32`).
- **Locals**: `$2` = `root` (`i32`), `$3` = `parent[root]` (`i32`), `$4` = `parent.len` (`i32`), `$5` = `&mut parent[x]` (`ptr`).

| Lines | Explanation |
| :--- | :--- |
| **113–115** | Load `$4 = self.parent.len` (offset `8`), overwrite `$0 = self.parent.ptr` (offset `4`), and set `root = x` (`$2 = $1`). |
| **117–125** | **Pass 1 — Find root (`$__loop_1`)**:<br>• Line 118: Rust slice bounds check — if `root >= len`, branch to `$__blk_8` → line 141 `unreachable`.<br>• Line 119: Read `$3 = parent[root]` (`ptr.read_i32($0, root << 2)`).<br>• Lines 120–123: If `$3 != root`, set `root = $3` and continue `$__loop_1`. Otherwise fall through with `$2 = root`. |
| **126–139** | **Pass 2 — Path compression (`$__loop_4`)**:<br>• Line 127: Bounds check `if x >= len` → `$__blk_7` → line 139 `unreachable`.<br>• Line 129: Compute element address `$5 = ptr.add($0, x << 2)`, read `next = parent[x]` into `$1`, and check `if root != next`:<br>• Line 131: Overwrite `parent[x] = root` (`ptr.write_i32($5, 0, $2)`).<br>• Lines 132–133: Bounds-check `next < len`; if true, loop `$__loop_4` (now with `$1 = next`), else branch to `$__blk_7` (`unreachable`). |
| **137** | Return `$2` (`root`). |

---

### Lines 143–198: `$fn_unio_LSp` — `Dsu::union(&mut self, a: usize, b: usize) -> bool`
Corresponds to `dsu.rs:45–61`.
- **Params**: `$0` = `&mut self`, `$1` = `a` (overwritten with `ra = find(a)`), `$2` = `b` (overwritten with `rb = find(b)`).
- **Locals**: `$3` = `rank.len` / `rb < parent.len`, `$4` = `rank.ptr`, `$5` = `&mut rank[ra]`, `$6` = `rank[ra]`, `$7` = `ra != rb` (return value `bool` as `i32`), `$8` = `rb << 2` (byte offset), `$9` = `rank[rb]`.

| Lines | Explanation |
| :--- | :--- |
| **151–153** | Three nested trap blocks (`$__blk_17`, `$__blk_16`, `$__blk_15`) corresponding to distinct Rust `panic_bounds_check` sites (lines 193, 195, 197 all trap with `unreachable`). |
| **154** | Calls `$1 = find($0, a)` and `$2 = find($0, b)`. Computes `$7 = (ra != rb)`. If `ra == rb`, skips the `then` body and returns `0` (`false`) at line 191. |
| **156–159** | Load `$4 = rank.ptr` (offset `16`) and `$3 = rank.len` (offset `20`). Bounds-check `ra < rank.len` (line 157), compute `$5 = &rank[ra]` and load `$6 = rank[ra]` (line 158), then bounds-check `rb < rank.len` (line 159). |
| **161** | Load `$9 = rank[rb]` (saving byte offset `$8 = rb << 2`). Compare `rank[ra] >= rank[rb]`: |
| **162–183** | **Branch `rank[ra] >= rank[rb]`**:<br>• Line 163: Check `$3 = (rb < parent.len)` (offset `8`).<br>• **Lines 164–175 (`rank[ra] == rank[rb]`, since `>=` and `<=`)**: if `$3` is true, set `parent[rb] = ra` (line 168), increment `rank[ra] += 1` via `$5` (line 169), and break out of `$__blk_13` (line 170). Else trap (line 173).<br>• **Lines 176–182 (`rank[ra] > rank[rb]`)**: if `$3` is true, set `parent[rb] = ra` (line 178) and break out of `$__blk_13` (line 179). Else trap (line 182). |
| **185–186** | **Branch `rank[ra] < rank[rb]`**: bounds-check `ra < parent.len` (line 185, else trap at `$__blk_15`), then set `parent[ra] = rb` (line 186). |
| **188** | Decrement `self.components` at offset `24` (`components -= 1`). |
| **191** | Return `$7` (`1` = `true` if merged, `0` = `false` if already in same set). |

---

## 4. Line-by-Line Walkthrough of `main.wat`

### Lines 1–8: Static String Data Segments
```wat
1: (module
2:   (data $str_before "before")          ;;  6 bytes
3:   (data $str_merged "merged")          ;;  6 bytes
4:   (data $str_components "components")  ;; 10 bytes
5:   (data $str_same_0_2 "same_0_2")      ;;  8 bytes
6:   (data $str_same_3_7 "same_3_7")      ;;  8 bytes
7:   (data $str_same_0_7 "same_0_7")      ;;  8 bytes
8:   (data $str_after_drop "after_drop")  ;; 10 bytes
```
- Each Rust `&str` literal from `main.rs` becomes its own immutable segmented memory block (7 blocks totaling **56 bytes**). They are materialized on demand via `ptr.data $str_...` and counted in SegMem's live memory stats from startup.

### Lines 9–15: Imports & Export
```wat
9:  (import "host" "trac~3aU" (func $fn_trac_iUK (param ptr i32)))
10: (import "dsu" "new~UIs" (func $fn_new_UIs (param ptr i32)))
11: (import "dsu" "unio~yPK" (func $fn_unio_yPK (param ptr ptr i32) (result i32)))
12: (import "dsu" "comp~JW1" (func $fn_comp_JW1 (param ptr) (result i32)))
13: (import "dsu" "find~QXR" (func $fn_find_QXR (param ptr i32) (result i32)))
14: (import "host" "trac~GTg" (func $fn_trac_Lgl (param ptr i32 i32)))
15: (export "main" (func $fn_main))
```
- Connects `main.wat` directly to `dsu.wat`'s exports (`new~UIs`, `unio~yPK`, `comp~JW1`, `find~QXR`) and the VM's built-in `"host"` functions (`trace_mem_stats`, `trace_i32`).

### Lines 16–70: `$fn_main` — `pub extern "C" fn main() -> i32`
Corresponds to `main.rs:11–41`.

| Lines | Rust Equivalent (`main.rs`) | What the WAT Does |
| :--- | :--- | :--- |
| **27** | Stack locals `edges` + `d` | `$0 = ptr.frame_alloc(84)` — 56 bytes for `edges` (`0..56`) + 28 bytes for `d: Dsu` (`56..84`). |
| **28** | `trace_mem("before");` | Calls `$fn_trac_iUK(ptr.data($str_before), 6)`. At this point: 7 data blocks (56 B) + 1 frame (84 B) = **8 blocks, 140 bytes**. |
| **29** | `let mut d = Dsu::new(8);` | Computes `$1 = ptr.add($0, 56)` (`&mut d`) and calls `$fn_new_UIs($1, 8)`. `dsu.wat` writes the initialized `Dsu` directly into `main.wat`'s stack frame. |
| **30–43** | `let edges = [(0,1), (1,2), (2,0), (3,4), (5,6), (6,7), (4,5)];` | Stores the 14 `i32` values (7 pairs × 8 bytes) at `$0 + 0` through `$0 + 52`. |
| **44** | `let merged = d.union_batch(&edges);` | Calls `$fn_unio_yPK($1, $0, 7)` → returns `$2 = 6` (`(2,0)` is redundant). |
| **45** | `let comps = d.components();` | Calls `$fn_comp_JW1($1)` → returns `$3 = 2` (`{0,1,2}` and `{3,4,5,6,7}`). |
| **46–51** | `d.find(0)`, `find(2)`, `find(3)`, `find(7)`, `find(0)`, `find(7)` | Six cross-module calls to `$fn_find_QXR($1, idx)`, storing roots in `$4..$9`. |
| **52–56** | `trace_i32(...)` × 5 | Calls `$fn_trac_Lgl` for `"merged"` (`$2`), `"components"` (`$3`), `"same_0_2"` (`$4 == $5` → `1`), `"same_3_7"` (`$6 == $7` → `1`), and `"same_0_7"` (`$8 == $9` → `0`). |
| **57–61** | `drop(d.parent)` (implicit at `}`) | Reads `d.parent.cap` at `$0 + 56`; if `!= 0`, calls `ptr.free(ptr.read_ptr($0, 60))` — freeing the 32-byte buffer allocated inside `dsu.wat`! |
| **62–66** | `drop(d.rank)` (implicit at `}`) | Reads `d.rank.cap` at `$0 + 68`; if `!= 0`, calls `ptr.free(ptr.read_ptr($0, 72))` — freeing the second 32-byte buffer. |
| **67** | `trace_mem("after_drop");` | Calls `$fn_trac_iUK(ptr.data($str_after_drop), 10)`. Both `Vec` buffers are freed, so live memory is back to **8 blocks, 140 bytes**. |
| **68–69** | Return `merged * 10 + comps` | `ptr.frame_free($0)` frees `main`'s 84-byte frame, then evaluates `$3 + ($2 * 10) = 2 + 60 = 62`. |

---

## 5. Exact Memory & Output Trace (`expected.txt`)

Every number in `expected.txt` maps 1-to-1 to the allocations and frees in `main.wat` and `dsu.wat`:

| Step | Event | Live Blocks | Live Bytes | Total Allocs | Total Frees | Peak Blocks / Bytes |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: |
| Module load | 7 `(data)` strings in `main.wat` | 7 | 56 | 7 | 0 | 7 / 56 |
| `main.wat:27` | `ptr.frame_alloc(84)` (`edges` + `d`) | 8 | 140 | 8 | 0 | 8 / 140 |
| `main.wat:28` | **`trace_mem("before")`** | **8** | **140** | **8** | **0** | **8 / 140** |
| `dsu.wat:42` | `ptr.frame_alloc(24)` in `Dsu::new` | 9 | 164 | 9 | 0 | 9 / 164 |
| `dsu.wat:53` | `ptr.alloc(32)` for `parent` (`8 × 4` B) | 10 | 196 | 10 | 0 | 10 / 196 |
| `dsu.wat:85` | `ptr.alloc(32)` for `rank` (`8 × 4` B) | **11** | **228** | **11** | 0 | **11 / 228** |
| `dsu.wat:103` | `ptr.frame_free` (24 B) in `Dsu::new` | 10 | 204 | 11 | 1 | 11 / 228 |
| `main.wat:59` | `ptr.free` `d.parent.ptr` (32 B) | 9 | 172 | 11 | 2 | 11 / 228 |
| `main.wat:64` | `ptr.free` `d.rank.ptr` (32 B) | 8 | 140 | 11 | 3 | 11 / 228 |
| `main.wat:67` | **`trace_mem("after_drop")`** | **8** | **140** | **11** | **3** | **11 / 228** |
| `main.wat:68–69` | `ptr.frame_free` (84 B), return **`62`** | 7 | 56 | 11 | 4 | 11 / 228 |

Matching `expected.txt` verbatim:
```text
before: live_blocks=8 live_bytes=140 total_allocs=8 total_frees=0 peak_blocks=8 peak_bytes=140 total_bytes=140
merged: 6
components: 2
same_0_2: 1
same_3_7: 1
same_0_7: 0
after_drop: live_blocks=8 live_bytes=140 total_allocs=11 total_frees=3 peak_blocks=11 peak_bytes=228 total_bytes=228
return: 62
```
