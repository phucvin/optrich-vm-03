# SegMem VM 01 — FAQ

## Architecture & Memory Model

### Why no GC, no Split Blocks, no `ro_handle`/`rw_handle`, no generation counters, and no `mem.span`?

`segmem-vm-01` is a clean-slate design tailored for **unmodified systems languages** (C, C++, Rust) and **zero-copy cross-module composition**:

* **No GC & no Split Blocks:** Every allocation is a single flat byte segment (`ptr.alloc`, `ptr.free`, `ptr.realloc`). Normal C/Rust layouts (`sizeof`, `offsetof`, `memcpy`, unions, interior pointers, mixed pointer/scalar structs) work directly without separating pointer fields from scalar fields or maintaining GC write barriers.
* **Unified 32-bit `ptr` (`0x6E`) type:** Dropping read-only handle variants, generation counters, ownership bits, and `mem.span` reduces every pointer to an opaque 32-bit value backed by a pluggable `MemoryMode` (`vaddr`, `packed`, or `mmap`). Every `ptr` fits in 4 bytes in guest memory (matching standard `wasm32-unknown-unknown` `sizeof(void*) == 4`) and in a single **8-byte** VM `Slot` on the operand stack.

See [Architecture & Memory Model](architecture.md) for the full design rationale.

---

### If `ptr` values are just 32-bit integers and can be forged, isn't that unsafe?

`segmem-vm-01` explicitly scopes its security boundary to **host memory safety**, not guest-to-guest isolation:

* In `vaddr` (default) and `packed` modes, every `ptr.read_*` / `ptr.write_*` bounds-checks the resolved segment and byte range, and freed segments are unmapped / have `blk.size` set to `0`, so use-after-free and double-frees trap cleanly instead of touching freed host memory.
* In `mmap` mode, accesses are sandboxed inside an 8 GiB guard-paged `mmap` reservation (`SIGSEGV` → `TrapError`), static `(data ...)` segments are `PROT_READ`, and double-frees trap via out-of-band TLSF metadata.
* A buggy or malicious guest that forges a pointer (e.g., via `ptr.from_i32` or memory corruption) can trap or corrupt other live guest allocations inside the shared `MemoryStore`, but **can never read or corrupt host memory**.

---

### Can `ptr` be made unforgeable?

Yes—`ptr` (`0x6E`) is already a distinct, statically typed Wasm value type on the operand stack and in locals, which gives `segmem-vm-01` a strong head start. However, making `ptr` truly unforgeable requires closing **four forgery vectors** that exist today:

1. **`ptr.from_i32` (`inttoptr`):** Guest code can cast any arbitrary `i32` into a `ptr`.
2. **In-memory type punning:** Because segments are flat `uint8_t[]` byte arrays with no side metadata, guest code can write a guessed address with `ptr.write_i32` and read it back with `ptr.read_ptr`.
3. **Cross-allocation arithmetic:** Already blocked in `vaddr` and `packed` modes via per-allocation bounds checks, but possible in `mmap` mode where allocations share a contiguous 8 GiB arena.
4. **Temporal forgery (ABA reuse):** Freeing a segment and recycling its address/ID allows a stale `ptr` to alias a newly allocated block belonging to another module.

The preferred design for closing these without giving up `wasm32` 4-byte pointers or flat C/Rust layouts is **Option A (CHERI-style 1-bit shadow tags per 4-byte word + restricted `ptr.from_i32` over `vaddr`)**, which could be added as an opt-in `--mem-mode=vaddr-tagged` backend. See [Targeting Unforgeable `ptr` Capabilities](targeting-unforgeable.md) for the full design comparison and tradeoffs.

---

### Why is `ptr.from_i32` needed?

Even when guest code is written in safe Rust or normal C, `llvm2wat` needs `ptr.from_i32` (LLVM `inttoptr`) for five concrete patterns that appear throughout real compiled modules:

1. **Rust `NonNull::dangling()` for empty `Vec<T>`, `String`, and ZSTs:** An empty `Vec<u32>` or `String` does not allocate on the heap, yet `NonNull<T>` must hold a non-zero, properly aligned address (so `Option<Vec<T>>` niche optimization can use `0` for `None`). `rustc` therefore materializes small alignment constants like `(ptr.from_i32 (i32.const 1))` (for `u8`/`String`, e.g. `09_zero_copy_kv_parser/main.wat`) or `(ptr.from_i32 (i32.const 4))` (for `u32`, e.g. `07_disjoint_set_library/dsu.wat`, `16_reactive_signals/signals.wat`).
2. **Packing `funcref` IDs into opaque `ptr` values:** LLVM uses a single opaque `ptr` type for both data pointers and function pointers. `llvm2wat` packs `ref.func` IDs (`1..65535`) into `ptr` via `(ptr.from_i32 (funcref.to_i32 (ref.func $fn)))` so callbacks and trait-object drop/method pointers can be passed and stored anywhere a `ptr` is expected.
3. **Sentinel pointer values & low-bit pointer tagging:** C and Rust libraries use sentinel addresses such as `(void*)-1` (`(ptr.from_i32 (i32.const -1))` in `16_reactive_signals/main.wat`) and tagged pointers (`ptr.to_i32` → set/clear low alignment bits → `ptr.from_i32`, as in `04_enums_niches_and_ptrtoint.rs`).
4. **LLVM `-O2` integer-carrier roundtrips (`Result` / `Option` / `phi`):** Even when source code never casts a pointer to an integer, LLVM's optimizer frequently merges a real allocation pointer and a dangling/error constant into a single `i32` `phi` or `select` (for example, `dsu.wat:54–57` stores either `4` or `ptr.to_i32($2)` into an `i32` local and converts it back with `ptr.from_i32`).
5. **Host-safety trap tests:** Negative tests like `15_host_safety_and_trap_guards/traps.wat` deliberately construct forged pointers via `ptr.from_i32` to verify the VM traps deterministically without touching host memory.

*(Note: Under a future unforgeable `vaddr-tagged` mode, cases 1, 2, and non-dereferenceable sentinels like `-1` can still work safely because they are never dereferenced as data, while case 4 can be eliminated by retyping `i32` pointer-carrier `if`/blocks back to `ptr` in `binaryen_opt.cpp` and case 3 can use Rust Strict Provenance `ptr::with_addr` / `ptr.add`.)*

---

### Why was the standard `wasm32` linear-memory transpiler deprecated in favor of LLVM IR → SegMem WAT?

Standard `wasm32` erases pointer provenance into flat 32-bit offsets inside a single linear memory. Once lowered to `wasm32`, a transpiler cannot reliably distinguish pointers from integers or recover which allocation a pointer belongs to, so idiomatic Rust/C structs (e.g., `&[T]`, `Vec<T>`, structs containing pointers) cannot be automatically lowered to per-allocation `ptr` values for zero-copy sharing across modules.

Lowering directly from **LLVM IR** (`wasm32-unknown-unknown`) preserves opaque `ptr` types, allowing `llvm2wat` to map every pointer uniformly to a 32-bit `ptr` (`0x6E`) while keeping guest C/C++/Rust code idiomatic.

See [Standard `wasm32` Transpiler (Deprecated)](standard-wasm32-transpiler.md) and [LLVM IR → SegMem WAT Backend](llvm-ir-backend.md).

---

### How does `segmem-vm-01` compare to Wasm linear memory, Multi-Memory, and WasmGC?

* **Standard Wasm linear memory:** Uses one flat byte array per module, which is very fast in a JIT (single base register + virtual-memory guard pages), but sharing memory across modules requires coordinating a shared address space or copying across boundaries.
* **Wasm Multi-Memory:** Allows multiple linear memories per module, but each memory is still a coarse, page-sized (`64 KiB`) region referenced by static compile-time indices rather than first-class dynamic allocation segments.
* **WasmGC:** Provides fine-grained cross-module sharing via GC structs/arrays, but requires a tracing collector and does not support normal C/Rust flat memory layouts (`memcpy`, interior pointers, manual `free`).
* **`segmem-vm-01`:** Trades linear memory's single-base-pointer fast path for fine-grained, manual-free allocation segments (`ptr`) that pass zero-copy across modules with native C/Rust layouts and no GC.

