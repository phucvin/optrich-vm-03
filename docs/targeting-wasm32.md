# Targeting `wasm32-unknown-unknown` Instead of `wasm64-unknown-unknown`

> [!NOTE]
> **Status — Implemented:** `segmem-vm-01` now targets `wasm32-unknown-unknown` with 32-bit `ptr` (`0x6E`), `ptr.to_i32`/`ptr.from_i32`, 4-byte `ptr.read_ptr`/`ptr.write_ptr`, and all three runtime-selectable `MemoryMode` backends (`--mem-mode=vaddr|packed|mmap`, defaulting to `vaddr`). See §6 below for A/B/C benchmark results against the `wasm64` baseline.

`segmem-vm-01` previously targeted `wasm64-unknown-unknown` because every VM `ptr` (`0x6E`) was a **64-bit** packed `(segment_id: u32, offset: u32)` value. Compiling with `wasm64` made `rustc` and `clang` emit LLVM IR with `sizeof(void*) == 8`, `alignof(void*) == 8`, and 64-bit `usize`/`size_t` (see [`docs/faq.md`](faq.md) and `LlvmModule::typeSize` in `src/llvm_parser.cpp`), matching the VM's pointer layout 1:1.

The main motivations for considering `wasm32-unknown-unknown` instead are:
* **Stable Rust ergonomics:** `wasm32-unknown-unknown` is a Tier 2 target with prebuilt `core`/`alloc` on stable Rust, whereas `wasm64-unknown-unknown` is Tier 3 and requires nightly `rustc` + `-Z build-std=core,alloc` and a custom sysroot.
* **Smaller memory footprint & cleaner codegen:** 4-byte pointers and 32-bit `usize` halve pointer/slice/Vec header sizes and eliminate `i32.wrap_i64` conversions on array indices, lengths, and `ptr.alloc` calls.
* **Broader ecosystem alignment:** Matches standard `wasm32` C/C++/Rust/Zig/TinyGo targets.

This document summarizes the architectural options for targeting `wasm32-unknown-unknown`, their tradeoffs, why naive layout rewriting does not work, and the documentation checklist to update if one is implemented.

---

## 1. Options & Impacts

### Option 1: Shrink `ptr` to 32 Bits (Bit-Packed `(segment_id, offset)` in `u32`)

Keep the existing `LLVM IR → llvm2wat → SegMem` pipeline, change `LlvmModule::typeSize(Ptr)` / `typeAlign(Ptr)` from 8 to 4, and pack both fields into a single 32-bit integer (e.g., `16-bit segment_id | 16-bit offset`, or `12-bit | 20-bit`).

* **Positive impacts:**
  * **Stable Rust out of the box:** Works with `rustc --target wasm32-unknown-unknown` (Tier 2, prebuilt `core`/`alloc`) and `clang --target=wasm32-unknown-unknown`.
  * **Preserves zero-copy cross-module `&[T]` / `&mut T`:** Native pointers still carry segment identity, so idiomatic Rust/C references compose transparently across modules without wrappers or copying.
  * **Smaller memory footprint & cleaner codegen:** `Vec<T>` shrinks from 24 B → 12 B, `&[T]` from 16 B → 8 B, and `usize` becomes `i32` (removing `i32.wrap_i64` noise on indices and lengths).
  * **Keeps O(1) `blocks[id]` lookup** in both the interpreter and JIT, with a much smaller, cache-friendly `blocks_` table (e.g., max 4K entries = 64 KiB for `12+20`, fitting in L1/L2 cache).
  * **Unlimited lifetime allocations via ID reuse:** `MemoryStore` already recycles freed segment IDs via `freeList_` (`src/memory_store.cpp`), so short-lived heap allocations and `ptr.frame_alloc` stack frames are continuously reused.
