# Compiling Static-Typed Languages to Optrich VM 03

Architecture and roadmap notes for compiling static-typed languages (**C, C++, Rust, Zig, Go**, etc.) to `optrich-vm-03` WAT/bytecode.

> **Current Plan (Supersedes the Old Custom C Compiler):**
> The original Phase 4 plan for a standalone custom C-to-Optrich-WAT compiler is now an **old/superseded option**. Instead, `optrich-vm-03` adopts a two-phase multi-language strategy:
> 1. **Phase 4 (Implemented & Tested First) — Option 2 (`wasm32` → Optrich WAT translator):** A small, pragmatic translator that unlocks C, C++, Rust, Zig, and full Go (with GC) immediately while supporting zero-copy cross-module buffer sharing.
> 2. **Phase 5 (Long-Term Solution) — Option 1 (LLVM IR → Optrich WAT):** A unified native `(handle, i32)` backend giving per-allocation flat blocks across C, C++, Rust, Zig, and TinyGo.

---

## Architectural Context

Because `optrich-vm-03` replaces standard WebAssembly linear memory with a **flat-block `MemoryStore`**, **4-byte `handle`s**, **8-byte `(handle, i32)` fat pointers**, and **`funcref` / `call_ref`** (with no GC), off-the-shelf `wasm32` toolchains cannot emit Optrich WAT directly.

One key design property of `optrich-vm-03` simplifies multi-language lowering considerably: because handles are **4-byte forgeable IDs with no side tags** (host safety is enforced by `MemoryStore`), a `(handle, i32)` pointer is simply **64 bits** (`(u64(handle) << 32) | u64(u32(offset))`).

---

## Option 1: LLVM IR → Optrich WAT *(Phase 5 — Long-Term Solution)*

Most static-typed systems languages share **LLVM IR** as an output format:
* **C / C++:** `clang -emit-llvm` / `clang++ -emit-llvm`
* **Rust:** `rustc --emit=llvm-ir`
* **Zig:** `zig build-exe -femit-llvm-ir`
* **Go (via TinyGo):** `tinygo` uses LLVM (with `-gc=leaking` / custom allocator and `-scheduler=none`)
* Plus Swift, Odin, LDC (D), Crystal, etc.

### Lowering Sketch

| LLVM IR Construct | Optrich VM 03 Lowering |
| :--- | :--- |
| `ptr` (opaque pointer) | `(handle, i32)` pair (8 bytes in structs, matching 64-bit targets) |
| `alloca` | Per-function frame block (`mem.alloc` on entry, `mem.free` on return; same as `c-lowering.md` §4) |
| `getelementptr` (GEP) | Offset arithmetic on the `i32` component; preserves `handle` |
| `load` / `store` | `mem.read_*` / `mem.write_*` |
| `llvm.memcpy` / `memmove` / `memset` | `mem.copy` / `mem.fill` |
| `malloc` / `free` / `realloc` | `mem.alloc` / `mem.free` / `mem.realloc` |
| Globals & string constants | `(data $name ...)` + `mem.data` |
| Indirect calls | `funcref` + `call_ref` |
| `ptrtoint` / `inttoptr` | 64-bit packing `(i64(handle) << 32) \| u32(off)` using zero-cost `handle.to_i32` / `handle.from_i32` opcodes (still 100% host-safe) |

### Tradeoffs
* **Pros:** One backend delivers true per-allocation `(handle, i32)` memory across C, C++, Rust, Zig, and TinyGo. Low-bit pointer tagging (Rust enum niches, `uintptr_t` bit-packing) works cleanly because `offset` occupies the low 32 bits of the packed `i64`.
* **Cons:** Medium-high engineering effort to cover LLVM's full instruction/intrinsic surface and runtime/libc stubs.

---

## Option 2: Standard `wasm32` → Optrich WAT Translator *(Phase 4 — Implemented & Tested First)*

Translate standard compiled `wasm32` modules into Optrich WAT by hosting each module's linear memory inside a single `handle` ("Linear-Memory-in-a-Handle"):

