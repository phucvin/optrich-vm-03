# Memory Access Performance (`ptr.read_*` / `ptr.write_*`)

> [!NOTE]
> **ISA & Backend Update (32-bit `ptr` / Pluggable `MemoryMode`):** This analysis was originally written for the legacy `(handle, i32)` + `mem.*` opcodes (and later 64-bit `ptr`). `segmem-vm-01` now uses a unified **32-bit `ptr` (`0x6E`)** value type targeting `wasm32-unknown-unknown` with three runtime-selectable `MemoryMode` backends (`--mem-mode=vaddr|packed|mmap`; see [`docs/targeting-wasm32.md`](targeting-wasm32.md)):
> * **`vaddr` (default):** 32-bit software virtual address space with a 2-level page table + L1 software TLB, full 4 GiB capacity, and per-allocation OOB/UAF/RO traps.
> * **`packed`:** 32-bit bit-packed `(segment_id: u12 << 20) | offset: u20` with direct O(1) `blocks[p >> 20]` lookup.
> * **`mmap`:** 8 GiB guard-paged `mmap` reservation + out-of-band TLSF allocator enabling branchless direct loads/stores (`*(T*)(base + (uint32_t)(p + off))`) with hardware `SIGSEGV` → `TrapError` guard pages (matching standard `wasm32` linear-memory load/store throughput in the JIT).
>
> Options 1, 2, 3b, 3c, part of 3a, and the AArch64 baseline JIT in Option 6 are implemented; the remaining open items (GEP offset-folded loads/stores, `ptr.frame_alloc` fast path, `MmapTlsf` bump frameArena + flat live-block table, and JIT loop hoisting) apply directly to `ptr.*`.

This document analyzes the runtime overhead of `ptr.read_*` and `ptr.write_*` (historically `mem.read_*` / `mem.write_*`) in `segmem-vm-01` and outlines concrete optimization options—from low-risk hot-path cleanups to JIT-level hoisting—while preserving **100% host memory safety**.

---

## 1. Current Implementation & Sources of Overhead

Typed memory loads and stores (`readPod<T>` / `writePod<T>` in `include/segmem/memory_store.hpp`) are inlined directly into the computed-goto VM loops (`src/vm.cpp` and `src/runtime.cpp`) with `[[unlikely]]` + `[[noreturn]]` out-of-line trap helpers, and `std::memcpy` compiles down to a single unaligned load/store instruction.

Even so, every `mem.read_*` / `mem.write_*` currently incurs several avoidable costs:

### A. 5 Branches (3 Redundant) on the Hot Path
`checkedBlock` / `checkedReadPtr` / `checkedWritePtr` currently execute five separate checks per access:

```cpp
if (id == kNullHandle || id >= blocks_.size()) [[unlikely]] trapInvalidHandle(id);
const Block& blk = blocks_[id];
if (blk.data == nullptr) [[unlikely]] trapFreedHandle(id);
if (off > blk.size || len > blk.size - off) [[unlikely]] trapOutOfBounds(id, off, len, blk.size);
```

* **`id == kNullHandle` and `blk.data == nullptr` are redundant for typed accesses (`sizeof(T) >= 1`):** Both `blocks_[0]` (the null sentinel) and freed block slots store `{nullptr, 0}`. Since `blk.size == 0`, the bounds check already catches both null handles and use-after-free accesses.
* **Two-branch overflow check:** `off > blk.size || len > blk.size - off` compiles to two conditional branches, whereas a single 64-bit unsigned comparison `uint64_t(off) + sizeof(T) > blk.size` cannot overflow and compiles to a single `lea` + `cmp` + `ja`.
* **I-cache bloat:** Inlining 5 branches and 3 distinct cold trap calls across ~25 `MemRead*` / `MemWrite*` / `LocalMemRead*` / `LocalMemWrite*` handlers inflates the interpreter loop's instruction footprint.

### B. `std::vector<Block>` Pointer/Size Reloads
In `ModuleInstance::execute` and `Runtime::executeGuest`, `blocks_` is accessed through `MemoryStore& mem`. Because `alloc`, `allocFrame`, or host calls may mutate `blocks_`, the compiler must reload `blocks_.begin` and `blocks_.end` (and compute `(end - begin) >> 4`) on every memory instruction.

### C. Per-Access Table Indirection (`blocks_[id]`)
Every load/store performs an extra 16-byte descriptor fetch `blocks_[id]` to obtain `{data, size}` before touching `data[off]`.