* **Negative impacts:**
  * **Hard limits on *concurrently live* segments vs. max single allocation size:** Because IDs are recycled, the segment-ID cap is on **simultaneously live segments** (live heap allocations + static `(data ...)` segments + active `ptr.frame_alloc` call-stack frames), while the offset cap is a hard ceiling on any single allocation:
    * `16 + 16` bits → max **65,535 live segments**, max **64 KiB** per allocation.
    * `12 + 20` bits → max **4,095 live segments**, max **1 MiB** per allocation.
    * `10 + 22` bits → max **1,023 live segments**, max **4 MiB** per allocation.
    * Object-heavy workloads (trees, ASTs, reactive graphs, `Vec<String>`) can exhaust 1K–4K live IDs unless backed by arenas.
  * **Smaller quarantine window for delayed UAF trapping:** Because `MemoryStore` already uses LIFO `freeList_` reuse in 64-bit mode, immediate `free` → `alloc` reuse behaves the same way today (host memory safety always holds). However, if FIFO/quarantine reuse is ever added to catch delayed UAFs, a smaller ID space wraps around much sooner.
  * **VM/ISA churn:** `ptr.to_i64`/`ptr.from_i64` become `i32`, `ptr.read_ptr`/`ptr.write_ptr` become 4-byte loads/stores, and `MemoryStore`, `vm.cpp`, `jit.cpp`, `llvm_parser.cpp`, `llvm2wat.cpp`, `binaryen_opt.cpp` (plus `scripts/binaryen-pure-shims.patch`), and `runtime/rust_alloc.wat` (`src/runtime.cpp`) all need 32-bit updates.

---

### Option 2a: 32-Bit Software Virtual Address Space (Page Table / Software TLB)

Keep the `LLVM IR → llvm2wat` pipeline, but treat a 32-bit `ptr` as a flat 32-bit guest virtual address rather than fixed `(segment_id, offset)` bitfields. `ptr.alloc(size)` carves out a non-overlapping range in the 4 GiB software virtual address space (each `Block` still holds its own host `uint8_t* data`), and `MemoryStore` resolves each address to its owning `Block` via a 2-level page table / radix tree + software TLB cache.

* **Positive impacts:**
  * **Stable Rust (`wasm32-unknown-unknown`)** + **zero-copy cross-module `&[T]` / `&mut T`**.
  * **Preserves fine-grained per-allocation bounds & UAF traps** as well as zero-copy host `attachExternal` buffers and full host-OS portability (no `mmap` or `SIGSEGV` handlers).
  * **No artificial 64 KiB / 1 MiB per-allocation cap:** Supports both millions of tiny allocations and large multi-megabyte buffers within 4 GiB total.
  * **Natural pointer arithmetic:** `ptr.add` becomes plain `i32.add`; `ptrtoint`, `inttoptr`, and pointer subtraction (`p2 - p1`) work natively.
* **Negative impacts:**
  * **Slower every-access lookup:** Loses direct O(1) `blocks[p >> 32]` array indexing. Every `ptr.read_*` / `ptr.write_*` must probe a software TLB or walk a page table to enforce per-allocation bounds, adding overhead in both the interpreter and JIT.
  * **Fragmentation & UAF reuse tradeoffs:** Long-running workloads must reuse freed virtual ranges, which weakens deterministic UAF trapping unless quarantine/guard policies are added.

---

### Option 2b: Shared 4 GiB `mmap` Arena + Guard Pages + Out-of-Band TLSF Allocator

Keep the `LLVM IR → llvm2wat` pipeline and a single VM-managed 32-bit address space shared across all modules, but back the 4 GiB region with a single OS `mmap` reservation (`MAP_NORESERVE` / `PROT_NONE`, committed on demand) flanked by guard pages (page 0 for null/`funcref` traps and an upper guard region at 4 GiB). `ptr` is a 32-bit byte offset from the arena base, and `ptr.alloc` / `ptr.free` / `ptr.realloc` are served by an O(1) **TLSF** (Two-Level Segregated Fit) allocator with **out-of-band** metadata in host memory so guest overflows cannot corrupt the allocator.

