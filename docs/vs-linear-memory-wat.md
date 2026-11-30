# Comparing SegMem WAT vs. Optimized Linear-Memory WAT (`07_disjoint_set_library`)

This document outlines the options and recommended plan for compiling [`examples/llvm_rust/07_disjoint_set_library/`](../examples/llvm_rust/07_disjoint_set_library/) to heavily optimized **linear-memory WebAssembly (WAT)** so it can be compared apples-to-apples against the existing **SegMem WAT** ([`dsu.wat`](../examples/llvm_rust/07_disjoint_set_library/dsu.wat): 251 lines, 1,121 B `.wasm`; [`main.wat`](../examples/llvm_rust/07_disjoint_set_library/main.wat): 80 lines, 595 B `.wasm`).

**Goal:** Identify concrete codegen and optimization gaps where linear-memory WAT is currently tighter than SegMem WAT, and use those findings to optimize `llvm2wat` + [`src/binaryen_opt.cpp`](../src/binaryen_opt.cpp) so SegMem WAT is as close to—or better than—linear-memory WAT.

---

## Comparability Factors (Apples-to-Apples Controls)

To ensure every difference in the comparison reflects **segmented memory vs. linear memory codegen** rather than unrelated compilation differences, three variables must be controlled:

1. **Pointer width (`wasm64` vs. `wasm32`)**
   - [`dsu.ll`](../examples/llvm_rust/07_disjoint_set_library/dsu.ll) and [`main.ll`](../examples/llvm_rust/07_disjoint_set_library/main.ll) were compiled for `wasm64-unknown-unknown` (64-bit `usize`/pointers, 56-byte `Dsu`, 16-byte `(usize, usize)` edges).
   - Comparing against `wasm32` changes struct layouts (28-byte `Dsu`, 8-byte edges) and removes `i64`↔`i32` casts, conflating ABI width with memory model.
2. **Module boundary (2 separate modules vs. 1 linked module)**
   - SegMem keeps `dsu.wat` and `main.wat` as two independent modules linked at runtime.
   - Linking both crates into a single `.wasm` lets `wasm-opt` optimize across the module boundary unless kept separate.
3. **Allocator & panic runtime**
   - SegMem lowers `__rust_alloc*` / `__rust_realloc` / `__rust_dealloc` to single `ptr.*` instructions and panics (`panic_bounds_check`, `handle_error`) to `unreachable`.
   - Bundling `dlmalloc` / `talc` in linear memory adds hundreds of lines of allocator code. Importing `__rust_alloc*` as `"env"` functions and trapping on panic isolates pure `dsu`/`main` codegen (while a separate bundled-allocator build can still measure total deployment size).

---

## Options