### D. Interpreter Dispatch & Operand Stack Traffic
For unfused memory instructions, pushing `(handle, offset[, value])` via `local.get` / `i32.const`, popping them, and dispatching via computed-goto is often as expensive as the bounds check itself. `src/compiler.cpp` already fuses several read patterns (`LocalMemReadI32[Imm]`, `LocalMemReadI64[Imm]`, `LocalMemReadHandleImm`, `LocalMemReadU8`) and 3-local `LocalMemWriteI32`, but several high-frequency LLVM-generated patterns remain unfused.

---

## 2. Optimization Options (Ordered by Effort vs. Payoff)

> **Recommended Next Steps:** **Option 1** (collapse 5 hot-path checks to 2), **Option 2** (cache `blocks_.data()` / `blocks_.size()` in the VM loop), and **Option 3b** (`mem.read_ptr` / `mem.write_ptr`) offer the best effort-to-payoff ratio right now—followed by internal bytecode unification (**Option 3c**) and write/GEP peephole fusion (**Option 3a**).

| # | Optimization | Effort | Safety / Semantics | Expected Impact |
| :-: | :--- | :---: | :--- | :--- |
| 1 | Collapse 5 hot-path checks to 2 + single cold trap | Low | Identical traps & messages | Fewer branches, smaller VM I-cache footprint (**all** mem ops) |
| 2 | Cache `blocks_.data()` & `blocks_.size()` in VM loop | Low | Identical | Eliminates vector header reloads & `(end-begin)>>4` (**all** mem ops) |
| 3a | Expand peephole superinstructions (writes, GEP, load-to-local) | Medium | Identical | Cuts dispatch & stack traffic in `llvm2wat` code |
| 3b | Add `mem.read_ptr` / `mem.write_ptr` for 8-byte `(handle, i32)` pointers | Low | Identical | ~2×–3× less work per pointer load/store; smaller `.wasm` |
| 3c | Unify `handle`/`func`/`f32`/`f64` loads & stores to `I32`/`I64` in VM bytecode | Low | Identical (WAT/`.wasm` still typed) | Shrinks interpreter I-cache; shares peephole ops for free |
| 4 | Dedicated fast path for `mem.frame_alloc` stack frames | Medium | Identical | Skips `blocks_[id]` lookup for `alloca` stack slots |
| 5 | 1-entry MRU `(lastId, lastData, lastSize)` cache in VM loop | Low | Identical | Speeds up single-buffer scans; benchmark carefully |
| 6 | Baseline JIT with loop-invariant handle & bounds hoisting | High | Identical | Removes dispatch + hoists `blocks_[id]` out of loops |

---

### Option 1: Collapse 5 Hot-Path Checks Down to 2 (Zero Semantic Change)
For `readPod<T>` / `writePod<T>` (where `sizeof(T) >= 1`):

```cpp
if (id >= blockCount) [[unlikely]] {
    trapInvalidHandle(id);
}
const Block& blk = blocks[id];
if (static_cast<uint64_t>(off) + sizeof(T) > blk.size) [[unlikely]] {
    trapAccess(id, off, sizeof(T)); // cold helper checks id==0, blk.data==nullptr, else OOB
}
```

* Reduces 5 branches + 3 trap calls per opcode to **2 branches + 1 cold trap call**.
* Preserves exact trap error messages (`null handle dereference`, `use-after-free`, `out-of-bounds`) because `trapAccess` disambiguates on the cold path.
* Note: zero-length bulk ops (`readBytes`, `writeBytes`, `copy`, `fill`, `cmp` with `len == 0`) still keep explicit `checkedBlock` validation so zero-length accesses on null/freed handles continue to trap.

### Option 2: Cache `blocks_.data()` and `blocks_.size()` in Local Registers
In `execute()` (`src/vm.cpp`) and `executeGuest()` (`src/runtime.cpp`), cache:

```cpp
const Block* blocks = mem.blocksData();
uint32_t blockCount = mem.blockCount();
```

Refresh `blocks` and `blockCount` only after opcodes that can append to `blocks_`:
* `MemAlloc`, `MemFrameAlloc`
* Host calls (`CallImport`, `CallRef` when targeting a host function)

`MemFree`, `MemFrameFree`, and `MemRealloc` only update `blocks_[id]` in place and never reallocate `blocks_`.

### Option 3a: Expand Peephole Superinstructions in `src/compiler.cpp`
Target the most common unfused patterns emitted by `llvm2wat`:
* **Immediate-offset writes:** `LocalGet(h) + I32Const(off) + LocalGet(val) + MemWrite{I32,I64,Handle,U8}` (struct field stores and stack `alloca` spills).
* **Load-to-local:** `LocalMemRead* + LocalSet(dst)` (direct memory-to-local load bypassing the operand stack).
* **GEP offset-folded loads/stores:** `LocalGet(h) + LocalGet(base) + I32Const(imm) + I32Add + MemRead*`.

