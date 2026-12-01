# Shared Rust Runtime Module (`rust_alloc` / `rust_core`) *(Needs More Work)*

> [!WARNING]
> **Status: Needs More Work.** While initial prototypes for Phases 1–8 have been implemented, Rust `std` support and shared `core`/`alloc`/`std` module factoring are **not yet at the desired state** and need further design and implementation work in the future (especially around separating `std` collection/runtime code cleanly from user modules, Binaryen compatibility, and broader `std` coverage).

This document describes the design, current prototype implementation, and future roadmap for factoring common Rust `alloc`/`core` slow-path helpers (such as `RawVecInner::grow_one`, `RawVecInner::grow_amortized`, and `RawVecInner::finish_grow`) out of compiled Rust modules into **shared SegMem Wasm/WAT runtime modules** that user modules import and call.

> [!NOTE]
> **Prototype Snapshot:** Phases 1–8 prototypes exist across `llvm2wat`, `Runtime`, `segmem`, and `scripts/build_std_shards.sh`, targeting 32-bit `wasm32-unknown-unknown` (`RawVecInner { cap: i32 @ 0, ptr: ptr @ 4 }`) with stateless symbol shortening, two-phase cyclic module linking, `i128` + SIMD vector scalarization + intrinsics, `--mono-cache-dir` generic extraction, `--shard-std-dir` `core`/`alloc`/`std` sharding, and the `std_pal` host PAL (`examples/llvm_rust_std/01_std_collections/main.rs`).

---

## Context & Problem Statement

When compiling `#![no_std]` + `extern crate alloc` Rust crates to SegMem WAT/Wasm via `rustc --emit=llvm-ir` → `llvm2wat`, three issues arise without a shared runtime module:

1. **Duplicated `liballoc` slow-path bodies across modules:**
   - `RawVec<T>::grow_one` is generic, so `liballoc.rlib` does not ship a precompiled symbol for `RawVec<u32>::grow_one` — `rustc` monomorphizes it directly into each crate's `.ll` file (e.g. `_RNvMs7_NtCs..._5alloc7raw_vecINtB5_6RawVecmE8grow_oneCs..._3dsu`).
   - At `-O`, `rustc` also pulls the non-generic `RawVecInner::finish_grow` / `RawVecInner::grow_amortized` bodies out of `liballoc.rlib`'s inlineable MIR/bitcode into each `.ll` file as `define internal fastcc ...`.
   - Without rewriting, every Rust module that uses `Vec::push` carries its own 45–60 line copy of `RawVec` growth logic, complete with `sret` `ptr.frame_alloc` frames, `Result` tag unpacking, and `ptr.to_i32`/`ptr.from_i32` sentinel roundtrips.

2. **Accidental exports from `rlib` generic sharing:**
   - Because `rustc` compiles `--crate-type=rlib` with generic sharing enabled, monomorphized `alloc`/`core` helpers like `RawVec<u32>::grow_one` get `dso_local` (external) linkage in `.ll`.
   - Without internalization, `llvm2wat` exports every non-`internal` function, so modules end up exporting `grow~*` symbols even though the Rust source never declared them `pub` and no other module imports them.

3. **Unresolved external `liballoc` calls in `-O0` / standalone crates:**
   - Conversely, when `rustc` does *not* inline/instantiate `RawVecInner::grow_one` / `finish_grow` locally (e.g., `-O0` or standalone `--crate-type=lib` builds), the `.ll` file contains unresolved `declare`s to `liballoc` symbols that fail to link unless provided externally.

---

## Core Idea: A Shared `rust_alloc` / `rust_core` Module

`segmem-vm-01` supports zero-copy multi-module linking with first-class 32-bit `ptr` capability handles. Passing a `&mut RawVecInner` (`ptr` handle) from any user module into a shared runtime module works directly with zero marshaling or linear-memory copying.

