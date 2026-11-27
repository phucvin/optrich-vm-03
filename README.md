# Optrich VM 03

A clean-slate, **no-GC** WebAssembly-inspired virtual machine designed so **normal C and other static-typed languages (Rust, C++, Zig, Go)** can compile to its WAT bytecode and **share memory with zero copying across Wasm modules/instances** (runtime composition).

> **Clean-Slate Rewrite:** `optrich-vm-03` is built **from scratch**. It builds on the lessons from [`optrich-vm-02`](https://github.com/phucvin/optrich-vm-02) (and its [No-GC Considerations](https://github.com/phucvin/optrich-vm-02/blob/main/docs/no-gc-consideration.md)), dropping tracing GC, Split Blocks, and adversarial handle unforgeability in favor of a minimal, fast, flat-block memory model tailored for systems languages and runtime composition.

## Core Design Choices

* **No GC, no Split Blocks:** Every allocation is a single flat byte buffer (`mem.alloc`, `mem.free`, `mem.realloc`). Normal C layouts (`sizeof`, `offsetof`, `memcpy`, `void*`, unions, mixed structs) work directly.
* **Single 4-byte `handle` type:** All handles are mutable (`rw`) 32-bit block IDs—no `ro_handle`/`rw_handle` split, no `mem.span`, no generation counters, no side tags. Every VM `Value` stack slot fits in **8 bytes**.
* **Host memory safety:** Every memory access bounds-checks `id` and `off + width <= blk.size` (freed blocks have `size == 0`, so reads/writes to freed slots and double-frees trap cleanly). Guest-to-guest isolation is explicitly out of scope; the VM guarantees the host can never be corrupted.
* **Multi-language compilation (Option 2 → Option 1):** Instead of a C-only custom compiler (old Phase 4 plan), `optrich-vm-03` targets standard **`wasm32` → Optrich WAT translation** first (hosting linear memory in a `$mem` handle with zero-copy `($mem, ptr, len)` sharing across Rust, C++, Zig, and Go), followed by a long-term **LLVM IR → Optrich WAT** backend lowering native pointers to `(handle, i32 offset)` pairs (`4 + 4 = 8` bytes, matching native 64-bit `sizeof(void*)`).
* **Runtime composition:** A unified multi-module `Runtime` and `Linker` host multiple module instances over a single shared `MemoryStore` with direct cross-module calls and `funcref` / `call_ref`.

## Documentation

* [Architecture & Memory Model](docs/architecture.md) — Flat `MemoryStore`, 4-byte handles, host-safety invariants, WAT opcode set, and multi-module runtime design.
* [Native C-ABI & `(handle, i32)` Lowering](docs/c-lowering.md) — `(handle, i32 offset)` pointers, structs/unions, `malloc`/`free`/`realloc`, `&local` frame blocks, function pointers, and cross-module composition (target ABI for Option 1 / LLVM IR).
* [Compiling Static-Typed Languages](docs/multi-language-compilation.md) — Multi-language strategy: Option 2 (Phase 4, first) and Option 1 (LLVM IR → Optrich WAT, Phase 5 long-term).
* [Standard `wasm32` Transpiler](docs/standard-wasm32-transpiler.md) — Phase 4 Option 2 design: linear-memory-in-a-handle, zero-copy cross-module WAT examples, and comparison with Wasm Multi-Memory.
* [Roadmap](docs/roadmap.md) — Phased implementation plan and milestones from core `MemoryStore` to the `wasm32` transpiler (Phase 4) and LLVM IR backend (Phase 5).
* [Examples](examples/README.md) — Runnable `.wat` examples with `.expected.txt` golden outputs (including host-safety `.trap.wat` demos).

## Build & Test

```bash
make all        # builds ./build/optrich CLI
make test       # runs Phase 1–4 unit tests + all single- and multi-module golden examples
make examples   # verifies all single-module & multi-module examples (.wat + .wasm)
make bench      # runs VM micro-benchmarks (including fused GlobalMemRead/Write)
```

> **Note on Sanitizers:** Sanitizer builds (`make test-asan`) are intentionally skipped during active prototype phases because compiling the computed-goto interpreter loops with `-fsanitize=address,undefined` is very slow. Use `make test` for day-to-day verification; run `make test-asan` only when explicitly hardening.

## Status

**Phase 1, Phase 2, Phase 3 & Phase 4 Complete** — Flat manual-free `MemoryStore`, WAT parser/validator/peephole compiler, computed-goto VM, unified multi-module `Runtime` + `Linker`, built-in binary `wasm32` decoder & linear-memory-in-a-handle transpiler (`Runtime::instantiateWasm`, `--transpile-wasm --emit-wat`, `"optrich"` zero-copy & `fn_to_funcref`/`call_ref` intrinsics), 15 golden examples (including real Rust `wasm32-unknown-unknown` multi-module pipelines), and benchmarks are implemented and passing. Next up: **Phase 5 — LLVM IR → Optrich WAT Backend**.