### Option 3b: Dedicated `mem.read_ptr` / `mem.write_ptr` (vs. Generic Multi-Field Struct Ops)
In `src/llvm2wat.cpp`, every 8-byte pointer load/store (`LlvmType::Kind::Ptr`, laid out as `offset: i32` at `+0` and `handle: u32` at `+4`) currently emits **two** separate memory ops plus an `i32.add(..., 4)` (~5–7 bytecode ops):

```wat
(local.set $h   (mem.read_handle $ptr_h (i32.add $ptr_off (i32.const 4))))
(local.set $off (mem.read_i32    $ptr_h $ptr_off))
```

Adding two targeted opcodes—`mem.read_ptr (h, off) -> (handle, i32)` and `mem.write_ptr (h, off, vh, voff)`—turns every pointer load/store into **1 dispatch**, **1 `blocks_[id]` lookup**, **1 8-byte bounds check**, and **1 `uint64_t` load/store** (unpacking/packing `(handle << 32) | off`).

* **Why NOT generic multi-field heterogeneous struct opcodes?**
  * Distinct opcodes per type combination cause a combinatorial explosion in the ISA and dispatch table.
  * A single generic opcode taking a field-layout descriptor forces an inner `for`-loop + `switch` at runtime to unpack/pack fields, which often costs *more* than 2–4 fused scalar ops with a 2-branch check.
  * Under LLVM `-O2`, SROA splits most struct accesses into individual scalar fields anyway, while whole-struct copies already lower to `mem.copy`. And once a JIT exists (Option 6), consecutive field accesses are merged/hoisted automatically.

### Option 3c: Unify `mem.read_handle` / `func` / `f32` / `f64` to `I32` / `I64` in VM Bytecode
At runtime, `HandleId`, `FuncRef`, `float`, and `int32_t` are all raw 4-byte values sitting in the low 32 bits of `union Slot` (and `double`/`int64_t` are both 8 bytes)—none of `readHandle`/`writeHandle` validate handle liveness on the loaded/stored value itself. They only differ during **compile-time static type checking** in `src/compiler.cpp`.

* Lowering `mem.read_handle`, `mem.read_func`, and `mem.read_f32` to internal bytecode `Op::MemReadI32` (and their writes to `Op::MemWriteI32`, plus `f64` → `I64`) keeps WAT and `.wasm` fully type-safe while:
  * Removing ~8 duplicate `CASE(...)` handlers from `src/vm.cpp` and `src/runtime.cpp` (smaller I-cache footprint).
  * Automatically giving `handle`, `funcref`, `f32`, and `f64` all existing `LocalMemReadI32*` / `LocalMemWriteI32*` / `LocalMemReadI64*` peephole superinstructions (and eliminating duplicate `LocalMemReadHandleImm`).

### Option 4: Dedicated Fast Path for `mem.frame_alloc` Stack Frames
LLVM-compiled C/C++/Rust functions frequently read/write local `alloca` stack frames at compile-time constant offsets.
* Because `frameArena_` (`src/memory_store.cpp`) is already a contiguous bump arena, the VM can cache the active function's `(uint8_t* framePtr, uint32_t frameSize)` in the call frame (or VM locals) and introduce `FrameRead*Imm` / `FrameWrite*Imm` opcodes.
* This eliminates `blocks_[id]` indirection completely for stack accesses; when the frame size is a compile-time constant (`mem.frame_alloc (i32.const N)`), constant-offset bounds checks can even be verified statically at compile time.

### Option 5: 1-Entry MRU Handle Cache in the VM Loop (Benchmark-Gated)
Maintain `(HandleId lastId, uint8_t* lastData, uint32_t lastSize)` in registers inside `executeGuest` (invalidated on `MemFree`, `MemFrameFree`, `MemRealloc`, and host calls).
* Avoids reloading `blocks_[id]` on consecutive accesses to the same handle (e.g., tight array loops like `sum_arr` in `benchmarks/bench_vm.cpp`).
* **Tradeoff:** Adds a branch (`id == lastId`) that can slightly regress pointer-chasing workloads touching many distinct handles; keep only if `make bench` and `make bench-llvm2wat` show a net win.

### Option 6: Baseline JIT with Loop-Invariant Handle & Bounds Hoisting
In a baseline JIT (see [`docs/todo.md`](todo.md)):
* Eliminate interpreter dispatch and operand stack traffic entirely.
* When a loop body does not `mem.free` / `mem.realloc` a handle (or call unknown functions), hoist `blocks[id]` resolution (`base`, `size`) out of the loop.
* For counted array loops, hoist the range check (`start + count * stride <= size`) before the loop so the inner loop body executes raw native loads/stores with zero per-element checks.