| Standard `wasm32` | Optrich VM 03 Translation |
| :--- | :--- |
| `(memory 1)` | Module-level `(global $mem (mut handle))` initialized via `mem.alloc` |
| `i32.load offset=K (addr)` | `(mem.read_i32 (global.get $mem) (i32.add addr K))` |
| `i32.store offset=K (addr, val)` | `(mem.write_i32 (global.get $mem) (i32.add addr K) val)` |
| `memory.grow (delta)` | `mem.realloc` on `$mem` by `delta * 65536` |
| `memory.size` | `mem.len($mem) / 65536` |
| `memory.copy` / `memory.fill` | `mem.copy` / `mem.fill` on `$mem` |
| `call_indirect` | `handle` table storing `funcref`s + `call_ref` |

### Zero-Copy Cross-Module Sharing
Even when a module uses a single `$mem` handle internally, it can still compose with zero copying across modules:
* **Exporting a buffer:** Module A (e.g., Rust or Go) passes `(global.get $mem, ptr, len)`—a standard `(handle, off, len)` slice—to Module B (e.g., native C or Zig). Module B reads/writes directly into Module A's block without copying.
* **Consuming a foreign buffer:** Map Wasm `externref` to Optrich `handle` and inline imported `mem.read_*` / `mem.write_*` / `mem.copy` intrinsics so a translated `wasm32` module can operate on another module's `handle` directly.

### Runtime Composition Examples (Option 2)

#### Example A: `wasm32` Rust Producer → Native `(handle, i32)` C Consumer

A Rust module compiled to `wasm32` passes a slice of its `$mem` directly to a native Optrich C module, which mutates it in place with zero copying:

```wat
;; producer.wat (translated from wasm32 Rust)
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

#### Example B: `wasm32` Module → `wasm32` Module via `externref` → `handle` Intrinsics

When the consumer is also a translated `wasm32` module (e.g., Zig or Rust), it declares foreign handles as `externref` and imports thin `"optrich"` intrinsics that the translator inlines directly into `mem.read_*` / `mem.write_*` / `mem.copy`:

```wat
;; zig_consumer.wat (translated from wasm32; externref lowered to handle, intrinsics inlined)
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

#### Example C: Streaming Callbacks with `funcref` + `call_ref`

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

#### Lifetime & Growth Invariants
* **`memory.grow` stays safe across modules:** `mem.realloc` updates `blocks_[id].data` in place behind the same 4-byte `HandleId`, so other modules holding a `$mem` handle never see a dangling host pointer even after `memory.grow`.
* **Guest-level pinning:** The `wasm32` module's internal allocator (Rust allocator, `dlmalloc`, or Go's GC) does not know another module is reading `(h, off, len)`, so the producer must keep the slice alive/pinned for the duration of the cross-module borrow (synchronous call or explicit `release(ptr)`).

#### Comparison with the Wasm Multi-Memory Proposal
Option 2 is spiritually similar to Wasm Multi-Memory (both allow accessing multiple byte buffers and direct `memory.copy`/`mem.copy` between them without host bounce buffers), but `optrich-vm-03` handles are **strictly more dynamic**:

| Dimension | Wasm Multi-Memory Proposal | Optrich Option 2 (`handle`-backed `$mem`) |
| :--- | :--- | :--- |
| **Memory identity** | Static immediate index baked into instructions (`i32.load 0`, `i32.load 1`, `memory.copy 0 1`) | First-class runtime value (`handle` passed on the stack, in locals, or stored in structs) |
| **Dynamic dispatch** | Cannot pass a memory as a function parameter or choose a memory at runtime | One function `process(h, off, len)` works on *any* caller's `$mem` or native C `mem.alloc` block |
| **Cross-module wiring** | Fixed at link/instantiation time (`(import "modA" "memory" (memory 1))`) | Arbitrary runtime fan-in/fan-out across N producers (Rust, Go, Zig, C) |
| **Granularity & lifecycle** | 64 KiB page-aligned linear memories; cannot be dynamically allocated/freed by guests | Byte-granular flat blocks (`mem.alloc`/`mem.realloc`/`mem.free`) coexisting with native C allocations |

