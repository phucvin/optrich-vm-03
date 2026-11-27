# Standard `wasm32` → Optrich VM Transpiler (Option 2 — Deprecated)

> [!WARNING]
> **Deprecated / Archived.** This approach was prototyped and rolled back (preserved in git history through commit `b5cdfc8`). Because standard `wasm32` erases pointers into `i32` offsets inside per-module linear memory, it cannot lower pointers to per-allocation `(handle, i32)` pairs — so idiomatic Rust/C `&[T]` and `&mut T` references cannot compose transparently across modules without wrapper types or copying. `optrich-vm-03` now targets **Option 1: LLVM IR → Optrich WAT** directly in Phase 4 (see [`docs/roadmap.md`](roadmap.md) and [`docs/multi-language-compilation.md`](multi-language-compilation.md)).

Translate standard compiled `wasm32` binary modules (from **C, C++, Rust, Zig, Go / TinyGo**, etc.) into `optrich-vm-03` bytecode / Optrich WAT by hosting each module's linear memory inside a single flat `handle` ("Linear-Memory-in-a-Handle").

---

## 1. Input Pipeline: Binary `.wasm` Decoder + Dual Output

Real toolchains (`clang --target=wasm32`, `rustc --target wasm32-unknown-unknown`, `zig build-exe -target wasm32-freestanding`, `GOOS=wasip1 GOARCH=wasm go build`, `tinygo`) emit **binary `.wasm`**, never WAT. Rather than shelling out to `wasm2wat` (which adds an external dependency and bloats large data sections into text), `optrich-vm-03` implements a **built-in binary `.wasm` decoder** (~400–600 LOC in C++):

* **Binary Decoder (`Wasm32Decoder`):** Parses the 8-byte magic/version header, LEB128 varints, all 12 standard sections (`Type`, `Import`, `Function`, `Table`, `Memory`, `Global`, `Export`, `Start`, `Element`, `DataCount`, `Code`, `Data`), and the optional `name` custom section for readable diagnostics.
* **Dual Output:**
  ```
  .wasm binary ──► Wasm32Decoder ──► Wasm32Transpiler ──┬──► CompiledModule (fast direct path, zero text roundtrip)
                                                        └──► Optrich .wat   (--emit-wat for inspection & golden tests)
  ```
  * **Direct path (`Runtime::instantiateWasm`):** Lowers decoded `wasm32` functions straight into `CompiledModule` bytecode without serializing or re-parsing WAT.
  * **Text path (`optrich --transpile-wasm foo.wasm --emit-wat`):** Pretty-prints equivalent Optrich WAT for debugging, documentation, and golden test verification.

---

## 2. Core Translation Mapping & Spec Semantics

| Standard `wasm32` | Optrich VM 03 Translation |
| :--- | :--- |
| `(memory min max?)` | Module-level `(global $mem (mut handle))` allocated in synthesized `(start $__wasm_init)` |
| `(export "memory" (memory 0))` | `(export "memory" (global $mem))` so host/sibling modules can inspect `$mem` |
| `i32.load offset=K (addr)` | Fused `GlobalMemReadI32($mem, K)` (or `(mem.read_i32 (global.get $mem) ...)` in WAT); **64-bit `uint64_t(addr) + K` bounds check** |
| `i32.store offset=K (addr, val)` | Fused `GlobalMemWriteI32($mem, K)` (64-bit `uint64_t(addr) + K` bounds check) |
| `i64.load{8,16,32}_{s,u}` | `GlobalMemRead{I8,U8,I16,U16,I32}` + `i64.extend_i32_{s,u}` (or `mem.read_*` + extend) |
| `i64.store{8,16,32}` | `i32.wrap_i64` + `GlobalMemWrite{U8,U16,I32}` |
| `memory.size` | `(i32.shr_u (mem.len (global.get $mem)) (i32.const 16))` |
| `memory.grow (delta)` | Non-trapping grow helper (see below): checks `max_pages` & `MemoryStore` cap, returns previous page count or `-1`, zero-fills new pages |
| `memory.copy` / `memory.fill` | `mem.copy` / `mem.fill` on `$mem` |
| `memory.init $d` / `data.drop $d` | Passive `(data $d ...)` handle + dropped-flag check (or nullable `(global $data_d (mut handle))` nulled on `data.drop`) |
| `(table N funcref)` + `elem` | `(global $table_N (mut handle))` storing 4-byte `FuncRef`s, populated in `$__wasm_init` |
| `call_indirect (type $t)` | Load `FuncRef` from `$table_N` at `idx * 4` (OOB traps automatically) + `call_ref (type $t)` (checks non-null & signature match) |
| `table.get/set/size/grow/init/copy/fill`, `elem.drop` | Operations on `$table_N` handle block (4 bytes per element) + passive elem segments |
| `externref` | Optrich `handle` (`ref.null extern` → `handle.null`, `ref.is_null` → `mem.is_null`) |