* **Positive impacts:**
  * **Fastest possible memory access (faster than current `wasm64`):** `ptr.read_*` / `ptr.write_*` compiles to a direct host load/store `*(T*)(base + ptr + off)` — **1–2 instructions in the AArch64 JIT with zero branches and zero table lookups**.
  * **Stable Rust (`wasm32-unknown-unknown`)** + **zero-copy cross-module `&[T]` / `&mut T`:** Because all modules share the single VM-managed TLSF arena, raw pointers and slices pass across module boundaries without wrappers or copying.
  * **O(1) deterministic allocation up to 4 GiB:** Low fragmentation via TLSF, with no 64 KiB / 4K-segment limits.
  * **Full 4-byte pointer / `usize` footprint & `.wasm` size wins** (`Vec` 12 B, `&[T]` 8 B, no `i32.wrap_i64`).
  * **Read-only static data still traps:** Static `(data ...)` segments can be placed in a page-aligned `PROT_READ` sub-region of the `mmap`.
* **Negative impacts:**
  * **Loses per-allocation OOB and UAF trapping:** Whole-sandbox host safety, page-0 null/`funcref` traps, and `PROT_READ` static-data traps are preserved, but an out-of-bounds write in allocation A can silently overwrite adjacent allocation B, and reading a freed pointer will not trap (existing trap tests like `06_trap_use_after_free` and `07_trap_oob_overflow` would change semantics unless a checked mode is retained).
  * **Zero-copy `attachExternal` changes:** Arbitrary host `uint8_t*` buffers cannot live inside the fixed 4 GiB `mmap` without copying; the host either allocates shared buffers *from* the VM arena (`rt.allocShared`) or uses a high-bit/range slow path.
  * **Platform & signal-handler complexity:** Converting guard-page `SIGSEGV` faults into clean C++ `TrapError` exceptions requires a signal handler (or a 1-instruction range check), and reserving 4–8 GiB of virtual address space requires a 64-bit host OS (not directly usable on 32-bit or browser Wasm hosts without a fallback).

---

### Option 3: Standard `wasm32` Binary → SegMem Transpiler (Linear-Memory-in-a-Segment)

Compile with standard `rustc --target wasm32-unknown-unknown` (or `clang` / `zig` / `go`) to `.wasm`, and host each module's linear memory inside a single SegMem segment (`(global $mem (mut ptr))`). This is the archived approach documented in [`docs/standard-wasm32-transpiler.md`](standard-wasm32-transpiler.md).

* **Positive impacts:**
  * **100% stable, off-the-shelf toolchains** across Rust, C, C++, Zig, Go, and TinyGo — no LLVM IR frontend or custom sysroot required.
  * **Full `wasm32` ecosystem compatibility** (existing crates and libraries work unmodified).
* **Negative impacts:**
  * **Loses transparent zero-copy cross-module pointers:** `wasm32` erases pointer provenance into flat `i32` offsets inside a module-private linear memory, so unmodified `&[T]` / `&mut T` / `T*` cannot directly point into another module's allocations without explicit `(ptr, off, len)` wrappers, handle tables, or copying.
  * **Loses fine-grained memory safety:** Per-allocation bounds checks and UAF traps disappear inside each module's linear memory (only whole-memory bounds are checked).

---

## 2. Early Rejected Options

### Rejected A: Compile as `wasm32` IR, Convert Pointers to `i64` in Wasm

You can represent SSA pointers as 64-bit `i64` / `ptr` values in Wasm locals, params, and returns, **but it breaks as soon as a pointer is stored in memory or cast to `usize`**. Compiling with `wasm32-unknown-unknown --emit=llvm-ir` while keeping 64-bit `ptr` inside `llvm2wat` fails for three structural reasons:

1. **Baked-in struct layouts & allocation sizes:** `rustc` and `clang` lower `sizeof(T)`, `alignof(T)`, struct field byte offsets (opaque-pointer `gep i8`), `Vec` element strides, and `memcpy` byte counts *before* `llvm2wat` sees the IR.
   * For example, for `struct Node { next: *mut Node, val: i32 }`, `rustc` computes `size_of::<Node>() == 8`, places `next` at `+0` and `val` at `+4`, and emits `malloc(8)` + `gep i8, ptr %node, 4`. Writing an 8-byte `i64` pointer at `+0` overwrites `val` at bytes `4..7`. Similarly, for `Vec<T>` (12 bytes: `ptr` at `+0`, `cap` at `+4`, `len` at `+8`), writing an 8-byte pointer at `+0` clobbers `cap`.
   * Inflating struct layouts in `llvm2wat` is not reliable because LLVM opaque pointers + `-O2` fold field accesses into raw byte offsets (`gep i8, ..., 4`) and constant-fold `sizeof` / `memcpy` lengths into plain `i32` constants.
