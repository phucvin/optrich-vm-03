# Pointer Representation: `(handle, i32)` Pair vs. Single Packed `i64`

In `optrich-vm-03`, an LLVM `ptr` currently has a **dual representation** (see [`llvm-ir-backend.md`](llvm-ir-backend.md)):

* **In SSA / locals / params / returns:** a pair of VM values `(h: handle, off: i32)` (2 × 8-byte VM slots).
* **In memory & `ptrtoint`/`inttoptr`:** a single 8-byte little-endian packed `i64`:
  ```
  packed_i64 = (u64(handle) << 32) | u64(u32(off))
  ```
  with `off` at bytes `[+0..+3]` and `handle` at bytes `[+4..+7]`.

This document summarizes the pros, cons, and design considerations of unifying pointers into a **single packed `i64` everywhere** (SSA values, locals, params, returns, and `mem.*` operands) instead of splitting them into `(handle, i32)`.

---

## 1. Pros of a Single Packed `i64`

### Half the Stack, Local, and Call-Frame Footprint
Every VM `Slot` is already 8 bytes ([`architecture.md`](architecture.md)). Representing a pointer as `(handle, i32)` consumes **16 bytes (2 slots)** in locals, operand stack, and call frames, whereas a packed `i64` uses **8 bytes (1 slot)**:
* Halves local/stack traffic and shrinks call frames.
* Eliminates multi-value `(result handle i32)` returns for pointer-returning functions, and reduces fat pointers (e.g. Rust `&[T]`) from 3 values `(handle, i32, i64)` to 2 values `(i64, i64)`.

### Cheaper Pointer-Level Operations & Simpler ISA
* **`ptrtoint` / `inttoptr` become zero-cost no-ops** (currently 4–5 ops of `handle.to_i32`, zero-extend, shift, and `or` / `wrap`).
* **Pointer comparisons (`icmp eq/ne/ult/ule/ugt/uge`)** become a single `i64` comparison instead of packing both pointers or combining `mem.eq` + `i32.eq` + `i32.and`.
* **`select` and `phi` moves** on pointers take 1 op / 1 copy instead of 2.
* **Pointer loads/stores in memory** become plain `mem.read_i64` / `mem.write_i64`, removing the need for dedicated `mem.read_ptr` / `mem.write_ptr` opcodes.
* **Bulk memory ops (`mem.copy`, `mem.fill`, `mem.cmp`)** take fewer operands (3 instead of 5 for `copy`/`cmp`, 3 instead of 4 for `fill`).

### Simpler `llvm2wat` & Better Wasm Tooling Compatibility
* Every LLVM scalar and `ptr` maps 1:1 to a single Wasm value type, removing 2-slot pointer plumbing across params, returns, phis, selects, and aggregate flattening in `src/llvm2wat.cpp`.
* Standard Wasm tooling (such as Binaryen) works naturally with single `i64` values rather than custom `handle` types and multi-value `(handle, i32)` returns.

### Function Pointers Remain Unchanged
* Encoding function pointers as `(0 << 32) | funcref_id` works identically in a single `i64`: valid function pointers are non-zero (preserving Rust `Option<fn()>` niches) and attempting to dereference one as data still traps immediately because `handle == 0`.

---

## 2. Cons of a Single Packed `i64`

### GEP / Pointer Arithmetic Can Corrupt `handle`
* With `(handle, i32)`, `i32.add off, delta` wraps cleanly inside the 32-bit offset without affecting `handle`.
* With packed `i64`, naive `i64.add ptr, delta` is **incorrect** for negative or wrapping offsets (e.g., `off == 0` with `delta == -4` borrows from bit 32 and silently mutates the block ID). While still host-safe due to `MemoryStore` validation, this breaks valid C/Rust wrapping pointer arithmetic (`GEP`, `wrapping_sub`, `offset`).
* Fixing this requires either a dedicated `ptr.add` opcode (32-bit wrapping add on the low half, high 32 bits unchanged) or multi-op bitmasking in WAT.