Because `RawVec<T>` growth only depends on the element size (SegMem's `ptr.alloc` / `ptr.realloc` handles allocation alignment), Rust runtime helpers split cleanly into two tiers:

1. **Shared non-generic runtime module (`runtime/rust_alloc.wat`):**
   - Exports compact, SegMem-native implementations of layout-parameterized `RawVecInner` helpers for the 32-bit `wasm32` layout (`cap: i32 @ 0`, `ptr: ptr @ 4`):
     - `raw_vec_grow_one(self: ptr, elem_size: i32)`
     - `raw_vec_grow_amortized(self: ptr, len: i32, additional: i32, elem_size: i32)`
     - `raw_vec_finish_grow(self: ptr, new_cap: i32, elem_size: i32) -> ptr`
   - Implemented directly with `ptr.alloc` / `ptr.realloc` (no `sret` `ptr.frame_alloc`, no `Result` tag unpacking, traps via `(unreachable)` on capacity overflow or OOM).
   - Loaded once per `Runtime` instance alongside user modules, so code is never duplicated across modules in multi-module apps.
   - Future shared `core` / `alloc` modules will extend this to UTF-8 validation, `core::num`, `core::fmt`, and `alloc::string` (see Phases 5–8 below).

2. **Thin per-type call sites in user modules:**
   - `llvm2wat` rewrites `RawVec<T>::grow_one(self)` call sites directly to `(call $__rust_alloc_grow_one (local.get $self) (i32.const <elem_size>))` importing from `"rust_alloc"` (or its stateless shortened form `"rust~vjr"` / `"raw~iTt"` by default):
     ```wat
     (import "rust~vjr" "raw~iTt" (func $__rust_alloc_grow_one (param ptr i32)))
     ...
     (call $__rust_alloc_grow_one (local.get $4) (i32.const 4))
     ```
   - Local `core`/`alloc` definitions are internalized and dead local `RawVec` bodies are skipped before lowering and Binaryen optimization.

---

## Current Implementation (Phases 1–4 — Complete)

### Phase 1 — Shared `rust_alloc.wat` Module & 32-bit ABI *(Complete)*
- **Canonical module:** [`runtime/rust_alloc.wat`](../runtime/rust_alloc.wat), embedded verbatim in [`src/runtime.cpp`](../src/runtime.cpp) via `rustAllocWatSource()` (with a unit test asserting byte-for-byte parity between the on-disk file and the embedded source).
- **32-bit `RawVecInner` ABI** (`cap: i32 @ 0`, `ptr: ptr @ 4`, updated in [`docs/targeting-wasm32.md`](targeting-wasm32.md)):
  - `raw_vec_finish_grow(self: ptr, new_cap: i32, elem_size: i32) -> ptr`: validates `elem_size > 0`, `new_cap > 0`, and `new_cap <= 2147483647 / elem_size`, allocates via `ptr.alloc(new_bytes)` when `old_cap == 0` or `ptr.realloc(old_ptr, new_bytes)` otherwise, and traps with `(unreachable)` on overflow or `ptr.is_null`.
  - `raw_vec_grow_amortized(self: ptr, len: i32, additional: i32, elem_size: i32)`: computes `required_cap = len + additional` with overflow checks, doubles `old_cap` (trapping if `old_cap > 1073741823`), applies Rust's `MIN_NON_ZERO_CAP` (`8` for 1-byte elements, `4` for `<= 1024`, else `1`), calls `raw_vec_finish_grow`, and writes `new_cap` @ 0 and `new_ptr` @ 4.
  - `raw_vec_grow_one(self: ptr, elem_size: i32)`: delegates to `raw_vec_grow_amortized(self, ptr.read_i32(self, 0), 1, elem_size)`.

### Phase 2 — Internalizing Non-Crate `core`/`alloc` Definitions in `llvm2wat` *(Complete)*
- Implemented in [`src/llvm2wat.cpp`](../src/llvm2wat.cpp) (`isRustStdDefiningCrate`) and controlled by `Llvm2WatOptions::internalizeStd` (default `true`, [`include/segmem/llvm2wat.hpp`](../include/segmem/llvm2wat.hpp)) and CLI flags `--internalize-std` / `--no-internalize-std` ([`src/llvm2wat_main.cpp`](../src/llvm2wat_main.cpp)).
- Inspects the root defining crate of Rust v0 mangled symbols (`_4core` / `_5alloc`) rather than naive substring matching, so user-crate trait impls and vtables (e.g. `Drop::drop` or `FnOnce::call_once` containing `_4core` in the trait path) keep their original linkage.
- Eliminates accidental `grow~*` and other `core`/`alloc` exports from compiled `rlib` modules.

### Phase 3 — Rewriting `RawVec` Calls to `rust_alloc` Imports in `llvm2wat` *(Complete)*
- Implemented in [`src/llvm2wat.cpp`](../src/llvm2wat.cpp) and controlled by `Llvm2WatOptions::sharedRustRuntime` (default `true`; CLI `--shared-rust-runtime` / `--import-rust-alloc` / `--no-shared-rust-runtime`).
- Before function lowering and Binaryen optimization, discovers local `RawVec<T>::grow_one`, `RawVecInner::grow_amortized`, and `RawVecInner::finish_grow` definitions, extracts constant element sizes where specialized, skips lowering dead local bodies, and rewrites both local and external `declare` call sites to `$__rust_alloc_grow_one`, `$__rust_alloc_grow_amortized`, or `$__rust_alloc_finish_grow`.
- Passes both the `"rust_alloc"` module name and field names through `formatSymbol()`, so with default stateless symbol shortening enabled (`shortenSymbols = true`), modules emit compact imports `(import "rust~vjr" "raw~iTt" ...)`.
- Handles both standard 4-/5-parameter `RawVecInner::grow_amortized` / `finish_grow` signatures and LLVM dead-argument-eliminated 3-/4-parameter `wasm32` `-O` forms (eliminating the last local `RawVec` body `$fn_grow_qjc` in [`examples/llvm_rust/16_reactive_signals/signals.wat`](../examples/llvm_rust/16_reactive_signals/signals.wat), reducing its total allocations by 1 and total bytes by 12).

### Phase 4 — Runtime Auto-Loading, Shortening Interop & Verification *(Complete)*
- **Auto-loading in `Runtime`:** [`Runtime::registerRustAllocRuntime()`](../include/segmem/runtime.hpp) and `autoLoadRustAlloc_` (default `true`) in [`src/runtime.cpp`](../src/runtime.cpp) automatically register the built-in `rust_alloc` module on demand whenever a loaded module imports `"rust_alloc"` or its default shortened form `"rust~vjr"`.
- **CLI override & opt-out:** `segmem` ([`src/main.cpp`](../src/main.cpp)) supports `--no-rust-alloc` to disable auto-loading and `--link rust_alloc=<file>` to explicitly override it with a custom `.wat`/`.wasm` module.
- **Shortening & minification integration:** `ShortenOptions::preserveModules` defaults to `{}` so both `host` and `rust_alloc` imports are shortened automatically while `Runtime` resolves both full and shortened names via `registerLinkedAliases`; `MinifyOptions::preserveModules` keeps `"rust_alloc"` preserved by default for external runtime auto-loading (see [`docs/symbol-shortening-and-minification.md`](symbol-shortening-and-minification.md)).
- **Test & example coverage:**
  - [`tests/test_runtime.cpp`](../tests/test_runtime.cpp): verifies `runtime/rust_alloc.wat` parity with `rustAllocWatSource()`, `cap == 0` allocation, doubling growth, large-element handling, overflow traps, on-demand auto-loading, `--no-rust-alloc` failure when unregistered, and shortened import auto-loading.
  - [`tests/test_llvm2wat.cpp`](../tests/test_llvm2wat.cpp): verifies standalone `Vec::push` lowering against external `RawVecInner` `declare`s and `core`/`alloc` internalization.
  - Regenerated `Vec`-growing examples now importing `"rust~vjr" "raw~iTt"` (`$__rust_alloc_grow_one`) with zero local `RawVec` growth bodies or `grow~*` exports:
    - [`examples/llvm_rust/03_heap_vec_and_box.wat`](../examples/llvm_rust/03_heap_vec_and_box.wat)
    - [`examples/llvm_rust/07_disjoint_set_library/dsu.wat`](../examples/llvm_rust/07_disjoint_set_library/dsu.wat)
    - [`examples/llvm_rust/14_cross_module_graph_bfs/bfs.wat`](../examples/llvm_rust/14_cross_module_graph_bfs/bfs.wat)
    - [`examples/llvm_rust/16_reactive_signals/signals.wat`](../examples/llvm_rust/16_reactive_signals/signals.wat)
    - [`examples/llvm_multilang/04_log_analytics_stress/analytics.wat`](../examples/llvm_multilang/04_log_analytics_stress/analytics.wat)

---

## Achieved Benefits
- **Smaller modules across the board:** Removed ~50–60 lines of duplicated `RawVec` growth code (plus `sret` `ptr.frame_alloc` frames) from Rust modules that push to a `Vec`.
- **Cleaner exports:** Eliminated accidental `grow~*` and `core`/`alloc` exports from `rlib` modules (including `16_reactive_signals`).
- **Standalone `Vec::push` without pre-sizing:** External `RawVecInner` `declare`s lower directly to `rust_alloc` imports and auto-link at runtime without bundling `liballoc.rlib` bitcode.
- **Extensible foundation:** The same import-and-share mechanism extends naturally to `core::fmt`, UTF-8 validation, sorting helpers, and eventually full Rust `std`.

---

## Verifying Coverage: How We Know Shareable `core`/`alloc` Code Is Moved

Every `core`/`alloc`/`___rustc` symbol appearing in compiled `.ll` files falls into one of four buckets:

1. **Allocator & panic shims (`declare`):** `___rust_alloc*`, `___rust_realloc`, `___rust_dealloc`, `core::panicking::*`, `handle_alloc_error`, `handle_error`, `slice_index_fail`, `unwrap_failed`, `assert_failed` — lowered directly in [`src/llvm2wat.cpp`](../src/llvm2wat.cpp) to `ptr.alloc`/`ptr.realloc`/`ptr.free` or `(unreachable)`.
2. **Non-generic `core`/`alloc` runtime helpers (`define`/`declare`):** Layout-parameterized or concrete stdlib helpers (e.g. `RawVecInner::*`, `alloc::string::from_utf16*`, `core::fmt::write`, `core::str::run_utf8_validation`) — **these belong in shared runtime modules**.
3. **Monomorphized generic `core`/`alloc` bodies (`define`):** Type-specific instantiations like `core::ptr::drop_glue`, `core::slice::sort::*`, or `Rc<T>::drop_slow` — **internalized in user modules** unless explicitly pre-sharded for common concrete types (see below).
4. **User-crate impls of `core` traits (`define`/`declare`):** User `Drop::drop` impls and `FnOnce::call_once` vtables — **stay in user modules with original linkage**.

To verify nothing shareable is missed as the codebase grows:
- **Unresolved `declare` check (`-O0` / standalone `--crate-type=lib`):** Compiling at `-O0` prevents `rustc` from inlining `libcore`/`liballoc` bodies, immediately surfacing any uncovered external `declare` as a link error in `llvm2wat`. (Standalone `Vec::push` against external `RawVecInner` `declare`s is already covered in [`tests/test_llvm2wat.cpp`](../tests/test_llvm2wat.cpp).)
- **Post-lowering `.wat`/`.wasm` assertions:** Assert zero user modules export `core`/`alloc` symbols (`grow~*`, etc.) and that `Vec`-growing modules import `"rust_alloc"` (`"rust~vjr"`) with zero local `ptr.realloc` bodies.
- **Diagnostic audit mode (`--warn-local-std`, future):** Have `llvm2wat` report any remaining locally defined `core`/`alloc` function (symbol + WAT size) after shared-runtime rewriting.
- **Cross-module duplication scan (future):** Scan `.ll` files for `core`/`alloc` `define`s appearing in ≥ 2 modules (ignoring crate-hash suffixes) to identify the next highest-value candidates to share.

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

## Phases 5–8 Implementation (Complete)

> [!NOTE]
> **Sequencing:** Built on [`docs/targeting-wasm32.md`](targeting-wasm32.md) (`wasm32-unknown-unknown`, 32-bit `ptr`, and 32-bit `RawVecInner { cap: i32 @ 0, ptr: ptr @ 4 }`).

### Phase 5 — Runtime Cyclic Linking & Remaining `llvm2wat` IR Gaps *(Complete)*
1. **Two-phase cyclic module linking in `Runtime` ([`src/runtime.cpp`](../src/runtime.cpp)):**
   - Implemented `collectDependencies` + `instantiateBatch` (Phase A: allocate instances, register defined functions/data segments, publish defined exports; Phase B: bind cross-module imports, re-exports, and globals; Phase C: run `(start ...)` in post-order).
   - Verified with 2-module mutual recursion and 3-module cycle + `(start ...)` tests in [`tests/test_runtime.cpp`](../tests/test_runtime.cpp).
2. **Dead-arg-eliminated 3-param `RawVecInner::grow_amortized(self, len, elem_size)` in `llvm2wat`:**
   - Matched in [`src/llvm2wat.cpp`](../src/llvm2wat.cpp), eliminating `$fn_grow_qjc` from [`examples/llvm_rust/16_reactive_signals/signals.wat`](../examples/llvm_rust/16_reactive_signals/signals.wat).
3. **`llvm2wat` IR coverage (`i128`, intrinsics, SIMD vector scalarization):**
   - Full `i128` constant parsing (`parseLlvmInt128`), load/store, arithmetic (`add`/`sub`/`mul`/`udiv`/`sdiv`/`urem`/`srem` via on-demand `$__segmem_udivrem128`), shifts (`shl`/`lshr`/`ashr`), comparisons (`icmp`), and casts (`trunc`/`zext`/`sext`).
   - Added `llvm.smul.with.overflow.*`, saturating arithmetic (`uadd`/`usub`/`sadd`/`ssub.sat`), `bswap`, `bitreverse`, `fshl`/`fshr`, `abs`, `scmp`/`ucmp`, narrow/`i128` `ctlz`/`cttz`/`ctpop`, and float `copysign`/`minnum`/`maxnum`/`minimum`/`maximum`/`round`/`rint`/`nearbyint`/`fma`.
   - Added `<N x T>` vector type/constant (`<...>` and `splat(...)`) parsing and scalarized lowering for vector arithmetic, comparisons, `select`, `extractelement`, `insertelement`, and `shufflevector`.
   - Verified in `testPhase5IrCoverage` ([`tests/test_llvm2wat.cpp`](../tests/test_llvm2wat.cpp)).

### Phase 6 — Demand-Driven Generic Specialization Extraction (`--mono-cache-dir`) *(Complete)*
1. **Canonical Rust v0 symbol parser in `llvm2wat` ([`src/llvm2wat.cpp`](../src/llvm2wat.cpp)):**
   - `parseRustV0Symbol()` extracts `(definingCrate, topSubmodule, canonicalSymbol, hasClosure)`, stripping trailing per-referencing-crate suffixes (`Cs...` / `B..._`).
2. **Extraction pass & CLI flags (`--mono-cache-dir <dir>`, `--mono-min-insts <N>`):**
   - Cross-crate non-closure monomorphizations above `monoMinInsts` (default 20) are extracted into `<monoCacheDir>/mono_<crate>_<hash>.wasm` on cache miss and imported on cache hit, preserving cyclic callbacks back into user modules (e.g. `types_mod ↔ mono_my_sorter_*`).
   - Verified in `testPhase6MonoCacheExtraction` ([`tests/test_llvm2wat.cpp`](../tests/test_llvm2wat.cpp)).

### Phase 7 — Automated Sharding of `libcore` & `liballoc` Bitcode *(Complete)*
1. **Subsystem sharding (`--shard-std-dir <out_dir>` & [`scripts/build_std_shards.sh`](../scripts/build_std_shards.sh)):**
   - `shardStdLlvmToDir()` partitions non-internal `core`/`alloc`/`std` definitions into subsystem `.wasm` shards (`rust_core_fmt`, `rust_core_str`, `rust_core_num`, `rust_alloc_string`, `rust_alloc_fmt`, etc.) while keeping `runtime/rust_alloc.wat` for `RawVec`.
2. **Automatic shard import routing & diagnostics:**
   - `opts_.routeStdShards` (default `true`; `--no-route-std-shards` opt-out) maps external `core`/`alloc`/`std` `declare`s to their subsystem shard names; `segmem -L <shard_dir>` discovers and links shards (including cross-shard cycles like `rust_core_str ↔ rust_core_fmt`) on demand.
   - Added `--warn-local-std` diagnostic flag (`Llvm2WatOptions::warnLocalStd`).
   - Verified in `testPhase7StdSharding` ([`tests/test_llvm2wat.cpp`](../tests/test_llvm2wat.cpp)).

### Phase 8 — Full Rust `std` Support & Host PAL (`std_pal`) *(Complete)*
1. **Thin host PAL (`std_pal`):**
   - Implemented [`Runtime::registerStdPalFuncs()`](../include/segmem/runtime.hpp) in [`src/runtime.cpp`](../src/runtime.cpp) (auto-registered in [`src/main.cpp`](../src/main.cpp)), providing `write_stdout`, `write_stderr`, `fill_random` (deterministic SplitMix64 or host `random_device`), `monotonic_time_ns`, `system_time_ns`, and `abort`.
   - Lowered `std::sys::random::*::hashmap_random_keys` to `std_pal::fill_random`, `hashbrown::raw::Fallibility::{alloc_err,capacity_overflow}` to trap/error shims, and zero-initialized live external `thread_local` globals (such as `RandomState::new::KEYS`) for single-threaded `wasm32`.
2. **End-to-end standard Rust example (no `#![no_std]`):**
   - Added [`examples/llvm_rust_std/01_std_collections/main.rs`](../examples/llvm_rust_std/01_std_collections/main.rs) using standard `Vec`, `String`, `BTreeMap`, `HashMap`, and `std_pal` (`write_stdout`, `monotonic_time_ns`) — compiles to an **18 KB** `.wasm` module and runs with zero leaked heap allocations in both VM and AArch64 `--jit` modes (`testPhase8FullStdAndPal` in [`tests/test_llvm2wat.cpp`](../tests/test_llvm2wat.cpp)).