If an input `wasm32` module *does* use Wasm Multi-Memory (`(memory 0)`, `(memory 1)`, ...), Option 2 translates it trivially by emitting one `(global $mem_N (mut handle))` per declared memory.

### Tradeoffs
* **Pros:** Very small implementation (~500–1,000 LOC); immediately unlocks **Rust, C++, Zig, full Go (`GOOS=wasip1`), TinyGo, Swift, MoonBit, AssemblyScript** with standard libraries and Go's GC/goroutines working out of the box inside `$mem`.
* **Cons:** Allocations *within* a single translated module share one `$mem` block (losing per-allocation `MemoryStore` bounds/UAF detection inside that module), and foreign `handle`s require helper intrinsics rather than transparent native `*T` dereferencing.

### Questions for a Closer Look
1. **Interop ergonomics with native `(handle, i32)` modules:** How cleanly can a translated `wasm32` module and a native C-compiled `(handle, i32)` module share structs, slices, and `funcref` callbacks inside the same `Runtime`?
2. **`externref` → `handle` ABI:** How well do Rust, Zig, Clang (`-mreference-types`), and TinyGo emit `externref` parameters/returns without awkward wrappers?
3. **Performance:** What is the interpreter overhead of `(global.get $mem)` + `(i32.add addr K)` on every load/store, and can superinstructions (e.g., `GlobalMemReadI32`) make it competitive?
4. **Minimal host/WASI surface:** What small subset of imports (if any) is needed for Rust `no_std`/`alloc`, Zig `wasm32-freestanding`, and TinyGo/Go modules?
5. **Realloc stability:** Since `mem.realloc` updates `Block::data` in place behind the same `HandleId`, `$mem` handles shared with other modules stay valid even after `memory.grow`—verify whether any offset/aliasing assumptions break across modules.

---

## Other Options Considered

### Option 3: Custom C Compiler / Compile-to-C *(Old / Superseded Option)*
The original Phase 4 plan proposed a custom C-to-Optrich-WAT compiler, which languages with C backends (**Zig** `-ofmt=c`, **Nim**, **V**, **Vala**, **Nelua**) could also target.
* **Pros:** Native `(handle, i32)` semantics without LLVM.
* **Cons:** High maintenance for a custom C frontend; weak story for modern C++, Rust, and Go; messy compiler-generated C (especially from `llvm-cbe`). Superseded by **Option 2 (Phase 4)** and **Option 1 (Phase 5)**.

### Option 4: Language-Specific Compiler Backends
Dedicated backends such as `rustc_codegen_*` (MIR/Cranelift) for Rust or a self-hosted Zig AIR backend.
* **Pros:** Most idiomatic lowering (e.g., Rust `&[T]` → `(handle, off, len)` directly).
* **Cons:** One backend per language; high maintenance burden.

---

## Language-by-Language Summary

| Language | Phase 4 — Implemented First (Option 2) | Phase 5 — Long-Term Native `(handle, i32)` (Option 1) | Key Gotcha |
| :--- | :--- | :--- | :--- |
| **C** | `clang --target=wasm32` | `clang -emit-llvm` | Minimal; VM is designed around C-ABI layouts. |
| **C++** | `clang++ --target=wasm32` | `clang++ -emit-llvm` | Exceptions (`-fno-exceptions` recommended), RTTI, `libc++` stubs. |
| **Rust** | `wasm32-unknown-unknown` | `rustc --emit=llvm-ir` | `ptrtoint`/`usize` casts & niche optimizations need 64-bit `(handle << 32) \| off` packing in Option 1; `no_std` + `alloc` is easiest first. |
| **Zig** | `wasm32-freestanding` | `zig -femit-llvm-ir` | Very clean fit; explicit `Allocator` maps directly to `mem.alloc`/`mem.free`. |
| **Go** | Standard Go (`GOOS=wasip1`) or TinyGo `wasm` | **TinyGo** (`-gc=leaking` / custom allocator, `-scheduler=none`) | Full Go requires GC + goroutines, which fit naturally inside Option 2's `$mem` handle but not a no-GC multi-handle heap. |