### Per-Access Unpacking Overhead
* `mem.read_*` / `mem.write_*` taking `(ptr: i64)` must extract `h = uint32_t(ptr >> 32)` and `off = uint32_t(ptr)` on every access. In an interpreter or JIT this is only 1–2 instructions, so the cost is small, but it is extra work compared to already having `h` and `off` in separate registers.

### Harder Loop-Invariant Handle Hoisting & Stack-Frame Fast Paths
* With `(handle, i32)`, `h` is a separate SSA value, so in pointer-increment loops (`p += 4`) or `alloca` frame accesses, `h` is manifestly invariant—making it straightforward for interpreter superinstructions, `mem.frame_alloc` fast paths, or a JIT to hoist `blocks[h]` out of loops ([`memory-access-performance.md`](memory-access-performance.md)).
* With a single mutated `i64`, a JIT/optimizer must prove that `ptr.add` preserves the upper 32 bits in order to hoist `blocks[h]`.

### Loss of Static `handle` Typing (and Future GC / Capability Constraints)
* The bytecode validator can no longer reject passing an arbitrary `i64` to `mem.free`, `mem.len`, or `mem.read_*` (host memory safety remains 100% enforced at runtime by `MemoryStore`). `mem.free(ptr)` also needs an explicit rule for non-zero offsets (e.g., trap if `uint32_t(ptr) != 0`).
* If tracing GC or unforgeable capability handles were ever reintroduced, mixing pointers and raw `i64` integers in the same value type would prevent precise root scanning without side metadata.

---

## 3. Recommended Design If Adopted

Given `optrich-vm-03`'s current threat model (no GC, forgeable handles, host safety enforced at `MemoryStore`, 8-byte `Slot`s, and `llvm2wat` as the primary frontend), a single packed `i64` is a strong fit **if** paired with two ISA primitives:

1. **`ptr.add (p: i64, delta: i32) -> i64`** — performs 32-bit wrapping addition on the low 32 bits while leaving the high 32-bit `handle` untouched, keeping GEP at 1 instruction and eliminating carry/borrow bugs.
2. **Offset-bearing memory ops (`mem.read_* (p: i64, imm_off: i32)` / indexed variants)** — avoids repacking `i64` for struct field accesses and array loops, and gives the JIT a clear base pointer for hoisting `blocks[p >> 32]`.

---

## 4. Cutover & A/B Benchmark Results

Based on the A/B results below, `llvm2wat` has been cut over to **packed `i64` pointers unconditionally** (the old 2-slot `(handle, i32)` lowering path in `src/llvm2wat.cpp` has been removed, while hand-written WAT `handle`/`mem.*` opcodes remain supported in the VM).

### Verification
* `make test` (all Phase 1–3 tests, 4 JIT tests including `ptr.add` wraparound/trap checks, default `llvm2wat` suite, and all 11 WAT examples): **PASS**
* `./build/test_llvm2wat --packed-ptr` (all 24 C, C++, Rust, multi-module, bitcode, and trap tests under both WAT and `.wasm` binary): **24/24 PASS**
* `./build/test_llvm2wat --packed-ptr --jit` (native AArch64 JIT): **23/24 PASS** (the single diff is a pre-existing `call_ref` trap wording mismatch between JIT and interpreter on `trap_forged_funcref`, unrelated to pointer representation)

### A/B Benchmark (`./build/bench_llvm2wat --compare-packed`, AArch64)

