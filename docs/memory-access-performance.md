# Memory Access Performance (`mem.read_*` / `mem.write_*`)

This document analyzes the runtime overhead of `mem.read_*` and `mem.write_*` in `optrich-vm-03` and outlines concrete optimization options—from low-risk hot-path cleanups to JIT-level hoisting—while preserving **100% host memory safety**.

---

## 1. Current Implementation & Sources of Overhead

Typed memory loads and stores (`readPod<T>` / `writePod<T>` in `include/optrich/memory_store.hpp`) are inlined directly into the computed-goto VM loops (`src/vm.cpp` and `src/runtime.cpp`) with `[[unlikely]]` + `[[noreturn]]` out-of-line trap helpers, and `std::memcpy` compiles down to a single unaligned load/store instruction.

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

| # | Optimization | Effort | Safety / Semantics | Expected Impact |
| :-: | :--- | :---: | :--- | :--- |
| 1 | Collapse 5 hot-path checks to 2 + single cold trap | Low | Identical traps & messages | Fewer branches, smaller VM I-cache footprint |
| 2 | Cache `blocks_.data()` & `blocks_.size()` in VM loop | Low | Identical | Eliminates vector header reloads & `(end-begin)>>4` |
| 3 | Expand peephole superinstructions (writes, GEP, load-to-local) | Medium | Identical | Cuts dispatch & stack traffic in `llvm2wat` code |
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

### Option 3: Expand Peephole Superinstructions in `src/compiler.cpp`
Target the most common unfused patterns emitted by `llvm2wat`:
* **Immediate-offset writes:** `LocalGet(h) + I32Const(off) + LocalGet(val) + MemWrite{I32,I64,Handle,U8}` (struct field stores and stack `alloca` spills).
* **Load-to-local:** `LocalMemRead* + LocalSet(dst)` (direct memory-to-local load bypassing the operand stack).
* **GEP offset-folded loads/stores:** `LocalGet(h) + LocalGet(base) + I32Const(imm) + I32Add + MemRead*`.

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
