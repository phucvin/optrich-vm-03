# Plan: Rename to `segmem-vm-01` & WebAssembly Segmented Memory Proposal

> **Status:** Draft (planning only). Revise and update this document with any new changes before executing.

This plan transitions the project from **`optrich-vm-03`** to **`segmem-vm-01`**, framing the VM's extended opcodes and memory model as a prototype implementation of the **WebAssembly Segmented Memory** (`segmented-memory`) proposal.

---

## 1. Proposal & Project Naming

| Layer | Current | New |
| :--- | :--- | :--- |
| **Wasm Proposal** | *(Optrich extension)* | **WebAssembly Segmented Memory** (`segmented-memory`) |
| **Prototype VM / Repo** | `optrich-vm-03` (`phucvin/optrich-vm-03`) | `segmem-vm-01` (`phucvin/segmem-vm-01`) |
| **CLI binary** | `./build/optrich` | `./build/segmem` *(keep `./build/llvm2wat`)* |
| **C++ headers & namespace** | `include/optrich/*.hpp`, `namespace optrich` | `include/segmem/*.hpp`, `namespace segmem` |
| **Binary format symbols** | `kOptrichPrefix` (`0xF0`), `OptrichSubOp`, `optrichOpByName_` | `kSegMemPrefix` (`0xF0`), `SegMemSubOp`, `segmemOpByName_` |
| **Binaryen shim imports** | `"__optrich"`, `"__optrich_data"`, `"__optrich_pdata"`, `"__optrich_call_ref"` | `"__segmem"`, `"__segmem_data"`, `"__segmem_pdata"`, `"__segmem_call_ref"` |
| **Compiler intrinsics & init** | `optrich_alloc`, `optrich_free`, `$__optrich_init` | `segmem_alloc`, `segmem_free`, `$__segmem_init` |
| **Macros** | `OPTRICH_USE_COMPUTED_GOTO`, `OPTRICH_RT_COMPUTED_GOTO` | `SEGMEM_USE_COMPUTED_GOTO`, `SEGMEM_RT_COMPUTED_GOTO` |
| **Env vars & temp files** | `OPTRICH_LLVM_DIS`, `OPTRICH_WASM64_SYSROOT`, `/tmp/optrich_*` | `SEGMEM_LLVM_DIS`, `SEGMEM_WASM64_SYSROOT`, `/tmp/segmem_*` |
| **Rust guest helper crate** | `examples/llvm_rust/optrich_host.rs` (`optrich_host`) | `examples/llvm_rust/segmem_host.rs` (`segmem_host`) |

---

## 2. WAT Value Type & Opcode Rename (`seghdl`, `segmem.*`, `segptr.*`)

### Value Type
* `handle` (`0x6E`) → **`seghdl`**

### Handle & Reference Ops
| Current | New |
| :--- | :--- |
| `handle.null` | `seghdl.null` |
| `handle.to_i32` | `seghdl.to_i32` |
| `handle.from_i32` | `seghdl.from_i32` |
| `funcref.to_i32` | `funcref.to_i32` *(unchanged)* |
| `funcref.from_i32` | `funcref.from_i32` *(unchanged)* |

### Segmented Memory Ops (`mem.*` → `segmem.*`)
| Current | New |
| :--- | :--- |
| `mem.alloc` / `mem.free` / `mem.realloc` | `segmem.alloc` / `segmem.free` / `segmem.realloc` |
| `mem.frame_alloc` / `mem.frame_free` | `segmem.frame_alloc` / `segmem.frame_free` |
| `mem.len` / `mem.is_null` / `mem.eq` / `mem.data` | `segmem.len` / `segmem.is_null` / `segmem.eq` / `segmem.data` |
| `mem.read_{u8,i8,u16,i16,i32,i64,f32,f64}` | `segmem.read_{u8,i8,u16,i16,i32,i64,f32,f64}` |
| `mem.read_handle` / `mem.read_func` / `mem.read_ptr` | `segmem.read_seghdl` / `segmem.read_func` / `segmem.read_segptr` |
| `mem.write_{u8,u16,i32,i64,f32,f64}` | `segmem.write_{u8,u16,i32,i64,f32,f64}` |
| `mem.write_handle` / `mem.write_func` / `mem.write_ptr` | `segmem.write_seghdl` / `segmem.write_func` / `segmem.write_segptr` |
| `mem.copy` / `mem.fill` / `mem.cmp` | `segmem.copy` / `segmem.fill` / `segmem.cmp` |

