# Targeting `wasm32-unknown-unknown` Instead of `wasm64-unknown-unknown`

`segmem-vm-01` currently targets `wasm64-unknown-unknown` because every VM `ptr` (`0x6E`) is a **64-bit** packed `(segment_id: u32, offset: u32)` value. Compiling with `wasm64` makes `rustc` and `clang` emit LLVM IR with `sizeof(void*) == 8`, `alignof(void*) == 8`, and 64-bit `usize`/`size_t` (see [`docs/faq.md`](faq.md) and `LlvmModule::typeSize` in `src/llvm_parser.cpp`), matching the VM's pointer layout 1:1.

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
  * **Keeps O(1) `blocks[id]` lookup** in both the interpreter and JIT.
* **Negative impacts:**
  * **Severe hard limits on segment count vs. max allocation size:**
    * `16 + 16` bits → max **65,535 segments**, max **64 KiB** per allocation.
    * `12 + 20` bits → max **4,095 segments**, max **1 MiB** per allocation.
    * `10 + 22` bits → max **1,023 segments**, max **4 MiB** per allocation.
  * **Weaker use-after-free (UAF) trapping:** With a small `segment_id` space, IDs must be recycled via a free-list, so dangling pointers can silently alias newly allocated segments (host memory safety still holds, but guest UAF detection degrades).
  * **VM/ISA churn:** `ptr.to_i64`/`ptr.from_i64` become `i32`, `ptr.read_ptr`/`ptr.write_ptr` become 4-byte loads/stores, and `MemoryStore`, `vm.cpp`, `jit.cpp`, `llvm_parser.cpp`, `llvm2wat.cpp`, and `binaryen_opt.cpp` all need 32-bit packing updates.

---

### Option 2: 32-Bit Segmented Virtual Address Space (Software Page Table / Radix Tree)

Keep the `LLVM IR → llvm2wat` pipeline, but treat a 32-bit `ptr` as a flat 32-bit guest virtual address rather than fixed `(segment_id, offset)` bitfields. `ptr.alloc(size)` carves out a non-overlapping range in the 4 GiB address space, and `MemoryStore` resolves each address to its owning `Block` via a radix tree, 2-level page table, or software TLB cache.

* **Positive impacts:**
  * **Stable Rust (`wasm32-unknown-unknown`)** + **zero-copy cross-module `&[T]` / `&mut T`**.
  * **No artificial 64 KiB / 1 MiB per-allocation cap:** Supports both millions of tiny allocations and large multi-megabyte buffers within 4 GiB total.
  * **Natural pointer arithmetic:** `ptr.add` becomes plain `i32.add`; `ptrtoint`, `inttoptr`, and pointer subtraction (`p2 - p1`) work natively.
* **Negative impacts:**
  * **Slower every-access lookup:** Loses direct O(1) `blocks[p >> 32]` array indexing. Every `ptr.read_*` / `ptr.write_*` must walk a page table / radix tree or probe a software TLB to enforce per-allocation bounds, adding overhead in both the interpreter and JIT.
  * **Fragmentation & UAF reuse tradeoffs:** Long-running workloads must reuse freed virtual ranges, which weakens deterministic UAF trapping unless quarantine/guard policies are added.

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

### Why "Compile as `wasm32` IR, Keep 64-Bit `ptr` in VM" Is Not Viable

Compiling with `wasm32-unknown-unknown --emit=llvm-ir` while keeping 64-bit `ptr` inside `llvm2wat` fails for three structural reasons:

1. **Baked-in layouts:** `rustc` and `clang` lower `sizeof(T)`, `alignof(T)`, struct field byte offsets (opaque-pointer `gep i8`), `Vec` element strides, and `memcpy` byte counts *before* `llvm2wat` sees the IR. Inflating 4-byte pointers to 8 bytes in `llvm2wat` corrupts struct layouts and `memcpy` sizes.
2. **Side-table indirection (storing 32-bit table IDs in memory):** Breaks untyped `memcpy` of structs containing pointers (impossible to trace in flat untyped byte segments) and causes unbounded side-table growth on pointer writes and GEPs.
3. **Hybrid `32-bit usize` + `64-bit ptr`:** Rust's `core`/`alloc` assumes `size_of::<usize>() == size_of::<*const u8>()`, so `rustc` cannot target that combination today (and any custom target JSON still requires nightly `-Z build-std`).

---

## 2. Summary Comparison

| Dimension | Current (`wasm64` + 64-bit `ptr`) | Option 1: 32-bit Packed `ptr` | Option 2: 32-bit Virtual Space | Option 3: `wasm32` Linear-in-Segment |
| :--- | :--- | :--- | :--- | :--- |
| **Rust toolchain** | Nightly + `-Z build-std` | **Stable `wasm32`** | **Stable `wasm32`** | **Stable `wasm32`** (any lang) |
| **Zero-copy `&[T]` across modules** | Yes | Yes | Yes | No (needs wrappers/copying) |
| **Per-alloc bounds & UAF traps** | Strong (4B IDs) | Weakened (small ID space) | Moderate (addr reuse) | No (whole-memory bounds only) |
| **Max alloc / segment count** | 4 GiB / 4B segments | Tight (e.g., 64 KiB / 65K) | Up to 4 GiB total | 4 GiB per module |
| **Memory access speed** | Fast (`blocks[p >> 32]`) | Fast (`blocks[p >> k]`) | Slower (radix/TLB lookup) | Fast (single `$mem` base) |
| **Struct / `usize` footprint** | 8 B ptr & `usize` | **4 B ptr & `usize`** | **4 B ptr & `usize`** | **4 B ptr & `usize`** |

