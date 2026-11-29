# Binaryen (`wasm-opt`) Optimization Bridge

`optrich-vm-03` runs a native C++ **Lower → `wasm-opt` → Lift** optimization bridge ([`src/binaryen_opt.cpp`](../src/binaryen_opt.cpp), with a standalone Python CLI equivalent at [`scripts/opt_wat_binaryen.py`](../scripts/opt_wat_binaryen.py)) by default inside `compileLlvmToWat()` (`Llvm2WatOptions::optimizeWithBinaryen = true`, `-O3`; pass `--no-binaryen` to disable). It lets Optrich WAT and `.wasm` modules reuse stock Binaryen passes (`--coalesce-locals`, `--simplify-locals`, `--reorder-locals`, `--optimize-instructions`, `--remove-unused-brs`, `--merge-blocks`, `--vacuum`, `--dce`) without forking Binaryen, requiring Python at runtime, or re-implementing CFG liveness and register-like slot allocation.

---

## Why Local Coalescing Matters in Optrich

`llvm2wat` lowers LLVM SSA values into fresh WAT locals without cross-statement slot reuse. Beyond WAT/Wasm size, high local counts directly affect runtime performance in `optrich-vm-03`:

1. **Per-call prologue zero-initialization:** Both the interpreter ([`src/vm.cpp`](../src/vm.cpp)) and the AArch64 baseline JIT ([`src/jit.cpp`](../src/jit.cpp)) zero-initialize `[paramCount .. localCount)` on every function call. In `examples/llvm_multilang/04_log_analytics_stress/analytics.wat`, recursive `$fn_lt_t00` (Rust's driftsort) originally declared **725 locals** (~5.8 KB zeroed per call, ~2.9 KB of unrolled `STR XZR` instructions in the JIT prologue).
2. **8-bit VM superinstruction cutoff (`< 256`):** Fused load/store/branch superinstructions in [`src/compiler.cpp`](../src/compiler.cpp) pack local indices into 8-bit fields (`<= 0xFF`). Any local at index `>= 256` cannot participate in superinstruction fusion. Binaryen's `--coalesce-locals` + `--reorder-locals` both shrinks local counts well below 256 and places the hottest locals at the lowest indices.

---

## How the Bridge Works

Stock `wasm-opt` does not understand Optrich's `handle` type or `mem.*` instructions directly. [`scripts/opt_wat_binaryen.py`](../scripts/opt_wat_binaryen.py) bridges the gap in three mechanical stages:

### 1. Lower (Optrich WAT → Standard Wasm + GC / Multivalue WAT)
| Optrich construct | Standard Wasm lowering | Why |
|---|---|---|
| `handle` | `eqref` | Distinct from `i32`/`i64`/`funcref` (so `--coalesce-locals` never mixes handles with integers) and supports `ref.eq`. |
| `(handle.null)` | `(ref.null eq)` | Standard Wasm GC null reference. |
| `(mem.is_null h)` | `(ref.is_null h)` | Binaryen knows `ref.is_null` is pure. |
| `(mem.eq a b)` | `(ref.eq a b)` | Binaryen knows `ref.eq` is pure and folds `(ref.eq h (ref.null eq))` → `(ref.is_null h)`. |
| `(mem.data $g)` | `(global.get $__data_g)` | Lowered to an immutable imported global (`"__optrich_data"`) so Binaryen treats data-segment handle lookups as pure. |
| `mem.*`, `handle.to_i32`/`from_i32`, `funcref.*`, `call_ref` | `(call $__op_...)` | Typed shim imports in `"__optrich"` / `"__optrich_call_ref"` (including multi-value `(result eqref i32)` for `mem.read_ptr`). Because they are opaque imports, Binaryen conservatively preserves memory ordering and side effects. |
| `(select a b c)` on `handle`/`funcref` | `(select (result eqref\|funcref) a b c)` | Required by Wasm reference-types validation. |
| `(ref.func $f)` | `(elem declare func ...)` | Required by Wasm reference-types validation. |
| `(data $g "...")` | Stored out-of-band | Re-attached verbatim on lift. |

### 2. Optimize (`wasm-opt`)
Runs stock `wasm-opt` with:

```bash
wasm-opt --enable-gc --enable-multivalue --enable-reference-types \
         --enable-nontrapping-float-to-int --enable-sign-ext \
         -S <lowered.wat> -o <opt.wat> -O3
```

### 3. Lift (Optimized Wasm WAT → Optrich WAT)
- Reverses the 1-to-1 mappings (`eqref` → `handle`, `ref.null eq` → `handle.null`, `ref.is_null` → `mem.is_null`, `ref.eq` → `mem.eq`, shim `call`s → `mem.*`/`call_ref`, data `global.get` → `mem.data`).
- Strips `(result ...)` from `select`, removes `(elem declare ...)`, strips `"__optrich*"` shim imports, and re-attaches original `(type ...)` and `(data ...)` declarations.
- **Desugars Binaryen `tuple` pseudo-ops:** `wasm-opt -S` represents multi-value locals/expressions internally as `(local $t (tuple ...))`, `tuple.make`, and `tuple.extract`. The lifter expands tuple locals into scalar slots (`$t__t0`, `$t__t1`, ...) and desugars `tuple.extract` via zero-cost `(block (result T) ...)`.

---

## Usage

### Prerequisite
Install Binaryen so `wasm-opt` is on `PATH` (e.g., `sudo apt-get install binaryen` on Debian/Ubuntu, or `brew install binaryen` on macOS).

### Via `llvm2wat`
```bash
# Emit Binaryen-optimized WAT (enabled by default at -O3)
./build/llvm2wat input.ll -o output.wat

# Emit unoptimized WAT (keeps LLVM SSA names and basic-block comments)
./build/llvm2wat input.ll --no-binaryen -o output.wat

# Emit Binaryen-optimized Optrich .wasm binary with a custom opt level
./build/llvm2wat input.ll --binaryen-opt -Oz -o output.wasm

# Combine with whole-graph minification or stateless symbol shortening
./build/llvm2wat --minify-dir examples/llvm_multilang/04_log_analytics_stress -o /tmp/min_opt
./build/llvm2wat --shorten-dir examples/llvm_rust/16_reactive_signals -o /tmp/short_opt
```

### Standalone Script (on existing `.wat` files)
```bash
# Single file
scripts/opt_wat_binaryen.py input.wat output.wat [--opt-level -O3]

# In-place across multiple files
scripts/opt_wat_binaryen.py --in-place a.wat b.wat

# Custom pass list
scripts/opt_wat_binaryen.py input.wat output.wat \
  --passes --coalesce-locals --simplify-locals --reorder-locals --optimize-instructions --vacuum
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

### End-to-End CLI Latency (30-run avg, includes WAT parse + compile + execute)
- `04_log_analytics_stress` (VM): `171.7 ms → 115.3 ms` (**-32.8%**)
- `04_log_analytics_stress` (JIT): `145.0 ms → 105.5 ms` (**-27.3%**)
- `16_reactive_signals` (VM): `113.2 ms → 87.7 ms` (**-22.5%**)
- `16_reactive_signals` (JIT): `115.4 ms → 92.1 ms` (**-20.1%**)

---

## Limitations & Remaining Headroom

Because `mem.*` and `handle.to_i32` are modeled as opaque imports, Binaryen conservatively avoids reordering or eliminating across them:
- **No load CSE / dead-load elimination** across `mem.read_*` (safe by default, since `mem.read_*` can trap on OOB).
- **No Optrich-specific same-handle `ptrtoint` folding** (e.g., collapsing 64-bit `(handle << 32) | off` pointer comparisons to `i32.lt_u` when both handles are known equal—best handled directly in `llvm2wat.cpp`).
- **Optional future native fixes in `llvm2wat.cpp`:** Avoiding redundant `$__t` temps in `umin`/`umax` and single-pointer `mem.read_ptr`/`mem.write_ptr` would also improve unoptimized WAT output when `--binaryen` is not used.