### Packed 64-bit Segmented Pointer Ops (`ptr.*` → `segptr.*`)
| Current | New |
| :--- | :--- |
| `ptr.add` | `segptr.add` |
| `ptr.alloc` / `ptr.free` / `ptr.realloc` | `segptr.alloc` / `segptr.free` / `segptr.realloc` |
| `ptr.frame_alloc` / `ptr.frame_free` | `segptr.frame_alloc` / `segptr.frame_free` |
| `ptr.len` / `ptr.data` | `segptr.len` / `segptr.data` |
| `ptr.read_{u8,i8,u16,i16,i32,i64,f32,f64}` | `segptr.read_{u8,i8,u16,i16,i32,i64,f32,f64}` |
| `ptr.write_{u8,u16,i32,i64,f32,f64}` | `segptr.write_{u8,u16,i32,i64,f32,f64}` |
| `ptr.copy` / `ptr.fill` / `ptr.cmp` | `segptr.copy` / `segptr.fill` / `segptr.cmp` |

### Open Questions to Finalize Before Execution
* **Internal C++ types:** Keep internal C++ identifiers like `ValType::Handle`, `HandleId`, `kNullHandle`, `Op::MemReadI32`, `Op::PtrReadI32` as-is (only renaming WAT syntax + binary format / namespace), or also rename C++ enums/types to `SegHdl` / `SegMem*` / `SegPtr*`?
* **`seghdl.is_null` / `seghdl.eq`:** Should `mem.is_null` / `mem.eq` become `segmem.is_null` / `segmem.eq` or `seghdl.is_null` / `seghdl.eq` (since they inspect handles, not memory contents)?
* **Sysroot fallback:** Should `scripts/regen_ll.sh` fall back to `~/.local/share/optrich-wasm64-sysroot` if `~/.local/share/segmem-wasm64-sysroot` does not exist yet?
* **New changes in flight:** Update the tables above if new opcodes (e.g., packed `segptr` additions, JIT changes, or removed legacy `handle` ops from `docs/pointer-consideration.md`) land before this rename is executed.

---

## 3. Execution Plan

### Phase 0 — Pre-flight Checkpoint
* Commit (or stash) all in-progress work before starting so the rename is isolated in a clean, reviewable commit.

### Phase 1 — Core C++ Headers, Source, Build & Tests
1. `git mv include/optrich include/segmem`.
2. Update `#include "optrich/..."` → `#include "segmem/..."` and `namespace optrich` → `namespace segmem` across:
   * `include/segmem/*.hpp`
   * `src/*.cpp`
   * `tests/*.cpp`
   * `benchmarks/` (`bench_vm.cpp`, `bench_llvm2wat.cpp`, `lang_compare/bench_lang.cpp`, `lang_compare/run.sh`)
   * `examples/11_host_shared_buffer/host_demo.cpp` and `expected.txt`
3. Update WAT syntax & opcode tables (`handle` → `seghdl`, `handle.*` → `seghdl.*`, `mem.*` → `segmem.*`, `ptr.*` → `segptr.*`) in:
   * `src/wat_parser.cpp` (value type parsing for `seghdl`)
   * `src/compiler.cpp` (WAT opcode dispatch & type error messages)
   * `include/segmem/wasm_binary.hpp` & `src/wasm_binary.cpp` (`kSegMemPrefix`, `SegMemSubOp`, `segmemOpByName_`, binary encoder/decoder)
   * `src/binaryen_opt.cpp` & `scripts/opt_wat_binaryen.py` (`segmemOpSigs()`, `SEGMEM_OP_SIGS`, `"__segmem*"` shim imports, `/tmp/segmem_wopt_*`)
   * `src/llvm2wat.cpp` (WAT emission for `seghdl`, `segmem.*`, `segptr.*`, `segmem_alloc`/`segmem_free`, `$__segmem_init`)
   * `src/minify.cpp` (if any WAT type/opcode names are referenced)
   * `tests/test_wat_vm.cpp`, `tests/test_runtime.cpp`, `tests/test_jit.cpp`, `tests/test_llvm2wat.cpp` (inline WAT test strings)
   * `benchmarks/bench_vm.cpp` (inline WAT benchmarks)
