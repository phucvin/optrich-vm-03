# Plan: Rename to `segmem-vm-01` & WebAssembly Segmented Memory Proposal

> **Status:** **Completed** (executed in commit `6799116` and follow-up housekeeping; kept as a historical record of the `optrich-vm-03` → `segmem-vm-01` transition).

This plan transitions the project from **`optrich-vm-03`** to **`segmem-vm-01`**, framing the VM's `ptr` value type (`0x6E`) and `ptr.*` opcodes (`0xF0` prefix) as a prototype implementation of the **WebAssembly Segmented Memory** (`segmented-memory`) proposal.

---

## 1. Proposal & Project Naming

| Layer | Current | New |
| :--- | :--- | :--- |
| **Wasm Proposal** | *(Optrich extension)* | **WebAssembly Segmented Memory** (`segmented-memory`) |
| **Prototype VM / Repo** | `optrich-vm-03` (`phucvin/optrich-vm-03`) | `segmem-vm-01` (`phucvin/segmem-vm-01`) |
| **CLI binary** | `./build/optrich` | `./build/segmem` *(keep `./build/llvm2wat`)* |
| **C++ headers & namespace** | `include/optrich/*.hpp`, `namespace optrich` | `include/segmem/*.hpp`, `namespace segmem` |
| **Binary format symbols** | `kOptrichPrefix` (`0xF0`), `OptrichSubOp`, `optrichOpByName_` | `kSegMemPrefix` (`0xF0`), `SegMemSubOp`, `segmemOpByName_` |
| **Binaryen shim imports** | `"__optrich"`, `"__optrich_pdata"`, `"__optrich_call_ref"` | `"__segmem"`, `"__segmem_pdata"`, `"__segmem_call_ref"` |
| **Compiler intrinsics & init** | `optrich_alloc`, `optrich_free`, `$__optrich_init` | `segmem_alloc`, `segmem_free`, `$__segmem_init` |
| **Macros** | `OPTRICH_USE_COMPUTED_GOTO`, `OPTRICH_RT_COMPUTED_GOTO` | `SEGMEM_USE_COMPUTED_GOTO`, `SEGMEM_RT_COMPUTED_GOTO` |
| **Env vars & temp files** | `OPTRICH_LLVM_DIS`, `OPTRICH_WASM64_SYSROOT`, `/tmp/optrich_*` | `SEGMEM_LLVM_DIS`, `SEGMEM_WASM64_SYSROOT`, `/tmp/segmem_*` |
| **Rust guest helper crate** | `examples/llvm_rust/optrich_host.rs` (`optrich_host`) | `examples/llvm_rust/host.rs` (`host`) |

---

## 2. WAT Value Type & Opcodes (Unchanged)

The WAT/ISA surface stays clean and unchanged:
* **Value type:** `ptr` (`0x6E`) — packed 64-bit `(segment_id: u32, offset: u32)` segmented pointer.
* **Opcodes (`0xF0` prefix):** `ptr.*` (`ptr.alloc`, `ptr.free`, `ptr.realloc`, `ptr.frame_alloc`, `ptr.frame_free`, `ptr.len`, `ptr.data`, `ptr.add`, `ptr.null`, `ptr.is_null`, `ptr.eq`, `ptr.ne`, `ptr.to_i64`, `ptr.from_i64`, `ptr.read_*`, `ptr.write_*`, `ptr.copy`, `ptr.fill`, `ptr.cmp`) and `funcref.to_i32` / `funcref.from_i32`.

Because `ptr` and `ptr.*` stay as-is, no WAT opcode rewrites are needed in the parser, compiler, JIT, tests, benchmarks, or hand-written `.wat` examples.

---

## 3. Open Questions / Cleanup Items to Confirm

* **Sysroot fallback:** Should `scripts/regen_ll.sh` fall back to `~/.local/share/optrich-wasm64-sysroot` if `~/.local/share/segmem-wasm64-sysroot` does not exist yet?
* **`scripts/opt_wat_binaryen.py`:** Still references the retired `mem.*` / `handle.*` ops and `__optrich_data`. Decide whether to update it to `ptr.*` + `"__segmem*"` or remove it since `src/binaryen_opt.cpp` is now the native default.
* **Minor stale leftovers to clean up during rename:**
  * `include/optrich/wasm_binary.hpp` line 19 comment still says ``Value type 0x6E = `handle` `` → update to `` `ptr` ``.
  * `src/binaryen_opt.cpp` line 1001 still has an unused `"__optrich_data"` check on lift → remove.

---

## 4. Execution Plan

