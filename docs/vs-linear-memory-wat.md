# Comparing SegMem WAT vs. Optimized Linear-Memory WAT

> [!NOTE]
> **Status — Ready for `wasm32` Comparison:** [`docs/targeting-wasm32.md`](targeting-wasm32.md) has landed, so SegMem now targets `wasm32-unknown-unknown` directly. Option B (`wasm32-unknown-unknown` linear memory vs. `wasm32-unknown-unknown` SegMem) is now a direct apples-to-apples comparison without any 32-bit vs. 64-bit ABI mismatch.

This document outlines the methodology, options, and recommended plan for compiling project examples to heavily optimized **linear-memory WebAssembly (WAT)** so they can be compared apples-to-apples against their **SegMem WAT** counterparts.

[`examples/llvm_rust/07_disjoint_set_library/`](../examples/llvm_rust/07_disjoint_set_library/) ([`dsu.wat`](../examples/llvm_rust/07_disjoint_set_library/dsu.wat): 199 lines; [`main.wat`](../examples/llvm_rust/07_disjoint_set_library/main.wat): 71 lines) is the **first example** we will apply this method to; once validated, the same pipeline and diffing workflow can be expanded to more or all examples across `examples/llvm_rust/` and `examples/llvm_multilang/`.

**Goal:** Systematically identify concrete codegen and optimization gaps where linear-memory WAT is currently tighter than SegMem WAT, and use those findings to optimize `llvm2wat` + [`src/binaryen_opt.cpp`](../src/binaryen_opt.cpp) so SegMem WAT is as close to—or better than—linear-memory WAT across the entire suite.

---

## Comparability Factors (Apples-to-Apples Controls)

To ensure every difference in the comparison reflects **segmented memory vs. linear memory codegen** rather than unrelated compilation differences, three variables must be controlled:

1. **Pointer width (`wasm32-unknown-unknown` on both sides)**
   - Both SegMem's checked-in `.ll` files (e.g., [`dsu.ll`](../examples/llvm_rust/07_disjoint_set_library/dsu.ll) and [`main.ll`](../examples/llvm_rust/07_disjoint_set_library/main.ll)) and standard linear-memory Rust Wasm now target **`wasm32-unknown-unknown`** (32-bit `usize`/pointers; e.g., 28-byte `Dsu`, 8-byte `(usize, usize)` edges).
   - Holding the target triple, `rustc` version, and flags identical guarantees zero ABI-width mismatch.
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
| **A. `wasm32` via stable `rustc` + `wasm-ld` + `wasm-opt` (Recommended)** | Compile each example's sources (`host.rs`, `dsu.rs`, `main.rs`) with the exact `wasm32-unknown-unknown` flags from [`scripts/regen_ll.sh`](../scripts/regen_ll.sh) → `--emit=obj` → `wasm-ld` (separate modules, `--import-memory`, imported alloc shims, `unreachable` panic stubs) → `wasm-opt -O3 --converge` → `wasm-dis` | **True apples-to-apples:** identical stable `rustc`, identical 32-bit struct layouts, identical `#[inline(never)]` boundaries, and identical Binaryen v120. Every diff is a real, actionable gap between LLVM's `wasm32` backend and `llvm2wat` + `binaryen_opt.cpp`. | Separate modules still need a tiny reusable stub object for panic/OOM → `unreachable`. |
| **B. Direct `llc` on checked-in `.ll` files** | `llc -march=wasm32` on existing `.ll` → `wasm-ld` → `wasm-opt -O3` | Guaranteed 100% identical input IR bytes. | System `llc` may lag behind `rustc`'s bundled LLVM version and reject newer IR attributes without text stripping. Option A uses `rustc`'s built-in LLVM directly. |
| **C. Self-contained single-module linear Wasm (with `dlmalloc` / `talc`)** | Link all modules + real allocator into one `.wasm` → `wasm-opt -O3` | Shows total deployment size (highlighting SegMem's advantage of not shipping a user-space allocator) and the cross-module optimization ceiling. | Allocator code and cross-module inlining muddy the 1:1 function-level codegen comparison. |

---

## Recommended Option: Option A

**Option A** holds the compiler (stable `rustc`), LLVM version, target ABI (`wasm32-unknown-unknown`), module boundaries, and Binaryen version (v120) constant—isolating pure codegen and optimization differences between linear memory and SegMem. Because it reuses the exact toolchain and build structure from [`scripts/regen_ll.sh`](../scripts/regen_ll.sh), it scales cleanly from a single pilot example to the full examples suite. Option C (single-module / bundled allocator) can optionally be run as a secondary reference point.

---

## Plan for Option A

### Step 1: Build the Reusable `wasm32` Linear-Memory Pipeline (Pilot: `07_disjoint_set_library`)

Start with [`07_disjoint_set_library`](../examples/llvm_rust/07_disjoint_set_library/) as the first example, keeping the build steps clean and scriptable so additional examples can plug into the same flow:

1. Compile each crate (`host.rs`, library crates such as `dsu.rs`, and `main.rs`) with the exact flags from [`scripts/regen_ll.sh`](../scripts/regen_ll.sh):
   - `rustc --target wasm32-unknown-unknown --edition=2021 -C opt-level=2 -C panic=abort -C overflow-checks=off -C llvm-args=-vectorize-loops=false -C llvm-args=-vectorize-slp=false`
   - Emit relocatable WebAssembly object files (`--emit=obj`).
2. Provide a minimal reusable stub object mapping panic/OOM symbols (e.g., `core::panicking::panic_bounds_check`, `alloc::raw_vec::handle_error`) to `unreachable` (matching `llvm2wat`'s panic lowering), while keeping `__rust_alloc`, `__rust_alloc_zeroed`, `__rust_realloc`, and `__rust_dealloc` as `"env"` imports.
3. Link each crate into its own **separate `.wasm` module** via `rust-lld` / `wasm-ld` (`--no-entry --import-memory --allow-undefined` with explicit exports matching the SegMem `.wat` exports—for `07_disjoint_set_library`, `dsu.wat`'s 5 exports and `main.wat`'s `main`).
4. Run `wasm-opt --enable-multivalue --enable-bulk-memory --enable-sign-ext --enable-nontrapping-float-to-int -O3 --converge` (and also inspect `-Oz`), then disassemble with `wasm-dis` into `*.linear32.wat` (e.g., `dsu.linear32.wat` and `main.linear32.wat`).
5. *(Optional)* Also link all modules of an example into a single combined `.wasm` to measure the cross-module optimization ceiling.

### Step 2: Quantitative & Function-by-Function Side-by-Side Diff

Compare SegMem `.wat`/`.wasm` against `*.linear32.wat`/`.wasm` across:

- **Module-level metrics:** WAT lines, `.wasm` binary bytes, total locals, max locals/function, instruction counts, and `local.get` / `local.set` / `local.tee` counts.
- **Function-by-function diff** (starting with all 6 functions of `07_disjoint_set_library`: `components`, `union_batch`, `new`, `find`, `union`, `main`), separating:
  - **Where SegMem is already ahead:** no `__stack_pointer` global prologue/epilogue, zero-initialized `ptr.alloc`, built-in `ptr.copy`, shared `rust_alloc` growth helper, no bundled allocator.
  - **Where linear-memory WAT is currently cleaner** (cross-referenced with [`docs/binaryen-optimization-opportunities.md`](binaryen-optimization-opportunities.md))—initial expected hotspots in `07_disjoint_set_library`:
    1. **`ptr.add` + `ptr.read_*`/`ptr.write_*` offset folding** — e.g., `$fn_find_QXR` path-compression loop and `$fn_unio_LSp` rank/parent indexing vs. `i32.load offset=K`.
    2. **Repeated loads of `self.parent.ptr` / `self.parent.len`** in `$fn_unio_LSp` because `ptr.read_*` is not yet modeled as `readsMemory` in `funcEffectsMap`.
    3. **`ptr.to_i32` / `ptr.from_i32` roundtrips** in `$fn_new_UIs`.
    4. **Temporary 24-byte `ptr.frame_alloc` + two 12-byte `ptr.copy`s** in `$fn_new_UIs`.
    5. **Uncollapsed duplicate `(unreachable)` trap blocks** in `$fn_unio_LSp` (`$__blk_15` / `$__blk_16` / `$__blk_17`).

### Step 3: Prioritize & Implement Targeted SegMem Optimizations

1. Rank the gaps identified in Step 2 by impact on `07_disjoint_set_library` and generality across `examples/llvm_rust/`.
2. Implement the highest-leverage passes in [`src/binaryen_opt.cpp`](../src/binaryen_opt.cpp) (and [`src/llvm2wat.cpp`](../src/llvm2wat.cpp) / [`scripts/binaryen-pure-shims.patch`](../scripts/binaryen-pure-shims.patch) as needed).
3. Re-compile `07_disjoint_set_library` and the rest of the examples, run the full test suite (`make test`), verify bit-for-bit identical runtime output, and re-measure SegMem WAT vs. linear-memory WAT.

### Step 4: Scale Out to More / All Examples

Once the pipeline and metrics harness are proven on `07_disjoint_set_library`:

1. Generalize Step 1 into a reusable comparison script (mirroring [`scripts/regen_ll.sh`](../scripts/regen_ll.sh)) that can run on any single example or batch-run across all of `examples/llvm_rust/` (and optionally C/C++ examples in `examples/llvm_multilang/` via `clang --target=wasm32-unknown-unknown`).
2. Generate an aggregate comparison table (SegMem vs. linear-memory `.wasm` bytes, WAT lines, locals, and instruction counts) across the expanded examples to uncover patterns that `07_disjoint_set_library` doesn't exercise (e.g., `dyn` trait vtables / `call_ref`, enums/niches, slices/loops, larger multi-module graphs like `16_reactive_signals` and `04_log_analytics_stress`).
3. Feed each new batch of gaps back into Step 3 iteratively until SegMem WAT matches or beats linear-memory WAT across the suite.