### Important Spec Invariants
1. **Non-wrapping effective address (`offset=K`):** In standard `wasm32`, `addr + offset` is computed in unbounded/64-bit unsigned arithmetic (`uint64_t(uint32_t(addr)) + uint64_t(K)`), **never wrapping modulo 2³²**. For example, `addr = 0xFFFF_FFF0` with `offset = 32` must trap out-of-bounds rather than wrapping to `16`. Fused `GlobalMemRead*` / `GlobalMemWrite*` opcodes perform this 64-bit check directly in `MemoryStore`.
2. **Non-trapping `memory.grow` with zero-fill:** Standard `memory.grow(delta)` must return the **previous size in 64 KiB pages**, or **`-1`** if growing would exceed the declared `max_pages`, 65536 pages (4 GiB), or `MemoryStore::maxBlockSize`—it must **not** trap. Newly allocated pages must be zero-initialized (`mem.fill` on the newly grown tail if `realloc` leaves capacity uninitialized).
3. **Automatic instantiation via `(start $__wasm_init)`:** Standard Wasm initializes active `data` and `elem` segments before running `(start $fn)`. The transpiler synthesizes a single `$__wasm_init` function that allocates `$mem` (and `$table_N`), copies active `data` segments, writes active `elem` `funcref`s, and finally invokes the module's original `start` function (if any), wiring it as Optrich's `(start $__wasm_init)` so `Runtime::instantiate*` requires no manual init call.

---

## 3. Required VM & Compiler Additions

Before implementing the transpiler, a small set of core Wasm features and performance opcodes should be added to `optrich-vm-03`:

1. **Saturating float-to-int (`0xFC 0x00..0x07`):** `i32.trunc_sat_f32_{s,u}`, `i32.trunc_sat_f64_{s,u}`, `i64.trunc_sat_f32_{s,u}`, `i64.trunc_sat_f64_{s,u}` (emitted by default by Rust and Zig).
2. **Multi-value block parameters & typed blocks:** Extend block/loop/if compilation in `src/compiler.cpp` to support `(param ...)` and `(type $t)` block signatures in addition to `(result ...)`.
3. **Typed `select (result t)`:** Support `select` on `handle` and `funcref` as well as numeric types.
4. **Global imports & extended const initializers:** Support `(import "mod" "field" (global ...))` and `global.get` / constant arithmetic initializers in `wat_parser.cpp`, `compiler.cpp`, and `runtime.cpp`.
5. **Fused `GlobalMemRead*` / `GlobalMemWrite*` superinstructions:**
   * Optrich's 8-byte `Instr { Op op; uint16_t a; uint32_t b; }` fits `a = globalIdx` (`$mem`) and `b = uint32_t offset` (`K`) with zero struct growth.
   * Collapses `(global.get $mem)` + `(i32.add addr K)` + `(mem.read_*/write_*)` from **4 instructions to 1**, eliminates stack traffic, and enforces the 64-bit `uint64_t(addr) + b` bounds check in the VM hot loop.
   * Covers `GlobalMemRead{U8,I8,U16,I16,I32,I64,F32,F64}` and `GlobalMemWrite{U8,U16,I32,I64,F32,F64}`.

---

## 4. Zero-Copy Cross-Module Sharing