### Phase 1 — Core C++ Headers, Source, Build & Tests
1. `git mv include/optrich include/segmem`.
2. Update `#include "optrich/..."` → `#include "segmem/..."` and `namespace optrich` → `namespace segmem` across:
   * `include/segmem/*.hpp`
   * `src/*.cpp`
   * `tests/*.cpp`
   * `benchmarks/` (`bench_vm.cpp`, `bench_llvm2wat.cpp`, `lang_compare/bench_lang.cpp`, `lang_compare/run.sh`)
   * `examples/11_host_shared_buffer/host_demo.cpp` and `expected.txt`
3. Rename internal symbols, shims, macros, CLI strings, and build targets:
   * `include/segmem/wasm_binary.hpp` & `src/wasm_binary.cpp`: `kSegMemPrefix`, `SegMemSubOp`, `segmemOpByName_`, and fix stale `0x6E = handle` comment.
   * `src/binaryen_opt.cpp`: `segmemOpSigs()`, `"__segmem"`, `"__segmem_pdata"`, `"__segmem_call_ref"`, `/tmp/segmem_wopt_*` (and drop dead `"__optrich_data"` check).
   * `src/llvm2wat.cpp`: `segmem_alloc` / `segmem_free`, `$__segmem_init`.
   * `src/llvm_parser.cpp`: `SEGMEM_LLVM_DIS`, `/tmp/segmem_bc_*`.
   * `src/vm.cpp` & `src/runtime.cpp`: `SEGMEM_USE_COMPUTED_GOTO`, `SEGMEM_RT_COMPUTED_GOTO`.
   * `src/main.cpp`: CLI usage (`Usage: segmem ...`).
   * `Makefile`: `$(BUILD_DIR)/optrich` → `$(BUILD_DIR)/segmem`, `include/segmem/*.hpp`.

### Phase 2 — Scripts & Examples Regeneration
1. Update `;; Run: ./build/optrich ...` comments in hand-written `.wat` examples (`examples/01_*.wat`–`examples/10_*`).
2. Update `scripts/regen_ll.sh`:
   * `SEGMEM_WASM64_SYSROOT`
   * `--crate-name=host` and `examples/llvm_rust/host.rs`
3. Update or retire `scripts/opt_wat_binaryen.py`.
4. `git mv examples/llvm_rust/optrich_host.rs examples/llvm_rust/host.rs`.
5. Update `extern crate optrich_host` / `use optrich_host::` → `host` across all Rust examples in `examples/llvm_rust/`.
6. Re-run `scripts/regen_ll.sh` and `./build/llvm2wat` to cleanly regenerate all `.ll` and `.wat` files in `examples/llvm_rust/` and `examples/llvm_multilang/` (updating mangled `host` symbols and `$__segmem_init`).
7. Update `examples/README.md` and `examples/llvm_rust/README.md`.

### Phase 3 — Wasm Proposal Framing & Documentation
1. Update `README.md`:
   * Title: **SegMem VM 01 (`segmem-vm-01`)** — prototype VM & LLVM IR backend for the **WebAssembly Segmented Memory** proposal.
   * Position **Segmented Memory** (`ptr` / `ptr.*`) alongside **Linear Memory** and **Wasm GC** (granularity, lifetime, zero-copy composition).
   * Keep a brief lineage note referencing `optrich-vm-02` as historical context.
2. Add a dedicated proposal draft (`docs/segmented-memory-proposal.md`) summarizing:
   * Motivation & threat model (host memory safety, zero-copy cross-module sharing)
   * `ptr` (`0x6E`) value type and `0xF0` prefix (`ptr.*`, `funcref.to_i32`/`from_i32`)
   * Interaction with existing Wasm proposals (Linear Memory, Multi-Memory, Wasm GC, Reference Types, Component Model)
3. Update active docs in `docs/` (`architecture.md`, `llvm-ir-backend.md`, `binaryen-optimization.md`, `faq.md`, `other-wasm-engines.md`, `multi-language-compilation.md`, `memory-access-performance.md`, `symbol-shortening-and-minification.md`, `roadmap.md`, `todo.md`, `pointer-consideration.md`, `supporting-gc.md`, `supporting-go.md`).
4. Leave archived/historical docs clearly marked as historical where appropriate.

### Phase 4 — Verification
1. Build and run full test suite:
   ```bash
   make clean && make all && make test && make examples
   ```
2. Run a grep sweep to ensure no stale `optrich` references remain:
   ```bash
   grep -rni "optrich" .
   ```
   *(Verify only intentional historical references to `optrich-vm-02` remain.)*

### Phase 5 — GitHub Repo & Local Workspace Rename
1. Rename GitHub repository `phucvin/optrich-vm-03` → `phucvin/segmem-vm-01` (or create a new repo).
2. Update git remote:
   ```bash
   git remote set-url origin https://github.com/phucvin/segmem-vm-01
   ```
3. Optionally rename the local directory (`/home/user/optrich-vm/vm-03` → `/home/user/segmem-vm-01` or `/home/user/optrich-vm/segmem-vm-01`).
