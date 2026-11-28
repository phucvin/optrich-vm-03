# Native C-ABI & `(handle, i32)` Lowering to Optrich VM 03 WAT *(Historical — Phase 3 Reference)*

> [!NOTE]
> **Historical Document:** This early design note describes the hand-written Phase 3 WAT C-ABI and an earlier C-only compiler sketch. It has been **superseded by [`docs/llvm-ir-backend.md`](llvm-ir-backend.md)**, which documents the implemented Phase 4 LLVM IR → Optrich WAT / `.wasm` backend. Key differences in the implemented Phase 4 ABI:
> * In-memory pointers are stored little-endian as `[off: u32, handle: u32]` (bit-identical to `ptrtoint` `(handle << 32) | off`).
> * Opaque `ptr` function pointers are 8-byte `(handle.null, funcref_id)` pairs (rather than 4-byte `funcref`s).
> * Static `alloca` stack frames use the LIFO stack-frame arena (`mem.frame_alloc` / `mem.frame_free`).

---

## 1. Pointer Representation: `(handle, i32 offset)` Pairs

Every C pointer `T*` lowers to a pair of VM values:
* `h: handle` (4-byte block ID)
* `off: i32` (4-byte byte offset within `h`)

In memory (structs, arrays of pointers, globals), a pointer occupies **8 bytes** (`[handle: u32 | off: i32]`)—matching native 64-bit C (`sizeof(void*) == 8`).

### Pointer Operations

| C Expression | Lowered Optrich WAT |
| :--- | :--- |
| `NULL` | `(handle.null)` and `(i32.const 0)` |
| `*p` (`int *p`) | `(mem.read_i32 (local.get $p_h) (local.get $p_off))` |
| `p[i]` (`int *p`) | `(mem.read_i32 (local.get $p_h) (i32.add (local.get $p_off) (i32.mul (local.get $i) (i32.const 4))))` |
| `p++` (`int *p`) | `(local.set $p_off (i32.add (local.get $p_off) (i32.const 4)))` |
| `p--` / `p[-1]` | `(local.set $p_off (i32.sub (local.get $p_off) (i32.const 4)))` |
| `p1 == p2` | `(i32.and (mem.eq $p1_h $p2_h) (i32.eq $p1_off $p2_off))` |
| `p1 - p2` (`int *`) | `(i32.div_s (i32.sub $p1_off $p2_off) (i32.const 4))` |
| `p1 < p2` | `(i32.lt_u $p1_off $p2_off)` *(within the same block)* |
| `(T*)q` / `void*` | Zero-cost—same `(handle, i32)` pair |

Because `p_off` is an ordinary `i32` local, tight pointer-increment loops stay fast and benefit directly from interpreter superinstructions (`LocalIncI32`, `LocalMemReadI32`, etc.).

---

## 2. Structs, Unions, `sizeof`, and `memcpy`

Because blocks are flat byte buffers with no Split Blocks and no side tags:
* **Structs & unions** use standard C byte layout (natural alignment; pointers are 8 bytes aligned to 4 or 8 bytes; function pointers are 4 bytes).
* **`sizeof(T)`** and **`offsetof(S, field)`** are compile-time `i32` constants.
* **Nested structs & arrays of structs** live inline in the same block; taking `&s.field` or `&arr[i]` simply returns `(s_h, s_off + field_offset)` with zero allocation.
* **`memcpy` / `memmove`** lower directly to `mem.copy(dst_h, dst_off, src_h, src_off, len)`—including structs containing pointers and function pointers.
* **`memset`** lowers directly to `mem.fill(dst_h, dst_off, val, len)`.
* **`memcmp`** lowers directly to `mem.cmp(a_h, a_off, b_h, b_off, len)`.

---

## 3. Dynamic Memory (`malloc`, `calloc`, `realloc`, `free`)

| C Standard Call | Lowered Optrich WAT |
| :--- | :--- |
| `malloc(n)` / `calloc(cnt, sz)` | `(mem.alloc n)` paired with offset `0` *(already zero-initialized)* |
| `free(p)` | `(if (i32.eqz (mem.is_null $p_h)) (then (mem.free $p_h)))` |
| `realloc(p, n)` | If `p_h == 0`, `mem.alloc(n)`; else `(mem.realloc $p_h n)` paired with offset `0` |

---

## 4. Address-Taken Locals (`&x`) and Stack Arrays (`char buf[64]`)

Ordinary scalar locals (`int i; double x;`) stay as fast VM locals (`local.get` / `local.set`).

For any function that has address-taken locals (`&x`) or stack-allocated aggregates (`struct S s; char buf[64];`):
* The compiler packs all such locals in the function into a **single per-function frame block**:
  * On function entry: `(local.set $frame (mem.alloc <frame_size>))`
  * `&x` evaluates to `($frame, <offset_of_x>)`
  * Before every `return`: `(mem.free (local.get $frame))`
* *(Future optimization: replace per-function `mem.alloc`/`mem.free` with a fast bump-allocated frame arena when needed.)*

---

## 5. Function Pointers & Multi-Module Composition

* **Function pointers (`int (*fn)(int, int)`):** Lower directly to a 4-byte `funcref`.
  * Taking `&foo` emits `(ref.func $foo)`.
  * Storing/loading in a struct emits `mem.write_func` / `mem.read_func`.
  * Calling `fn(a, b)` emits `(call_ref (type $sig) ...)`.
* **Static globals & string literals:** Emit `(data $str "hello\0")` blocks initialized at module instantiation; a string literal evaluates to `((mem.data $str), 0)`.
* **Cross-module runtime composition:**
  * A C module exports functions and imports functions from other modules by name.
  * Passing a buffer across modules simply passes `(buf_h, buf_off, buf_len)`—zero copy, zero marshaling, and works identically whether the buffer came from `malloc`, a static `(data ...)` block, or a caller's stack frame block.
