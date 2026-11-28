# Optrich VM 03 — FAQ

## Why is `live_blocks` not `0` at `before:` in `trace_mem_stats` output?

Two categories of blocks are already allocated in the shared `MemoryStore` by the time `trace_mem("before")` executes inside `main()`:

1. **Static `(data ...)` segments allocated at module instantiation:**
   In `src/runtime.cpp` (`Runtime::instantiate`), every `(data ...)` segment across all instantiated modules (string literals like `"before"` / `"after"`, vtables, static constants) is allocated via `mem_.alloc(...)` in `MemoryStore` before `main()` is invoked, and remains live for the lifetime of the runtime.

2. **`main()`'s own stack frame (`mem.frame_alloc`):**
   Whenever `main()` contains `alloca`s, `llvm2wat` emits a single `mem.frame_alloc` in the function prologue—*before* the first user statement (`trace_mem("before")`)—and releases it via `mem.frame_free` right before `main()` returns (after `trace_mem("after")`).

### Concrete example: `examples/llvm_rust/03_heap_vec_and_box`

* **5 `(data ...)` segments:** `"before"` (6 B) + `"list_sum"` (8 B) + `"vec_len"` (7 B) + `"vec_sum"` (7 B) + `"after"` (5 B) = **5 blocks, 33 bytes**
* **1 stack frame in `main()`:** `(mem.frame_alloc (i32.const 24))` = **1 block, 24 bytes**
* **Baseline at `before:`:** `live_blocks=6 live_bytes=57`

Returning to the exact same `live_blocks=6 live_bytes=57` at `after:` (with `total_allocs=13 total_frees=7`) proves that every heap allocation performed inside `main()` was freed with zero leaks.
