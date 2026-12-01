# Comparing SegMem WAT vs. Optimized Linear-Memory WAT

> [!NOTE]
> **Status — Deferred:** Wait for [`docs/targeting-wasm32.md`](targeting-wasm32.md) to be completed before executing this plan, and revisit this document at that point. Once SegMem targets `wasm32` instead of `wasm64`, the baseline options (`wasm32` vs. `wasm64`), struct layouts, and expected codegen differences below should be re-evaluated accordingly.

This document outlines the methodology, options, and recommended plan for compiling project examples to heavily optimized **linear-memory WebAssembly (WAT)** so they can be compared apples-to-apples against their **SegMem WAT** counterparts.

[`examples/llvm_rust/07_disjoint_set_library/`](../examples/llvm_rust/07_disjoint_set_library/) ([`dsu.wat`](../examples/llvm_rust/07_disjoint_set_library/dsu.wat): 251 lines, 1,121 B `.wasm`; [`main.wat`](../examples/llvm_rust/07_disjoint_set_library/main.wat): 80 lines, 595 B `.wasm`) is the **first example** we will apply this method to; once validated, the same pipeline and diffing workflow can be expanded to more or all examples across `examples/llvm_rust/` and `examples/llvm_multilang/`.

**Goal:** Systematically identify concrete codegen and optimization gaps where linear-memory WAT is currently tighter than SegMem WAT, and use those findings to optimize `llvm2wat` + [`src/binaryen_opt.cpp`](../src/binaryen_opt.cpp) so SegMem WAT is as close to—or better than—linear-memory WAT across the entire suite.

---

## Comparability Factors (Apples-to-Apples Controls)

To ensure every difference in the comparison reflects **segmented memory vs. linear memory codegen** rather than unrelated compilation differences, three variables must be controlled:

1. **Pointer width (`wasm64` vs. `wasm32`)**
   - The checked-in LLVM IR files (e.g., [`dsu.ll`](../examples/llvm_rust/07_disjoint_set_library/dsu.ll) and [`main.ll`](../examples/llvm_rust/07_disjoint_set_library/main.ll)) were compiled for `wasm64-unknown-unknown` (64-bit `usize`/pointers; e.g., 56-byte `Dsu`, 16-byte `(usize, usize)` edges).
   - Comparing against `wasm32` changes struct layouts (28-byte `Dsu`, 8-byte edges) and removes `i64`↔`i32` casts, conflating ABI width with memory model.
2. **Module boundary (separate modules vs. 1 linked module)**
   - SegMem keeps multi-module examples (such as `dsu.wat` and `main.wat`) as independent modules linked at runtime.
   - Linking all crates into a single `.wasm` lets `wasm-opt` optimize across module boundaries unless kept separate.
3. **Allocator & panic runtime**
   - SegMem lowers `__rust_alloc*` / `__rust_realloc` / `__rust_dealloc` to single `ptr.*` instructions and panics (`panic_bounds_check`, `handle_error`) to `unreachable`.
   - Bundling `dlmalloc` / `talc` in linear memory adds hundreds of lines of allocator code. Importing `__rust_alloc*` as `"env"` functions and trapping on panic isolates pure module codegen (while a separate bundled-allocator build can still measure total deployment size).

---

## Options

