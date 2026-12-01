# Shared Rust Runtime Module (`rust_alloc` / `rust_core`)

This document describes the design and implementation plan for factoring common Rust `alloc`/`core` slow-path helpers (such as `RawVecInner::grow_amortized` and `RawVecInner::finish_grow`) out of every compiled Rust module into a **single shared SegMem Wasm/WAT runtime module** that user modules import and call.

---

## Context & Problem Statement

When compiling `#![no_std]` + `extern crate alloc` Rust crates to SegMem WAT/Wasm via `rustc --emit=llvm-ir` → `llvm2wat`:

1. **Duplicated `liballoc` slow-path bodies across modules:**
   - `RawVec<T>::grow_one` is generic, so `liballoc.rlib` does not ship a precompiled symbol for `RawVec<u32>::grow_one` — `rustc` monomorphizes it directly into each crate's `.ll` file (e.g. `_RNvMs7_NtCs..._5alloc7raw_vecINtB5_6RawVecmE8grow_oneCs..._3dsu`).
   - At `-O`, `rustc` also pulls the non-generic `RawVecInner::finish_grow` / `RawVecInner::grow_amortized` bodies out of `liballoc.rlib`'s inlineable MIR/bitcode into each `.ll` file as `define internal fastcc ...`.
   - As a result, every Rust module that uses `Vec::push` carries its own 45–60 line copy of `RawVec` growth logic, complete with `sret` `ptr.frame_alloc` frames, `Result` tag unpacking, and `ptr.to_i64`/`ptr.from_i64` sentinel roundtrips. In `examples/`, this repeats across:
     - [`examples/llvm_rust/03_heap_vec_and_box.wat`](../examples/llvm_rust/03_heap_vec_and_box.wat) (`$fn_grow_VBu`)
     - [`examples/llvm_rust/07_disjoint_set_library/dsu.wat`](../examples/llvm_rust/07_disjoint_set_library/dsu.wat) (`$fn_grow_5Sx`)
     - [`examples/llvm_rust/14_cross_module_graph_bfs/bfs.wat`](../examples/llvm_rust/14_cross_module_graph_bfs/bfs.wat) (`$fn_grow_cYF`)
     - [`examples/llvm_rust/16_reactive_signals/signals.wat`](../examples/llvm_rust/16_reactive_signals/signals.wat) (`$fn_grow_Jno` + 4 wrappers `$fn_grow_SY3`, `$fn_grow_1z9`, `$fn_grow_cWE`, `$fn_grow_ALk`)
     - [`examples/llvm_multilang/04_log_analytics_stress/analytics.wat`](../examples/llvm_multilang/04_log_analytics_stress/analytics.wat) (`$fn_grow_bl9`)

2. **Accidental exports from `rlib` generic sharing:**
   - Because `rustc` compiles `--crate-type=rlib` with generic sharing enabled, monomorphized `alloc`/`core` helpers like `RawVec<u32>::grow_one` get `dso_local` (external) linkage in `.ll`.
   - `llvm2wat` exports every non-`internal` function (`src/llvm2wat.cpp`), so modules end up exporting `grow~5Sx`, `grow~cYF`, etc. even though the Rust source never declared them `pub` and no other module imports them.

3. **Unresolved external `liballoc` calls in `-O0` / standalone crates:**
   - Conversely, when `rustc` does *not* inline/instantiate `RawVecInner::grow_one` / `finish_grow` locally (e.g., `-O0` or certain standalone `--crate-type=lib` builds), the `.ll` file contains unresolved `declare`s to `liballoc` symbols that fail to link unless provided externally (the original motivation in [`todo.md`](todo.md)).

---

## Core Idea: A Shared `rust_alloc` / `rust_core` Module

`segmem-vm-01` already supports zero-copy multi-module linking with first-class `ptr` capability handles. Passing a `&mut RawVecInner` (`ptr` handle) from any user module into a shared runtime module works directly with zero marshaling or linear-memory copying.

