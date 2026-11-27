# Optrich VM 03 Examples

Every example pairs `.wat` source files with a `.expected.txt` (or `expected.txt` for multi-module directories) golden output file (`.trap.wat` / `.trap.expected.txt` for deterministic host-safety trap demos).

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