See [Memory Access Performance §4](memory-access-performance.md#4-comparison-with-standard-wasm32-linear-memory) for the performance tradeoffs.

---

## LLVM IR, Targets & Compilation Pipeline

### Why does `segmem-vm-01` target `wasm32-unknown-unknown` (and how do 32-bit `ptr` values work)?

In `segmem-vm-01`, every native pointer is a 4-byte `ptr` (`0x6E`) matching standard `wasm32-unknown-unknown` (`sizeof(void*) == 4`, 32-bit `usize`/`size_t`). Targeting `wasm32-unknown-unknown` means **stable Rust Tier 2** (`rustc --target wasm32-unknown-unknown`, with prebuilt `core`/`alloc` rlibs—no nightly or `-Z build-std` required) and standard `clang --target=wasm32-unknown-unknown` emit LLVM IR whose struct layouts, fat pointers (`&[T]`, `&dyn Trait`), and `offsetof` match the VM directly, while shrinking guest heap footprints ~30% compared to the earlier 64-bit `wasm64` prototype.

At runtime, the same `.wasm` bytecode runs unchanged across three selectable `MemoryMode` backends (`--mem-mode=vaddr|packed|mmap`): `vaddr` (default, 32-bit software virtual address space with full 4 GiB capacity + per-allocation OOB/UAF traps), `packed` (`(segment_id: u12 << 20) | offset: u20` direct table lookup), and `mmap` (8 GiB guard-paged `mmap` + out-of-band TLSF allocator). See [Targeting `wasm32-unknown-unknown`](targeting-wasm32.md) for the full design and A/B/C benchmarks.

---

### How does cross-module symbol resolution work without a `modules.txt` manifest?

Guest modules declare which module an imported symbol lives in directly in source:

* **Rust:** `#[link(wasm_import_module = "dsu")] extern "C" { ... }`
* **C / C++:** `__attribute__((import_module("scale")))`

LLVM preserves this as the `"wasm-import-module"` function attribute in the `.ll` IR. `llvm2wat` translates it into `(import "dsu" "fn_name" ...)`, and `segmem` auto-discovers sibling modules and resolves all imports through the multi-module `Linker`—no `modules.txt` manifest is needed.

See [LLVM IR → SegMem WAT Backend — Automatic Multi-Module Resolution](llvm-ir-backend.md#automatic-multi-module-resolution-no-manifest-needed).

---

### Can `segmem` run binary `.wasm` files as well as `.wat`, and is `.wasm` faster?

Yes. `./build/segmem` runs `.wat` text modules, `.wasm` binary modules (standard WebAssembly binary encoding extended with `0x6E` `ptr` and `0xF0` SegMem opcodes), and `.ll` LLVM IR files directly.

* **Load time & size:** `.wasm` binaries are smaller on disk and skip text lexing/S-expression parsing, so startup is faster.
* **Steady-state execution speed:** Identical—both `.wat` and `.wasm` compile into the same internal VM bytecode (and optional baseline JIT).

---

### Are the transpiled `.wat` files optimized? Does `wasm-opt` work on them?

Yes—optimization happens at three stages:

1. **Before `llvm2wat`:** `rustc` / `clang` run LLVM's `-O2` IR optimization passes (inlining, SROA, GVN, loop optimizations, dead-code elimination), so `llvm2wat` receives already-optimized IR.
2. **Inside `llvm2wat` (Binaryen bridge):** By default (`--no-binaryen` to disable), `src/binaryen_opt.cpp` lowers `ptr` / `ptr.*` to standard Wasm + `"__segmem"` shim imports, runs stock Binaryen `wasm-opt -O3` (local coalescing, `local.tee` / stack-passing, peepholes), and lifts the optimized WAT back losslessly (see [Binaryen Optimization Bridge](binaryen-optimization.md)).
3. **Inside `segmem`:** The bytecode compiler (`src/compiler.cpp`) fuses common patterns into peephole superinstructions before execution.

---

## Memory, Performance & Opcodes

### Why is `live_blocks` not `0` at `before:` in `trace_mem_stats` output?

Two categories of blocks are already allocated in the shared `MemoryStore` by the time `trace_mem("before")` executes inside `main()`:

1. **Static `(data ...)` segments allocated at module instantiation:**
   Because `segmem-vm-01` has no single linear memory, a module's static data (string literals like `"before"` / `"after"`, vtables, lookup tables, and C/Rust `static` variables) is stored as top-level `(data ...)` segments. During instantiation (`Runtime::instantiate` in `src/runtime.cpp`, or `ModuleInstance` in `src/vm.cpp`), the VM allocates a block in `MemoryStore` for each segment via `mem_.alloc(...)`, copies its initial bytes via `mem_.writeBytes(...)`, and records the resulting `HandleId` in the instance's `dataHandles_` table (which `ptr.data` resolves at runtime). These blocks remain live for the lifetime of the `Runtime` / `MemoryStore`.

2. **`main()`'s own stack frame (`ptr.frame_alloc`):**
   Whenever `main()` contains `alloca`s, `llvm2wat` emits a single `ptr.frame_alloc` in the function prologue—*before* the first user statement (`trace_mem("before")`)—and releases it via `ptr.frame_free` right before `main()` returns (after `trace_mem("after")`).

#### Concrete example: `examples/llvm_rust/03_heap_vec_and_box`

* **5 `(data ...)` segments:** `"before"` (6 B) + `"list_sum"` (8 B) + `"vec_len"` (7 B) + `"vec_sum"` (7 B) + `"after"` (5 B) = **5 blocks, 33 bytes**
* **1 stack frame in `main()`:** `(ptr.frame_alloc (i32.const 12))` = **1 block, 12 bytes**
* **Baseline at `before:`:** `live_blocks=6 live_bytes=45`

Returning to the exact same `live_blocks=6 live_bytes=45` at `after:` (with `total_allocs=11 total_frees=5`) proves that every heap allocation performed inside `main()` was freed with zero leaks.

#### Per-instance independence & why `(data ...)` segments are copied instead of aliased

* **Repeated per instance:** Static `(data ...)` allocation runs on every instantiation, not once per module definition. Each `ModuleInstance` or `LinkedInstance` gets its own `dataHandles_` and independent byte copies in `MemoryStore`, so mutating a `static` in one instance never affects another instance of the same module.
* **Why copied instead of aliased today:** `MemoryStore` already supports zero-copy host-backed read-only handles (`MemoryStore::attachExternalReadOnly`), which could alias pure read-only constants (such as string literals or numeric tables) directly against `CompiledModule::dataSegments` without `malloc`/`memcpy`. However, `(data ...)` segments cannot all be blindly aliased today for two reasons:
  1. **Mutable statics:** `llvm2wat` currently lowers both LLVM `constant` and mutable `global` definitions to plain `(data ...)` segments without a read-only flag in WAT/Wasm; mutable statics must remain per-instance writable copies.
  2. **Static relocations (`$__segmem_init`):** Even for LLVM `constant` globals (e.g., Rust vtables or static structs containing pointers/`FuncRef`s), `llvm2wat` emits a `(start $__segmem_init)` function that patches instance-specific handles/funcRefs into those segments at startup, so relocated segments cannot alias raw module bytes.
  Aliasing pure non-relocated constants would require adding an explicit read-only flag to `(data ...)` (in WAT, `.wasm`, and `CompiledData`), emitting it in `llvm2wat` when `isConstant` is true with no `GlobalReloc` targeting that global, and calling `attachExternalReadOnly` at instantiation time. *(Note: `attachExternalReadOnly` still counts toward `live_blocks` / `live_bytes`, so it eliminates allocation/copying overhead while keeping handle accounting identical.)*

---

### Where is `ptr.frame_alloc` used, and how does it differ from `ptr.alloc`?

`llvm2wat` lowers function-local LLVM `alloca` instructions (address-taken locals, local structs/arrays, `sret` buffers) into a single `ptr.frame_alloc` in the function prologue and a matching `ptr.frame_free` before every return.

Unlike `ptr.alloc` (general-purpose heap allocation), `ptr.frame_alloc` / `ptr.frame_free` are backed by a fast LIFO stack-frame arena in `MemoryStore` (`src/memory_store.cpp`), avoiding general heap allocator overhead for short-lived stack frames while still participating in the same bounds-checked segmented memory model.

---

### Does a Rust local variable without its address taken live in `ptr.frame_alloc` or in a normal Wasm `local`?

It lives in a **normal Wasm `(local ...)` variable** (or directly on the operand stack), with no `ptr.frame_alloc` at all:

* At `-O2`, LLVM's `mem2reg` and SROA passes promote non-escaping scalar locals—and even small local structs whose fields don't escape—into pure SSA values, which `llvm2wat` lowers directly to Wasm locals (`local.get` / `local.set`).
* If a function has no surviving `alloca` instructions in its LLVM IR, `llvm2wat` emits **no `ptr.frame_alloc` / `ptr.frame_free`** for that function (for example, none of the functions in `examples/llvm_rust/01_scalars_cfg_and_phi.wat` allocate a frame).
* A local only goes into `ptr.frame_alloc` when an `alloca` survives LLVM optimization—typically because its address is passed to another function (`&x` / `&mut s`), it is dynamically indexed (`arr[i]`), it is a large aggregate/`sret` buffer kept in memory, or it was compiled at `-O0`.

---

### Is `ptr.read_*` / `ptr.write_*` overhead mostly from bounds checking?

Not in the interpreter, and only partially in a JIT:

* **In the bytecode interpreter:** Instruction dispatch, operand-stack traffic, and `std::vector<Block>` reloads dominate; bounds checking is only one piece alongside redundant branches that can be collapsed.
* **In a JIT:** Once interpreter dispatch is eliminated, per-access segment-table indirection (`blocks[id]`) and bounds checks become the primary gap compared to standard `wasm32` linear memory (which relies on a single base pointer + OS virtual-memory guard pages).

See [Memory Access Performance](memory-access-performance.md) for the full breakdown and optimization options.

---

### Are `ptr.read_ptr` / `ptr.read_f32` / `ptr.read_f64` different from `ptr.read_i32` / `ptr.read_i64` at runtime?

At runtime, no—`ptr` values are 4-byte 32-bit bit patterns (stored zero-extended in the 8-byte VM `Slot`), `f32` is a raw 4-byte IEEE-754 bit pattern, and `f64` is a raw 8-byte IEEE-754 bit pattern. The typed `ptr.read_*` / `ptr.write_*` opcodes exist for WAT readability and static type validation, and are unified to untyped 32-bit/64-bit loads and stores in internal VM bytecode.

---

### Why do `ptr.read_*` / `ptr.write_*` take an extra `offset: i32` operand when `ptr` already contains an offset?

Even though a `ptr` already points to a byte offset within its segment (or 32-bit virtual address), every `ptr.read_* (p: ptr, off: i32)` and `ptr.write_* (p: ptr, off: i32, val: T)` takes a second `i32` displacement (added to `p` before bounds checking; pass `0` to read directly at `p`):

1. **Avoids `ptr.add` on struct fields and array indexing:** Accessing `p->field` (e.g., `+12`) or `buf[off]` would otherwise require emitting a `ptr.add` before every load/store. Folding `off` into the load/store performs the addition directly in one instruction.
2. **Enables VM/JIT superinstruction fusion:** The bytecode compiler (`src/compiler.cpp`) fuses `local.get $p` + `i32.const k` (or `local.get $off`) + `ptr.read_*` into single superinstructions (`LocalPtrReadI32Imm`, `LocalPtrReadI32`, and `*ToLocal` variants), eliminating intermediate stack pushes and dispatches.
3. **Keeps the base pointer invariant for hoisting:** Leaving `$p` unchanged while varying `off` keeps the base segment/TLB lookup manifestly loop-invariant, simplifying hoisting compared to mutating `$p` with `ptr.add`.
4. **Continuity from the original `(handle, i32)` ISA:** Retaining the `(p, off)` shape when migrating from `mem.read_* (h: handle, off: i32)` preserved existing superinstructions and `llvm2wat` struct/array lowering patterns.

See [Pointer Representation](pointer-consideration.md#3-recommended-design-if-adopted) for the full design rationale.

---

### How do function pointers work?

`segmem-vm-01` represents callable functions via a **runtime-global `FuncRef` table** and invokes them through typed `call_ref` instructions:

1. **Runtime-global `FuncRef` IDs (`src/runtime.cpp`):**
   * The `Runtime` maintains a single flat `funcTable_` shared across all linked module instances and registered host functions.
   * Every function gets a 1-based `uint32_t` `FuncRef` ID (`0` is `kNullFuncRef`), and each table entry stores the target `LinkedInstance*` + function index (or host callback) along with its `FuncType` signature.
   * In hand-written WAT, functions can be passed directly as `funcref` values (`ref.func $fn`) and invoked with `(call_ref (type $sig) ...)`.

2. **How C / C++ / Rust function pointers fit into `ptr` (`src/llvm2wat.cpp`):**
   * Because LLVM uses opaque `ptr` for both data and function pointers (so function pointers can live in structs, arrays, vtables, and `Option<fn(...)>`), `llvm2wat` packs a function pointer into a 32-bit `ptr` in the reserved low address range (`0x0000_0001..0x0000_FFFF`, i.e., segment 0 in `packed` or guard page 0 in `vaddr`/`mmap`):
     ```wat
     (ptr.from_i32 (funcref.to_i32 (ref.func $fn)))
     ```
   * Because every valid `FuncRef` is `>= 1`, a valid function pointer is always non-zero, preserving C null checks and Rust's `Option<fn(...)>` niche optimization.
   * Static function pointers and vtables (such as Rust `&dyn Trait` or C++ vtables) are stored in `(data ...)` segments and patched at instantiation time by `(start $__segmem_init)` using `ptr.write_i32` with the instance's `ref.func` IDs.

3. **Indirect calls (`call_ref`):**
   * Indirect calls unpack the 32-bit `FuncRef` ID and dispatch through a deduplicated `(type $__sig_N ...)`:
     ```wat
     (call_ref (type $__sig_N) args...
       (funcref.from_i32 (ptr.to_i32 $fn_ptr)))
     ```
   * `funcref.to_i32` and `funcref.from_i32` are zero-cost bit-casts on the 8-byte VM `Slot`.

4. **Zero-copy cross-module callbacks & vtables:**
   * Because `FuncRef` IDs are runtime-global rather than module-local, a callback pointer or `&dyn Trait` fat pointer `(data_ptr, vtable_ptr)` created in Module A can be passed directly to Module B and invoked via `call_ref` with no translation or trampolines—`call_ref` automatically switches to the callee's `LinkedInstance`.

5. **Host safety:**
   * Every `call_ref` validates at runtime that `fref != 0` (non-null), `fref < funcTableSize` (in bounds), and `entry.sig == expectedType` (exact signature match), trapping cleanly on null, forged, or wrong-signature function pointers.
   * Accidentally dereferencing a function pointer as data (`ptr.read_*` / `ptr.write_*`) also traps cleanly because IDs `1..65535` live in the reserved unmapped guard page (`vaddr`/`mmap`) or segment 0 (`packed`).

**Examples:** Start with [`examples/llvm_rust/06_fn_pointers_and_dyn_trait.rs`](../examples/llvm_rust/06_fn_pointers_and_dyn_trait.rs) → [`06_fn_pointers_and_dyn_trait.wat`](../examples/llvm_rust/06_fn_pointers_and_dyn_trait.wat) for a compact end-to-end example of `$__segmem_init` vtable patching and `call_ref`. For cross-module dispatch and safety traps, see [`11_cross_module_callbacks_and_closures`](../examples/llvm_rust/11_cross_module_callbacks_and_closures), [`12_cross_module_dyn_trait_plugins`](../examples/llvm_rust/12_cross_module_dyn_trait_plugins), [`02_cpp_shapes_vtable`](../examples/llvm_multilang/02_cpp_shapes_vtable), and [`15_host_safety_and_trap_guards`](../examples/llvm_rust/15_host_safety_and_trap_guards).

---

### Why does Rust `Vec::drop` still guard `ptr.free` with an `if`, and why doesn't `ptr.free` ignore already-freed pointers?

Historically, lowered Rust `Vec` drops had **two** nested `if` guards before `ptr.free`: an outer `cap != 0` check and an inner `ptr.is_null` check.

* **Inner `ptr.is_null` guard (eliminated):** `llvm2wat` previously injected `(if (i32.eqz (ptr.is_null p)) (then (ptr.free p)))` for `___rust_dealloc` (and a null-check branch for `___rust_realloc`), treating them like C's `free(NULL)` / `realloc(NULL, sz)`. Because Rust's `GlobalAlloc` contract forbids null pointers and LLVM annotates `nonnull` / `dereferenceable` on those call arguments (as well as C++ deleting destructors like `_ZdlPvm`), `llvm_parser.cpp` now tracks `callArgNonNull` and `llvm2wat.cpp` emits direct `(ptr.free p)` / `(ptr.realloc p newSz)` for `___rust_dealloc`, `___rust_realloc`, `segmem_free`, and any `nonnull`/`dereferenceable`-annotated C/C++ `free`/`operator delete`/`realloc` call (nullable C/C++ calls retain the guard).
* **Outer `cap != 0` guard (still needed):** The remaining `if` is **not** checking "already freed" — it is emitted directly by `rustc`'s `RawVecInner::deallocate` into LLVM IR because an empty `Vec<T>` (`cap == 0`) does not allocate and stores `NonNull::dangling()` (`align_of::<T>()`, e.g. `ptr(0, 4)` for `Vec<u32>`, not `null`) for niche optimization. When the `Vec` comes from an opaque cross-module import (such as `Dsu::new` in `examples/llvm_rust/07_disjoint_set_library/main.wat`), LLVM cannot statically prove `cap != 0` and must keep the branch.
* **Why `ptr.free` traps instead of silently ignoring already-freed pointers:** Deterministic double-free detection (and trapping on null, forged, or non-zero-offset pointers) is a core VM safety invariant (`04_double_free.trap.expected.txt`). Furthermore, `MemoryStore` recycles freed segment IDs via `freeList_`, so silently ignoring a stale handle could instead destroy a newly allocated object reusing that ID. Relaxing `ptr.free` wouldn't remove the `cap != 0` check in Rust anyway, since `rustc` emits that check before `llvm2wat` runs.

---

## Guest Rust & Build/Test Workflow

### Do all Rust guest modules need `#![no_std]` and a `#[global_allocator]`?

* **`#![no_std]`:** Yes, guest Rust modules compile as `#![no_std]` (with `extern crate alloc;` when using heap types like `Box`, `Vec`, `String`, or `Rc`).
* **`#[global_allocator]`:** Only modules that actually perform heap allocations need a `#[global_allocator]` wired to `segmem_malloc`/`segmem_free` (provided via [`examples/llvm_rust/host.rs`](../examples/llvm_rust/host.rs)). Pure consumer modules that only borrow slices or pointers passed from another module do not need a global allocator.

---

### How do Rust `Rc`, closures, and generic types work when lowered to SegMem WAT?

They require no special VM opcodes:

* **Generics / polymorphic types (`Signal<i64>`, `Signal<String>`, etc.):** `rustc` monomorphizes all generic types and functions before emitting LLVM IR, so `llvm2wat` lowers concrete functions and layouts directly.
* **`Rc<T>`:** Lowers to ordinary heap allocations (`ptr.alloc` via `#[global_allocator]`) with reference-count increments/decrements lowered to standard `ptr.read_i32` / `ptr.write_i32` operations.
* **Closures & `dyn Trait`:** Capture structs lower to normal stack/heap memory, and trait objects / closure calls lower to function pointers stored inside 32-bit `ptr` values invoked via `call_ref`.

---

### How are `.ll`, `.wat`, and `.wasm` files in `examples/` managed?

* **`.ll` files:** Checked into git so `make test` works without requiring `rustc` or `clang` installed. Regenerate them from `.rs`/`.c`/`.cpp` sources with `make regen-ll` (uses standard stable `rustc --target wasm32-unknown-unknown` and `clang --target=wasm32-unknown-unknown`).
* **`.wat` files:** Checked into git and verified against live `llvm2wat` output during `make test` so snapshots cannot silently drift. Regenerate them after `llvm2wat` changes with `make regen-wat`.
* **`.wasm` files:** Generated at build time by `make all` / `make wasm` and excluded via `.gitignore`.

---

### Why isn't `make test-asan` part of `make test`?

Compiling the computed-goto interpreter dispatch loop with `-fsanitize=address,undefined` is very slow. To keep day-to-day edit-build-test cycles fast, `make test` runs the standard `-O3` test suites while `make test-asan` is kept as an explicit opt-in target for memory-safety hardening runs.