Notice that in [`16_reactive_signals/signals.wat`](../examples/llvm_rust/16_reactive_signals/signals.wat#L1096-L1145), all four monomorphized `Vec<T>` types (`Vec<Vec<u32>>`, `Vec<u32>`, `Vec<Slot>`, `Vec<DepEdge>`) already funnel into a **single non-generic function**:

```wat
;; RawVecInner::grow_amortized(self: ptr, len: i64, align: i64, elem_size: i64)
(call $fn_grow_Jno (local.get $0) (ptr.read_i64 (local.get $0) (i32.const 0)) (i64.const 8) (i64.const 24))
```

This naturally splits Rust runtime helpers into two tiers:

1. **Shared non-generic runtime module (`rust_alloc.wat` / `rust_core.wat`):**
   - Exports compact, SegMem-native implementations of layout-parameterized `alloc`/`core` helpers:
     - `raw_vec_grow_amortized(self: ptr, len: i64, additional: i64, align: i64, elem_size: i64)` (or the exact ABI used by `RawVecInner::grow_amortized` / `finish_grow`)
     - `raw_vec_grow_one(self: ptr, align: i64, elem_size: i64)`
     - Future shared `core` helpers (e.g. UTF-8 validation, `core::slice::sort` non-generic helpers, `core::fmt` formatting routines).
   - Implemented directly with `ptr.alloc` / `ptr.realloc` (no 24-byte `sret` `ptr.frame_alloc`, no `Result` tag unpacking, traps via `(unreachable)` on capacity overflow or OOM).
   - Loaded once per `Runtime` instance alongside user modules, so code is never duplicated across modules in multi-module apps.

2. **Thin per-type call sites in user modules:**
   - Monomorphized `RawVec<T>::grow_one(self)` only needs to pass constant `(align, elem_size)` into `(import "rust_alloc" "raw_vec_grow_one" ...)`.
   - With unused `alloc`/`core` exports internalized (see Phase 2 below), Binaryen can either keep a 1-line wrapper or inline the single `(call $rust_alloc.raw_vec_grow_one (local.get $0) (i64.const <align>) (i64.const <size>))` directly at the cold branch of `Vec::push`.

---

## Implementation Plan

### Phase 1 — Define the Shared `rust_alloc.wat` Module & ABI
1. Create a canonical shared runtime module (e.g. `runtime/rust_alloc.wat`, compiled/bundled or loadable via CLI/runtime flag).
2. Implement the core `RawVecInner` operations in SegMem WAT:
   - `raw_vec_grow_one(self: ptr, elem_size: i64)`:
     - Reads `cap = ptr.read_i64(self, 0)` and `old_ptr = ptr.read_ptr(self, 8)`.
     - Computes `min_cap` (`8` if `elem_size == 1`, `4` if `elem_size <= 1024`, else `1`, matching Rust's `RawVec::MIN_NON_ZERO_CAP`) and `new_cap = max(cap * 2, min_cap)`.
     - Checks `new_cap * elem_size` overflow against `i32` / `isize::MAX`; traps with `(unreachable)` on overflow.
     - Allocates via `ptr.alloc(new_bytes)` if `cap == 0`, otherwise `ptr.realloc(old_ptr, new_bytes)`; traps on `ptr.is_null`.
     - Writes `new_cap` to `(self, 0)` and `new_ptr` to `(self, 8)`.
   - `raw_vec_grow_amortized(self: ptr, len: i64, additional: i64, elem_size: i64)` and `raw_vec_finish_grow(...)` for `Vec::reserve` / `Vec::extend` paths.
3. Add unit tests verifying `cap == 0` initial allocation, doubling growth, ZST/large-element handling, and overflow/OOM traps.

### Phase 2 — Internalize Non-Crate `core`/`alloc` Instantiations in `llvm2wat`
1. In [`src/llvm2wat.cpp`](../src/llvm2wat.cpp), add an option (e.g. `--internalize-std`, or enabled by default when `--shared-rust-runtime` is active) that inspects Rust v0 mangled symbol names:
   - Any locally defined function whose **defining crate** is `core` (`_4core`) or `alloc` (`_5alloc`) is marked `isInternal = true` so it is not needlessly exported as part of the user module's public ABI.
   - *Important:* Check the root defining crate rather than naive substring matching — user-crate trait impls and vtables (e.g. `_RNvX..._4core3ops4drop4Drop4drop` or `_RNSNvY..._4core3ops8function6FnOnce...vtable`) contain `_4core` in the trait path even though the implementation belongs to the user crate and may be imported cross-module.
2. *(Optional complementary `rustc` flag)*: Document `-Z share-generics=no -C codegen-units=1` for builds that want `rustc` itself to mark monomorphized generics `internal` in LLVM IR.

### Phase 3 — Rewrite `RawVec` Calls to `rust_alloc` Imports in `llvm2wat`
1. Add a `--shared-rust-runtime` (or `--import-rust-alloc`) mode in `Llvm2WatOptions` (`include/segmem/llvm2wat.hpp`, `src/llvm2wat.cpp`):
   - **External `declare`s** to `alloc::raw_vec::RawVecInner::grow_one` / `grow_amortized` / `finish_grow`: lower directly to `(import "rust_alloc" ...)` instead of failing as unresolved symbols.
   - **Locally defined `RawVecInner::grow_amortized` / `finish_grow`:** skip lowering the local LLVM body and redirect call sites to `(import "rust_alloc" ...)`.
   - **Locally defined monomorphized `RawVec<T>::grow_one`:**
     - If it delegates to `RawVecInner::grow_amortized`, redirecting `RawVecInner::grow_amortized` automatically reduces `RawVec<T>::grow_one` to a 1-call stub (as in `signals.wat`).
     - If `rustc` already inlined `grow_amortized`/`finish_grow` into `RawVec<T>::grow_one` (as in `dsu.ll`), either recognize the `RawVec<T>::grow_one` symbol + extract `elem_size` from the IR (or pass `-C inline-threshold` / `noinline` on `RawVecInner`) and emit a 1-call stub to `(import "rust_alloc" "raw_vec_grow_one")`.
2. Ensure Binaryen runs *after* this rewrite so the dead local `RawVec` bodies are never lowered or optimized, and tiny 1-call stubs can be cleanly inlined or kept minimal.

### Phase 4 — Runtime Auto-Loading & End-to-End Verification
1. Teach the `segmem` CLI ([`src/main.cpp`](../src/main.cpp)) and `Runtime` ([`src/runtime.cpp`](../src/runtime.cpp)) to optionally auto-register the built-in `rust_alloc` module when a loaded module imports `"rust_alloc"` (similar to host/builtin module registration), while still allowing explicit `rust_alloc.wat` / `rust_alloc.wasm` loading for standalone inspection.
2. Benchmark and verify across all `Vec`-using examples (`03_heap_vec_and_box`, `07_disjoint_set_library`, `14_cross_module_graph_bfs`, `16_reactive_signals`, `04_log_analytics_stress`) in both VM and AArch64 `--jit` modes:
   - Measure `.wat` / `.wasm` size reduction across single-module and multi-module apps.
   - Verify bit-for-bit identical stdout and memory-accounting (`trace_mem`) output.
   - Add a dedicated test for un-pre-sized `Vec::new()` + repeated `Vec::push()` growth in a standalone `--crate-type=lib` crate.

---

## Expected Benefits
- **Smaller modules across the board:** Removes ~50–60 lines of duplicated `RawVec` growth code (plus 24-byte `ptr.frame_alloc` frames) from every Rust module that pushes to a `Vec`.
- **Cleaner exports:** Eliminates accidental `grow~*` exports from `rlib` modules.
- **Unlocks standalone `Vec::push` without pre-sizing:** Resolves the external `liballoc` slow-path gap tracked in [`todo.md`](todo.md) without needing to link the full `liballoc.rlib` bitcode into every module.
- **Extensible foundation:** The same import-and-share mechanism extends naturally to `core::fmt`, UTF-8 validation, sorting helpers, and eventually full Rust `std`.

---

## Verifying Coverage: How We Know Shareable `core`/`alloc` Code Is Moved

Every `core`/`alloc`/`___rustc` symbol appearing in compiled `.ll` files falls into one of four buckets:

1. **Allocator & panic shims (`declare`):** `___rust_alloc*`, `___rust_realloc`, `___rust_dealloc`, `core::panicking::*`, `handle_alloc_error`, `handle_error`, `slice_index_fail`, `unwrap_failed`, `assert_failed` — lowered directly in [`src/llvm2wat.cpp`](../src/llvm2wat.cpp) to `ptr.alloc`/`ptr.realloc`/`ptr.free` or `(unreachable)`.
2. **Non-generic `core`/`alloc` runtime helpers (`define`/`declare`):** Layout-parameterized or concrete stdlib helpers (e.g. `RawVecInner::*`, `alloc::string::from_utf16*`, `core::fmt::write`, `core::str::run_utf8_validation`) — **these belong in shared runtime modules**.
3. **Monomorphized generic `core`/`alloc` bodies (`define`):** Type-specific instantiations like `core::ptr::drop_glue`, `core::slice::sort::*`, or `Rc<T>::drop_slow` — **internalized in user modules** unless explicitly pre-sharded for common concrete types (see below).
4. **User-crate impls of `core` traits (`define`/`declare`):** User `Drop::drop` impls and `FnOnce::call_once` vtables — **stay in user modules with original linkage**.

To verify nothing shareable is missed as the codebase grows:
- **Unresolved `declare` check (`-O0` / standalone `--crate-type=lib`):** Compiling at `-O0` prevents `rustc` from inlining `libcore`/`liballoc` bodies, immediately surfacing any uncovered external `declare` as a link error in `llvm2wat`.
- **Diagnostic audit mode (`--warn-local-std`, future):** Have `llvm2wat` report any remaining locally defined `core`/`alloc` function (symbol + WAT size) after shared-runtime rewriting.
- **Post-lowering `.wat`/`.wasm` assertions:** Assert zero user modules export `core`/`alloc` symbols (`grow~*`, etc.) and that `Vec`-growing modules import `"rust_alloc"` with zero local `ptr.realloc` bodies.
- **Cross-module duplication scan:** Scan `.ll` files for `core`/`alloc` `define`s appearing in ≥ 2 modules (ignoring crate-hash suffixes) to identify the next highest-value candidates to share.

---

## Beyond `RawVec`: Scaling to Multi-Module `core`, `alloc`, and Full `std`

### Actual Non-Generic Surface Area (`rustc 1.102.0-nightly`)
Inspecting `liballoc-*.rlib` and `libcore-*.rlib` shows that most of `alloc` is generic (only **107** non-generic global symbols total), while `core` carries **538** non-generic global symbols:
- **`liballoc` (107):** `string` (31 — UTF-8/UTF-16 decoding, `Clone`, `try_reserve`, `Drain`), `ffi` (25 — `CString`/`CStr`), `wtf8` (12), `io` (7), `boxed` (6), `vec` (5 — mostly `assert_failed` traps), `str` (4 — Unicode case mapping), `raw_vec` (3), `rcs` (3), `collections` (3 — *only* `Display::fmt` for error types; `BTreeMap`/`VecDeque`/`BinaryHeap` are generic, though `VecDeque` and `String` growth already delegate to `RawVec`), `fmt` (1 — `format_inner`).
- **`libcore` (538):** dominated by `fmt` (166), `num` (87), `panicking` (43 — already trapped), `char` (40), `net` (30), `mem` (22), `str` (21), `io` (18), `unicode` (16), `slice` (12).

### 1. Compile `core`/`alloc` Through Our Own Pipeline (Not Hand-Written WAT)
Hand-written WAT (`runtime/rust_alloc.wat`) is a pragmatic Phase 1 choice for `RawVec` (small, hot, avoids `sret` + `Result` overhead, and requires no new `llvm2wat` features). It does **not** scale to 600+ `core`/`alloc` functions.

Once the remaining IR lowering gaps in [`docs/todo.md`](todo.md) are closed — primarily **full `i128` arithmetic/shifts** (required by `core::fmt`/`core::num`), remaining overflow/saturating/bit intrinsics, and small-vector scalarization — we can compile `libcore` and `liballoc` bitcode directly through `rustc → llvm2wat` into shared `.wasm` runtime modules, keeping hand-written overrides only where desired (e.g. `RawVec`).

### 2. Multi-Module Sharding for On-Demand Lazy Loading
`Runtime::instantiateWithResolver` ([`src/runtime.cpp`](../src/runtime.cpp)) already resolves module imports lazily by module name. Instead of one monolithic runtime module, `core` and `alloc` can be compiled into **subsystem shards** so only the shards a user module actually imports are loaded:
- e.g. `rust_alloc_raw_vec.wasm`, `rust_alloc_string.wasm`, `rust_alloc_str.wasm`, `rust_core_str.wasm`, `rust_core_num.wasm`, `rust_core_fmt.wasm`, `rust_core_unicode.wasm`.
- `llvm2wat` maps external symbol prefixes (`_4core3fmt` → `"rust_core_fmt"`, `_5alloc6string` → `"rust_alloc_string"`, etc.) to the corresponding shard.
- **Handling cyclic dependencies:** Because `Runtime::instantiateWithResolverImpl` currently enforces acyclic module graphs and `libcore` has a few cross-module cycles (e.g. `core::str` ↔ `core::fmt`), we can either:
  1. Partition `libcore`/`liballoc` by **strongly connected components (SCCs)** at build time to guarantee a strict DAG of shards, or
  2. Add **two-phase cyclic module linking** in `Runtime` (register all module exports/tables first, then bind imports).

### 3. Demand-Driven Generic Specialization Modules (`--mono-cache-dir`)
Rather than maintaining a hardcoded allowlist of pre-compiled types, we can generalize generic sharing across **both `core`/`alloc` and arbitrary user generic libraries** by emitting concrete specializations into their own reusable Wasm modules on demand:

- **How it works (zero `rustc` modifications):**
  - Rust v0 mangled symbols already encode `(defining_crate, item_path, concrete_type_args)`. Stripping the per-referencing-crate instantiation suffix gives a **canonical symbol** shared by every user crate that instantiates the same generic with the same concrete types (e.g. `BTreeMap<u64, Order>::insert`, `slice::sort::<u32>`, or `my_graph::Graph<NodeId>::bfs`).
  - When `llvm2wat` compiles a user `.ll` with `--mono-cache-dir <dir>`, any `define` whose **defining crate ≠ current crate** and that passes extraction heuristics is mapped to a specialization module (e.g. `mono_<crate>_<hash>.wasm`):
    - **Cache miss:** Extract the function (plus any private immutable `ptr.data` constants it references) into `<dir>/mono_<crate>_<hash>.wasm`.
    - **Cache hit:** Skip lowering the local body completely.
  - In the user module, replace the local definition with `(import "mono_<crate>_<hash>" "<canonical_sym>" ...)`.
  - Multiple user modules (`A.wasm`, `B.wasm`, `C.wasm`) automatically share the exact same specialized `.wasm` module, and `Runtime::instantiateWithResolver` loads it only when actually imported.
- **Key heuristics & edge cases:**
  - **Size / hotness threshold:** Only extract non-trivial or cold bodies (e.g. ≥ 20–30 IR instructions, loops, recursion, or `#[cold]` paths like `sort`, `BTreeMap` rebalance, `HashMap` rehash). Keep small helpers (`Option::map`, `Vec::len`, `Iterator::next`) inlined in user modules.
  - **Skip non-shareable types:** Do not extract instantiations containing anonymous closures (`NC...` in v0 mangling, e.g. `sort_by(|a, b| ...)`) or private crate-local types.
  - **User-type cycles:** If `types.wasm` defines `Order` *and* calls `sorter::sort<Order>` (which in turn calls `Order::cmp` in `types.wasm`), `types.wasm` ↔ `mono_sorter_Order.wasm` forms a cycle — cleanly handled once `Runtime` supports two-phase cyclic linking.
  - **Read-only globals:** Copy any referenced private LLVM constant globals into the extracted specialization module as immutable `ptr.data` segments.

### 4. Path to Full Rust `std` (No `#![no_std]`) with Tiny User Modules
In standard Wasm, per-module linear memory makes dynamically sharing `std`/`alloc`/`core` impractical without copying or sacrificing isolation, so every Rust `.wasm` binary statically bundles `core` + `alloc` + `std` (100 KB–2 MB+).

Because SegMem passes `ptr` capability handles across module boundaries with zero copying and per-allocation bounds checks, **`std`, `alloc`, and `core` can live as shared on-demand `.wasm` shards**, leaving normal Rust user modules at just a few KB of business logic.

---

## Future Implementation Plan (Post-[`targeting-wasm32.md`](targeting-wasm32.md))

> [!NOTE]
> **Sequencing:** Phases 5–8 below are planned **after** [`docs/targeting-wasm32.md`](targeting-wasm32.md) lands, so that sharded `core`/`alloc`/`std` modules and the generic monomorphization cache are built once against the target ABI (enabling stable Rust `wasm32-unknown-unknown` as well as `wasm64`).

### Phase 5 — Runtime Cyclic Linking & Remaining `llvm2wat` IR Gaps
1. **Two-phase cyclic module linking in `Runtime` ([`src/runtime.cpp`](../src/runtime.cpp)):**
   - Split instantiation into (a) allocate instances + register exports/function tables for all modules in a strongly connected component, then (b) bind cross-module imports and run init/start.
   - Unblocks both `libcore` cross-module cycles (`core::str` ↔ `core::fmt`) and user-type generic specialization cycles (`types.wasm` ↔ `mono_lib_Type.wasm`).
2. **Close `llvm2wat` IR gaps ([`docs/todo.md`](todo.md)):**
   - Full `i128` arithmetic, comparison, and shift lowering (required for `core::fmt` and `core::num`).
   - Remaining overflow, saturating, bit, and math intrinsics + small SIMD vector scalarization.

### Phase 6 — Demand-Driven Generic Specialization Extraction (`--mono-cache-dir`)
1. **Canonical Rust v0 symbol parser in `llvm2wat`:**
   - Extract `(defining_crate, canonical_symbol, contains_closure_or_local_type)` from Rust v0 mangled names, stripping the per-referencing-crate instantiation suffix.
2. **Extraction pass + `--mono-cache-dir <dir>` CLI flag:**
   - Identify cross-crate monomorphizations above the IR instruction/complexity threshold (skipping closures and tiny inlineable helpers).
   - Emit missing specialization modules (function + transitive private `ptr.data` constants + external imports) into `<dir>/mono_<crate>_<hash>.wasm`, and replace local definitions in user modules with imports.
   - Add multi-module tests verifying two user crates instantiating the same generic library (`my_sorter::sort<Order>`, `core::slice::sort::<u32>`, `BTreeMap<u64, u64>`) produce one shared specialization `.wasm` imported by both, with bit-for-bit identical VM & JIT results.

### Phase 7 — Automated Sharding of `libcore` & `liballoc` Bitcode
1. Build a script/driver that compiles `libcore` and `liballoc` bitcode through `llvm2wat` into subsystem `.wasm` shards (`rust_core_str`, `rust_core_num`, `rust_core_fmt`, `rust_core_unicode`, `rust_alloc_string`, `rust_alloc_str`, while optionally retaining the compact `rust_alloc` `RawVec` override).
2. Teach `llvm2wat` symbol resolution to map external `core`/`alloc` `declare`s to their corresponding shard modules, and teach `Runtime` resolver search paths (`-L`) to auto-discover shards on demand.
3. Add a `--warn-local-std` diagnostic flag and CI test asserting zero unexpected local `core`/`alloc` definitions or accidental exports.

### Phase 8 — Full Rust `std` Support (`-Z build-std=std,panic_abort`)
1. Compile `libstd` (with `-C panic=abort` and single-threaded no-op `std::sync` primitives) into on-demand `.wasm` runtime shards using the Phase 7 pipeline.
2. Add a thin host PAL module for OS-facing `std` features:
   - `stdout`/`stderr` (`println!`, `eprintln!`) → host write/trace
   - `RandomState` (`HashMap`) → host entropy (or deterministic seed option)
   - `Instant`/`SystemTime` → host clock
   - `fs`/`net`/`env` → clean `Unsupported` stubs (or optional host capability imports).
3. Add end-to-end standard Rust examples (no `#![no_std]`, using `println!`, `HashMap`, `BTreeMap`, `format!`, `String`, `Vec`) and benchmark user `.wasm` size vs. standard statically linked Rust Wasm.
