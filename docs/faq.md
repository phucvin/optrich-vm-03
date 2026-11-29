# Optrich VM 03 — FAQ

## Architecture & Memory Model

### Why no GC, no Split Blocks, no `ro_handle`/`rw_handle`, no generation counters, and no `mem.span`?

`optrich-vm-03` is a clean-slate design tailored for **unmodified systems languages** (C, C++, Rust) and **zero-copy cross-module composition**:

* **No GC & no Split Blocks:** Every allocation is a single flat byte buffer (`mem.alloc`, `mem.free`, `mem.realloc`). Normal C/Rust layouts (`sizeof`, `offsetof`, `memcpy`, unions, interior pointers, mixed pointer/scalar structs) work directly without separating pointer fields from scalar fields or maintaining GC write barriers.
* **Single 4-byte `handle` type:** Dropping read-only handle variants, generation counters, ownership bits, and `mem.span` reduces a handle to a plain 32-bit block ID. Every VM `Value` stack slot fits in **8 bytes**, and a native pointer `(handle, i32 offset)` fits in a single `i64` (matching native 64-bit `sizeof(void*)`).

See [Architecture & Memory Model](architecture.md) for the full design rationale.

---

### If handles are just 32-bit integers and can be forged, isn't that unsafe?

`optrich-vm-03` explicitly scopes its security boundary to **host memory safety**, not guest-to-guest isolation:

* Every `mem.read_*` / `mem.write_*` bounds-checks both the block ID (`id < blocks.size()`) and the byte range (`off + width <= blk.size`).
* Freed blocks have `blk.size` set to `0`, so reads/writes through a freed handle and double-frees trap cleanly instead of touching freed host memory.
* A buggy or malicious guest that forges a handle can trap or corrupt other live guest blocks inside the shared `MemoryStore`, but **can never read or corrupt host memory**.

---

### Why was the standard `wasm32` linear-memory transpiler deprecated in favor of LLVM IR → Optrich WAT?

Standard `wasm32` erases pointer provenance into flat 32-bit offsets inside a single linear memory. Once lowered to `wasm32`, a transpiler cannot reliably distinguish pointers from integers or recover which allocation a pointer belongs to, so idiomatic Rust/C structs (e.g., `&[T]`, `Vec<T>`, structs containing pointers) cannot be automatically lowered to per-allocation `(handle, offset)` pairs for zero-copy sharing across modules.

Lowering directly from **LLVM IR** preserves opaque `ptr` types, allowing `llvm2wat` to map every pointer uniformly to a packed 64-bit `(handle << 32) | offset` while keeping guest C/C++/Rust code idiomatic.

See [Standard `wasm32` Transpiler (Deprecated)](standard-wasm32-transpiler.md) and [LLVM IR → Optrich WAT Backend](llvm-ir-backend.md).

---

### How does `optrich-vm-03` compare to Wasm linear memory, Multi-Memory, and WasmGC?

* **Standard Wasm linear memory:** Uses one flat byte array per module, which is very fast in a JIT (single base register + virtual-memory guard pages), but sharing memory across modules requires coordinating a shared address space or copying across boundaries.
* **Wasm Multi-Memory:** Allows multiple linear memories per module, but each memory is still a coarse, page-sized (`64 KiB`) region referenced by static compile-time indices rather than first-class dynamic allocation handles.
* **WasmGC:** Provides fine-grained cross-module sharing via GC structs/arrays, but requires a tracing collector and does not support normal C/Rust flat memory layouts (`memcpy`, interior pointers, manual `free`).
* **`optrich-vm-03`:** Trades linear memory's single-base-pointer fast path for fine-grained, manual-free allocation handles that pass zero-copy across modules with native C/Rust layouts and no GC.