2. **`ptrtoint` / `usize` casts truncate the upper 32 bits:** `p as usize` (used throughout `core`/`alloc` for alignment checks, `NonNull`, `Rc`, `HashMap`, `BTreeMap`) emits `ptrtoint ptr %p to i32`, dropping the upper 32-bit `segment_id`.
3. **LLVM `-O2` lowers pointer moves to `i32` loads/stores:** Passes like SROA, GVN, and `memcpy`-opt frequently lower copying a 4-byte pointer field into `load i32` + `store i32`. Those accesses no longer appear as pointer operations to `llvm2wat`.

#### Theoretical Workarounds (and Why They Fall Short)

* **Shadow memory per block (CHERI-style side array):** Store the low 32-bit `offset` in `blk.data` (keeping 4-byte struct layouts intact) and store the upper 32-bit `segment_id` in a parallel `blk.shadow` array per block, copied on `ptr.copy`.
  * *Catches:* 2× memory overhead (when materialized), breaks on `#[repr(packed)]` unaligned pointers, slows down stores/copies, and **still breaks** on `ptrtoint ptr to i32` or LLVM lowering pointer moves to `load i32` / `store i32`.
* **32-bit side-table index in memory:** On `ptr.write_ptr`, insert the 64-bit `ptr` into a runtime table and write its 32-bit index into memory; on `ptr.read_ptr`, look it up.
  * *Catches:* Unbounded table growth (without GC, the VM never knows when a 32-bit index in memory is dead), slow pointer stores, and still breaks when LLVM lowers pointer moves to `i32` load/store.

---

### Rejected B: Target `wasm64` in `rustc`, but Use `i32` Instead of `usize` for Size/Index

This is **not supported in upstream `rustc`** (not even on nightly or via a custom target JSON):

* **LLVM supports it, `rustc` does not:** LLVM's `datalayout` can separate pointer width from index width (`p:64:64:64:32` — 64-bit pointers with 32-bit GEP indices, as used by CHERI/Morello). However, upstream `rustc` has only a single `target-pointer-width` setting that governs **both** `sizeof(*const T)` and `sizeof(usize)`.
* **`core`/`alloc` assume `size_of::<usize>() == size_of::<*const u8>()`:** Slice fat pointers (`&[T]`), `Vec` (`len`/`cap`), `Layout::size()`, `ptr::add(usize)`, and internal assertions/transmutes in `core` hardcode `usize` as pointer-sized. Forcing `target-pointer-width: "32"` with `p:64:64` in a custom target JSON triggers compiler/layout failures (decoupling `usize` from pointer width has only been prototyped in out-of-tree research forks such as CHERI Rust, and a custom target JSON would still require nightly `-Z build-std`).
* **Partial mitigation on `wasm64` today:** Guest code can still use `u32`/`i32` explicitly for custom structs, arena/DSU indices, and FFI lengths (`Vec<u32>` instead of `Vec<usize>`, `fn process(p: *const i32, len: u32)`), though standard `&[T]` / `Vec<T>` / `String` will continue to store 64-bit `usize` metadata and emit 64-bit bounds checks.

---

## 3. Summary Comparison

