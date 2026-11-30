# Supporting GC Languages on SegMem VM 01

> [!NOTE]
> **ISA Update (`ptr` / `ptr.*`):** `segmem-vm-01` has unified `(handle, i32)` and `mem.*` into a single packed 64-bit `ptr` (`0x6E`) value type and `ptr.*` opcodes (`ptr.alloc`, `ptr.free`, `ptr.realloc`, `ptr.frame_alloc`, `ptr.to_i64` / `ptr.from_i64`). Where the design notes below say `mem.alloc` / `mem.free` / `(handle, off)`, read `ptr.alloc` / `ptr.free` / `ptr`.

`segmem-vm-01` is intentionally a **no-GC, flat-segment** VM (`ptr.alloc`, `ptr.free`, `ptr.realloc`, `ptr.frame_alloc`, and packed 64-bit `ptr` values). Even so, garbage-collected languages (Go, Java, OCaml, Swift, Nim, JavaScript, Python, Lua, Koka, Scheme, etc.) can target `segmem-vm-01` **without embedding a tracing garbage collector in the VM itself**.

This document tracks the design space, trade-offs, and open questions for compiling or hosting GC languages on `segmem-vm-01`.

---

## Design Constraints

Any GC strategy on `segmem-vm-01` should preserve the VM's core invariants:

1. **No GC in the VM core:** Zero GC pauses, zero write barriers, zero Split Blocks, and zero runtime overhead for manual-memory languages (C, C++, Rust, Zig).
2. **Host memory safety:** Freed blocks set `size == 0`, so premature collection or stale handles trap cleanly instead of corrupting host memory.
3. **Zero-copy cross-module composition:** GC-managed buffers/slices (`String`, `[]byte`, `Uint8Array`, structs) should be passable to Rust/C/Zig modules as `(handle, off, len)` without copying whenever possible.

---

## Options Overview

| Option | VM Changes | Shadow Stack Needed? | Zero-Copy Rust/C Interop | Best-Fit Languages |
|---|---|---|---|---|
| **1. RC / ORC Languages** | None | No | Excellent (non-moving) | Nim (`--mm:orc`), Koka (Perceus), Swift, Lobster |
| **2a. Guest Tracing GC (Slabs)** | None | Yes | Needs pinning if moving | Go, Java, OCaml, Scheme |
| **2b. Guest Tracing GC (1 Handle / Obj)** | None | Yes | Excellent (non-moving) | Lisp, Lua-like, custom managed langs |
| **3. Compile a C Language Runtime** | None | No (internal to runtime) | Good (via `handle`-backed buffers) | JS (QuickJS), Lua 5.4, MicroPython, mruby |
| **4. Escape Analysis + Request Arenas** | None | No | Excellent | TinyGo, serverless / request-scoped plugins |
| **5. `vm.visit_stack_handles` Hook** | ~50–100 LoC | **No** | **Excellent (even across Rust/C frames)** | Any tracing GC language |

---

## Option 1: RC / ORC Languages (Zero VM Changes — Best Immediate Fit)

Target languages that manage memory via **automatic reference counting + optional cycle collection** rather than stop-the-world tracing:

* **Examples:** Nim (`--mm:orc`), Koka (Perceus), Swift (ARC), Lobster.
* **Mapping to `segmem-vm-01`:**
  * Each heap object is a `mem.alloc` block with an `i32` refcount header (or side table).
  * The compiler emits `retain` / `release` calls and calls `mem.free(h)` deterministically when the count reaches `0`.
  * Reference cycles are reclaimed by a small guest-side trial-deletion cycle collector (e.g., Nim ORC / CPython) or weak references.
* **Why it fits well:**
  * No VM stack scanning, safepoints, or shadow stacks.
  * Objects never move, so passing borrowed slices/pointers to Rust or C is zero-copy `(handle, off, len)`. Ownership transfers simply increment the refcount.
  * Languages that compile to C (Nim `--mm:orc`, Koka) can go through the existing `clang -target wasm64 → llvm2wat` pipeline immediately.

---

## Option 2: Guest-Space Tracing GC over `mem.alloc` (Zero VM Changes)

The GC language ships its own collector as a guest module (or linked runtime library), using `mem.alloc` / `mem.free` as its backing allocator.

### 2a. Slab / Arena GC (Linear-Heap-in-Handles)
* Allocate 64 KB–1 MB slabs via `mem.alloc` and bump-allocate or free-list-allocate GC objects inside `(slab_handle, offset)` (similar to Go `mspan`, V8, Immix, or Boehm).
* **Pros:** Fast bump-pointer allocation (no VM call per object); supports generational, semi-space, and compacting collectors.
* **Cons:** Moving/compacting collectors invalidate raw `(handle, off)` pointers handed to Rust/C modules unless explicitly pinned across the FFI boundary.

