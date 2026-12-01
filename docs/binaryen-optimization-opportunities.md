# Binaryen Optimization Opportunities (`examples/llvm_rust` Audit)

> [!NOTE]
> **`wasm32` Update:** The quantified audit below was captured on the earlier `wasm64-unknown-unknown` snapshots (where `usize` was `i64` and casts used `ptr.to_i64`/`ptr.from_i64`). `segmem-vm-01` now targets **`wasm32-unknown-unknown`** with 32-bit `ptr` (`ptr.to_i32` / `ptr.from_i32`), which naturally eliminates `usize`-driven `i32.wrap_i64(i64.extend_i32_u ...)` conversions (item #3 below). The remaining SegMem-specific passes (`ptr.add` folding, `Inlining.cpp` `__op_*` exemption, `ptr.to_i32`/`ptr.from_i32` cancellation, `SegMemNonNullFlowPass`, `SegMemFrameSROAPass`, etc.) apply directly to the current `wasm32` pipeline (`src/binaryen_opt.cpp`).

This document catalogs concrete inefficiencies remaining across all **33 `.wat` files** in [`examples/llvm_rust/`](../examples/llvm_rust/) after the current in-process `libbinaryen` (`-O3` + pure-shim CSE) pipeline in [`src/binaryen_opt.cpp`](../src/binaryen_opt.cpp), along with how each can be optimized using Binaryen (`version_120`), small patches to `third_party/binaryen`, lowering/lifting improvements, or custom Binaryen IR passes.

For how the current **Lower → Binaryen → Lift** bridge works, see [`binaryen-optimization.md`](binaryen-optimization.md).

---

## Quantified Summary (All 33 `.wat` Files)

| # | Optimization Opportunity | Occurrences | Affected Files | Primary Mechanism |
|---|---|---:|---:|---|
| 1 | `ptr.add` + `ptr.read_*`/`ptr.write_*` offset folding | **174** (86 direct/tee + 88 local@0) | **16** | Custom Binaryen IR pass (pre-`local-cse` & post-inlining) |
| 2 | Systemic inlining suppression (`__op_*` sets `hasCalls = true`) | **~15+ call sites** | **5+** | Patch `Inlining.cpp::visitCall` to exempt `__op_ptr_*`/`__op_funcref_*` |
| 3 | Redundant `i32.wrap_i64(i64.extend_i32_u $x)` across locals | **47** | **3** | Custom Binaryen local-equivalence pass |
| 4 | Tuple-desugaring waste (`$__ltmp_*` & dead `$*__t*` slots) | **24 locals** (16 `__t` + 8 `__ltmp`) | **5** | Lifter fix in `src/binaryen_opt.cpp` (`drop` instead of dead sets) |
| 5 | Dominated / post-deref redundant `ptr.is_null` guards | **15+** | **7** | Custom `SegMemNonNullFlowPass` + import `ptr.data` as `(ref eq)` |
| 6 | Dead `(drop (ptr.read_i64 ...))` & duplicate reads | **13 dead** + **~10 dup** | **6+** | Model `ptr.read_*` as `readsMemory` in `funcEffectsMap` + in-bounds dead-read pass |
| 7 | Redundant `(i32.and (ptr.read_u8/u16 ...) 255/65535)` | **10** | **3** | Lower `ptr.read_u8`/`u16` wrapped in `i32.and 255`/`65535`, strip on lift |
| 8 | Non-escaping `ptr.frame_alloc` frames (SROA) | **5–7 frames** | **6** | Custom `SegMemFrameSROAPass` for constant-offset non-escaping frames |
| 9 | `ptr.to_i64`/`ptr.from_i64` & `funcref` roundtrips + `call_ref` devirt | **8+ sites** | **7** | Custom inverse-cancellation & `if`-pushing pass + `call_ref(ref.func)` → `call` |
| 10 | Missing `licm` pass & `local.tee`-blocked CSE | **4+ loops/sites** | **4** | Enable built-in `runner.add("licm")` + split `local.tee` before `local-cse` |
| 11 | Unlifted `(i32.eqz (ptr.eq ...))` → `(ptr.ne ...)` | **4** | **4** | 5-line fix in `liftExpr` (`src/binaryen_opt.cpp`) |
| 12 | Leftover `(drop (i64.const 0))` & `if (c) (then (br $b))` | **9** | **7** | Run trailing `vacuum` + `remove-unused-brs` (or `--converge`) |
| 13 | Vtable trampolines, export wrappers, unused tuple returns | **6 funcs + 1 multivalue** | **3** | Custom `SegMemTrampolineAndAliasPass` + multivalue return pruner |
| 14 | Small constant `ptr.fill` / `ptr.copy` + unused `data`/`type` GC | **9 ops** | **5** | Peephole `ptr.fill`/`ptr.copy` `<= 32B` + prune unused `data`/`type` in `liftModule` |

*(Files already minimal/optimal for single-module optimization: `07_disjoint_set_library/main.wat`, `12_cross_module_dyn_trait_plugins/plugin_add.wat`, `12_cross_module_dyn_trait_plugins/plugin_mul.wat`, `13_shared_arena_ast_eval/main.wat`, `14_cross_module_graph_bfs/graph.wat`.)*

---

## Detailed Findings

### 1. `ptr.add` Not Folded Into `ptr.read_*` / `ptr.write_*` Offsets (174 sites, 16 files)

Binaryen treats `ptr.add` and `ptr.read_*`/`ptr.write_*` as opaque imports and does not know the algebraic identities:
- `(ptr.read_* (ptr.add p c1) c2)` → `(ptr.read_* p (c1 + c2))`
- `(ptr.write_* (ptr.add p c1) c2 v)` → `(ptr.write_* p (c1 + c2) v)`
- `(ptr.read_* (ptr.add p off) 0)` → `(ptr.read_* p off)` (even for dynamic `i32` `off`)
- `(ptr.write_* (ptr.add p off) 0 v)` → `(ptr.write_* p off v)`
- `(ptr.add (ptr.add p c1) c2)` → `(ptr.add p (c1 + c2))`

Additionally, `local-cse` caches `(ptr.add p c)` into a `local.tee $tmp` shared between a read and write, hiding the `ptr.add` behind a local alias.

**Key examples:**
- [`08_in_place_slice_pipeline/transform.wat`](../examples/llvm_rust/08_in_place_slice_pipeline/transform.wat) (`$fn_norm_cpU` L42–44, hot unrolled loop):
  ```wat
  (ptr.write_i32 (local.tee $5 (ptr.add (local.get $4) (i32.const 4))) (i32.const 0)
    (i32.mul (i32.add (ptr.read_i32 (local.get $5) (i32.const 0)) (local.get $2)) (local.get $3)))
  ;; repeated for offsets 8 and 12 — 3 ptr.add calls per iteration!
  ```
- [`07_disjoint_set_library/dsu.wat`](../examples/llvm_rust/07_disjoint_set_library/dsu.wat) (`$fn_find_QXR` L132–134, path-compression loop):
  ```wat
  (ptr.read_i32 (local.tee $6 (ptr.add (local.get $0) (i32.shl (i32.wrap_i64 (local.get $1)) (i32.const 2)))) (i32.const 0))
  ...
  (ptr.write_i32 (local.get $6) (i32.const 0) (local.get $5))
  ```
  Caching the `i32` offset instead of `ptr.add` eliminates a `ptr.add` per loop iteration.
- [`16_reactive_signals/signals.wat`](../examples/llvm_rust/16_reactive_signals/signals.wat): direct `(ptr.read_i64 (ptr.add (local.get $2) (i32.const 16)) (i32.const 0))` in `$fn_upda_RGE` (L177), plus ~25 local-aliased sites across `$fn_upda_RGE`, `$fn_exit_Obh`, `$fn_ente_BAc`, `$fn_allo_jIe`, `$fn_exit_xyY`, `$fn_sign_P2m`, `$fn_memo_Osw`, `$fn_set_CXU`, `$fn_allo_KVN`, `$fn_disp_MxV`, `$fn_prop_OqG`, and `$fn_reco_Z7A`.
- Also in [`02_stack_alloca_and_structs.wat`](../examples/llvm_rust/02_stack_alloca_and_structs.wat) (L20), [`03_heap_vec_and_box.wat`](../examples/llvm_rust/03_heap_vec_and_box.wat) (L38–62), [`08_in_place_slice_pipeline/main.wat`](../examples/llvm_rust/08_in_place_slice_pipeline/main.wat) (L20–26), [`10_shared_ring_buffer/ringbuf.wat`](../examples/llvm_rust/10_shared_ring_buffer/ringbuf.wat) (L41–68), [`12_cross_module_dyn_trait_plugins/main.wat`](../examples/llvm_rust/12_cross_module_dyn_trait_plugins/main.wat) (L52–55, nested `ptr.add(ptr.add($0, 32), 4/8/12)`), [`13_shared_arena_ast_eval/arena.wat`](../examples/llvm_rust/13_shared_arena_ast_eval/arena.wat) (L29–34), and [`16_reactive_signals/main.wat`](../examples/llvm_rust/16_reactive_signals/main.wat) (L200–375).

**Fix:** Add a custom Binaryen IR pass (run *before* `addDefaultOptimizationPasses()` and *after* inlining) that folds direct/nested `ptr.add` into `ptr.read_*`/`ptr.write_*` and rewrites single-def local aliases `$tmp = ptr.add($base, c)` when `$base` is unmodified between def and uses.

---

### 2. Systemic Inlining Suppression (`__op_*` Sets `hasCalls = true`)

In `third_party/binaryen/src/passes/Inlining.cpp` (L146 & L198), *any* `wasm::Call` sets `infos[fn].hasCalls = true`, preventing Binaryen's flexible inliner from inlining functions above `alwaysInlineMaxSize` (2 AST nodes). Because `ptr.*` and `funcref.*` are lowered to `call $__op_*`, every function touching pointers or memory is penalized as if it made real function calls.

**Key examples:**
- [`06_fn_pointers_and_dyn_trait.wat`](../examples/llvm_rust/06_fn_pointers_and_dyn_trait.wat) (`$fn_main` L46–50): unexported 1-`if` `$fn_appl_Wiy` and 1-expr `$fn_run_Unn` are not inlined; inlining `$fn_appl_Wiy` immediately folds `(call $fn_appl_Wiy (ptr.null))` → `(i32.const 15)` and unlocks devirtualization of `$fn_doub_0a6(15)` → `(i32.const 30)`.
- [`02_stack_alloca_and_structs.wat`](../examples/llvm_rust/02_stack_alloca_and_structs.wat) (`$fn_main` L39–51): four 1–2 statement helpers (`$fn__02_dj8`, `$fn__02_gsL`, `$fn__02_FBS`, `$fn__02_X08`) are not inlined; inlining them makes the entire 52-byte `ptr.frame_alloc` non-escaping.
- [`04_enums_niches_and_ptrtoint.wat`](../examples/llvm_rust/04_enums_niches_and_ptrtoint.wat) (`$fn_main` L67–72): 1-expr `$fn_read_16g`, `$fn_tag_RAV`, `$fn_unta_Zfn` are not inlined (`$fn_read_16g(ptr.null)` → `-1`, `(x | 2) & -4` → `x & -4`), plus constant calls to `$fn_chec_J8e`.
- [`01_scalars_cfg_and_phi.wat`](../examples/llvm_rust/01_scalars_cfg_and_phi.wat) (`$fn_main` L72–74): 3 all-constant calls to `$fn_clas_iFb`.
- [`13_shared_arena_ast_eval/builder.wat`](../examples/llvm_rust/13_shared_arena_ast_eval/builder.wat) (`$fn_allo_pBi` L38–41): 2-statement helper called 7× in `$fn_buil_QDW`.

**Fix:** Extend [`scripts/binaryen-pure-shims.patch`](../scripts/binaryen-pure-shims.patch) in `Inlining.cpp::visitCall` so `__op_ptr_*` and `__op_funcref_*` shims (which are single VM instructions, not function calls) do not set `hasCalls = true`.

---

### 3. Redundant `i32.wrap_i64(i64.extend_i32_u $x)` Across Locals (47 sites, 3 files)

Binaryen's `optimize-instructions` only folds directly nested `(i32.wrap_i64 (i64.extend_i32_u x))`. Rust's bounds-checked indexing routinely widens a `u32` index to `usize`/`i64` via `(local.tee $ext (i64.extend_i32_u (local.get $x)))` for the bounds check and then wraps `$ext` back to `i32` for `ptr.add`.

**Key examples:**
- [`16_reactive_signals/signals.wat`](../examples/llvm_rust/16_reactive_signals/signals.wat): ~40+ sites across 13 functions (`$fn_upda_RGE` L134→L137/157/171/193/201/230/275, `$fn_disp_nqo`, `$fn_memo_JGm`, `$fn_sign_P2m`, `$fn_memo_Osw`, `$fn_sign_e2z`, `$fn_memo_Pd7`, `$fn_sign_3mA`, `$fn_node_4YA`, `$fn_set_CXU`, `$fn_allo_KVN`, `$fn_disp_MxV`, `$fn_prop_OqG`, `$fn_reco_Z7A`).
- [`14_cross_module_graph_bfs/bfs.wat`](../examples/llvm_rust/14_cross_module_graph_bfs/bfs.wat) (`$fn_run_BhJ` L86→L92, L89→L95).

**Fix:** Custom Binaryen local-equivalence pass tracking `$ext = i64.extend_i32_u($x)` and replacing `(i32.wrap_i64 (local.get $ext))` with `(local.get $x)` whenever `$x` is unmodified.

---

### 4. Tuple-Desugaring Artifacts (`$__ltmp_*` & Dead `$*__t*` Slots) (24 locals, 5 files)

In [`src/binaryen_opt.cpp`](../src/binaryen_opt.cpp) (L804–858), `liftExpr` expands Binaryen's `tuple.extract` *after* Binaryen finishes:
1. For `tuple.extract 2 0 (call ...)`, it allocates two `$__ltmp_*` locals and emits 2 `local.set` + 1 `local.get` when `(block (result T) (call ...) (drop))` needs **0 locals** — occurs 4× (8 locals) in [`16_reactive_signals/signals.wat`](../examples/llvm_rust/16_reactive_signals/signals.wat) (`$fn_grow_SY3`, `$fn_grow_1z9`, `$fn_grow_cWE`, `$fn_grow_ALk`, L1161–1220).
2. For `tuple` locals with unread slots (e.g., `$5__t0`, `$6__t0` in [`04_enums_niches_and_ptrtoint.wat`](../examples/llvm_rust/04_enums_niches_and_ptrtoint.wat) L59–74, `$4__t0` in [`10_shared_ring_buffer/reader.wat`](../examples/llvm_rust/10_shared_ring_buffer/reader.wat) L21–27, `$10__t0`/`$11__t0` in [`12_cross_module_dyn_trait_plugins/main.wat`](../examples/llvm_rust/12_cross_module_dyn_trait_plugins/main.wat) L28–39), it declares and writes dead slots instead of emitting `(drop)`, and leaves redundant `(local.set $dst (local.get $t__tK))` copies.

**Fix:** In `liftModule`/`liftExpr`:
- Special-case `tuple.extract N k <val>` when `k == 0`: emit `<val>` followed by `(N - 1)` `(drop)`s (0 locals).
- Track which tuple slots are actually read; emit `(drop)` for unread slots and omit their local declarations.

---

### 5. Dominated & Post-Deref Redundant `ptr.is_null` Guards (15+ sites, 7 files)

Binaryen does not propagate non-nullness of an `eqref` local across `(if (i32.eqz (ref.is_null $x)) ...)`, `(br_if $blk (ref.is_null $x))`, or a `ptr.read_*`/`ptr.write_*` dereference (which traps on null).

**Key examples:**
- **Dominated by earlier `ptr.is_null` check:** [`03_heap_vec_and_box.wat`](../examples/llvm_rust/03_heap_vec_and_box.wat) (`$fn_Node_NRM` L12→L15; `$fn_main` L104→L107 & L161), [`04_enums_niches_and_ptrtoint.wat`](../examples/llvm_rust/04_enums_niches_and_ptrtoint.wat) (L64→L81), [`08_in_place_slice_pipeline/main.wat`](../examples/llvm_rust/08_in_place_slice_pipeline/main.wat) (L17→L28), [`16_reactive_signals/main.wat`](../examples/llvm_rust/16_reactive_signals/main.wat) (L109→L127, L326→L351), and 6 sites in [`16_reactive_signals/signals.wat`](../examples/llvm_rust/16_reactive_signals/signals.wat) (L45→L53, L233→L241, L212→L263, L400→L473, L808→L816, L977→L985).
- **Dominated by `ptr.read_*`/`ptr.write_*` dereference:** [`14_cross_module_graph_bfs/main.wat`](../examples/llvm_rust/14_cross_module_graph_bfs/main.wat) (L26→L38), [`16_reactive_signals/main.wat`](../examples/llvm_rust/16_reactive_signals/main.wat) (`$fn_Stri_gpt` L68→L77; `$fn_drop_PXu` L200→L203).

**Fix:** Custom `SegMemNonNullFlowPass` doing scoped AST-dominator tracking of known-non-null `eqref` locals (invalidated on `local.set`/`local.tee`), replacing dominated `ref.is_null($x)` with `(i32.const 0)`. Also import `ptr.data` globals as `(ref eq)` (non-null) instead of `eqref`.

---

### 6. Effect Modeling for All `ptr.*` Ops, Dead Reads, & Duplicate Loads (6+ files)

Currently `passOptions.funcEffectsMap` in [`src/binaryen_opt.cpp`](../src/binaryen_opt.cpp) (L1181–1198) only models the 5 pure shims. All `ptr.read_*`, `ptr.write_*`, `ptr.len`, `ptr.cmp`, `ptr.fill`, `ptr.copy`, `ptr.alloc`, `ptr.free` default to opaque imports (`calls = true`, arbitrary side effects).

**Consequences observed:**
- **13 dead `(drop (ptr.read_i64 ...))`** (provably in-bounds frame reads before `unreachable` or unused vtable alignment loads): [`03_heap_vec_and_box.wat`](../examples/llvm_rust/03_heap_vec_and_box.wat) (L75), [`07_disjoint_set_library/dsu.wat`](../examples/llvm_rust/07_disjoint_set_library/dsu.wat) (L253–254), [`14_cross_module_graph_bfs/bfs.wat`](../examples/llvm_rust/14_cross_module_graph_bfs/bfs.wat) (L201–202), and 8 sites in [`16_reactive_signals/signals.wat`](../examples/llvm_rust/16_reactive_signals/signals.wat) (L52, L84, L225, L240, L262, L815, L845, L984).
- **Duplicate `ptr.read_i64($0, 0)` with no intervening writes:** [`03_heap_vec_and_box.wat`](../examples/llvm_rust/03_heap_vec_and_box.wat) (L30/32/41), [`07_disjoint_set_library/dsu.wat`](../examples/llvm_rust/07_disjoint_set_library/dsu.wat) (L212/221), [`14_cross_module_graph_bfs/bfs.wat`](../examples/llvm_rust/14_cross_module_graph_bfs/bfs.wat) (L156/167), [`16_reactive_signals/signals.wat`](../examples/llvm_rust/16_reactive_signals/signals.wat) (L1227/1245).
- **Redundant global reloads across read-only/non-writing callees:** `ACTIVE_RT.0` reloaded in [`16_reactive_signals/signals.wat`](../examples/llvm_rust/16_reactive_signals/signals.wat) (`$fn_exit_Obh` L90, `$fn_sign_P2m` L589).

**Fix:**
1. Populate `funcEffectsMap` for all `ptr.*` shims: `ptr.read_*`/`ptr.len`/`ptr.cmp` → `readsMemory = true, trap = true` (no `writesMemory`, no `calls`); `ptr.write_*`/`ptr.fill` → `writesMemory = true, trap = true` (no `calls`).
2. Add a custom pass eliminating `(drop (ptr.read_* p off))` when provably in-bounds (either `p` is `ptr.frame_alloc(size)` with `off + width <= size`, or dominated by an earlier `ptr.read_*`/`ptr.write_*` on `p` at `>= off + width`).

---

### 7. Redundant Masking of `ptr.read_u8` / `ptr.read_u16` (10 sites, 3 files)

Because `__op_ptr_read_u8` and `__op_ptr_read_u16` are opaque imports returning `i32`, Binaryen does not know their upper bits are already zero.

**Occurrences:**
- [`09_zero_copy_kv_parser/parser.wat`](../examples/llvm_rust/09_zero_copy_kv_parser/parser.wat) (`$fn_pars_gIl` L29, L53): `(i32.and (ptr.read_u8 ...) (i32.const 255))`.
- [`16_reactive_signals/main.wat`](../examples/llvm_rust/16_reactive_signals/main.wat) (`$fn_main` L333): two `i32.and (ptr.read_u8 ...) 255` AND an outer `i32.and ... 65535` over `xor`/`or` of `ptr.read_u16`/`ptr.read_u8`.
- [`16_reactive_signals/signals.wat`](../examples/llvm_rust/16_reactive_signals/signals.wat) (L138, L202, L250, L598, L950, L1046).

**Fix:** On lower, emit `(i32.and (call $__op_ptr_read_u8 ...) (i32.const 255))` (and `65535` for `read_u16`) so Binaryen's native `optimize-instructions` folds all downstream masks (including the outer `and 65535`), then strip the single remaining `i32.and ... 255`/`65535` directly wrapping `ptr.read_u8`/`ptr.read_u16` during lifting.

---

### 8. Non-Escaping `ptr.frame_alloc` Elimination (Frame SROA) (5–7 frames, 6 files)

Several functions allocate a small `ptr.frame_alloc` stack frame that never escapes (only accessed at constant offsets via `ptr.read_*`/`ptr.write_*` before `ptr.frame_free`):
- [`03_heap_vec_and_box.wat`](../examples/llvm_rust/03_heap_vec_and_box.wat) (`$fn_grow_VBu` L31–77, 24B frame)
- [`07_disjoint_set_library/dsu.wat`](../examples/llvm_rust/07_disjoint_set_library/dsu.wat) (`$fn_grow_5Sx` L211–255, 24B frame)
- [`12_cross_module_dyn_trait_plugins/main.wat`](../examples/llvm_rust/12_cross_module_dyn_trait_plugins/main.wat) (`$fn_main` L27–63, 48B frame, 12 writes + 12 reads + 4 `ptr.add`)
- [`14_cross_module_graph_bfs/bfs.wat`](../examples/llvm_rust/14_cross_module_graph_bfs/bfs.wat) (`$fn_grow_cYF` L155–203, 24B frame)
- [`16_reactive_signals/signals.wat`](../examples/llvm_rust/16_reactive_signals/signals.wat) (`$fn_grow_Jno` L1226–1282, 24B frame)
- Plus [`02_stack_alloca_and_structs.wat`](../examples/llvm_rust/02_stack_alloca_and_structs.wat) (52B frame) and [`13_shared_arena_ast_eval/builder.wat`](../examples/llvm_rust/13_shared_arena_ast_eval/builder.wat) (168B frame) after inlining.

**Fix:** Custom `SegMemFrameSROAPass` that checks whether a `ptr.frame_alloc` local is only used as the base of constant-offset `ptr.read_*`/`ptr.write_*` and `ptr.frame_free`, and promotes each accessed `(offset, type)` slot to a scalar Wasm local.

---

### 9. `ptr.to_i64` / `ptr.from_i64` & `funcref` Roundtrips + `call_ref` Devirtualization (7 files)

- **Direct inverse roundtrip:** [`15_host_safety_and_trap_guards/traps.wat`](../examples/llvm_rust/15_host_safety_and_trap_guards/traps.wat) (L13): `(ptr.to_i64 (ptr.from_i64 (i64.const 777)))` → `(i64.const 777)`.
- **Devirtualization after inlining:** [`06_fn_pointers_and_dyn_trait.wat`](../examples/llvm_rust/06_fn_pointers_and_dyn_trait.wat) (L46): `funcref.from_i32(i32.wrap_i64(ptr.to_i64(ptr.from_i64(i64.extend_i32_u(funcref.to_i32(ref.func $fn_doub_0a6))))))` → `(ref.func $fn_doub_0a6)`, then `call_ref (args..., ref.func $f)` → `(call $f args...)` → constant `30`.
- **`if`/block `i64` carrier roundtrips:** Rust `RawVec` / arena init carries either a real pointer (`ptr.to_i64($p)`) or a ZST dangling sentinel (`i64.const 1/4/8`) out of an `if`/`block` into an immediate `(ptr.from_i64 $tmp)`. Retyping the `if`/block to `eqref` (pushing `ptr.from_i64` onto the constant arm) cancels `ptr.to_i64` + `ptr.from_i64` on the allocation path in [`07_disjoint_set_library/dsu.wat`](../examples/llvm_rust/07_disjoint_set_library/dsu.wat) (L58–61, L88–101), [`10_shared_ring_buffer/ringbuf.wat`](../examples/llvm_rust/10_shared_ring_buffer/ringbuf.wat) (L14–24), [`13_shared_arena_ast_eval/arena.wat`](../examples/llvm_rust/13_shared_arena_ast_eval/arena.wat) (L9–19), [`14_cross_module_graph_bfs/bfs.wat`](../examples/llvm_rust/14_cross_module_graph_bfs/bfs.wat) (L25–36, L51–62), and [`16_reactive_signals/signals.wat`](../examples/llvm_rust/16_reactive_signals/signals.wat) (L489–510).

---

### 10. Missing `licm` Pass & `local.tee`-Blocked CSE (4+ files)

- **Built-in `licm`:** Binaryen `version_120` includes `"licm"` (`createLoopInvariantCodeMotionPass`), which is *not* part of `addDefaultOptimizationPasses()`. Adding `runner.add("licm")` hoists loop-invariant pure expressions such as `(funcref.from_i32 (i32.wrap_i64 (ptr.to_i64 (local.get $10))))` out of the $O(n^2)$ inner loop in [`11_cross_module_callbacks_and_closures/sorter.wat`](../examples/llvm_rust/11_cross_module_callbacks_and_closures/sorter.wat) (L27) and `(ptr.add (local.get $2) (i32.const 24))` in [`07_disjoint_set_library/dsu.wat`](../examples/llvm_rust/07_disjoint_set_library/dsu.wat) (L70).
- **`local.tee`-blocked CSE:** Binaryen's `local-cse` skips expressions with side-effecting children, so `(ptr.add (local.tee $0 (ptr.frame_alloc 56)) 8)` in [`10_shared_ring_buffer/main.wat`](../examples/llvm_rust/10_shared_ring_buffer/main.wat) (L22/24) and `(funcref.from_i32 (... (local.tee $4 (ptr.read_ptr ...))))` in [`12_cross_module_dyn_trait_plugins/main.wat`](../examples/llvm_rust/12_cross_module_dyn_trait_plugins/main.wat) (L52/53) fail to CSE with the next line. Splitting `local.tee` out of pure shim calls before `local-cse` fixes this.

---

### 11. Unlifted `(i32.eqz (ptr.eq a b))` → `(ptr.ne a b)` (4 sites, 4 files)

`lowerExpr` lowers `(ptr.ne a b)` → `(i32.eqz (ref.eq a b))`, but `liftExpr` ([`src/binaryen_opt.cpp`](../src/binaryen_opt.cpp) L731–735) never lifts `(i32.eqz (ref.eq a b))` back to `(ptr.ne a b)`.

**Occurrences:** [`07_disjoint_set_library/dsu.wat`](../examples/llvm_rust/07_disjoint_set_library/dsu.wat) (L27), [`08_in_place_slice_pipeline/transform.wat`](../examples/llvm_rust/08_in_place_slice_pipeline/transform.wat) (L45), [`10_shared_ring_buffer/writer.wat`](../examples/llvm_rust/10_shared_ring_buffer/writer.wat) (L25), [`14_cross_module_graph_bfs/bfs.wat`](../examples/llvm_rust/14_cross_module_graph_bfs/bfs.wat) (L114).

---

### 12. Leftover `(drop (i64.const 0))` & Control-Flow Cleanup (7+ files)

- **Leftover `(drop (i64.const 0))`:** Late Binaryen passes leave `(else (drop (i64.const 0)))` after `vacuum` has already run, blocking `remove-unused-brs` from collapsing `if/then/else` into `br_if` in [`07_disjoint_set_library/dsu.wat`](../examples/llvm_rust/07_disjoint_set_library/dsu.wat) (L15–23), [`09_zero_copy_kv_parser/parser.wat`](../examples/llvm_rust/09_zero_copy_kv_parser/parser.wat) (L14–21), [`10_shared_ring_buffer/reader.wat`](../examples/llvm_rust/10_shared_ring_buffer/reader.wat) (L11–19), and [`10_shared_ring_buffer/writer.wat`](../examples/llvm_rust/10_shared_ring_buffer/writer.wat) (L8–16).
- **`(if cond (then (br $blk)))` instead of `(br_if $blk cond)`:** 5 sites in [`05_static_globals_and_slices.wat`](../examples/llvm_rust/05_static_globals_and_slices.wat) (L18–29) and [`16_reactive_signals/signals.wat`](../examples/llvm_rust/16_reactive_signals/signals.wat) (L143–175, L459–464).
- **Nested `(unreachable)` trap ladders:** Deeply nested blocks all ending in `(unreachable)` in `dsu.wat` (3-deep), `bfs.wat` (5-deep), `pricing.wat` (4-deep), `signals.wat` (4–5-deep), `16/main.wat` (11-deep).

**Fix:** Run a trailing `vacuum` + `remove-unused-brs` (or `--converge`) at the end of the pipeline.

---

### 13. Vtable Trampolines, Export Wrappers, & Unused Multi-Value Returns (`16_reactive_signals`)

- **4 unexported single-call vtable trampolines:** `$fn_vtab_DLv`/`$fn_vtab_e62` in [`16_reactive_signals/main.wat`](../examples/llvm_rust/16_reactive_signals/main.wat) (L174–179) and `$fn_vtab_leY`/`$fn_vtab_oHO` in [`16_reactive_signals/pricing.wat`](../examples/llvm_rust/16_reactive_signals/pricing.wat) (L112–117) simply forward all params to another function; redirecting `ref.func` in `$__segmem_init` deletes all 4 functions.
- **2 exported forwarding wrappers:** `$fn_runs_O1R` → `$fn_node_4YA` and `$fn_disp_xnQ` → `$fn_disp_nqo` in [`16_reactive_signals/signals.wat`](../examples/llvm_rust/16_reactive_signals/signals.wat) (L1155–1160); exporting the callee directly under both names eliminates both wrappers.
- **Unused 2nd return element of internal `$fn_grow_Jno`:** In [`16_reactive_signals/signals.wat`](../examples/llvm_rust/16_reactive_signals/signals.wat) (L1221–1282), all 4 callers ignore the 2nd `i64` result; pruning it deadens the error-path stores in `$fn_grow_Jno`.

---

### 14. Small Constant `ptr.fill` / `ptr.copy` & Unused `data`/`type` Pruning (5 files)

- **Small constant `ptr.fill` (`<= 24B`):** [`10_shared_ring_buffer/ringbuf.wat`](../examples/llvm_rust/10_shared_ring_buffer/ringbuf.wat) (L26, 24B zero-fill → 3× `ptr.write_i64`) and [`16_reactive_signals/signals.wat`](../examples/llvm_rust/16_reactive_signals/signals.wat) (L315, 16B zero-fill → 2× `ptr.write_i64`), each also eliminating a `ptr.add`.
- **Small constant `ptr.copy` (`3–5B` from `ptr.data`):** [`16_reactive_signals/main.wat`](../examples/llvm_rust/16_reactive_signals/main.wat) (L122, L295, L328) copying `":ok"`, `"order"`, `"vip"` → 2 scalar writes each.
- **Unused `data`/`type` GC in `liftModule`:** [`src/binaryen_opt.cpp`](../src/binaryen_opt.cpp) (L1119–1120) unconditionally re-emits all original `ctx.typeNodes` and `ctx.dataNodes`. Filtering them to only symbols still referenced in the lifted module allows eliminated data segments and devirtualized function signatures to be removed.

---

## Suggested Implementation Roadmap

1. **Phase 1 — Low-Effort, High-ROI Bridge & Patch Wins (no new IR passes):**
   - Lift `(i32.eqz (ref.eq a b))` → `(ptr.ne a b)` and prune unused `data`/`type` nodes in `liftModule`.
   - Fix `tuple.extract` lifting (0-local `k == 0`, `(drop)` for unread tuple slots).
   - Wrap `ptr.read_u8`/`ptr.read_u16` in `i32.and 255`/`65535` on lower and strip on lift.
   - Populate `funcEffectsMap` for all `ptr.*` ops + import `ptr.data` globals as `(ref eq)`.
   - Exempt `__op_ptr_*`/`__op_funcref_*` from `hasCalls = true` in `Inlining.cpp`.
   - Enable built-in `runner.add("licm")` and trailing `vacuum` + `remove-unused-brs`.
2. **Phase 2 — Core SegMem Custom Binaryen IR Passes:**
   - `SegMemOffsetFoldPass`: `ptr.add` folding into `ptr.read_*`/`ptr.write_*` (direct + single-def local aliases).
   - `SegMemPeepholePass`: `i32.wrap_i64(i64.extend_i32_u)` local equivalence, `ptr.to_i64`/`ptr.from_i64` & `funcref` inverse cancellation, `call_ref(ref.func)` devirtualization, small constant `ptr.fill`/`ptr.copy`.
   - `SegMemNonNullFlowPass`: dominator-based `ptr.is_null` elimination.
3. **Phase 3 — Structural & Inter-Procedural Passes:**
   - `SegMemFrameSROAPass` + in-bounds dead-read elimination.
   - `SegMemTrampolineAndAliasPass` + unused multivalue return pruning.

---

## Implementation Results (Phases 1–3)

All three roadmap phases have been implemented in [`src/binaryen_opt.cpp`](../src/binaryen_opt.cpp) and [`scripts/binaryen-pure-shims.patch`](../scripts/binaryen-pure-shims.patch), regenerated across all examples, and verified with `make test`.

### Overall `.wasm` Size Progression (`examples/llvm_rust`, all 33 modules)

| Stage | Total `.wasm` Size | Step Delta | Cumulative Delta |
|---|---:|---:|---:|
| Baseline (pre-Phase 1) | 23,196 B | — | — |
| After **Phase 1** (bridge + inliner patch + effects + `licm`/cleanup) | 23,053 B | −143 B (−0.62%) | −143 B (−0.62%) |
| After **Phase 2** (`OffsetFold` + `Peephole` + `NonNullFlow`) | 22,523 B | −530 B (−2.30%) | −673 B (−2.90%) |
| After **Phase 3** (`FrameSROA` + `DeadRead` + `TrampolineAndAlias` + `PruneUnusedTupleReturn`) | **22,292 B** | **−231 B (−1.03%)** | **−904 B (−3.90%)** |

---

### Phase 1 Summary & Results (Bridge, Effects, & Inliner Patch)

**Implemented:**
- Exempted `__op_ptr_*`, `__op_funcref_*`, and `__op_call_ref_*` from `hasCalls = true` in Binaryen's `Inlining.cpp::visitCall` ([`scripts/binaryen-pure-shims.patch`](../scripts/binaryen-pure-shims.patch)).
- Lifted `(i32.eqz (ref.eq a b))` → `(ptr.ne a b)` and pruned unreferenced `data`/`type` definitions in `liftModule`.
- Fixed `tuple.extract` lifting: 0-local `(drop)` expansion for `k == 0`, single-temp for `k > 0`, and pre-scanned tuple local usage to drop unread `$*__t*` slots.
- Wrapped `ptr.read_u8`/`ptr.read_u16` in `i32.and 255`/`65535` on lower and stripped redundant masks on lift.
- Populated `passOptions.funcEffectsMap` for all `ptr.*` shims (pure, read-only, write-only, read-write; none setting `calls = true`) and imported `ptr.data` globals as non-nullable `(ref eq)`.
- Enabled `licm`, trailing `vacuum`, `remove-unused-brs`, and trailing `optimize-instructions` at `-O2`+.

**Impact:**
- **`.wasm` size:** 23,196 B → **23,053 B (−143 B / −0.62%)**. Largest wins: `16_reactive_signals/signals.wasm` (−64 B), `11_cross_module_callbacks_and_closures/main.wasm` (−46 B / −7.8%), `06_fn_pointers_and_dyn_trait.wasm` (−22 B / −5.3%, inlined & deleted `$fn_appl_Wiy` and `$fn_run_Unn`), `09_zero_copy_kv_parser/parser.wasm` (−14 B / −4.0%). Partially offset by +48 B in `02_stack_alloca_and_structs.wasm` from inlining 3 exported helpers into `main`.
- **Performance (`bench_llvm2wat`):** `16 reactive signals` JIT −4.9% (1184.27 → 1125.78 ms) / interp −1.7%; `13 AST arena eval` JIT −4.3%; `07 DSU` interp −4.2%; `14 graph BFS` −2.1% both.

---

### Phase 2 Summary & Results (Core SegMem Custom IR Passes)

**Implemented:**
- `SegMemOffsetFoldPass`: direct, nested, and scoped local-alias (`$tmp = ptr.add($base, c)`) offset folding into `ptr.read_*`/`ptr.write_*` and `ptr.add`.
- `SegMemPeepholePass`: `i32.wrap_i64(i64.extend_i32_u/s)` local equivalence, `ptr.to_i64`/`ptr.from_i64` & `funcref` inverse cancellation (including cross-local `ref.func` chains and `if`-`i64` carrier retyping), `call_ref(ref.func)` devirtualization, and small constant `ptr.fill` (`<= 24 B`) / `ptr.copy` from `ptr.data` (`<= 8 B`) expansion.
- `SegMemNonNullFlowPass`: dominator-based `ptr.is_null` elimination across `ptr.is_null` guards, `br_if`, `ptr.read_*`/`ptr.write_*`/`ptr.len` dereferences, `ptr.data`, and non-zero `ptr.from_i64`/`ref.func` chains.

**Impact:**
- **Eliminated operations (`examples/llvm_rust`, Phase 1 → Phase 2):**
  - `ptr.add`: 143 → **93 (−50 / −35.0%)**
  - `i32.wrap_i64`: 178 → **148 (−30 / −16.9%)**
  - `ptr.is_null`: 123 → **105 (−18 / −14.6%)**
  - `ptr.to_i64`: 29 → **25 (−4)**, `ptr.copy`: 10 → **7 (−3)**, `ptr.fill`: 3 → **1 (−2)**, `ptr.from_i64`: 30 → **28 (−2)**, `call_ref`: 23 → **22 (−1)**
- **Runtime memory reduction:** constant `ptr.copy` expansion + unused `data` pruning eliminated **3 live data blocks (−11 B)** in `16_reactive_signals` and **4 live data blocks (−21 B)** in `04_log_analytics_stress`.
- **`.wasm` size:** 23,053 B → **22,523 B (−530 B / −2.30%)**. Largest wins: `16_reactive_signals/signals.wasm` (−255 B / −4.0%), `06_fn_pointers_and_dyn_trait.wasm` (−51 B / −12.9%; `$fn_doub_0a6(15)` devirtualized and constant-folded to `30`, deleting `$fn_doub_0a6` and `$__sig_0`), `02_stack_alloca_and_structs.wasm` (−28 B), `08/main.wasm` (−26 B / −8.1%), `03_heap_vec_and_box.wasm` (−26 B), `10/ringbuf.wasm` (−26 B / −6.3%), `12/main.wasm` (−24 B), `16/main.wasm` (−23 B), `08/transform.wasm` (−18 B; all 3 hot-loop `ptr.add`s folded).

---

### Phase 3 Summary & Results (Structural & Inter-Procedural Passes)

**Implemented:**
- `SegMemFrameSROAPass`: promotes non-escaping single-def `ptr.frame_alloc(const)` frames with constant-offset, non-overlapping accesses into scalar Wasm locals (supporting mixed `i64`/`ptr` 8 B union slots).
- `SegMemDeadReadPass`: eliminates provably in-bounds `(drop (ptr.read_* ...))` on `ptr.frame_alloc` frames or dominated by an earlier `ptr.read_*`/`ptr.write_*` on the same pointer.
- `SegMemTrampolineAndAliasPass`: redirects unexported vtable trampolines and exported forwarding wrappers directly to their target functions so `remove-unused-module-elements` removes them.
- `SegMemPruneUnusedTupleReturnPass`: prunes unused return elements from internal multivalue functions when all callers extract a strict subset of the tuple.

**Impact:**
- **Structural eliminations (`examples/llvm_rust`, Phase 2 → Phase 3):**
  - **−6 functions deleted** (`291 → 285`): all 4 vtable trampolines (`16/main.wat`, `16/pricing.wat`) + both exported forwarding wrappers (`16/signals.wat`).
  - **−8 dead reads deleted** (`13 → 5`, −61.5%).
  - **−2 `ptr.frame_alloc`/`ptr.frame_free` frames promoted** (`03_heap_vec_and_box` `$fn_grow_VBu` and `07/dsu` `$fn_grow_5Sx`), saving **−2 runtime frame allocs/frees (−48 B)** in `03_heap_vec_and_box` (and **−1 live data block / −16 B** in `02_cpp_shapes_vtable`).
  - **1 multivalue return pruned:** `$fn_grow_Jno` in `16/signals.wat` reduced from `(result i64 i64)` to `(result i64)`.
- **`.wasm` size:** 22,523 B → **22,292 B (−231 B / −1.03%)**. Largest wins: `16/signals.wasm` (−62 B), `03_heap_vec_and_box.wasm` (−61 B / −6.4%), `07/dsu.wasm` (−56 B / −4.8%), `16/main.wasm` (−20 B), `14/bfs.wasm` (−16 B), `16/pricing.wasm` (−16 B).

---

### End-to-End Benchmark Comparison (`bench_llvm2wat`)

*(Best of runs; note that container wall-clock timings have modest CFS quota jitter, while `.wasm` sizes and op counts are deterministic.)*

| Benchmark | Baseline Wasm | Phase 3 Wasm | Wasm Delta | Phase 2 → 3 Interp | Phase 2 → 3 JIT |
|---|---:|---:|---:|---:|---:|
| `01 fib(40) x 50k` | 497 B | 499 B | +2 B (+0.4%) | 273.15 → 270.12 ms (−1.1%) | 57.25 → 56.62 ms (−1.1%) |
| `02 stack_alloca main x 20k` | 552 B | 572 B | +20 B (+3.6%) | 368.61 → 359.42 ms (−2.5%) | 297.99 → 293.03 ms (−1.7%) |
| `03 heap_vec_and_box main x 10k` | 974 B | **888 B** | **−86 B (−8.8%)** | 274.16 → 263.42 ms (−3.9%) | 210.50 → 208.02 ms (−1.2%) |
| `07 DSU multi-mod main x 5k` | 1,795 B | **1,716 B** | **−79 B (−4.4%)** | 314.83 → 309.33 ms (−1.7%) | 154.98 → 162.89 ms |
| `13 AST arena eval main x 10k` | 955 B | **937 B** | **−18 B (−1.9%)** | 239.44 → 245.85 ms | 175.89 → 192.00 ms |
| `14 graph BFS main x 5k` | 1,463 B | **1,439 B** | **−24 B (−1.6%)** | 158.25 → 169.66 ms | 104.42 → 111.86 ms |
| `16 reactive signals x 5k` | 10,834 B | **10,381 B** | **−453 B (−4.2%)** | 2507.58 → 2405.57 ms (−4.1%) | 1300.67 → 1236.92 ms (−4.9%) |