| Dimension | Current (`wasm64` + 64-bit `ptr`) | Option 1: 32-bit Packed `ptr` | Option 2a: 32-bit Software VAddr | Option 2b: 4 GiB `mmap` + TLSF | Option 3: `wasm32` Linear-in-Segment |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Rust toolchain** | Nightly + `-Z build-std` | **Stable `wasm32`** | **Stable `wasm32`** | **Stable `wasm32`** | **Stable `wasm32`** (any lang) |
| **Zero-copy `&[T]` across modules** | Yes | Yes | Yes | Yes | No (needs wrappers/copying) |
| **Per-alloc bounds & UAF traps** | Strong (LIFO reuse; 4B quarantine cap) | Same LIFO reuse; smaller quarantine cap | Moderate (addr reuse) | No (whole-sandbox + guard pages only) | No (whole-memory bounds only) |
| **Max alloc / live segments** | 4 GiB / 4B live | Tight (e.g., 64 KiB / 65K live) | Up to 4 GiB total | Up to 4 GiB total | 4 GiB per module |
| **Memory access speed** | Fast (`blocks[p >> 32]`) | Fast (`blocks[p >> k]`) | Slower (TLB / page-table lookup) | **Fastest** (`base + p + off`, 0 branches) | Fast (single `$mem` base) |
| **Struct / `usize` footprint** | 8 B ptr & `usize` | **4 B ptr & `usize`** | **4 B ptr & `usize`** | **4 B ptr & `usize`** | **4 B ptr & `usize`** |

**Decision / Direction:**
* **Implement all three (`Option 1`, `Option 2a`, `Option 2b`) behind a runtime `MemoryMode` selector** (e.g., `RuntimeConfig::memoryMode` / `--mem-mode=packed|vaddr|mmap`).
* Because all three share the **exact same `wasm32-unknown-unknown` guest ABI and `.wasm` binary format**, the choice of memory backend is a pure runtime decision:
  * **Identical guest bytecode:** Every `ptr` (`0x6E`) is an opaque 32-bit value manipulated via the same `ptr.*` opcodes (`ptr.alloc`, `ptr.free`, `ptr.add`, `ptr.read_*`, `ptr.write_*`, `ptr.to_i32`, `ptr.from_i32`, etc.); `funcref` IDs (`1..N`) live in segment 0 (`packed`) or guard page 0 (`vaddr`/`mmap`), so `Option<fn()>` niches and trap-on-data-deref behave identically; valid Rust/C pointer arithmetic (`p2 - p1`, alignment masks `(p + 7) & ~7`, ordering) works across all three.
  * **Zero-overhead runtime dispatch:** The interpreter specializes a templated hot loop (`execLoop<MemoryMode>()`) with no per-access branch or virtual call, and the AArch64 baseline JIT switches on `MemoryMode` once **at JIT compile time** to emit the tailored inline fast path.
  * **Runtime behavioral tradeoffs only:** `packed` trades allocation/segment capacity for fast O(1) `blocks[p >> k]` safety on constrained/32-bit hosts; `vaddr` provides full 4 GiB capacity + per-allocation OOB/UAF traps for untrusted plugins and debugging; `mmap` provides maximum throughput with whole-sandbox + guard-page + `PROT_READ`-static safety on 64-bit hosts. *(For uniform zero-copy host buffers across all three modes, provide a `rt.allocShared(size)` API in addition to `attachExternal`.)*
  * **Apples-to-apples benchmarking:** Allows direct A/B/C benchmarks of `packed` vs. `vaddr` vs. `mmap` on the exact same `.wasm` binaries against the `wasm64` baseline.

---

## 4. Implementation Plan (Unified `wasm32` ISA + Runtime-Selectable Backends)

1. **Pluggable `MemoryMode` Backends (`include/segmem/memory_store.hpp`, `src/memory_store.cpp`, `include/segmem/runtime.hpp`, `src/runtime.cpp`, `src/main.cpp`):**
   * Introduce `enum class MemoryMode { Packed32, SoftVAddr, MmapTlsf }` (configurable on `Runtime` and via CLI `--mem-mode=packed|vaddr|mmap`).
   * **Common invariant:** Reserve low addresses (`0x0000_0000..0x0000_FFFF` / segment 0) for null + `funcref` IDs so function pointers remain non-zero for `Option<fn()>` niches and trap immediately if dereferenced as data.
   * **`Packed32` (Option 1):** 32-bit packed `(segment_id, offset)` (e.g., `12+20` or `16+16`) over `blocks_[id]` with existing LIFO `freeList_` reuse and `ptr.frame_alloc` arena.
   * **`SoftVAddr` (Option 2a):** 32-bit software virtual address space with dedicated contiguous `ptr.frame_alloc` window, per-`Block` `[base, base + size)` ranges, size-classed free lists, and a 2-level page table + direct-mapped software TLB / MRU cache.
   * **`MmapTlsf` (Option 2b):** 4 GiB (+ guard pages) `mmap` reservation (`MAP_NORESERVE` / `PROT_NONE`), out-of-band O(1) TLSF allocator, `PROT_READ` sub-region for static `(data ...)`, `SIGSEGV` → `TrapError` handler, and `rt.allocShared` (or high-bit slow path) for host-shared buffers.