---

## 3. Where the Overhead Actually Comes From (Interpreter vs. JIT)

Bounds checking is **not** always the largest contributor—the dominant bottleneck shifts depending on execution tier:

### In the Bytecode Interpreter
On modern out-of-order CPUs, bounds-check branches never trap in normal execution, so they are ~100% branch-predicted and execute speculatively in parallel (~1–3 cycles). The real dominant costs, in order, are:

1. **Dispatch & operand-stack traffic (largest):** An unfused `mem.read_*` executes 3 bytecode instructions (`local.get`, `local.get`/`i32.const`, `mem.read_*`) and an unfused `mem.write_*` executes 4—each paying computed-goto indirect dispatch and `sp` updates.
2. **Dependent memory-load chain (pointer chasing):** `mem.blocks_.data()` → `blocks_[id]` (16-byte descriptor) → `blk.data[off]` is 2–3 serial loads (~4–5 cycles each even in L1, much more on cache misses).
3. **Code size / register pressure in `executeGuest()`:** Inlining 5 branches + 3 cold trap calls into ~25 `CASE` handlers inflates the interpreter loop's I-cache footprint. *(Options #1 and #2 help the interpreter primarily by shrinking the `CASE` bodies and removing `blocks_.begin`/`end` from the load chain, not just by saving a single branch cycle.)*

### In a JIT
Once interpreter dispatch and operand-stack traffic are gone, **handle lookup + bounds checking** becomes the primary memory overhead:
* A native load is 1 instruction (`ldr` / `mov`).
* An unhoisted SegMem JIT load pays the `blocks_[id]` table lookup (an extra dependent load—usually more expensive than the bounds check itself) plus the bounds check (which is cheap when predicted, but bloats tight loops and prevents auto-vectorization).
* Hoisting `blocks_[id]` and loop range checks out of loops is what closes the gap to native speed.

---

## 4. Comparison with Standard Wasm32 Linear Memory

| Aspect | Standard Wasm32 Linear Memory | SegMem Handle Memory (`segmem-vm-01`) |
| :--- | :--- | :--- |
| **Pointer representation** | 1 value: `i32` (4 B) | 2 values: `(handle, i32)` (8 B) |
| **Base pointer lookup** | **0 loads** (`memBase` sits in 1 register for the whole module) | **1 load** (`blocks_[id]` 16-byte descriptor lookup) |
| **Bounds check (interpreter)** | 1 check (`off + width <= memSize`) | 2 checks after Option #1 (`id < count` + `off + width <= blk.size`) |
| **Bounds check (64-bit JIT)** | **0 instructions** (4 GiB `mmap` guard pages trap OOB in hardware) | Explicit check (cannot reserve 4 GiB guard pages per handle), unless hoisted out of loops |
| **Loading/storing a pointer** | 1 × 4 B op (`i32.load`) | 2 × 4 B ops (or 1 × 8 B op with `mem.read_ptr`/`write_ptr`) |
| **Register / local pressure** | Lower (1 slot per pointer) | Higher (2 slots per pointer: `handle` + `off`) |

### Real-World Speed Gap
* **Interpreter:** **Small (~1.2×–1.6× on memory-heavy code, ~1.0× on compute-heavy code)** because bytecode dispatch dominates both.
* **Naive JIT (no hoisting):** **Noticeable (~1.5×–3× on tight memory loops)** compared to Wasm32 JITs that lower `i32.load` to a single guard-page-checked load instruction.
* **Optimizing JIT (with loop hoisting + frame fast path):**
  * **Array/slice loops:** Nearly matches linear memory once `base = blocks[h].data` and the range check are hoisted out of the loop.
  * **Pointer-chasing (linked lists, trees, graphs with one `handle` per node):** Remains slower than linear memory because each hop to a new handle requires a fresh `blocks_[next_h]` lookup and bounds check. *(Arena-allocated structures—like `examples/llvm_rust/13_shared_arena_ast_eval`—avoid this because all nodes share a single arena `handle`.)*

### Fundamental Tradeoff
* **Linear memory** buys zero-indirection, guard-page-checked loads at the cost of per-module memory isolation (cross-module sharing requires copying across a boundary like the Wasm Component Model, and an OOB bug inside a module silently corrupts adjacent objects in the same linear memory).
* **SegMem handles** pay the `blocks_[id]` indirection + per-block bounds check in exchange for **zero-copy multi-module composition** with unmodified Rust `&[T]` / C structs, **per-allocation spatial & temporal trapping**, and **zero-copy host shared buffers**.