4. Rename remaining internal symbols, macros, CLI strings, and build targets:
   * `src/llvm_parser.cpp`: `SEGMEM_LLVM_DIS`, `/tmp/segmem_bc_*`
   * `src/vm.cpp` & `src/runtime.cpp`: `SEGMEM_USE_COMPUTED_GOTO`, `SEGMEM_RT_COMPUTED_GOTO`
   * `src/main.cpp`: CLI usage (`Usage: segmem ...`)
   * `Makefile`: `$(BUILD_DIR)/optrich` → `$(BUILD_DIR)/segmem`, `include/segmem/*.hpp`

### Phase 2 — Hand-Written WAT Examples & Rust/LLVM Examples Regeneration
1. Update all hand-written `.wat` examples in `examples/` (`01_*.wat` through `11_*`, multi-module examples, `.trap.wat` demos) to use `seghdl`, `seghdl.*`, `segmem.*`, and `segptr.*`.
2. Update `scripts/regen_ll.sh`:
   * `SEGMEM_WASM64_SYSROOT`
   * `--crate-name=segmem_host` and `examples/llvm_rust/segmem_host.rs`
3. `git mv examples/llvm_rust/optrich_host.rs examples/llvm_rust/segmem_host.rs`.
4. Update `extern crate optrich_host` / `use optrich_host::` → `segmem_host` across all Rust examples in `examples/llvm_rust/`.
5. Re-run `scripts/regen_ll.sh` and `./build/llvm2wat` to cleanly regenerate all `.ll` and `.wat` files in `examples/llvm_rust/` and `examples/llvm_multilang/` (avoiding hand-editing mangled Rust symbols).
6. Update `examples/README.md` and `examples/llvm_rust/README.md`.

### Phase 3 — Wasm Proposal Framing & Documentation
1. Update `README.md`:
   * Title: **SegMem VM 01 (`segmem-vm-01`)** — prototype VM & LLVM IR backend for the **WebAssembly Segmented Memory** proposal.
   * Position **Segmented Memory** alongside **Linear Memory** and **Wasm GC** (granularity, lifetime, zero-copy composition).
   * Keep a brief lineage note referencing `optrich-vm-02` as historical context.
2. Add a dedicated proposal draft (`docs/segmented-memory-proposal.md`) summarizing:
   * Motivation & threat model (host memory safety, zero-copy cross-module sharing)
   * `seghdl` (`0x6E`) value type and `0xF0` prefix (`seghdl.*`, `segmem.*`, `segptr.*`)
   * Interaction with existing Wasm proposals (Linear Memory, Multi-Memory, Wasm GC, Reference Types, Component Model)
3. Update active docs in `docs/` (`architecture.md`, `llvm-ir-backend.md`, `binaryen-optimization.md`, `faq.md`, `other-wasm-engines.md`, `multi-language-compilation.md`, `memory-access-performance.md`, `symbol-shortening-and-minification.md`, `roadmap.md`, `todo.md`, `pointer-consideration.md`, `supporting-gc.md`, `supporting-go.md`).
4. Leave archived/historical docs clearly marked as historical where appropriate.

### Phase 4 — Verification
1. Build and run full test suite:
   ```bash
   make clean && make all && make test && make examples
   ```
2. Run a grep sweep to ensure no stale `optrich` or old WAT opcode references remain:
   ```bash
   grep -rni "optrich" .
   grep -rn "\b\(handle\|mem\|ptr\)\." examples/ tests/ src/
   ```
   *(Verify only intentional historical references to `optrich-vm-02` remain.)*

### Phase 5 — GitHub Repo & Local Workspace Rename
1. Rename GitHub repository `phucvin/optrich-vm-03` → `phucvin/segmem-vm-01` (or create a new repo).
2. Update git remote:
   ```bash
   git remote set-url origin https://github.com/phucvin/segmem-vm-01
   ```
3. Optionally rename the local directory (`/home/user/optrich-vm/vm-03` → `/home/user/segmem-vm-01` or `/home/user/optrich-vm/segmem-vm-01`).