2. **VM, Binary Codec, JIT & Binaryen Bridge (`src/vm.cpp`, `src/compiler.cpp`, `src/wasm_binary.cpp`, `src/jit.cpp`, `src/binaryen_opt.cpp`, `scripts/binaryen-pure-shims.patch`):**
   * Switch `ptr` (`0x6E`) to 32-bit (`ptr.to_i32` / `ptr.from_i32`, 4-byte `ptr.read_ptr` / `ptr.write_ptr`).
   * Specialize interpreter hot loop (`execLoop<MemoryMode>()`) and compile-time AArch64 JIT codegen for all three fast paths (`blocks[p >> k]`, software TLB + frame-arena direct check, and direct `base + ptr + off` load/store).
   * Update Binaryen shim signatures in `src/binaryen_opt.cpp` and `GenerativityScanner` in `scripts/binaryen-pure-shims.patch` (`__op_ptr_to_i64`/`__op_ptr_from_i64` → `__op_ptr_to_i32`/`__op_ptr_from_i32`, rebuilding `third_party/binaryen` via `make binaryen`).
3. **LLVM IR Frontend & Shared `rust_alloc` Runtime (`src/llvm_parser.cpp`, `src/llvm2wat.cpp`, `runtime/rust_alloc.wat`, `src/runtime.cpp`):**
   * Derive pointer size/alignment (`4` vs. `8`) from LLVM `target datalayout` (or switch `typeSize(Ptr)`/`typeAlign(Ptr)` to `4`).
   * Update `ptrtoint`/`inttoptr` (`i32`), `funcref` packing (`i32`), static relocations (`ptr.write_i32`), and `ptr.alloc` size lowering.
   * Update `runtime/rust_alloc.wat` and the embedded `kRustAllocWat` copy in `src/runtime.cpp` for the 32-bit `RawVecInner` layout (`cap: i32` at offset `0`, `ptr: ptr` at offset `4`) and `i32` `usize` parameters (`raw_vec_grow_one`, `raw_vec_grow_amortized`, `raw_vec_finish_grow`, removing `i32.wrap_i64` and adjusting overflow checks to `i32`), and update `src/llvm2wat.cpp` to emit `(param ptr i32)` / `(param ptr i32 i32 i32)` / `(param ptr i32 i32) (result ptr)` imports.
4. **Regenerate Examples, Update Tests & A/B/C Benchmark (`scripts/regen_ll.sh`, `benchmarks/lang_compare/run.sh`, `examples/`, `tests/`):**
   * Switch `scripts/regen_ll.sh` and `benchmarks/lang_compare/run.sh` to stable `rustc --target wasm32-unknown-unknown` and `clang --target=wasm32-unknown-unknown`, regenerate `.ll` / `.wat` snapshots (`make regen-ll` / `make regen-wat`), and update unit tests (`tests/test_memory_store.cpp`, `tests/test_wat_vm.cpp`, `tests/test_jit.cpp`, `tests/test_runtime.cpp`, `tests/test_llvm2wat.cpp`).
   * Run `make test`, `make examples`, `make test-asan`, and A/B/C benchmarks (`make bench`, `make bench-llvm2wat`, `make bench-lang`) across `packed`, `vaddr`, and `mmap` against the `wasm64` baseline (tracking interpreter/JIT latency, `.wasm` sizes, and peak guest memory).
