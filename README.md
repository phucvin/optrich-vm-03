# Optrich VM 03

A clean-slate, **no-GC** WebAssembly-inspired virtual machine designed so **normal C** can compile directly to its WAT bytecode and **share memory with zero copying across Wasm modules/instances** (runtime composition).

> **Clean-Slate Rewrite:** `optrich-vm-03` is built **from scratch**. It builds on the lessons from [`optrich-vm-02`](https://github.com/phucvin/optrich-vm-02) (and its [No-GC Considerations](https://github.com/phucvin/optrich-vm-02/blob/main/docs/no-gc-consideration.md)), dropping tracing GC, Split Blocks, and adversarial handle unforgeability in favor of a minimal, fast, flat-block memory model tailored for C and runtime composition.

## Core Design Choices

* **No GC, no Split Blocks:** Every allocation is a single flat byte buffer (`mem.alloc`, `mem.free`, `mem.realloc`). Normal C layouts (`sizeof`, `offsetof`, `memcpy`, `void*`, unions, mixed structs) work directly.
* **Single 4-byte `handle` type:** All handles are mutable (`rw`) 32-bit block IDs—no `ro_handle`/`rw_handle` split, no `mem.span`, no generation counters, no side tags. Every VM `Value` stack slot fits in **8 bytes**.
* **Host memory safety:** Every memory access bounds-checks `id` and `off + width <= blk.size` (freed blocks have `size == 0`, so reads/writes to freed slots and double-frees trap cleanly). Guest-to-guest isolation is explicitly out of scope; the VM guarantees the host can never be corrupted.
* **Normal C via a custom compiler:** C pointers lower to `(handle, i32 offset)` pairs (`4 + 4 = 8` bytes, matching native 64-bit `sizeof(void*)`), and slices are passed C-style as `(handle, offset, len)` across module boundaries with zero copying.
* **Runtime composition:** A unified multi-module `Runtime` and `Linker` host multiple module instances over a single shared `MemoryStore` with direct cross-module calls and `funcref` / `call_ref`.

## Documentation

* [Architecture & Memory Model](docs/architecture.md) — Flat `MemoryStore`, 4-byte handles, host-safety invariants, WAT opcode set, and multi-module runtime design.
* [Compiling Normal C to Optrich WAT](docs/c-lowering.md) — `(handle, i32 offset)` pointers, structs/unions, `malloc`/`free`/`realloc`, `&local` frame blocks, function pointers, and cross-module composition.
* [Compiling Static-Typed Languages](docs/multi-language-compilation.md) — Options for compiling Rust, C++, Zig, and Go to `optrich-vm-03` (LLVM IR long-term path vs. `wasm32` linear-memory-in-a-handle translator).
* [Roadmap](docs/roadmap.md) — Phased implementation plan and milestones from core `MemoryStore` to the custom C-to-WAT compiler.
* [Examples](examples/README.md) — Runnable `.wat` examples with `.expected.txt` golden outputs (including host-safety `.trap.wat` demos).

## Build & Test

```bash
make all        # builds ./build/optrich CLI
make test       # runs Phase 1 & 2 unit tests + golden example verification
make examples   # verifies all examples/*.wat against .expected.txt
make test-asan  # runs all tests with AddressSanitizer + UndefinedBehaviorSanitizer
```

## Status

**Phase 1 & Phase 2 Complete** — Flat manual-free `MemoryStore`, host-safety test suite, WAT S-expression parser, static type validator, peephole bytecode compiler, and computed-goto interpreter are implemented and passing (including ASan/UBSan). Next up: **Phase 3 — Multi-Module `Runtime`, `Linker` & C-ABI WAT Examples**.
