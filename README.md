# SegMem VM 01 (`segmem-vm-01`)

A clean-slate, **no-GC** WebAssembly prototype virtual machine and LLVM IR backend implementing the **WebAssembly Segmented Memory** (`segmented-memory`) proposal—designed so **normal C and other static-typed languages (Rust, C++, Zig, Go)** can compile to its WAT/Wasm bytecode and **share memory with zero copying across Wasm modules/instances** (runtime composition).

> **Interactive Project Overview:** https://segmem-vm-01.puter.site (source: [`site/index.html`](site/index.html))

> **Lineage:** `segmem-vm-01` (formerly `optrich-vm-03`) is a clean-slate rewrite building on lessons from [`optrich-vm-02`](https://github.com/phucvin/optrich-vm-02), dropping tracing GC, Split Blocks, and adversarial handle unforgeability in favor of a minimal, fast, segmented memory model tailored for systems languages and runtime composition.

## Why WebAssembly Segmented Memory?

| Wasm Memory Model | Granularity | Lifetime | Best Fit |
| :--- | :--- | :--- | :--- |
| **Linear Memory** (MVP / Multi-Memory) | Monolithic array | Module-scoped | Isolated single modules |
| **Wasm GC** | Fine-grained typed structs | Garbage collected | Managed languages (Java, Kotlin, Dart) |
| **Segmented Memory** *(this prototype)* | Fine-grained flat byte segments | Manual (`alloc`/`free`) | Unmodified C/C++/Rust/Zig + zero-copy composition |

## Core Design Choices

* **No GC, no Split Blocks:** Every allocation is a single flat byte segment (`ptr.alloc`, `ptr.free`, `ptr.realloc`, `ptr.frame_alloc`, `ptr.frame_free`). Normal C layouts (`sizeof`, `offsetof`, `memcpy`, `void*`, unions, mixed structs) work directly.
* **Unified 32-bit `ptr` value type (`0x6E`) with pluggable `MemoryMode` backends:** Every pointer is an opaque 32-bit value (`--mem-mode=vaddr|packed|mmap`), matching standard `wasm32-unknown-unknown` 4-byte `sizeof(void*)` and `usize`:
  * `vaddr` *(default)*: 32-bit software virtual address space (2-level page table + L1 software TLB) with full 4 GiB capacity, fine-grained per-allocation bounds & UAF traps, and zero-copy `attachExternal`.
  * `packed`: 32-bit bit-packed `(segment_id: u12 << 20) | offset: u20` (4,095 live segments, ~1 MiB max allocation) with direct O(1) `blocks[p >> 20]` lookup.
  * `mmap`: 8 GiB guard-paged `mmap` reservation + out-of-band O(1) TLSF allocator with branchless direct loads/stores (`*(T*)(base + (uint32_t)(p + off))`) and `SIGSEGV` → `TrapError` guard pages.
* **Host memory safety:** Every memory access is sandboxed so guest code can never corrupt host memory (`vaddr` and `packed` enforce per-allocation bounds, UAF, read-only, and double-free traps; `mmap` enforces whole-sandbox, guard-page, `PROT_READ` static data, and double-free traps).
* **Multi-language compilation (LLVM IR → SegMem WAT/Wasm):** `llvm2wat` consumes standard `wasm32-unknown-unknown` LLVM IR (stable Rust Tier 2 + standard `clang`), lowering native pointers across C, C++, Rust, Zig, and TinyGo directly to 32-bit `ptr` values so unmodified `&[T]` / `&mut T` / structs compose zero-copy across modules.
* **Runtime composition:** A unified multi-module `Runtime` and `Linker` host multiple module instances over a single shared `MemoryStore` with direct cross-module calls and `funcref` / `call_ref`.

## Documentation

* [WebAssembly Segmented Memory Proposal (Draft)](docs/segmented-memory-proposal.md) — Proposal overview, `ptr` (`0x6E`) value type, `0xF0` opcode family, and comparison with Linear Memory and Wasm GC.
* [Architecture & Memory Model](docs/architecture.md) — Flat `MemoryStore`, segmented pointers, host-safety invariants, WAT opcode set, and multi-module runtime design.
* [Pointer Representation Notes](docs/pointer-consideration.md) — Design analysis of packed `i64` vs. distinct `ptr` (`0x6E`) value type.
* [Targeting `wasm32-unknown-unknown`](docs/targeting-wasm32.md) — Options, tradeoffs, and post-implementation doc checklist for targeting `wasm32` instead of `wasm64`.
* [Targeting Unforgeable `ptr` Capabilities](docs/targeting-unforgeable.md) — Design analysis of forgery vectors and options for unforgeable `ptr` (preferring CHERI-style 1-bit shadow tags as an opt-in `vaddr-tagged` mode).
* [Memory Access Performance](docs/memory-access-performance.md) — Analysis of `ptr.read_*` / `ptr.write_*` hot-path overhead and optimization options (check collapsing, table caching, peephole writes, frame fast paths, JIT hoisting).
* [Native C-ABI Lowering (Historical)](docs/c-lowering.md) — Early Phase 3 C-ABI reference (superseded by [`docs/llvm-ir-backend.md`](docs/llvm-ir-backend.md)).
* [Compiling Static-Typed Languages](docs/multi-language-compilation.md) — Multi-language strategy: LLVM IR → SegMem WAT (Phase 4) and archived alternatives.
* [Supporting GC Languages](docs/supporting-gc.md) — Options for compiling and hosting GC languages (RC/ORC, guest tracing GC, compiled C runtimes, request arenas) without putting a GC in the VM.
* [Supporting Go (TinyGo)](docs/supporting-go.md) — Deep dive on running Go / TinyGo on `segmem-vm-01`.
* [Supporting Embedded Swift (Archived)](docs/supporting-embedded-swift.md) — Historical notes on Embedded Swift (support removed because Swift itself is relatively heavy; see also [Swift vs. Rust vs. C Benchmark (Archived)](docs/benchmark-swift-rust-c.md)).
* [LLVM IR → SegMem WAT Backend](docs/llvm-ir-backend.md) — Phase 4 design & implementation: opaque `ptr` unification, Stackifier CFG lowering, static relocations, SegMem Wasm binary format (`0xF0` opcodes), and multi-language validation.
* [Running Full Rust `std` *(Experimental — Needs More Work)*](docs/rust-std.md) — Early prototype commands for compiling & running standard Rust (no `#![no_std]`) with `Vec`/`String`/`BTreeMap`/`HashMap` and notes on current internals and remaining work.
* [Symbol Shortening & Minification](docs/symbol-shortening-and-minification.md) — Stateless `<leaf>~<hash>` symbol shortening (default for dynamic runtime composition with transparent `Runtime` fallback) and whole-graph `--minify-dir` bundling.
* [Binaryen (`libbinaryen` / `wasm-opt`) Optimization Bridge](docs/binaryen-optimization.md) — Default Lower → Binaryen → Lift pipeline (`src/binaryen_opt.cpp`, `--no-binaryen` to disable) with in-process `libbinaryen.a` pure-shim CSE (`make binaryen`), local coalescing, `local.tee` / stack-passing, and peephole optimization (falls back to `wasm-opt`).
* [Integrating Other Wasm Engines](docs/other-wasm-engines.md) — Effort, trade-offs, and integration paths for running Segmented Memory on Wasmi 2.x and `DLR-FT/wasm-interpreter`.
* [Standard `wasm32` Transpiler (Deprecated)](docs/standard-wasm32-transpiler.md) — Archived Option 2 design notes (rolled back in favor of native LLVM IR lowering).
* [Roadmap](docs/roadmap.md) — Phased implementation plan and milestones.
* [TODO & Deferred Work](docs/todo.md) — Deferred / later items (`i128`, SIMD scalarization, Zig/TinyGo, ASan/fuzzing, baseline JIT).
* [FAQ](docs/faq.md) — Frequently asked questions covering the memory model, `wasm32`/LLVM IR pipeline, opcodes/performance, guest Rust conventions, and build/test workflows.
* [Examples](examples/README.md) — Runnable `.wat`, `.ll`, and multi-language examples with `.expected.txt` golden outputs (including host-safety `.trap.wat` demos).

## Build & Test

```bash
make all           # builds ./build/segmem (runs .wat, .wasm, .ll) and ./build/llvm2wat
make test          # runs Phase 1–4 unit tests, JIT tests, Rust + C/C++ golden suites, and examples
make examples      # verifies all single-module & multi-module .wat examples against expected outputs
make bench         # runs VM interpreter vs. baseline JIT micro-benchmarks
make bench-llvm2wat # benchmarks llvm2wat-compiled Rust examples
```

> **Note on Sanitizers:** Sanitizer builds (`make test-asan`) are intentionally skipped during active prototype phases because compiling the computed-goto interpreter loops with `-fsanitize=address,undefined` is very slow. Use `make test` for day-to-day verification; run `make test-asan` only when explicitly hardening.

## Status

**Phases 1–4 Complete** — Flat manual-free `MemoryStore` (with small-block pool and LIFO stack-frame arena `ptr.frame_alloc`/`ptr.frame_free`), WAT parser/validator/peephole compiler, SegMem Wasm binary format (`.wasm` with `0x6E` `ptr` type and `0xF0` extension opcodes), computed-goto interpreter + baseline JIT, unified multi-module `Runtime` + `Linker`, and the self-contained C++20 `llvm2wat` backend (16 Rust examples + C/C++ interop + 4-module Rust+C log analytics stress test) are implemented and passing. See [docs/todo.md](docs/todo.md) for deferred / future items.