| Option | Pipeline | Pros | Cons |
| :--- | :--- | :--- | :--- |
| **A. `wasm64` via existing `rustc +nightly` + `wasm-ld` + `wasm-opt` (Recommended)** | Compile each example's sources (e.g., `host.rs`, `dsu.rs`, `main.rs`) with the exact `wasm64-unknown-unknown` sysroot and flags from [`scripts/regen_ll.sh`](../scripts/regen_ll.sh) → `--emit=obj` → `wasm-ld` (separate modules, `--import-memory`, imported alloc shims, `unreachable` panic stubs) → `wasm-opt --enable-memory64 -O3 --converge` → `wasm-dis` | **True apples-to-apples:** identical LLVM 23 IR, 64-bit struct layouts, `#[inline(never)]` boundaries, and Binaryen v120. Every diff is a real, actionable gap between LLVM's Wasm backend and `llvm2wat` + `binaryen_opt.cpp`. **All tools are already installed locally** and easily scriptable across all examples. | Uses `memory64` (`i64` addresses) rather than the more common `wasm32` ABI. |
| **B. `wasm32` standard Rust (`wasm32-unknown-unknown`)** | `rustc --target wasm32-unknown-unknown` → `wasm-ld` → `wasm-opt -O3` → `wasm-dis` | Shows the industry-standard `wasm32` baseline and exposes what SegMem pays for 64-bit `usize` indices + `i32.wrap_i64` offsets. | Conflates 32-bit vs. 64-bit ABI with linear vs. segmented memory; requires installing the `wasm32-unknown-unknown` target via `rustup`. |
| **C. Direct `llc` on checked-in `.ll` files** | `llc -march=wasm64` on existing `.ll` → `wasm-ld` → `wasm-opt -O3` | Guaranteed 100% identical input IR bytes. | System `llc` is LLVM 19.1.7, while the `.ll` files were emitted by `rustc` nightly (LLVM 23) with newer attributes (`captures(none)`, `range(...)`, etc.) that `llc-19` rejects without fragile text stripping. Option A already uses `rustc`'s built-in LLVM 23 directly. |
| **D. Self-contained single-module linear Wasm (with `dlmalloc` / `talc`)** | Link all modules + real allocator into one `.wasm` → `wasm-opt -O3` | Shows total deployment size (highlighting SegMem's advantage of not shipping a user-space allocator) and the cross-module optimization ceiling. | Allocator code and cross-module inlining muddy the 1:1 function-level codegen comparison. |

---

## Recommended Option: Option A

**Option A** holds the compiler (`rustc 1.102.0-nightly`), LLVM version (23), target ABI (`wasm64-unknown-unknown`), module boundaries, and Binaryen version (v120) constant—isolating pure codegen and optimization differences between linear memory and SegMem. Because it reuses the exact toolchain and build structure from [`scripts/regen_ll.sh`](../scripts/regen_ll.sh), it also scales cleanly from a single pilot example to the full examples suite. Option B (`wasm32`) and Option D (single-module / bundled allocator) can optionally be run as secondary reference points.

---

## Plan for Option A

### Step 1: Build the Reusable `wasm64` Linear-Memory Pipeline (Pilot: `07_disjoint_set_library`)

Start with [`07_disjoint_set_library`](../examples/llvm_rust/07_disjoint_set_library/) as the first example, keeping the build steps clean and scriptable so additional examples can plug into the same flow:

1. Compile each crate (`host.rs`, library crates such as `dsu.rs`, and `main.rs`) with the exact flags from [`scripts/regen_ll.sh`](../scripts/regen_ll.sh):
   - `rustc +nightly --target wasm64-unknown-unknown --sysroot ~/.local/share/segmem-wasm64-sysroot --edition=2021 -C opt-level=2 -C panic=abort -C overflow-checks=off -C llvm-args=-vectorize-loops=false -C llvm-args=-vectorize-slp=false`
   - Emit relocatable WebAssembly object files (`--emit=obj`).
2. Provide a minimal reusable stub object mapping panic/OOM symbols (e.g., `core::panicking::panic_bounds_check`, `alloc::raw_vec::handle_error`) to `unreachable` (matching `llvm2wat`'s panic lowering), while keeping `__rust_alloc`, `__rust_alloc_zeroed`, `__rust_realloc`, and `__rust_dealloc` as `"env"` imports.
3. Link each crate into its own **separate `.wasm` module** via `rust-lld` / `wasm-ld` (`--no-entry --import-memory --allow-undefined` with explicit exports matching the SegMem `.wat` exports—for `07_disjoint_set_library`, `dsu.wat`'s 6 exports and `main.wat`'s `main`).
4. Run `wasm-opt --enable-memory64 --enable-multivalue --enable-bulk-memory --enable-sign-ext --enable-nontrapping-float-to-int -O3 --converge` (and also inspect `-Oz`), then disassemble with `wasm-dis` into `*.linear64.wat` (e.g., `dsu.linear64.wat` and `main.linear64.wat`).
5. *(Optional)* Also link all modules of an example into a single combined `.wasm` to measure the cross-module optimization ceiling.

### Step 2: Quantitative & Function-by-Function Side-by-Side Diff

Compare SegMem `.wat`/`.wasm` against `*.linear64.wat`/`.wasm` across:

- **Module-level metrics:** WAT lines, `.wasm` binary bytes, total locals, max locals/function, instruction counts, and `local.get` / `local.set` / `local.tee` counts.
- **Function-by-function diff** (starting with all 7 functions of `07_disjoint_set_library`: `components`, `union_batch`, `new`, `find`, `union`, `grow_one`, `main`), separating:
  - **Where SegMem is already ahead:** no `__stack_pointer` global prologue/epilogue, zero-initialized `ptr.alloc`, built-in `ptr.copy`, no bundled allocator.
  - **Where linear-memory WAT is currently cleaner** (cross-referenced with [`docs/binaryen-optimization-opportunities.md`](binaryen-optimization-opportunities.md))—initial expected hotspots in `07_disjoint_set_library`:
    1. **`ptr.add` + `ptr.read_*`/`ptr.write_*` offset folding** — e.g., `$fn_find_QXR` path-compression loop and `$fn_unio_LSp` rank/parent indexing vs. `i32.load offset=K`.
    2. **Repeated loads of `self.parent.ptr` / `self.parent.len`** in `$fn_unio_LSp` because `ptr.read_*` is not yet modeled as `readsMemory` in `funcEffectsMap`.
    3. **`ptr.to_i64` / `ptr.from_i64` roundtrips** in `$fn_new_UIs` and `$fn_grow_5Sx`.
    4. **Temporary 48-byte `ptr.frame_alloc` + two 24-byte `ptr.copy`s** in `$fn_new_UIs`.
    5. **Uncollapsed duplicate `(unreachable)` trap blocks** in `$fn_unio_LSp` (`$__blk_15` / `$__blk_16` / `$__blk_17`).

### Step 3: Prioritize & Implement Targeted SegMem Optimizations

1. Rank the gaps identified in Step 2 by impact on `07_disjoint_set_library` and generality across `examples/llvm_rust/`.
2. Implement the highest-leverage passes in [`src/binaryen_opt.cpp`](../src/binaryen_opt.cpp) (and [`src/llvm2wat.cpp`](../src/llvm2wat.cpp) / [`scripts/binaryen-pure-shims.patch`](../scripts/binaryen-pure-shims.patch) as needed).
3. Re-compile `07_disjoint_set_library` and the rest of the examples, run the full test suite (`make test`), verify bit-for-bit identical runtime output, and re-measure SegMem WAT vs. linear-memory WAT.

### Step 4: Scale Out to More / All Examples

Once the pipeline and metrics harness are proven on `07_disjoint_set_library`:

1. Generalize Step 1 into a reusable comparison script (mirroring [`scripts/regen_ll.sh`](../scripts/regen_ll.sh)) that can run on any single example or batch-run across all of `examples/llvm_rust/` (and optionally C/C++ examples in `examples/llvm_multilang/` via `clang --target=wasm64-unknown-unknown`).
2. Generate an aggregate comparison table (SegMem vs. linear-memory `.wasm` bytes, WAT lines, locals, and instruction counts) across the expanded examples to uncover patterns that `07_disjoint_set_library` doesn't exercise (e.g., `dyn` trait vtables / `call_ref`, enums/niches, slices/loops, larger multi-module graphs like `16_reactive_signals` and `04_log_analytics_stress`).
3. Feed each new batch of gaps back into Step 3 iteratively until SegMem WAT matches or beats linear-memory WAT across the suite.
