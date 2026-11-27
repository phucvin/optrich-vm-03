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
* [Native C-ABI & `(handle, i32)` Lowering](docs/c-lowering.md) — `(handle, i32 offset)` pointers, structs/unions, `malloc`/`free`/`realloc`, `&local` frame blocks, function pointers, and cross-module composition (target ABI for Option 1 / LLVM IR).
* [Compiling Static-Typed Languages](docs/multi-language-compilation.md) — Multi-language strategy: LLVM IR → Optrich WAT (Phase 4) and archived alternatives.
* [LLVM IR → Optrich WAT Backend](docs/llvm-ir-backend.md) — Phase 4 design & phased implementation plan: opaque `ptr` unification, 64-bit `(handle << 32) | off` packing, CFG structurization, static relocations, and multi-language validation.
* [Standard `wasm32` Transpiler (Deprecated)](docs/standard-wasm32-transpiler.md) — Archived Option 2 design notes (rolled back in favor of native `(handle, i32)` LLVM IR lowering).
* [Roadmap](docs/roadmap.md) — Phased implementation plan and milestones from core `MemoryStore` to the LLVM IR → Optrich WAT backend (Phase 4).
* [Examples](examples/README.md) — Runnable `.wat` examples with `.expected.txt` golden outputs (including host-safety `.trap.wat` demos).

## Build & Test

```bash
make all        # builds ./build/optrich CLI
make test       # runs Phase 1, 2, & 3 unit tests + golden example verification
make examples   # verifies all single-module & multi-module examples against expected outputs
make bench      # runs VM micro-benchmarks
```

> **Note on Sanitizers:** Sanitizer builds (`make test-asan`) are intentionally skipped during active prototype phases because compiling the computed-goto interpreter loops with `-fsanitize=address,undefined` is very slow. Use `make test` for day-to-day verification; run `make test-asan` only when explicitly hardening.

## Status

**Phase 1, Phase 2 & Phase 3 Complete** — Flat manual-free `MemoryStore`, WAT parser/validator/peephole compiler, computed-goto VM, unified multi-module `Runtime` + `Linker` with zero-copy shared memory and cross-module `call_ref`, golden examples, and benchmarks are implemented and passing. Next up: **Phase 4 — LLVM IR → Optrich WAT Backend**.
