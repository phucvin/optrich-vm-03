# Optrich VM 03

A clean-slate, **no-GC** WebAssembly-inspired virtual machine designed so **normal C and other static-typed languages (Rust, C++, Zig, Go)** can compile to its WAT bytecode and **share memory with zero copying across Wasm modules/instances** (runtime composition).

> **Clean-Slate Rewrite:** `optrich-vm-03` is built **from scratch**. It builds on the lessons from [`optrich-vm-02`](https://github.com/phucvin/optrich-vm-02) (and its [No-GC Considerations](https://github.com/phucvin/optrich-vm-02/blob/main/docs/no-gc-consideration.md)), dropping tracing GC, Split Blocks, and adversarial handle unforgeability in favor of a minimal, fast, flat-block memory model tailored for systems languages and runtime composition.

## Core Design Choices

* **No GC, no Split Blocks:** Every allocation is a single flat byte buffer (`mem.alloc`, `mem.free`, `mem.realloc`). Normal C layouts (`sizeof`, `offsetof`, `memcpy`, `void*`, unions, mixed structs) work directly.
* **Single 4-byte `handle` type:** All handles are mutable (`rw`) 32-bit block IDs—no `ro_handle`/`rw_handle` split, no `mem.span`, no generation counters, no side tags. Every VM `Value` stack slot fits in **8 bytes**.
* **Host memory safety:** Every memory access bounds-checks `id` and `off + width <= blk.size` (freed blocks have `size == 0`, so reads/writes to freed slots and double-frees trap cleanly). Guest-to-guest isolation is explicitly out of scope; the VM guarantees the host can never be corrupted.
* **Multi-language compilation (LLVM IR → Optrich WAT):** `optrich-vm-03` targets an **LLVM IR → Optrich WAT** backend (Phase 4) that lowers native pointers across C, C++, Rust, Zig, and TinyGo directly to per-allocation `(handle, i32 offset)` pairs (`4 + 4 = 8` bytes, matching native 64-bit `sizeof(void*)`) so unmodified `&[T]` / `&mut T` / structs compose zero-copy across modules. *(The earlier `wasm32` linear-memory-in-a-handle transpiler approach is deprecated/archived.)*
* **Runtime composition:** A unified multi-module `Runtime` and `Linker` host multiple module instances over a single shared `MemoryStore` with direct cross-module calls and `funcref` / `call_ref`.

## Documentation

* [Architecture & Memory Model](docs/architecture.md) — Flat `MemoryStore`, 4-byte handles, host-safety invariants, WAT opcode set, and multi-module runtime design.
* [Memory Access Performance](docs/memory-access-performance.md) — Analysis of `mem.read_*` / `mem.write_*` hot-path overhead and optimization options (check collapsing, table caching, peephole writes, frame fast paths, JIT hoisting).
* [Native C-ABI & `(handle, i32)` Lowering (Historical)](docs/c-lowering.md) — Early Phase 3 C-ABI reference (superseded by [`docs/llvm-ir-backend.md`](docs/llvm-ir-backend.md)).
* [Compiling Static-Typed Languages](docs/multi-language-compilation.md) — Multi-language strategy: LLVM IR → Optrich WAT (Phase 4) and archived alternatives.
* [Supporting GC Languages](docs/supporting-gc.md) — Options for compiling and hosting GC languages (RC/ORC, guest tracing GC, compiled C runtimes, request arenas, and `vm.visit_stack_handles`) without putting a GC in the VM.
* [Supporting Embedded Swift (Archived)](docs/supporting-embedded-swift.md) — Historical notes on Embedded Swift, ARC runtime mapping over `mem.alloc`/`mem.free`, and zero-copy interop (support removed because Swift itself is relatively heavy; see also [Swift vs. Rust vs. C Benchmark (Archived)](docs/benchmark-swift-rust-c.md)).
* [LLVM IR → Optrich WAT Backend](docs/llvm-ir-backend.md) — Phase 4 design & implementation: opaque `ptr` unification, 64-bit `(handle << 32) | off` packing, Stackifier CFG lowering, static relocations, Optrich Wasm binary format (`0xF0` opcodes), and multi-language validation.
* [Symbol Shortening & Minification](docs/symbol-shortening-and-minification.md) — Stateless `<leaf>~<hash>` symbol shortening (default for dynamic runtime composition with transparent `Runtime` fallback) and whole-graph `--minify-dir` bundling.
* [Binaryen (`wasm-opt`) Optimization Bridge](docs/binaryen-optimization.md) — Default Lower → `wasm-opt` → Lift pipeline (`scripts/opt_wat_binaryen.py`, `--no-binaryen` to disable) for local coalescing, `local.tee` / stack-passing, and peephole optimization.
* [Integrating Other Wasm Engines](docs/other-wasm-engines.md) — Effort, trade-offs, and integration paths (zero-fork lowering, intrinsic-intercept fork, full native fork) for running `optrich-vm-03` on Wasmi 2.x and `DLR-FT/wasm-interpreter`.
* [Standard `wasm32` Transpiler (Deprecated)](docs/standard-wasm32-transpiler.md) — Archived Option 2 design notes (rolled back in favor of native `(handle, i32)` LLVM IR lowering).
* [Roadmap](docs/roadmap.md) — Phased implementation plan and milestones from core `MemoryStore` to the LLVM IR backend (Phase 4).
* [TODO & Deferred Work](docs/todo.md) — Deferred / later items (`i128`, SIMD scalarization, Zig/TinyGo, ASan/fuzzing, baseline JIT).
* [FAQ](docs/faq.md) — Frequently asked questions covering the memory model, `wasm64`/LLVM IR pipeline, opcodes/performance, guest Rust conventions, and build/test workflows.
* [Examples](examples/README.md) — Runnable `.wat`, `.ll`, and multi-language examples with `.expected.txt` golden outputs (including host-safety `.trap.wat` demos).

## Build & Test

```bash
make all           # builds ./build/optrich (runs .wat, .wasm, .ll) and ./build/llvm2wat
make test          # runs Phase 1–4 unit tests, 15 Rust + C/C++ golden suites (WAT + Wasm binary), and examples
make examples      # verifies all single-module & multi-module .wat examples against expected outputs
make bench         # runs VM micro-benchmarks
make bench-llvm2wat # benchmarks llvm2wat-compiled Rust examples
```

> **Note on Sanitizers:** Sanitizer builds (`make test-asan`) are intentionally skipped during active prototype phases because compiling the computed-goto interpreter loops with `-fsanitize=address,undefined` is very slow. Use `make test` for day-to-day verification; run `make test-asan` only when explicitly hardening.

## Status

**Phases 1–4 Complete** — Flat manual-free `MemoryStore` (with small-block pool and LIFO stack-frame arena `mem.frame_alloc`/`mem.frame_free`), WAT parser/validator/peephole compiler, Optrich Wasm binary format (`.wasm` with `0xF0` extension opcodes), computed-goto VM, unified multi-module `Runtime` + `Linker`, and the self-contained C++20 `llvm2wat` backend (Stackifier + loop-aware RPO, 15 Rust examples + C/C++ interop + 4-module Rust+C log analytics stress test) are implemented and passing. See [docs/todo.md](docs/todo.md) for deferred / future items.
