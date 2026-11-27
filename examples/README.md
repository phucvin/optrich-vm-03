# Optrich VM 03 Examples

Every example pairs `.wat` (and in Phase 4, compiled Rust `wasm32-unknown-unknown` `.wasm` + transpiled `.optrich.wat`) source files with a `.expected.txt` (or `expected.txt` for multi-module directories) golden output file (`.trap.wat` / `.trap.expected.txt` for deterministic host-safety trap demos).

Build and verify all examples against their expected outputs with:

```bash
make examples
```

| Example | Phase | Showcases | Expected Output |
| :--- | :---: | :--- | :--- |
| [`01_core_wasm.wat`](01_core_wasm.wat) | 2 | `i32`/`f64`, bitwise ops, conversions, `if`/`else`, `br_table`, recursion, mutable globals | [`01_core_wasm.expected.txt`](01_core_wasm.expected.txt) (`264`) |
| [`02_flat_memory_and_realloc.wat`](02_flat_memory_and_realloc.wat) | 1 & 2 | `mem.alloc`, `mem.realloc`, `mem.fill`, overlapping `mem.copy` (`memmove`), `mem.cmp`, `mem.free` | [`02_flat_memory_and_realloc.expected.txt`](02_flat_memory_and_realloc.expected.txt) |
| [`03_c_pointers_and_structs.wat`](03_c_pointers_and_structs.wat) | 2 | Multi-value `(handle, i32)` C pointers, flat `Node` struct linked list, manual `mem.free` | [`03_c_pointers_and_structs.expected.txt`](03_c_pointers_and_structs.expected.txt) (`100`) |
| [`04_data_segments_and_slices.wat`](04_data_segments_and_slices.wat) | 2 | Static `(data ...)` segments, `mem.data`, zero-copy `(handle, off, len)` CSV tokenizer & `mem.cmp` | [`04_data_segments_and_slices.expected.txt`](04_data_segments_and_slices.expected.txt) |
| [`05_funcref_callbacks.wat`](05_funcref_callbacks.wat) | 2 | `ref.func`, function pointers stored in flat structs (`mem.write_func`/`mem.read_func`), `mem.copy`, `call_ref` | [`05_funcref_callbacks.expected.txt`](05_funcref_callbacks.expected.txt) (`55`) |
| [`06_trap_use_after_free.trap.wat`](06_trap_use_after_free.trap.wat) | 1 & 2 | Host-safety trap: reading from a freed handle | [`06_trap_use_after_free.trap.expected.txt`](06_trap_use_after_free.trap.expected.txt) |
| [`07_trap_oob_overflow.trap.wat`](07_trap_oob_overflow.trap.wat) | 1 & 2 | Host-safety trap: 32-bit integer-overflow offset (`0xFFFFFFFC + 4`) | [`07_trap_oob_overflow.trap.expected.txt`](07_trap_oob_overflow.trap.expected.txt) |
| [`08_multimodule_pipeline/`](08_multimodule_pipeline/) | 3 | Zero-copy 3-module pipeline (`producer` -> `parser` -> `main`) passing `(handle, off, len)` slices with zero allocations | [`expected.txt`](08_multimodule_pipeline/expected.txt) (`90`) |
| [`09_cross_module_callbacks/`](09_cross_module_callbacks/) | 3 | Cross-module `funcref` vtable/callback struct passed from `math_ops` to decoupled `runner` and invoked via `call_ref` | [`expected.txt`](09_cross_module_callbacks/expected.txt) (`92`) |
| [`10_c_abi_vec_realloc/`](10_c_abi_vec_realloc/) | 3 | C-ABI multi-module dynamic vector of pointer-bearing structs (`mem.realloc` growth + multi-value `(handle, i32)` pointer return) | [`expected.txt`](10_c_abi_vec_realloc/expected.txt) (`four`, `150`) |
| [`11_rust_wasm32_zero_copy/`](11_rust_wasm32_zero_copy/) | 4 | Real Rust (`wasm32-unknown-unknown`) producer + native Optrich WAT consumer mutating Rust's `$mem` in place with zero copy | [`expected.txt`](11_rust_wasm32_zero_copy/expected.txt) |
| [`12_rust_wasm32_cross_module_fnptr/`](12_rust_wasm32_cross_module_fnptr/) | 4 | Real Rust `wasm32` function pointers & stateful closures (`__indirect_function_table`) invoked cross-module via `call_ref` | [`expected.txt`](12_rust_wasm32_cross_module_fnptr/expected.txt) (`56`, `86`, `142`) |
| [`13_rust_two_wasm32_shared_pipeline/`](13_rust_two_wasm32_shared_pipeline/) | 4 | 3-module pipeline: two independent Rust `wasm32` modules (`encoder` + `stats` using `trunc_sat`) bridged handle-to-handle via `mem.copy` | [`expected.txt`](13_rust_two_wasm32_shared_pipeline/expected.txt) (`500`, `50`, `550`) |
| [`14_wasm32_realloc_grow_stability/`](14_wasm32_realloc_grow_stability/) | 4 | Zero-copy foreign `$mem` handle stability across Rust `memory.grow` (`mem.realloc`) | [`expected.txt`](14_wasm32_realloc_grow_stability/expected.txt) |
| [`15_wasm32_streaming_callbacks/`](15_wasm32_streaming_callbacks/) | 4 | Bidirectional streaming CSV parser: Rust `wasm32` → native Optrich collector → dynamic `funcref` sink with zero-copy `(handle, off, len)` slices | [`expected.txt`](15_wasm32_streaming_callbacks/expected.txt) (`alpha..delta`, `19`) |
| [`16_rust_disjoint_set/`](16_rust_disjoint_set/) | 4 | Two pure Rust `wasm32` modules: multi-instance Disjoint Set Union (Union-Find with path compression & union by rank) library (`dsu.wasm`) + Rust `main.wasm` operating on two independent DSU instances | [`expected.txt`](16_rust_disjoint_set/expected.txt) (`574`) |

## Running Individually

```bash
# Single-module examples
./build/optrich examples/01_core_wasm.wat main
./build/optrich --mem-stats examples/02_flat_memory_and_realloc.wat main
./build/optrich --mem-stats examples/03_c_pointers_and_structs.wat main
./build/optrich examples/04_data_segments_and_slices.wat main
./build/optrich --mem-stats examples/05_funcref_callbacks.wat main

# Multi-module Phase 3 examples
./build/optrich \
  --link producer=examples/08_multimodule_pipeline/producer.wat \
  --link parser=examples/08_multimodule_pipeline/parser.wat \
  examples/08_multimodule_pipeline/main.wat main

./build/optrich --mem-stats \
  --link math_ops=examples/09_cross_module_callbacks/math_ops.wat \
  --link runner=examples/09_cross_module_callbacks/runner.wat \
  examples/09_cross_module_callbacks/main.wat main

./build/optrich --mem-stats \
  --link vec=examples/10_c_abi_vec_realloc/vec.wat \
  examples/10_c_abi_vec_realloc/main.wat main
```