Even when a transpiled module uses a single `$mem` handle internally, it can still compose with zero copying across modules in the same `Runtime`:
* **Exporting a buffer:** Module A (e.g., Rust or Go) passes `(global.get $mem, ptr, len)`—a standard `(handle, off, len)` slice—to Module B (e.g., native C or Zig). Module B reads/writes directly into Module A's block without copying.
* **Consuming a foreign buffer:**
  * **Primary (`externref` → `handle`):** Where the frontend supports reference types cleanly (e.g., Clang `-mreference-types` with `__externref_t`), map Wasm `externref` directly to Optrich `handle` and inline imported `"optrich"` `mem.read_*` / `mem.write_*` / `mem.copy` intrinsics.
  * **Companion fallback (for toolchains without ergonomic `externref` params, e.g., stable Rust / Go):** Allow importing `"optrich"` intrinsics backed by a small `i32` handle-table or explicit `"optrich"` `get_self_mem` / `mem_copy_from` host helpers so languages that cannot easily pass `externref` in function signatures still participate in zero-copy sharing.

---

## 5. Runtime Composition Examples

### Example A: `wasm32` Rust Producer → Native `(handle, i32)` C Consumer

A Rust module compiled to `wasm32` passes a slice of its `$mem` directly to a native Optrich C module, which mutates it in place with zero copying (initialized automatically via `(start $__wasm_init)`):

```wat
;; producer.wat (transpiled from wasm32 Rust)
(module
  (import "consumer" "process_in_place"
    (func $process_in_place (param handle i32 i32) (result i32)))

  ;; Rust's linear memory lives in a single flat Optrich block
  (global $mem (mut handle) (handle.null))
  (global $sp  (mut i32)    (i32.const 65536))
  (data $rodata "hello optrich")

  (export "memory" (global $mem))

  (func $__wasm_init
    (global.set $mem (mem.alloc (i32.const 65536)))
    (mem.copy
      (global.get $mem) (i32.const 1024)
      (mem.data $rodata) (i32.const 0)
      (i32.const 13))
  )
  (start $__wasm_init)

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

## 6. Function Pointers & Closures (Intra-Module & Cross-Module)

### Intra-Module Function Pointers & Closures (Automatic)
In standard `wasm32`, function pointers are `i32` indices into the module's `__indirect_function_table` (`(table N funcref)`), and closures in C/C++, Rust (`impl Fn`, `&dyn Fn`, `Box<dyn Fn>`), Zig, and Go lower to captured structs/vtables in linear memory paired with `i32` function indices invoked via `call_indirect`.

When transpiled to `optrich-vm-03`:
* `(table N funcref)` becomes `(global $table_0 (mut handle))` (`N * 4` bytes storing 4-byte global `FuncRef`s, `0` = null), populated from active `elem` segments inside `$__wasm_init`.
* `call_indirect (type $sig) (args..., idx)` lowers to a bounds-checked `mem.read_func` on `$table_0` at `idx << 2` followed by `(call_ref (type $sig) ...)`, which traps on OOB, null, or signature mismatch.
* Because all vtables, closure environments, and `i32` table indices stay inside `$mem` and `$table_0`, **all intra-module function pointers and closures work unchanged**.

### Cross-Module Function Pointers & Closures (`"optrich"` Intrinsics)
A standard `wasm32` `i32` function pointer is module-local (it only indexes the producer's `$table_0`). To pass portable callbacks or stateful closures across modules with zero copying, the transpiler lowers two `"optrich"` intrinsics:

| Imported `"optrich"` Intrinsic | Transpiler Inlines To (Optrich WAT) |
| :--- | :--- |
| `optrich.fn_to_funcref(fp_idx: i32) -> funcref` | Bounds-checked `(mem.read_func (global.get $table_0) (i32.shl fp_idx 2))` |
| `optrich.call_ref(args..., cb: funcref) -> res` | `(call_ref (type $sig) args... cb)` *(for `wasm32` consumers without native `call_ref`)* |

#### Example: C `wasm32` Stateful Closure → Native Optrich (or `wasm32`) Consumer

**1. C source (`producer.c`, compiled with `clang --target=wasm32`):**
```c
#include <stdint.h>

typedef __externref_t optrich_funcref_t;

__attribute__((import_module("optrich"), import_name("fn_to_funcref")))
optrich_funcref_t optrich_fn_to_funcref(int32_t (*fn)(void*, int32_t));