| Option | Pipeline | Pros | Cons |
| :--- | :--- | :--- | :--- |
| **A. `wasm64` via existing `rustc +nightly` + `wasm-ld` + `wasm-opt` (Recommended)** | Compile `host.rs`, `dsu.rs`, and `main.rs` with the exact `wasm64-unknown-unknown` sysroot and flags from [`scripts/regen_ll.sh`](../scripts/regen_ll.sh) → `--emit=obj` → `wasm-ld` (separate modules, `--import-memory`, imported alloc shims, `unreachable` panic stubs) → `wasm-opt --enable-memory64 -O3 --converge` → `wasm-dis` | **True apples-to-apples:** identical LLVM 23 IR, 64-bit `Dsu` layout, `#[inline(never)]` boundaries, and Binaryen v120. Every diff is a real, actionable gap between LLVM's Wasm backend and `llvm2wat` + `binaryen_opt.cpp`. **All tools are already installed locally.** | Uses `memory64` (`i64` addresses) rather than the more common `wasm32` ABI. |
| **B. `wasm32` standard Rust (`wasm32-unknown-unknown`)** | `rustc --target wasm32-unknown-unknown` → `wasm-ld` → `wasm-opt -O3` → `wasm-dis` | Shows the industry-standard `wasm32` baseline and exposes what SegMem pays for 64-bit `usize` indices + `i32.wrap_i64` offsets. | Conflates 32-bit vs. 64-bit ABI with linear vs. segmented memory; requires installing the `wasm32-unknown-unknown` target via `rustup`. |
| **C. Direct `llc` on checked-in `dsu.ll` / `main.ll`** | `llc -march=wasm64` on existing `.ll` → `wasm-ld` → `wasm-opt -O3` | Guaranteed 100% identical input IR bytes. | System `llc` is LLVM 19.1.7, while the `.ll` files were emitted by `rustc` nightly (LLVM 23) with newer attributes (`captures(none)`, `range(...)`, etc.) that `llc-19` rejects without fragile text stripping. Option A already uses `rustc`'s built-in LLVM 23 directly. |
| **D. Self-contained single-module linear Wasm (with `dlmalloc` / `talc`)** | Link `dsu` + `main` + real allocator into one `.wasm` → `wasm-opt -O3` | Shows total deployment size (highlighting SegMem's advantage of not shipping a user-space allocator) and the cross-module optimization ceiling. | Allocator code and cross-module inlining muddy the 1:1 function-level codegen comparison. |

---

## Recommended Option: Option A

**Option A** holds the compiler (`rustc 1.102.0-nightly`), LLVM version (23), target ABI (`wasm64-unknown-unknown`), module split (`dsu` + `main`), and Binaryen version (v120) constant—isolating pure codegen and optimization differences between linear memory and SegMem. Option B (`wasm32`) and Option D (single-module / bundled allocator) can optionally be run as secondary reference points.

---

## Plan for Option A

### Step 1: Generate the Optimized `wasm64` Linear-Memory Baseline

1. Compile [`examples/llvm_rust/host.rs`](../examples/llvm_rust/host.rs), [`dsu.rs`](../examples/llvm_rust/07_disjoint_set_library/dsu.rs), and [`main.rs`](../examples/llvm_rust/07_disjoint_set_library/main.rs) with the exact flags from [`scripts/regen_ll.sh`](../scripts/regen_ll.sh):
   - `rustc +nightly --target wasm64-unknown-unknown --sysroot ~/.local/share/segmem-wasm64-sysroot --edition=2021 -C opt-level=2 -C panic=abort -C overflow-checks=off -C llvm-args=-vectorize-loops=false -C llvm-args=-vectorize-slp=false`
   - Emit relocatable WebAssembly object files (`--emit=obj`).
2. Provide a minimal stub object mapping `core::panicking::panic_bounds_check` and `alloc::raw_vec::handle_error` to `unreachable` (matching `llvm2wat`'s panic lowering), while keeping `__rust_alloc`, `__rust_alloc_zeroed`, `__rust_realloc`, and `__rust_dealloc` as `"env"` imports.
3. Link `dsu` and `main` as **two separate `.wasm` modules** via `rust-lld` / `wasm-ld` (`--no-entry --import-memory --allow-undefined` with explicit exports matching [`dsu.wat`](../examples/llvm_rust/07_disjoint_set_library/dsu.wat)'s 6 exports and [`main.wat`](../examples/llvm_rust/07_disjoint_set_library/main.wat)'s `main`).
4. Run `wasm-opt --enable-memory64 --enable-multivalue --enable-bulk-memory --enable-sign-ext --enable-nontrapping-float-to-int -O3 --converge` (and also inspect `-Oz`), then disassemble with `wasm-dis` into `dsu.linear64.wat` and `main.linear64.wat`.
5. *(Optional)* Link `dsu.o + main.o` into a single combined module to measure the cross-module optimization ceiling.

### Step 2: Quantitative & Function-by-Function Side-by-Side Diff

Compare `dsu.wat` vs. `dsu.linear64.wat` and `main.wat` vs. `main.linear64.wat` across:

- **Module-level metrics:** WAT lines, `.wasm` binary bytes, total locals, max locals/function, instruction counts, and `local.get` / `local.set` / `local.tee` counts.
- **Function-by-function diff** on all 7 functions (`components`, `union_batch`, `new`, `find`, `union`, `grow_one`, `main`), separating:
  - **Where SegMem is already ahead:** no `__stack_pointer` global prologue/epilogue, zero-initialized `ptr.alloc`, built-in `ptr.copy`, no bundled allocator.
  - **Where linear-memory WAT is currently cleaner** (cross-referenced with [`docs/binaryen-optimization-opportunities.md`](binaryen-optimization-opportunities.md)):
    1. **`ptr.add` + `ptr.read_*`/`ptr.write_*` offset folding** — e.g., `$fn_find_QXR` path-compression loop and `$fn_unio_LSp` rank/parent indexing vs. `i32.load offset=K`.
    2. **Repeated loads of `self.parent.ptr` / `self.parent.len`** in `$fn_unio_LSp` because `ptr.read_*` is not yet modeled as `readsMemory` in `funcEffectsMap`.
    3. **`ptr.to_i64` / `ptr.from_i64` roundtrips** in `$fn_new_UIs` and `$fn_grow_5Sx`.
    4. **Temporary 48-byte `ptr.frame_alloc` + two 24-byte `ptr.copy`s** in `$fn_new_UIs`.
    5. **Uncollapsed duplicate `(unreachable)` trap blocks** in `$fn_unio_LSp` (`$__blk_15` / `$__blk_16` / `$__blk_17`).

### Step 3: Prioritize & Implement Targeted SegMem Optimizations

1. Rank the gaps identified in Step 2 by impact on `07_disjoint_set_library` and generality across `examples/llvm_rust/`.
2. Implement the highest-leverage passes in [`src/binaryen_opt.cpp`](../src/binaryen_opt.cpp) (and [`src/llvm2wat.cpp`](../src/llvm2wat.cpp) / [`scripts/binaryen-pure-shims.patch`](../scripts/binaryen-pure-shims.patch) as needed).
3. Re-compile `07_disjoint_set_library`, run the full test suite (`make test`), verify bit-for-bit identical runtime output, and re-measure SegMem WAT vs. linear-memory WAT.