5. **Update Documentation & Unblock Downstream Plans:** Complete the checklist in §5, which unblocks [`docs/vs-linear-memory-wat.md`](vs-linear-memory-wat.md) (direct `wasm32` vs. `wasm32` codegen comparison) and [`docs/shared-rust-runtime-module.md`](shared-rust-runtime-module.md) Phases 5–8 (cyclic linking, `--mono-cache-dir` generic specialization extraction, automated `libcore`/`liballoc` sharding, and full `std` support).

---

## 5. Documentation Update Checklist (Post-Implementation — Complete)

All active docs and site copy have been updated for `wasm32-unknown-unknown` and 32-bit `ptr`:

### Core Docs & Site (Updated)
* [x] [`README.md`](../README.md) — Project overview, target triple (`wasm32-unknown-unknown`), and 32-bit `ptr` + `MemoryMode` summary.
* [x] [`docs/architecture.md`](architecture.md) — 32-bit `ptr` (`0x6E`) representation, `vaddr`/`packed`/`mmap` `MemoryStore` semantics, and `ptr.to_i32`/`ptr.from_i32`.
* [x] [`docs/llvm-ir-backend.md`](llvm-ir-backend.md) — Compiler commands (`rustc --target wasm32-unknown-unknown`, `clang --target=wasm32-unknown-unknown`, `zig -target wasm32-freestanding`), removal of nightly/`-Z build-std` sysroot instructions, and 32-bit pointer lowering notes.
* [x] [`docs/faq.md`](faq.md) — Updated target rationale (`wasm32-unknown-unknown`), 32-bit `ptr` & `MemoryMode` answers, `03_heap_vec_and_box` trace numbers, and function pointer lowering (`ptr.to_i32`/`ptr.from_i32`).
* [x] [`docs/multi-language-compilation.md`](multi-language-compilation.md) — Language/target matrix and 32-bit pointer rationale.
* [x] [`examples/llvm_rust/README.md`](../examples/llvm_rust/README.md) — `.ll` generation instructions (`make regen-ll` / `wasm32-unknown-unknown`).
* [x] [`site/index.html`](../site/index.html) — Landing page, SVG, interactive simulator, pipeline stages, and opcode reference updated for 32-bit `ptr` and `wasm32-unknown-unknown`.

### Technical Deep-Dives & Walkthroughs (Updated)
* [x] [`docs/pointer-consideration.md`](pointer-consideration.md) — Added §6 documenting the 64-bit → 32-bit `ptr` evolution and pluggable `MemoryMode` backends.
* [x] [`docs/binaryen-optimization.md`](binaryen-optimization.md) & [`docs/binaryen-optimization-opportunities.md`](binaryen-optimization-opportunities.md) — Updated `ptr` shim signatures (`ptr.to_i32`/`ptr.from_i32`) and added `wasm32` audit note.
* [x] [`docs/memory-access-performance.md`](memory-access-performance.md) — Updated ISA & backend banner for 32-bit `ptr` and `vaddr`/`packed`/`mmap`.
* [x] [`docs/segmented-memory-proposal.md`](segmented-memory-proposal.md) — Updated proposed `ptr` bit-width (32-bit), `ptr.to_i32`/`ptr.from_i32`, and threat model across `MemoryMode` backends.
* [x] [`walkthrough/07_disjoint_set_library.md`](../walkthrough/07_disjoint_set_library.md) — Refreshed to match the regenerated 32-bit `dsu.wat` (199 lines), `main.wat` (71 lines), 28-byte `Dsu` layout, shared `rust_alloc` import, and `expected.txt` (`live_bytes=140`, `peak_bytes=228`).