See [Memory Access Performance §4](memory-access-performance.md#4-comparison-with-standard-wasm32-linear-memory) for the performance tradeoffs.

---

## LLVM IR, Targets & Compilation Pipeline

### Why does `optrich-vm-03` target `wasm64-unknown-unknown` (and nightly Rust) instead of `wasm32-unknown-unknown`?

In `optrich-vm-03`, every native pointer is an 8-byte packed `(handle: u32, offset: u32)` value stored in an `i64`. Targeting `wasm64-unknown-unknown` makes `clang`/`clang++` and `rustc` emit LLVM IR with `sizeof(void*) == 8` and 64-bit `usize`/`size_t` out of the box, so struct field offsets, fat pointers (`&[T]`, `&dyn Trait`), and `offsetof` match the VM's 64-bit pointer representation without rewriting struct layouts.

For Rust, `wasm64-unknown-unknown` is a Tier 3 target without prebuilt `core`/`alloc` rlibs, so regenerating `.ll` files uses nightly `rustc` with `-Z build-std=core,alloc` (via `scripts/regen_ll.sh`).

---

### How does cross-module symbol resolution work without a `modules.txt` manifest?

Guest modules declare which module an imported symbol lives in directly in source:

* **Rust:** `#[link(wasm_import_module = "dsu")] extern "C" { ... }`
* **C / C++:** `__attribute__((import_module("scale")))`

LLVM preserves this as the `"wasm-import-module"` function attribute in the `.ll` IR. `llvm2wat` translates it into `(import "dsu" "fn_name" ...)`, and `optrich` auto-discovers sibling modules and resolves all imports through the multi-module `Linker`—no `modules.txt` manifest is needed.

See [LLVM IR → Optrich WAT Backend — Automatic Multi-Module Resolution](llvm-ir-backend.md#automatic-multi-module-resolution-no-manifest-needed).

---

### Can `optrich` run binary `.wasm` files as well as `.wat`, and is `.wasm` faster?

Yes. `./build/optrich` runs `.wat` text modules, `.wasm` binary modules (standard WebAssembly binary encoding extended with `0xF0` Optrich opcodes), and `.ll` LLVM IR files directly.

* **Load time & size:** `.wasm` binaries are smaller on disk and skip text lexing/S-expression parsing, so startup is faster.
* **Steady-state execution speed:** Identical—both `.wat` and `.wasm` compile into the same internal VM bytecode (and optional baseline JIT).

---

### Are the transpiled `.wat` files optimized? Why not run `wasm-opt` on them?

Optimization happens at two stages:

1. **Before `llvm2wat`:** `rustc` / `clang` run LLVM's `-O2` IR optimization passes (inlining, SROA, GVN, loop optimizations, dead-code elimination), so `llvm2wat` receives already-optimized IR.
2. **Inside `optrich`:** The bytecode compiler (`src/compiler.cpp`) fuses common patterns into peephole superinstructions before execution.

Standard `wasm-opt` (Binaryen) cannot be run on Optrich `.wat`/`.wasm` files because it does not understand Optrich's custom `mem.*` / `0xF0` extension opcodes.

---

## Memory, Performance & Opcodes

### Why is `live_blocks` not `0` at `before:` in `trace_mem_stats` output?

Two categories of blocks are already allocated in the shared `MemoryStore` by the time `trace_mem("before")` executes inside `main()`:

1. **Static `(data ...)` segments allocated at module instantiation:**
   In `src/runtime.cpp` (`Runtime::instantiate`), every `(data ...)` segment across all instantiated modules (string literals like `"before"` / `"after"`, vtables, static constants) is allocated via `mem_.alloc(...)` in `MemoryStore` before `main()` is invoked, and remains live for the lifetime of the runtime.

2. **`main()`'s own stack frame (`mem.frame_alloc`):**
   Whenever `main()` contains `alloca`s, `llvm2wat` emits a single `mem.frame_alloc` in the function prologue—*before* the first user statement (`trace_mem("before")`)—and releases it via `mem.frame_free` right before `main()` returns (after `trace_mem("after")`).

#### Concrete example: `examples/llvm_rust/03_heap_vec_and_box`

* **5 `(data ...)` segments:** `"before"` (6 B) + `"list_sum"` (8 B) + `"vec_len"` (7 B) + `"vec_sum"` (7 B) + `"after"` (5 B) = **5 blocks, 33 bytes**
* **1 stack frame in `main()`:** `(mem.frame_alloc (i32.const 24))` = **1 block, 24 bytes**
* **Baseline at `before:`:** `live_blocks=6 live_bytes=57`

Returning to the exact same `live_blocks=6 live_bytes=57` at `after:` (with `total_allocs=13 total_frees=7`) proves that every heap allocation performed inside `main()` was freed with zero leaks.

---

### Where is `mem.frame_alloc` used, and how does it differ from `mem.alloc`?

`llvm2wat` lowers function-local LLVM `alloca` instructions (address-taken locals, local structs/arrays, `sret` buffers) into a single `mem.frame_alloc` in the function prologue and a matching `mem.frame_free` before every return.

Unlike `mem.alloc` (general-purpose heap allocation), `mem.frame_alloc` / `mem.frame_free` are backed by a fast LIFO stack-frame arena in `MemoryStore` (`src/memory_store.cpp`), avoiding general heap allocator overhead for short-lived stack frames while still participating in the same bounds-checked handle model.

---

### Does a Rust local variable without its address taken live in `mem.frame_alloc` or in a normal Wasm `local`?

It lives in a **normal Wasm `(local ...)` variable** (or directly on the operand stack), with no `mem.frame_alloc` at all:

* At `-O2`, LLVM's `mem2reg` and SROA passes promote non-escaping scalar locals—and even small local structs whose fields don't escape—into pure SSA values, which `llvm2wat` lowers directly to Wasm locals (`local.get` / `local.set`).
* If a function has no surviving `alloca` instructions in its LLVM IR, `llvm2wat` emits **no `mem.frame_alloc` / `mem.frame_free`** for that function (for example, none of the functions in `examples/llvm_rust/01_scalars_cfg_and_phi.wat` allocate a frame).
* A local only goes into `mem.frame_alloc` when an `alloca` survives LLVM optimization—typically because its address is passed to another function (`&x` / `&mut s`), it is dynamically indexed (`arr[i]`), it is a large aggregate/`sret` buffer kept in memory, or it was compiled at `-O0`.

---

### Is `mem.read_*` / `mem.write_*` overhead mostly from bounds checking?

Not in the interpreter, and only partially in a JIT:

* **In the bytecode interpreter:** Instruction dispatch, operand-stack traffic, and `std::vector<Block>` reloads dominate; bounds checking is only one piece alongside redundant branches that can be collapsed.
* **In a JIT:** Once interpreter dispatch is eliminated, per-access handle-table indirection (`blocks[id]`) and bounds checks become the primary gap compared to standard `wasm32` linear memory (which relies on a single base pointer + OS virtual-memory guard pages).

See [Memory Access Performance](memory-access-performance.md) for the full breakdown and optimization options.

---

### Are `mem.read_handle` / `mem.read_f64` different from `mem.read_i32` / `mem.read_i64` at runtime?

At runtime, no—handles are raw 4-byte `u32` block IDs and `f32`/`f64` values are raw 4-byte/8-byte bit patterns stored in the same 8-byte `Value` slot. The typed `mem.read_*` / `mem.write_*` opcodes exist for WAT readability and type validation, and can be unified to untyped 32-bit/64-bit loads and stores in internal VM bytecode.

---

## Guest Rust & Build/Test Workflow

### Do all Rust guest modules need `#![no_std]` and a `#[global_allocator]`?

* **`#![no_std]`:** Yes, guest Rust modules compile as `#![no_std]` (with `extern crate alloc;` when using heap types like `Box`, `Vec`, `String`, or `Rc`).
* **`#[global_allocator]`:** Only modules that actually perform heap allocations need a `#[global_allocator]` wired to `optrich_malloc`/`optrich_free` (provided via [`examples/llvm_rust/optrich_host.rs`](../examples/llvm_rust/optrich_host.rs)). Pure consumer modules that only borrow slices or pointers passed from another module do not need a global allocator.

---

### How do Rust `Rc`, closures, and generic types work when lowered to Optrich WAT?

They require no special VM opcodes:

* **Generics / polymorphic types (`Signal<i64>`, `Signal<String>`, etc.):** `rustc` monomorphizes all generic types and functions before emitting LLVM IR, so `llvm2wat` lowers concrete functions and layouts directly.
* **`Rc<T>`:** Lowers to ordinary heap allocations (`mem.alloc` via `#[global_allocator]`) with reference-count increments/decrements lowered to standard `mem.read_i64` / `mem.write_i64` operations.
* **Closures & `dyn Trait`:** Capture structs lower to normal stack/heap memory, and trait objects / closure calls lower to function pointers stored inside packed `ptr` values invoked via `call_ref`.

---

### How are `.ll`, `.wat`, and `.wasm` files in `examples/` managed?

* **`.ll` files:** Checked into git so `make test` works without requiring nightly `rustc` or `clang` installed. Regenerate them from `.rs`/`.c`/`.cpp` sources with `make regen-ll`.
* **`.wat` files:** Checked into git and verified against live `llvm2wat` output during `make test` so snapshots cannot silently drift. Regenerate them after `llvm2wat` changes with `make regen-wat`.
* **`.wasm` files:** Generated at build time by `make all` / `make wasm` and excluded via `.gitignore`.

---

### Why isn't `make test-asan` part of `make test`?

Compiling the computed-goto interpreter dispatch loop with `-fsanitize=address,undefined` is very slow. To keep day-to-day edit-build-test cycles fast, `make test` runs the standard `-O3` test suites while `make test-asan` is kept as an explicit opt-in target for memory-safety hardening runs.