### 2b. One-Object-Per-Handle Mark-Sweep
* Every GC object is its own `mem.alloc` block.
* The guest collector tracks live handle IDs via `handle.to_i32`, traces object graphs using per-type pointer maps in object headers, and calls `mem.free(h)` on unmarked handles.
* **Pros:** Objects never move (natural zero-copy Rust/C interop); premature frees trap cleanly on UAF instead of silently corrupting memory.
* **Cons:** Higher per-object overhead (one `MemoryStore` slot + small-block pool allocation per object).

### Root Discovery (Shadow Stack)
Because `segmem-vm-01`'s VM call stack is opaque, both 2a and 2b require the compiler to maintain an explicit **guest shadow stack** (e.g., pushing/popping live roots into a `mem.frame_alloc` buffer or thread-local root stack, similar to LLVM `gcroot` or Cheney-on-the-MTA).

---

## Option 3: Compile an Existing Small C Runtime via `clang → llvm2wat` (Zero VM Changes)

Instead of building a new compiler frontend for dynamic GC languages, compile a compact C-based interpreter/VM directly to SegMem WAT/Wasm:

* **Candidates:** **QuickJS** (reference counting + cycle GC), **Lua 5.4** (incremental mark-sweep), **MicroPython**, **mruby**.
* **How it works:** Their internal allocator maps `malloc`/`free` to `mem.alloc`/`mem.free` and runs their existing GC/RC inside the SegMem module.
* **Zero-copy interop:** Binary buffer types (`ArrayBuffer`, `Uint8Array`, `bytearray`) can be backed directly by standalone SegMem `handle`s, letting JS/Lua/Python scripts share buffers zero-copy with Rust and C modules in the same `Runtime`.

---

## Option 4: Escape Analysis + Request Arenas (Zero VM Changes)

For short-lived serverless, plugin, or request-handler workloads:

* Lower non-escaping allocations to `mem.frame_alloc` (already supported by `segmem-vm-01`).
* Route escaping allocations into a per-request arena (a bump slab or list of `handle`s) and bulk-free the entire arena when the request finishes.
* **Pros:** Zero GC pauses, zero tracing overhead, trivial Rust/C interop.
* **Cons:** Memory is bounded by request lifetime (unsuitable for long-lived daemon loops without periodic resets).

---

## Option 5: Minimal VM Primitive — `vm.visit_stack_handles(cb: funcref)` (Still a No-GC VM)

If we want **fast, precise tracing GC without shadow-stack overhead** while keeping `segmem-vm-01` completely GC-free, a single small VM primitive is enough:

### Proposed Primitive
```wat
;; Calls $cb(h: handle) for every non-null handle currently live in any
;; active VM call frame's locals or operand stack.
(vm.visit_stack_handles (ref.func $mark_root))
```

### Why It Works Cleanly on `segmem-vm-01`
* **Compile-time type precision:** `segmem-vm-01`'s bytecode compiler already statically validates every local slot and operand-stack slot. It can record a compact per-function bitmap of `handle`-typed slots at compile time (and per-safepoint operand-stack bitmaps if needed).
* **Zero steady-state cost:** Normal execution (C, C++, Rust, Zig, and GC mutator code) pays **zero** runtime overhead—no shadow stack pushes/pops, no write barriers, no tagged values, and no GC in the VM.
* **Automatic cross-language FFI pinning:** Because Rust and C modules in `segmem-vm-01` also store pointers as typed `handle` locals, if a GC language passes a `handle` into a Rust/C function and that function calls back into the GC language and triggers collection, `vm.visit_stack_handles` **automatically discovers the live `handle` sitting on the Rust/C call frame** without any manual FFI pinning protocol.
* **Caveats to consider:**
  * Handles packed into `i64` (e.g., `(handle << 32) | off` in memory or during `ptrtoint`) would only be seen if kept in `handle` locals/slots or if the guest collector also scans its own heap objects via type maps.
  * In JIT mode (`--jit`), stack maps or frame-slot descriptors would need to mirror the interpreter's local layout so `vm.visit_stack_handles` works identically under both VM and JIT.
  * A `vm.visit_stack_handles` callback sees *all* handles on the stack (including non-GC Rust/C handles), so the guest GC must check whether a visited `handle` belongs to its managed set (e.g., via a bitset/table indexed by `handle.to_i32`) and ignore foreign handles.

---

## GC Languages That Compile to LLVM IR

Yes — many major GC languages already emit LLVM IR, which means they can potentially feed directly into `llvm2wat` without building a new frontend. In practice, LLVM-targeting GC languages fall into **four IR patterns**, which map very differently onto `segmem-vm-01`:

| LLVM IR GC Pattern | Example Languages | Compatibility with `segmem-vm-01` |
|---|---|---|
| **A. Plain-IR Reference Counting** (`retain`/`release` calls) | **Swift**, **Nim (`--mm:orc` via clang)**, **Koka (via clang)** | **Best immediate fit.** Plain LLVM IR, zero VM changes, no shadow stack, non-moving zero-copy FFI. |
| **B. Plain-IR Shadow Stack** (explicit root frame `alloca` + linked list) | **TinyGo (`-gc=precise`)**, **Kotlin/Native**, **Julia**, **.NET NativeAOT-LLVM (Wasm)**, **GHC Haskell (STG stack)** | **Works with zero VM changes.** Root frames lower to `mem.frame_alloc` and normal `mem.read_*`/`mem.write_*`. |
| **C. LLVM Statepoints** (`addrspace(1)` + `llvm.experimental.gc.statepoint` / `gc.relocate`) | **Azul Falcon (JVM)**, **.NET NativeAOT-LLVM**, custom LLVM GC frontends | Needs `llvm2wat` lowering for `gc.statepoint` (either to a shadow stack, or directly onto Option 5's `vm.visit_stack_handles`). |
| **D. Conservative C-Stack Scanning** (Boehm-style `sp` walk) | **Crystal**, **Codon (Python)**, **D (LDC)**, **TinyGo (`-gc=conservative`)**, **Clasp (Common Lisp)** | **Incompatible as-is** (SegMem's VM call stack is opaque). Requires switching the frontend to shadow-stack/Wasm mode or adding `vm.visit_stack_handles`. |

### Most Practical LLVM-to-SegMem Candidates
1. **TinyGo (`wasm` / `wasm64` + `-gc=precise` or `-gc=leaking`):** Already emits LLVM IR with Wasm-friendly shadow-stack / arena GC — no C-stack scanning required.
2. **Swift (`swiftc -emit-ir`):** Emits LLVM IR with ARC (`swift_retain`/`swift_release`) and value types; no tracing stack scan needed (though `libswiftCore` runtime size is non-trivial).
3. **Kotlin/Native:** Emits LLVM IR with an explicit shadow-stack tracing GC designed to be target-independent.
4. **Julia:** Uses `addrspace(10)` tracked pointers lowered to explicit shadow-stack GC frames in LLVM IR before codegen.
5. **GHC (Haskell LLVM backend):** Keeps all GC roots on an explicit heap-allocated STG stack rather than the native call stack, avoiding VM stack scanning entirely.

### Interesting Synergy with `llvm2wat`
If `segmem-vm-01` ever adds `vm.visit_stack_handles` (Option 5), `llvm2wat` could treat LLVM's standard `ptr addrspace(1)` + `gc.statepoint` convention as a **universal GC ABI**: any LLVM frontend that emits `gc.statepoint` would automatically get precise, zero-shadow-stack tracing GC on `segmem-vm-01` while the VM itself stays 100% GC-free.

---

## Deep Dive: Embedded Swift

**Embedded Swift** (`swiftc -enable-experimental-feature Embedded`) is one of the strongest near-term Option 1 (ARC) candidates—zero VM changes, compact monomorphized LLVM IR, ~50 LoC ARC runtime over `mem.alloc`/`mem.free`, and zero-copy Swift ↔ Swift (including cross-module ARC `deinit` and CoW) and Swift ↔ Rust/C interop.

See [`docs/supporting-embedded-swift.md`](supporting-embedded-swift.md) for the full breakdown, comparison with normal Swift, cross-module interop tiers, and prototyping checklist.

---

## Deep Dive: Go (TinyGo)

**TinyGo** (`-scheduler=none` + `-gc=leaking` / `-gc=custom` on a 64-bit target spec) is the primary path for compiling Go to `segmem-vm-01` via LLVM IR—covering Option 4 (request arenas), Option 2a/2b (slab or per-handle mark-sweep using TinyGo's portable shadow stack), and Option 5 (`vm.visit_stack_handles`), with zero-copy `[]T` slice interop against Rust and C.

See [`docs/supporting-go.md`](supporting-go.md) for the full breakdown, Standard Go vs. TinyGo comparison, non-contiguous handle-GC design, cross-module interop tiers, and phased implementation plan.

---

## Open Questions & Next Steps

* [ ] **Prototype Embedded Swift (Zero VM changes):** See [`docs/supporting-embedded-swift.md`](supporting-embedded-swift.md).
* [ ] **Prototype Go via TinyGo (Zero VM changes):** See [`docs/supporting-go.md`](supporting-go.md).

* [ ] **Prototype Option 1 (Zero VM changes):** Test compiling a small **Nim (`--mm:orc`)** or **Koka** program through `clang → llvm2wat` to measure codegen size and Rust/C zero-copy interop.
* [ ] **Prototype Option 3 (Zero VM changes):** Evaluate compiling **QuickJS** or **Lua 5.4** via `clang -target wasm64 → llvm2wat` as a real-world C stress test + zero-copy `ArrayBuffer` interop demo.
* [ ] **Design Option 5 (If tracing GC becomes a priority):** Specify exact semantics for `vm.visit_stack_handles` across interpreter frames, JIT frames, and re-entrant `call_ref` boundaries.
