# Standard `wasm32` → Optrich WAT Transpiler (Option 2)

> **Phase 4 — Implemented & Tested First.** Part of the multi-language compilation strategy in [`docs/multi-language-compilation.md`](multi-language-compilation.md) (followed by **Option 1: LLVM IR → Optrich WAT** in Phase 5).

Translate standard compiled `wasm32` modules (from **C, C++, Rust, Zig, Go / TinyGo**, etc.) into `optrich-vm-03` WAT by hosting each module's linear memory inside a single flat `handle` ("Linear-Memory-in-a-Handle").

---

## 1. Core Translation Mapping

| Standard `wasm32` | Optrich VM 03 Translation |
| :--- | :--- |
| `(memory 1)` | Module-level `(global $mem (mut handle))` initialized via `mem.alloc` |
| `i32.load offset=K (addr)` | `(mem.read_i32 (global.get $mem) (i32.add addr K))` |
| `i32.store offset=K (addr, val)` | `(mem.write_i32 (global.get $mem) (i32.add addr K) val)` |
| `memory.grow (delta)` | `mem.realloc` on `$mem` by `delta * 65536` |
| `memory.size` | `mem.len($mem) / 65536` |
| `memory.copy` / `memory.fill` | `mem.copy` / `mem.fill` on `$mem` |
| `call_indirect` | `handle` table storing `funcref`s + `call_ref` |

---

## 2. Zero-Copy Cross-Module Sharing

Even when a transpiled module uses a single `$mem` handle internally, it can still compose with zero copying across modules in the same `Runtime`:
* **Exporting a buffer:** Module A (e.g., Rust or Go) passes `(global.get $mem, ptr, len)`—a standard `(handle, off, len)` slice—to Module B (e.g., native C or Zig). Module B reads/writes directly into Module A's block without copying.
* **Consuming a foreign buffer:** Map Wasm `externref` to Optrich `handle` and inline imported `"optrich"` `mem.read_*` / `mem.write_*` / `mem.copy` intrinsics so a transpiled `wasm32` module can operate on another module's `handle` directly.

---

## 3. Runtime Composition Examples

### Example A: `wasm32` Rust Producer → Native `(handle, i32)` C Consumer

A Rust module compiled to `wasm32` passes a slice of its `$mem` directly to a native Optrich C module, which mutates it in place with zero copying:

```wat
;; producer.wat (transpiled from wasm32 Rust)
(module
  (import "consumer" "process_in_place"
    (func $process_in_place (param handle i32 i32) (result i32)))

  ;; Rust's linear memory lives in a single flat Optrich block
  (global $mem (mut handle) (handle.null))
  (global $sp  (mut i32)    (i32.const 65536))
  (data $rodata "hello optrich")

  (func (export "_start_init")
    (global.set $mem (mem.alloc (i32.const 65536)))
    (mem.copy
      (global.get $mem) (i32.const 1024)
      (mem.data $rodata) (i32.const 0)
      (i32.const 13))
  )

  (func (export "run") (result i32)
    (local $ptr i32)
    (local.set $ptr (i32.sub (global.get $sp) (i32.const 16)))
    (global.set $sp (local.get $ptr))

    (mem.copy
      (global.get $mem) (local.get $ptr)
      (global.get $mem) (i32.const 1024)
      (i32.const 13))

    ;; Zero-copy cross-module call: pass ($mem, $ptr, 13) directly
    (call $process_in_place
      (global.get $mem)
      (local.get $ptr)
      (i32.const 13))
  )
)
```

```wat
;; consumer.wat (native Optrich C — agnostic to whether buf_h came from C or wasm32)
(module
  (func (export "process_in_place")
    (param $buf_h handle) (param $buf_off i32) (param $buf_len i32) (result i32)
    (local $i i32) (local $sum i32) (local $c i32) (local $pos i32)

    (block $done
      (loop $loop
        (br_if $done (i32.ge_u (local.get $i) (local.get $buf_len)))
        (local.set $pos (i32.add (local.get $buf_off) (local.get $i)))

        ;; Direct read/write into Rust's $mem block — zero copy, host-safe
        (local.set $c (mem.read_u8 (local.get $buf_h) (local.get $pos)))
        (if (i32.and (i32.ge_u (local.get $c) (i32.const 97))
                     (i32.le_u (local.get $c) (i32.const 122)))
          (then
            (local.set $c (i32.sub (local.get $c) (i32.const 32)))
            (mem.write_u8 (local.get $buf_h) (local.get $pos) (local.get $c))
          )
        )

        (local.set $sum (i32.add (local.get $sum) (local.get $c)))
        (local.set $i   (i32.add (local.get $i)   (i32.const 1)))
        (br $loop)
      )
    )
    (local.get $sum)
  )
)
```

### Example B: `wasm32` Module → `wasm32` Module via `externref` → `handle` Intrinsics

When the consumer is also a transpiled `wasm32` module (e.g., Zig or Rust), it declares foreign handles as `externref` and imports thin `"optrich"` intrinsics that the transpiler inlines directly into `mem.read_*` / `mem.write_*` / `mem.copy`:

```wat
;; zig_consumer.wat (transpiled from wasm32; externref lowered to handle, intrinsics inlined)
(module
  (global $mem (mut handle) (handle.null))

  (func (export "count_newlines")
    (param $src_h handle) (param $src_off i32) (param $len i32) (result i32)
    (local $count i32) (local $i i32)

    (block $done
      (loop $loop
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        ;; Inlined directly from `extern "optrich" fn mem_read_u8(h, off)`
        (if (i32.eq
              (mem.read_u8 (local.get $src_h) (i32.add (local.get $src_off) (local.get $i)))
              (i32.const 10))
          (then
            (local.set $count (i32.add (local.get $count) (i32.const 1)))
          )
        )
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $loop)
      )
    )
    (local.get $count)
  )
)
```

When a `wasm32` consumer does need a sub-slice inside its own linear memory (e.g., for `serde_json` or Go's `encoding/json`), `mem_copy_from` inlines to a direct handle-to-handle `mem.copy` with no host bounce buffer:

```wat
(mem.copy
  (global.get $mem) (local.get $dst_local_off)
  (local.get $src_h) (local.get $src_off)
  (local.get $len))
```

### Example C: Streaming Callbacks with `funcref` + `call_ref`

A `wasm32` producer can stream slices of its `$mem` directly to a `funcref` callback provided by another module:

```wat
(module
  (type $on_chunk_sig (func (param handle i32 i32)))
  (global $mem (mut handle) (handle.null))

  (func (export "parse_lines")
    (param $buf_ptr i32) (param $buf_len i32) (param $on_line funcref)
    (local $line_start i32) (local $line_len i32)
    ;; ... locate each line inside $mem ...

    ;; Direct cross-module callback with zero copy
    (call_ref (type $on_chunk_sig)
      (global.get $mem)
      (local.get $line_start)
      (local.get $line_len)
      (local.get $on_line))
  )
)
```

---

## 4. Lifetime & Growth Invariants

* **`memory.grow` stays safe across modules:** `mem.realloc` updates `blocks_[id].data` in place behind the same 4-byte `HandleId`, so other modules holding a `$mem` handle never see a dangling host pointer even after `memory.grow`.
* **Guest-level pinning:** The `wasm32` module's internal allocator (Rust allocator, `dlmalloc`, or Go's GC) does not know another module is reading `(h, off, len)`, so the producer must keep the slice alive/pinned for the duration of the cross-module borrow (synchronous call or explicit `release(ptr)`).

---

## 5. Comparison with the Wasm Multi-Memory Proposal

This transpiler design is spiritually similar to Wasm Multi-Memory (both allow accessing multiple byte buffers and direct `memory.copy`/`mem.copy` between them without host bounce buffers), but `optrich-vm-03` handles are **strictly more dynamic**:

| Dimension | Wasm Multi-Memory Proposal | Optrich `wasm32` Transpiler (`handle`-backed `$mem`) |
| :--- | :--- | :--- |
| **Memory identity** | Static immediate index baked into instructions (`i32.load 0`, `i32.load 1`, `memory.copy 0 1`) | First-class runtime value (`handle` passed on the stack, in locals, or stored in structs) |
| **Dynamic dispatch** | Cannot pass a memory as a function parameter or choose a memory at runtime | One function `process(h, off, len)` works on *any* caller's `$mem` or native C `mem.alloc` block |
| **Cross-module wiring** | Fixed at link/instantiation time (`(import "modA" "memory" (memory 1))`) | Arbitrary runtime fan-in/fan-out across N producers (Rust, Go, Zig, C) |
| **Granularity & lifecycle** | 64 KiB page-aligned linear memories; cannot be dynamically allocated/freed by guests | Byte-granular flat blocks (`mem.alloc`/`mem.realloc`/`mem.free`) coexisting with native C allocations |

If an input `wasm32` module *does* use Wasm Multi-Memory (`(memory 0)`, `(memory 1)`, ...), the transpiler handles it trivially by emitting one `(global $mem_N (mut handle))` per declared memory.

---

## 6. Tradeoffs & Open Questions

### Tradeoffs
* **Pros:** Very small implementation (~500–1,000 LOC); immediately unlocks **Rust, C++, Zig, full Go (`GOOS=wasip1`), TinyGo, Swift, MoonBit, AssemblyScript** with standard libraries and Go's GC/goroutines working out of the box inside `$mem`.
* **Cons:** Allocations *within* a single transpiled module share one `$mem` block (losing per-allocation `MemoryStore` bounds/UAF detection inside that module), and foreign `handle`s require helper intrinsics rather than transparent native `*T` dereferencing.

### Open Questions to Validate During Phase 4
1. **Interop ergonomics with native `(handle, i32)` modules:** How cleanly can a transpiled `wasm32` module and a native `(handle, i32)` module share structs, slices, and `funcref` callbacks inside the same `Runtime`?
2. **`externref` → `handle` ABI:** How well do Rust, Zig, Clang (`-mreference-types`), and TinyGo emit `externref` parameters/returns without awkward wrappers?
3. **Performance:** What is the interpreter overhead of `(global.get $mem)` + `(i32.add addr K)` on every load/store, and can superinstructions (e.g., `GlobalMemReadI32`) make it competitive?
4. **Minimal host/WASI surface:** What small subset of imports (if any) is needed for Rust `no_std`/`alloc`, Zig `wasm32-freestanding`, and TinyGo/Go modules?
5. **Realloc stability:** Verify whether any offset/aliasing assumptions break across modules when `memory.grow` triggers `mem.realloc` on `$mem`.