__attribute__((import_module("runner"), import_name("apply_twice")))
int32_t runner_apply_twice(optrich_funcref_t cb, void* ctx, int32_t x);

typedef struct { int32_t bias; } AdderCtx;

static int32_t add_with_bias(void* raw_ctx, int32_t x) {
    return x + ((AdderCtx*)raw_ctx)->bias;
}

int32_t run(int32_t bias, int32_t x) {
    AdderCtx ctx = { .bias = bias };
    optrich_funcref_t cb = optrich_fn_to_funcref(add_with_bias);
    return runner_apply_twice(cb, &ctx, x);
}
```

**2. Transpiled Optrich WAT (`producer.optrich.wat`):**
```wat
(module
  (import "runner" "apply_twice"
    (func $apply_twice (param funcref i32 i32) (result i32)))

  (global $mem     (mut handle) (handle.null))
  (global $table_0 (mut handle) (handle.null))
  (global $sp      (mut i32)    (i32.const 65536))

  (func $__wasm_init
    (global.set $mem (mem.alloc (i32.const 65536)))
    (global.set $table_0 (mem.alloc (i32.const 8)))
    (mem.write_func (global.get $table_0) (i32.const 4) (ref.func $add_with_bias))
  )
  (start $__wasm_init)

  ;; Reads captured `ctx->bias` from producer's own `$mem` when invoked via call_ref
  (func $add_with_bias (param $ctx i32) (param $x i32) (result i32)
    (i32.add (local.get $x) (mem.read_i32 (global.get $mem) (local.get $ctx)))
  )

  (func (export "run") (param $bias i32) (param $x i32) (result i32)
    (local $ctx i32)
    (local.set $ctx (i32.sub (global.get $sp) (i32.const 16)))
    (global.set $sp (local.get $ctx))
    (mem.write_i32 (global.get $mem) (local.get $ctx) (local.get $bias))

    ;; Inlined from `optrich.fn_to_funcref(1)` -> runtime-global FuncRef
    (call $apply_twice
      (mem.read_func (global.get $table_0) (i32.shl (i32.const 1) (i32.const 2)))
      (local.get $ctx)
      (local.get $x))
  )
)
```

**3. Consumer (`runner.wat` — native Optrich WAT, or transpiled from `wasm32` using `optrich.call_ref`):**
```wat
(module
  (type $cb_sig (func (param i32 i32) (result i32)))

  (func (export "apply_twice")
    (param $cb funcref) (param $ctx i32) (param $x i32) (result i32)
    (local $tmp i32)
    (local.set $tmp
      (call_ref (type $cb_sig) (local.get $ctx) (local.get $x) (local.get $cb)))
    (call_ref (type $cb_sig) (local.get $ctx) (local.get $tmp) (local.get $cb))
  )
)
```

When `runner` executes `call_ref`, `Runtime` switches the active `LinkedInstance*` to `producer`, so `$add_with_bias` automatically sees `producer`'s `$mem` and reads `ctx->bias` with zero copying. For **Rust closures** (`Fn`/`FnMut`), a tiny generic trampoline `extern "C" fn call_fn<F: Fn(i32) -> i32>(ctx: *const F, x: i32) -> i32` works identically without any transpiler knowledge of Rust's vtable layout. For uniform interop with native `(handle, i32)` modules that also inspect the context, closures can be passed or stored as the 12-byte tuple `(funcref, handle, i32)`.

---

## 7. Lifetime & Growth Invariants

* **`memory.grow` stays safe across modules:** `mem.realloc` updates `blocks_[id].data` in place behind the same 4-byte `HandleId`, so other modules holding a `$mem` handle never see a dangling host pointer even after `memory.grow`.
* **Guest-level pinning:** The `wasm32` module's internal allocator (Rust allocator, `dlmalloc`, or Go's GC) does not know another module is reading `(h, off, len)`, so the producer must keep the slice alive/pinned for the duration of the cross-module borrow (synchronous call or explicit `release(ptr)`).

---

## 8. Comparison with the Wasm Multi-Memory Proposal

This transpiler design is spiritually similar to Wasm Multi-Memory (both allow accessing multiple byte buffers and direct `memory.copy`/`mem.copy` between them without host bounce buffers), but `optrich-vm-03` handles are **strictly more dynamic**:

| Dimension | Wasm Multi-Memory Proposal | Optrich `wasm32` Transpiler (`handle`-backed `$mem`) |
| :--- | :--- | :--- |
| **Memory identity** | Static immediate index baked into instructions (`i32.load 0`, `i32.load 1`, `memory.copy 0 1`) | First-class runtime value (`handle` passed on the stack, in locals, or stored in structs) |
| **Dynamic dispatch** | Cannot pass a memory as a function parameter or choose a memory at runtime | One function `process(h, off, len)` works on *any* caller's `$mem` or native C `mem.alloc` block |
| **Cross-module wiring** | Fixed at link/instantiation time (`(import "modA" "memory" (memory 1))`) | Arbitrary runtime fan-in/fan-out across N producers (Rust, Go, Zig, C) |
| **Granularity & lifecycle** | 64 KiB page-aligned linear memories; cannot be dynamically allocated/freed by guests | Byte-granular flat blocks (`mem.alloc`/`mem.realloc`/`mem.free`) coexisting with native C allocations |

If an input `wasm32` module *does* use Wasm Multi-Memory (`(memory 0)`, `(memory 1)`, ...), the transpiler handles it trivially by emitting one `(global $mem_N (mut handle))` per declared memory.

---

## 9. Tradeoffs & Open Questions

### Tradeoffs
* **Pros:** Small implementation (~400–600 LOC binary decoder + ~500–800 LOC transpiler); immediately unlocks **Rust (`wasm32-unknown-unknown`), C/C++ (`clang --target=wasm32`), Zig (`wasm32-freestanding`), Swift, MoonBit, AssemblyScript** (and later Go/TinyGo with WASI).
* **Cons:** Allocations *within* a single transpiled module share one `$mem` block (losing per-allocation `MemoryStore` bounds/UAF detection inside that module), and foreign `handle`s require helper intrinsics rather than transparent native `*T` dereferencing.

### Open Questions to Validate During Phase 4
1. **Interop ergonomics with native `(handle, i32)` modules:** How cleanly can a transpiled `wasm32` module and a native `(handle, i32)` module share structs, slices, and `funcref` callbacks inside the same `Runtime`?
2. **`externref` → `handle` ABI:** How well do Rust, Zig, and Clang (`-mreference-types`) emit `externref` parameters/returns vs. the companion `"optrich"` intrinsic fallback?
3. **Performance:** Measure interpreter speed before vs. after `GlobalMemRead*` / `GlobalMemWrite*` fusion on compute- and memory-heavy `wasm32` benchmarks.
4. **Realloc stability:** Verify that cross-module `(h, off, len)` borrows stay valid and trap-free when `memory.grow` triggers `mem.realloc` on `$mem`.

---

## 10. Deferred / Future: Minimal WASI Preview 1 Support

> [!IMPORTANT]
> **Deferred — requires explicit confirmation before implementing.** Core Phase 4 focuses on freestanding / `wasm32-unknown-unknown` modules first (C/C++, Rust, Zig) with zero WASI surface.

When ready to run full **Go (`GOOS=wasip1 GOARCH=wasm`)**, **Rust (`wasm32-wasip1`)**, or **TinyGo** modules that depend on `wasi_snapshot_preview1`:

* **Minimal host shim (~8–10 functions):** `fd_write`, `proc_exit`, `clock_time_get`, `random_get`, `args_sizes_get`, `args_get`, `environ_sizes_get`, `environ_get`, `poll_oneoff` (and stubbed `fd_close`/`fd_fdstat_get`/`fd_prestat_get` as needed).
* **Caller `$mem` handle wiring:** Standard WASI host calls pass linear-memory byte offsets (`iovs_ptr`, `nwritten_ptr`) and expect the host to read/write the **calling module's** linear memory. Because `HostFunc` only receives `(MemoryStore&, args)`, two clean options exist:
  1. **Transpiler rewrite (recommended):** Rewrite calls to `wasi_snapshot_preview1` imports to prepend `(global.get $mem)` as a leading `handle` argument, keeping `Runtime` stateless and multi-instance safe.
  2. **Per-instance host shim:** Bind WASI host closures per `LinkedInstance` that look up the instance's exported `"memory"` global handle.