| Benchmark | Interp `(handle, i32)` → `i64` | JIT `(handle, i32)` → `i64` | `.wasm` Size |
| :--- | :---: | :---: | :---: |
| `01 fib(40) x 50k` | 283.2 → 199.3 ms (**1.42×**) | 119.9 → 50.2 ms (**2.39×**) | 513 → 497 B (-3.1%) |
| `02 stack_alloca main x 20k` | 372.0 → 344.7 ms (**1.08×**) | 290.1 → 272.6 ms (**1.06×**) | 587 → 550 B (-6.3%) |
| `03 heap_vec_and_box main x 10k` | 319.2 → 292.2 ms (**1.09×**) | 230.9 → 228.9 ms (**1.01×**) | 1149 → 959 B (-16.5%) |
| `07 DSU multi-mod main x 5k` | 343.4 → 302.3 ms (**1.14×**) | 154.3 → 150.7 ms (**1.02×**) | 2067 → 1800 B (-12.9%) |
| `13 AST arena eval main x 10k` | 277.4 → 252.2 ms (**1.10×**) | 183.1 → 173.6 ms (**1.05×**) | 1248 → 942 B (-24.5%) |
| `14 graph BFS main x 5k` | 165.6 → 170.7 ms (0.97×) | 108.7 → 105.5 ms (**1.03×**) | 1718 → 1422 B (-17.2%) |
| `16 reactive signals x 5k` | 3022.1 → 2391.2 ms (**1.26×**) | 1418.8 → 1392.0 ms (**1.02×**) | 13867 → 10650 B (-23.2%) |

`ValType::Handle` and all legacy `handle.*` / `mem.*` / `LocalMem*` opcodes have since been retired in favor of packed `i64` + `ptr.*` across the VM, binary codec, JIT, Binaryen bridge, examples, and tests.

---

## 5. `i64` vs. a Distinct `ptr` Value Type in WAT/Wasm

Even when a pointer is stored internally as an 8-byte `uint64_t` `(handle << 32) | off`, there is a separate design choice at the WAT/Wasm type-system level: keep **`i64`** (current choice) or introduce a distinct **`ptr`** value type.

### Pros of a Distinct `ptr` Value Type
* **Self-documenting WAT & safer cross-module/host linking:** `(func $sum (param ptr i64) (result i64))` makes pointer vs. integer parameters explicit and catches swapped arguments at compile/link time instead of trapping at runtime.
* **Static misuse prevention:** Rejects passing an arbitrary `i64` to `ptr.free`, `ptr.read_*`, or `ptr.add` without an explicit zero-cost `ptr.from_i64` cast.
* **Better debugging & future JIT metadata:** `TypedValue` can format `ptr(h=3, off=16)` instead of a raw 64-bit integer, and a future optimizing JIT can distinguish pointer locals from integer locals (helpful for `blocks[p >> 32]` hoisting).
* **Zero runtime cost:** `ptr.to_i64` / `ptr.from_i64` are runtime no-ops on `Slot` and JIT registers, and `ptr.read_ptr`/`ptr.write_ptr` lower to `PtrReadI64`/`PtrWriteI64` in bytecode.

### Cons of a Distinct `ptr` Value Type
* **Binaryen (`wasm-opt`) optimization loss (biggest practical cost):** Standard Wasm has no `ptr` value type. Lowering `ptr` → `i64` cannot be safely lifted back because Binaryen passes (`coalesce-locals`, `local-cse`) can merge `ptr` and `i64` locals; lowering `ptr` → `eqref` turns `ptr.to_i64`/`from_i64` and ordered pointer comparisons into opaque shim calls and blocks `i64` optimizations.
* **Extra ISA surface & cast noise:** With `i64`, `i64.const 0`, `i64.eqz`, `i64.eq/ne/lt_u/...`, `ptrtoint`, and `inttoptr` are all standard Wasm ops (zero extra opcodes). With `ptr`, you need `ptr.null`, `ptr.is_null`, `ptr.eq`, `ptr.to_i64`, `ptr.from_i64`, and `ptr.read_ptr`/`ptr.write_ptr`.

### Decision
* **Keep `i64` for now** to preserve maximum Binaryen optimization, smallest `.wasm` size, and minimal ISA surface—matching standard **Wasm64 (`memory64`)**, which also uses `i64` for pointers, while `MemoryStore` enforces 100% host safety at runtime.
* **Revisit a distinct `ptr` type** only if hand-written WAT / strict host-ABI typing becomes a priority or if Binaryen is replaced by an Optrich-native IR optimizer.