**Rule of thumb:**
* **Option 1** fits small-buffer / embedded workloads where stable Rust and O(1) lookup matter more than >64 KiB–1 MiB allocations.
* **Option 2** is the only path that keeps both stable `wasm32` and unrestricted zero-copy cross-module `&[T]` sharing, at the cost of memory-access lookup overhead.
* **Option 3** trades away `segmem-vm-01`'s per-allocation pointer model for full `wasm32` ecosystem compatibility.

---

## 3. Documentation Update Checklist (Post-Implementation)

If one of the options above is implemented, update the following docs in order of priority:

### Core Docs & Site (Must Update)
* [`README.md`](../README.md) — Project overview, target triple (`wasm64-unknown-unknown` → `wasm32-unknown-unknown`), and pointer model summary.
* [`docs/architecture.md`](architecture.md) — `ptr` (`0x6E`) representation (32-bit packed split or 32-bit virtual address space), `MemoryStore` lookup/bounds/UAF semantics, and `ptr.to_i32`/`ptr.from_i32` (if replacing `i64` casts).
* [`docs/llvm-ir-backend.md`](llvm-ir-backend.md) — Compiler commands (`rustc --target wasm32-unknown-unknown`, `clang --target=wasm32-unknown-unknown`, `zig -target wasm32-freestanding`), removal of nightly/`-Z build-std` sysroot instructions, and pointer lowering notes.
* [`docs/faq.md`](faq.md) — *"Why does `segmem-vm-01` target `wasm64-unknown-unknown`..."*, unified `ptr` description, and `MemoryStore` / performance answers.
* [`docs/multi-language-compilation.md`](multi-language-compilation.md) — Language/target matrix and pointer-width rationale.
* [`examples/llvm_rust/README.md`](../examples/llvm_rust/README.md) — `.ll` generation instructions (`make regen-ll` / target triple).
* [`site/index.html`](../site/index.html) — Landing page / playground copy referencing `wasm64`, 64-bit `ptr`, and `ptr.to_i64`.

### Technical Deep-Dives & Walkthroughs (Update for Options 1 & 2)
* [`docs/pointer-consideration.md`](pointer-consideration.md) — Add a section documenting the 64-bit → 32-bit `ptr` change, capacity/UAF tradeoffs, and A/B benchmarks.
* [`docs/binaryen-optimization.md`](binaryen-optimization.md) & [`docs/binaryen-optimization-opportunities.md`](binaryen-optimization-opportunities.md) — Update `ptr` shim signatures (`i64` → `i32` if changed) and remove/revise `i32.wrap_i64` items that disappear with 32-bit `usize`.
* [`docs/memory-access-performance.md`](memory-access-performance.md) — Update per-access unpacking / lookup cost (especially for Option 2's page table / radix tree / software TLB).
* [`docs/segmented-memory-proposal.md`](segmented-memory-proposal.md) — Update the proposed `ptr` bit-width and semantics.
* [`walkthrough/07_disjoint_set_library.md`](../walkthrough/07_disjoint_set_library.md) — Refresh `.ll`/`.wat` snippets and `usize` (`i64` → `i32`) explanations after regenerating examples.

### Language Guides, Benchmarks & Planning Docs (Consistency Pass)
* **Language docs:** [`docs/supporting-go.md`](supporting-go.md), [`docs/supporting-embedded-swift.md`](supporting-embedded-swift.md), [`docs/supporting-gc.md`](supporting-gc.md), [`docs/c-lowering.md`](c-lowering.md), [`docs/shared-rust-runtime-module.md`](shared-rust-runtime-module.md).
* **Benchmarks:** [`docs/vs-linear-memory-wat.md`](vs-linear-memory-wat.md) & [`docs/benchmark-swift-rust-c.md`](benchmark-swift-rust-c.md) (baseline becomes a direct `wasm32` vs. `wasm32` comparison).
* **Roadmap / misc:** [`docs/roadmap.md`](roadmap.md), [`docs/todo.md`](todo.md), [`docs/other-wasm-engines.md`](other-wasm-engines.md), [`docs/symbol-shortening-and-minification.md`](symbol-shortening-and-minification.md).

### Leave As-Is (Historical)
* [`docs/rename-from-optrich-vm-03.md`](rename-from-optrich-vm-03.md) — Historical migration record.
* [`docs/standard-wasm32-transpiler.md`](standard-wasm32-transpiler.md) — Keep archived unless **Option 3** is revived (in which case un-deprecate it and update legacy `handle`/`mem.*` syntax to `ptr`/`ptr.*`).
