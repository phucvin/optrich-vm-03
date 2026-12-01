# Binaryen (`libbinaryen` / `wasm-opt`) Optimization Bridge

`segmem-vm-01` runs a native C++ **Lower → Binaryen → Lift** optimization bridge ([`src/binaryen_opt.cpp`](../src/binaryen_opt.cpp)) by default inside `compileLlvmToWat()` (`Llvm2WatOptions::optimizeWithBinaryen = true`, `-O3`; pass `--no-binaryen` to disable). It reuses Binaryen's passes (`--coalesce-locals`, `--simplify-locals`, `--reorder-locals`, `--local-cse`, `--optimize-instructions`, `--remove-unused-brs`, `--merge-blocks`, `--vacuum`, `--dce`) without requiring Python at runtime or re-implementing CFG liveness and register-like slot allocation.

The bridge supports two execution modes:
1. **In-process `libbinaryen.a` (`SEGMEM_USE_LIBBINARYEN`, recommended):** Auto-enabled by [`Makefile`](../Makefile) whenever `third_party/binaryen/build/lib/libbinaryen.a` is present. Eliminates `fork`/`execvp` and `/tmp` file I/O, and models pure SegMem value shims (`ptr.add`, `ptr.to_i32`, `ptr.from_i32`, `funcref.to_i32`, `funcref.from_i32`) as effect-free and non-generative so Binaryen's `LocalCSE`, `DCE`, and `CodePushing` can optimize them.
2. **Subprocess `wasm-opt` fallback (`USE_LIBBINARYEN=0`):** Used automatically when `libbinaryen.a` has not been built; requires only stock `wasm-opt` on `PATH` (all `"__segmem"` shims remain opaque imports).

---

## Why Local Coalescing Matters in SegMem

`llvm2wat` lowers LLVM SSA values into fresh WAT locals without cross-statement slot reuse. Beyond WAT/Wasm size, high local counts directly affect runtime performance in `segmem-vm-01`:

1. **Per-call prologue zero-initialization:** Both the interpreter ([`src/vm.cpp`](../src/vm.cpp)) and the AArch64 baseline JIT ([`src/jit.cpp`](../src/jit.cpp)) zero-initialize `[paramCount .. localCount)` on every function call. In `examples/llvm_multilang/04_log_analytics_stress/analytics.wat`, recursive `$fn_lt_t00` (Rust's driftsort) originally declared **725 locals** (~5.8 KB zeroed per call, ~2.9 KB of unrolled `STR XZR` instructions in the JIT prologue).
2. **8-bit VM superinstruction cutoff (`< 256`):** Fused load/store/branch superinstructions in [`src/compiler.cpp`](../src/compiler.cpp) pack local indices into 8-bit fields (`<= 0xFF`). Any local at index `>= 256` cannot participate in superinstruction fusion. Binaryen's `--coalesce-locals` + `--reorder-locals` both shrinks local counts well below 256 and places the hottest locals at the lowest indices.

---

## How the Bridge Works

Stock `wasm-opt` does not understand SegMem's `ptr` type (`0x6E`) or `ptr.*` instructions directly. [`src/binaryen_opt.cpp`](../src/binaryen_opt.cpp) bridges the gap in three mechanical stages:

### 1. Lower (SegMem WAT → Standard Wasm + GC / Multivalue WAT)
| SegMem construct | Standard Wasm lowering | Why |
|---|---|---|
| `ptr` | `eqref` | Distinct from `i32`/`i64`/`funcref` (so `--coalesce-locals` never mixes pointers with integers) and supports `ref.eq`. |
| `(ptr.null)` | `(ref.null eq)` | Standard Wasm GC null reference. |
| `(ptr.is_null p)` | `(ref.is_null p)` | Binaryen knows `ref.is_null` is pure. |
| `(ptr.eq a b)` | `(ref.eq a b)` | Binaryen knows `ref.eq` is pure and folds `(ref.eq p (ref.null eq))` → `(ref.is_null p)`. |
| `(ptr.ne a b)` | `(i32.eqz (ref.eq a b))` | Pure comparison foldable by Binaryen. |
| `(ptr.data $g)` | `(global.get $__pdata_g)` | Lowered to an immutable imported global (`"__segmem_pdata"`) so Binaryen treats data-segment pointer lookups as pure. |
| `ptr.add`, `ptr.to_i32`, `ptr.from_i32`, `funcref.to_i32`, `funcref.from_i32` | `(call $__op_...)` | Typed shim imports in `"__segmem"`. In `libbinaryen` mode, marked effect-free (`PassOptions::funcEffectsMap`) and non-generative ([`scripts/binaryen-pure-shims.patch`](../scripts/binaryen-pure-shims.patch)) so `LocalCSE`/`DCE` can deduplicate and eliminate them. |
| Other `ptr.*`, `call_ref` | `(call $__op_...)` | Typed shim imports in `"__segmem"` / `"__segmem_call_ref"`. Kept opaque so Binaryen conservatively preserves memory ordering, allocation/free lifetime, and traps. |
| `(select a b c)` on `ptr`/`funcref` | `(select (result eqref\|funcref) a b c)` | Required by Wasm reference-types validation. |
| `(ref.func $f)` | `(elem declare func ...)` | Required by Wasm reference-types validation. |
| `(data $g "...")` | Stored out-of-band | Re-attached verbatim on lift. |

### 2. Optimize (In-Process `libbinaryen` or `wasm-opt`)

- **In-process `libbinaryen` (`SEGMEM_USE_LIBBINARYEN`):**
  1. Parses the lowered WAT in memory with `wasm::WATParser::parseModule` (`GC | Multivalue | ReferenceTypes | TruncSat | SignExt`).
  2. Populates `PassOptions::funcEffectsMap` with zero-effect `wasm::EffectAnalyzer` entries for `__op_ptr_add`, `__op_ptr_to_i32`, `__op_ptr_from_i32`, `__op_funcref_to_i32`, and `__op_funcref_from_i32`.
  3. Runs `wasm::PassRunner::addDefaultOptimizationPasses()` at the requested opt level (`-O0`..`-O4`, `-Os`, `-Oz`). Because [`scripts/binaryen-pure-shims.patch`](../scripts/binaryen-pure-shims.patch) also exempts those 5 shims from `GenerativityScanner::visitCall` in Binaryen's `src/ir/properties.cpp`, `LocalCSE` caches repeated pure `ptr.add` expressions (e.g., frame-offset pointers passed across multiple calls) into locals automatically.
  4. Serializes the optimized `wasm::Module` back to WAT text in memory (`Colors::setEnabled(false)`).
- **Subprocess fallback (`USE_LIBBINARYEN=0`):** Runs stock `wasm-opt` via `fork`/`execvp`:

```bash
wasm-opt --enable-gc --enable-multivalue --enable-reference-types \
         --enable-nontrapping-float-to-int --enable-sign-ext \
         -S <lowered.wat> -o <opt.wat> -O3
```

### 3. Lift (Optimized Wasm WAT → SegMem WAT)
- Reverses the 1-to-1 mappings (`eqref` → `ptr`, `ref.null eq` → `ptr.null`, `ref.is_null` → `ptr.is_null`, `ref.eq` → `ptr.eq`, shim `call`s → `ptr.*`/`call_ref`, data `global.get` → `ptr.data`).
- Strips `(result ...)` from `select`, removes `(elem declare ...)`, strips `"__segmem*"` shim imports, and re-attaches original `(type ...)` and `(data ...)` declarations.
- **Desugars Binaryen `tuple` pseudo-ops:** `wasm-opt -S` represents multi-value locals/expressions internally as `(local $t (tuple ...))`, `tuple.make`, and `tuple.extract`. The lifter expands tuple locals into scalar slots (`$t__t0`, `$t__t1`, ...) and desugars `tuple.extract` via zero-cost `(block (result T) ...)`.

---

## Usage

### Prerequisite / Building `libbinaryen.a`

- **Recommended (in-process `libbinaryen.a` with pure-shim CSE):**
  ```bash
  # Clones Binaryen version_120 into third_party/binaryen, applies
  # scripts/binaryen-pure-shims.patch, and builds libbinaryen.a
  make binaryen

  # Rebuild segmem / llvm2wat / test_llvm2wat (auto-detects libbinaryen.a)
  make all
  ```
  `libbinaryen.a` is linked only into LLVM-facing binaries (`segmem`, `llvm2wat`, `test_llvm2wat`); core VM targets (`test_wat_vm`, `test_runtime`, `test_jit`) remain Binaryen-free.
  *(Note: distro packages such as Debian's `libbinaryen.so` only export the C API `binaryen-c.h`, which cannot override import effects or `GenerativityScanner`, so `make binaryen` builds the static C++ library.)*
- **Fallback (stock `wasm-opt` subprocess):**
  Install Binaryen so `wasm-opt` is on `PATH` (e.g., `sudo apt-get install binaryen` on Debian/Ubuntu, or `brew install binaryen` on macOS). You can also force the subprocess path explicitly with `make USE_LIBBINARYEN=0`.

### Via `llvm2wat`
```bash
# Emit Binaryen-optimized WAT (enabled by default at -O3)
./build/llvm2wat input.ll -o output.wat

# Emit unoptimized WAT (keeps LLVM SSA names and basic-block comments)
./build/llvm2wat input.ll --no-binaryen -o output.wat

# Emit Binaryen-optimized SegMem .wasm binary with a custom opt level
./build/llvm2wat input.ll --binaryen-opt -Oz -o output.wasm

# Combine with whole-graph minification or stateless symbol shortening
./build/llvm2wat --minify-dir examples/llvm_multilang/04_log_analytics_stress -o /tmp/min_opt
./build/llvm2wat --shorten-dir examples/llvm_rust/16_reactive_signals -o /tmp/short_opt
```

---

## Measured Impact

Verified across all **58 `.wat` files** in `examples/` (all 58 lower, optimize with `-O3`, and lift cleanly) and end-to-end in both VM and AArch64 `--jit` modes with bit-for-bit identical output.

### Top 10 Largest WAT Files (`wasm-opt -O3`)

| File | Lines | WAT Size (KB) | Total Locals | Max Locals / fn | `get / set / tee` |
|---|---:|---:|---:|---:|---:|
| `16_reactive_signals/signals.wat` | 2,858 → 2,001 (-30%) | 133.3 → 90.0 (-32%) | 675 → 261 (-61%) | 116 → 30 | 1508/728/0 → 1116/351/232 |
| `04_log_analytics_stress/analytics.wat` | 2,773 → 894 (-68%) | 160.7 → 61.9 (-61%) | 939 → 102 (-89%) | **725 → 49 (-93%)** | 2209/1120/0 → 1316/229/310 |
| `16_reactive_signals/main.wat` | 860 → 618 (-28%) | 52.0 → 37.2 (-28%) | 210 → 58 (-72%) | 134 → 25 | 495/213/0 → 334/98/66 |
| `04_log_analytics_stress/parser.wat` | 667 → 304 (-54%) | 32.9 → 16.9 (-49%) | 105 → 14 (-87%) | 105 → 14 | 393/271/0 → 195/71/21 |
| `04_log_analytics_stress/codec.wat` | 536 → 325 (-39%) | 23.0 → 15.1 (-34%) | 117 → 32 (-73%) | 55 → 15 | 321/173/0 → 235/75/27 |
| `07_disjoint_set_library/dsu.wat` | 517 → 310 (-40%) | 22.8 → 13.5 (-41%) | 111 → 39 (-65%) | 35 → 11 | 286/138/0 → 191/45/27 |
| `04_log_analytics_stress/main.wat` | 506 → 288 (-43%) | 29.9 → 18.8 (-37%) | 96 → 22 (-77%) | 66 → 17 | 311/113/0 → 213/25/30 |
| `14_cross_module_graph_bfs/bfs.wat` | 489 → 256 (-48%) | 24.2 → 12.3 (-49%) | 117 → 31 (-74%) | 82 → 21 | 274/162/0 → 162/57/20 |
| `16_reactive_signals/pricing.wat` | 473 → 239 (-49%) | 24.8 → 12.5 (-50%) | 108 → 25 (-77%) | 19 → 5 | 284/114/0 → 150/32/20 |
| `03_heap_vec_and_box.wat` | 386 → 224 (-42%) | 18.1 → 10.2 (-44%) | 86 → 20 (-77%) | 38 → 9 | 221/103/0 → 127/32/23 |
| **Total (10 files)** | **10,065 → 5,459 (-45.8%)** | **521.7 → 288.3 (-44.7%)** | **2,564 → 604 (-76.4%)** | — | **6302/3135/0 → 4039/1015/776 (-38.2%)** |

### Compiled `.wasm` Binary Size
- `analytics.wasm`: `12 KB → 6.2 KB` (**-48%**)
- `signals.wasm`: `11 KB → 8.4 KB` (**-24%**)
- `04_log_analytics_stress` (`--minify-dir` across all 4 modules): `19,079 B → 11,302 B` (**-40.8%**)

### Pure-Shim CSE Impact (`libbinaryen.a` + `binaryen-pure-shims.patch`)
Modeling `ptr.add`, `ptr.to_i32`, `ptr.from_i32`, `funcref.to_i32`, and `funcref.from_i32` as effect-free and non-generative improved **20 `.wat` snapshots** across `examples/llvm_rust/` and `examples/llvm_multilang/`. For example, in [`examples/llvm_rust/07_disjoint_set_library/main.wat`](../examples/llvm_rust/07_disjoint_set_library/main.wat):
- **Before (stock `wasm-opt`):** `(ptr.add (local.get $0) (i32.const 112))` was recomputed **9 times** across calls to `dsu::new`, `dsu::union_batch`, `dsu::components`, and 6× `dsu::find`.
- **After (`libbinaryen` pure shims):** Collapsed to **1× `(local.tee $1 (ptr.add (local.get $0) (i32.const 112)))`** + **8× `(local.get $1)`** (reusing `$1`, 0 extra locals), shrinking `main.wasm` from **633 B → 595 B (-6.0%)**.

### End-to-End CLI Latency (30-run avg, includes WAT parse + compile + execute)
- `04_log_analytics_stress` (VM): `171.7 ms → 115.3 ms` (**-32.8%**)
- `04_log_analytics_stress` (JIT): `145.0 ms → 105.5 ms` (**-27.3%**)
- `16_reactive_signals` (VM): `113.2 ms → 87.7 ms` (**-22.5%**)
- `16_reactive_signals` (JIT): `115.4 ms → 92.1 ms` (**-20.1%**)

---

## Limitations & Remaining Headroom

Because memory and allocation `ptr.*` ops (`ptr.read_*`, `ptr.write_*`, `ptr.alloc`, `ptr.free`, etc.) remain opaque imports, Binaryen conservatively avoids reordering or eliminating across them:
- **No load CSE / dead-load elimination** across `ptr.read_*` (safe by default, since `ptr.read_*` can trap on OOB).
- **No SegMem-specific same-segment `ptrtoint` folding** (e.g., collapsing `ptr.to_i32` roundtrips or pointer comparisons when both segments are known equal—best handled directly in `llvm2wat.cpp` or custom Binaryen IR passes).
- **Optional future native fixes in `llvm2wat.cpp`:** Avoiding redundant `$__t` temps in `umin`/`umax` would also improve unoptimized WAT output when `--no-binaryen` is used.

For a full audit of remaining Binaryen optimization opportunities across all 33 `.wat` files in `examples/llvm_rust/` (including `ptr.add` offset folding, inlining `hasCalls` exemption, `licm`, `ptr.is_null` flow, and `ptr.frame_alloc` SROA), see [`binaryen-optimization-opportunities.md`](binaryen-optimization-opportunities.md).