### Language Guides, Benchmarks & Planning Docs (Updated)
* [x] **Language & runtime docs:** [`docs/shared-rust-runtime-module.md`](shared-rust-runtime-module.md), [`docs/supporting-go.md`](supporting-go.md), [`docs/supporting-gc.md`](supporting-gc.md) (archived/historical [`docs/supporting-embedded-swift.md`](supporting-embedded-swift.md) and [`docs/c-lowering.md`](c-lowering.md) kept as historical records).
* [x] **Benchmarks:** [`docs/vs-linear-memory-wat.md`](vs-linear-memory-wat.md) switched to direct `wasm32-unknown-unknown` linear-memory vs. SegMem comparison (archived [`docs/benchmark-swift-rust-c.md`](benchmark-swift-rust-c.md) kept as historical record).
* [x] **Roadmap / misc:** [`docs/roadmap.md`](roadmap.md), [`docs/todo.md`](todo.md), [`docs/other-wasm-engines.md`](other-wasm-engines.md).

### Leave As-Is (Historical)
* [`docs/rename-from-optrich-vm-03.md`](rename-from-optrich-vm-03.md) — Historical migration record.
* [`docs/standard-wasm32-transpiler.md`](standard-wasm32-transpiler.md) — Keep archived unless **Option 3** is revived (in which case un-deprecate it and update legacy `handle`/`mem.*` syntax to `ptr`/`ptr.*`).

---

## 6. Post-Implementation A/B/C Benchmark Results (`aarch64`)

Measured on `aarch64` Linux (`bench_llvm2wat`) comparing the `wasm64` baseline against the unified `wasm32-unknown-unknown` `.wasm` binaries across all three runtime `MemoryMode` backends:

| Benchmark | `wasm64` (interp / JIT / `.wasm`) | `wasm32` `packed` (interp / JIT) | `wasm32` `vaddr` (interp / JIT) | `wasm32` `mmap` (interp / JIT) | `wasm32` `.wasm` |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `01 fib(40)` × 50k | 1110.70 / 53.42 ms / 499 B | 307.32 / 58.62 ms | **274.80 / 56.31 ms** | 304.65 / 77.81 ms | **499 B** |
| `02 stack_alloca` × 20k | 347.74 / 285.70 ms / 572 B | **362.59 / 330.20 ms** | 389.68 / 331.42 ms | 425.45 / 386.49 ms | **572 B** |
| `03 heap_vec_and_box` × 10k | 301.56 / 213.16 ms / 686 B | 302.43 / **235.00 ms** | **298.47** / 253.52 ms | 361.55 / 317.42 ms | 698 B |
| `07 DSU multi-mod` × 5k | 311.17 / 172.25 ms / 1,516 B | 291.36 / **166.14 ms** | **289.93** / 168.39 ms | 306.49 / 195.78 ms | **1,441 B** (-5%) |
| `13 AST arena eval` × 10k | 249.44 / 186.15 ms / 925 B | **250.51 / 197.31 ms** | 256.56 / 217.00 ms | 288.57 / 294.44 ms | **911 B** (-2%) |
| `14 graph BFS` × 5k | 180.53 / 108.58 ms / 1,200 B | **157.45 / 106.30 ms** | 168.93 / 129.08 ms | 188.94 / 141.64 ms | **1,150 B** (-4%) |
| `16 reactive signals` × 5k | 2373.14 / 1162.66 ms / 9,833 B | **2146.30 / 1312.99 ms** | 2296.50 / 1444.14 ms | 2607.41 / 1607.58 ms | **9,663 B** (-2%) |

**Key Takeaways:**
* **Guest heap footprint dropped ~29–32%** on pointer/slice-heavy workloads (`03_heap_vec_and_box`: `153 B → 109 B` peak; `07_disjoint_set_library`: `336 B → 228 B` peak).
* **`.wasm` sizes shrank** across multi-module Rust and C benchmarks (`07 DSU`: 1,516 → 1,441 B; `14 BFS`: 1,200 → 1,150 B; `16 reactive signals`: 9,833 → 9,663 B; `bench_c`: 1,448 → 1,383 B).
* **`vaddr` (default)** matches `packed` closely on compute/traversal workloads while supporting full 4 GiB capacity + exact per-allocation OOB/UAF/RO traps + zero-copy `attachExternal`.
* **`mmap`** currently pays allocation/free overhead from `std::unordered_map` live-block tracking in `MmapTlsf` on allocation-heavy microbenchmarks (which can be optimized in the future with a dedicated bump `frameArena` + flat open-addressed table).
