# Integrating Other Wasm Engines with `optrich-vm-03`

> **Related note:** For a detailed overview and side-by-side comparison of Wasmi 2.x and `DLR-FT/wasm-interpreter`, see [`phucvin/agy-notes-01` — `notes/wasmi-vs-dlr-wasm-interpreter.md`](https://github.com/phucvin/agy-notes-01/blob/main/notes/wasmi-vs-dlr-wasm-interpreter.md).

Because `optrich-vm-03` dropped tracing GC, Split Blocks, and side tags ([`docs/architecture.md`](architecture.md)), its surface area on top of standard WebAssembly 2.0 is intentionally small ([`include/optrich/wasm_binary.hpp`](../include/optrich/wasm_binary.hpp)):

- One 4-byte value type: `handle` (`0x6E` in Optrich `.wasm` binary; a `uint32_t` block ID, `0` = null).
- One custom opcode prefix: `0xF0 <subop>` (~35 sub-opcodes covering `mem.alloc`/`free`/`realloc`/`len`, `mem.frame_alloc`/`frame_free`, `mem.data`, typed `mem.read_*`/`write_*`, bulk `mem.copy`/`fill`/`cmp`, and `handle`/`funcref` integer casts).
- One store-wide `MemoryStore` shared across module instances.
- Flat 32-bit `funcref` IDs and typed `call_ref`.

This makes integrating external Rust Wasm interpreters—specifically **[Wasmi 2.x](https://github.com/wasmi-labs/wasmi)** and **[DLR-FT/wasm-interpreter](https://github.com/DLR-FT/wasm-interpreter)**—straightforward via three distinct paths depending on the effort-vs-speed trade-off.

---

## Path 1: Zero-Fork Host-Import Lowering (Easiest — ~1–2 days)

`optrich-vm-03` already lowers `handle` and `mem.*` to standard Wasm + `"__optrich"` shim imports inside the Binaryen optimization bridge ([`docs/binaryen-optimization.md`](binaryen-optimization.md), [`src/binaryen_opt.cpp`](../src/binaryen_opt.cpp)).

Because neither Wasmi 2.x nor DLR-FT supports WasmGC (`eqref`), lowering to plain **Wasm 2.0** makes Optrich modules runnable on **unmodified** engines:

- `handle` → `i32` (safe because Optrich handles are already forgeable `u32` IDs bounds-checked by `MemoryStore`)
- `funcref` → `i32` index into a shared runtime `funcref` `Table`, and `call_ref` → `call_indirect`
- `mem.data $g` → imported `i32` global
- `0xF0` `mem.*` opcodes → imported host functions in `"__optrich"` backed by a Rust `MemoryStore` inside `Store`

### Effort
- **Wasmi 2.x (~1 day):** Store `MemoryStore` in `Store<MemoryStore>`, register the ~30 `"__optrich"` host functions on `Linker`, and share one `Table` across instances.
- **DLR-FT/wasm-interpreter (~1–2 days):** Wire `"__optrich"` via `dlr-wasm-interpreter-linker` + `dlr-wasm-interpreter-checked` (or dispatch host-call yields directly in the host loop).

### Trade-off
Every `mem.read_*` / `mem.write_*` crosses the **Wasm → host call** boundary (~5×–20× slower than native opcodes; even heavier in DLR-FT where host calls yield back to the host loop). Best for **prototyping and cross-engine differential testing**, not production throughput.

---

## Path 2: Native Fork of `DLR-FT/wasm-interpreter` (Easy–Moderate — ~3–7 days)

DLR-FT is significantly easier to fork than Wasmi 2.x because it is a minimal **in-place interpreter** with no custom IR compiler and no external `wasmparser` dependency:

1. **In-tree decoder & validator:** Add `0x6E` (`ValType::Handle`, stored as `u32` on the operand stack) and the `0xF0 <subop>` prefix (~35 cases; nearly all have zero immediates except `mem.data u32`).
2. **`MemoryStore` in `Store`:** Port [`src/memory_store.cpp`](../src/memory_store.cpp) (~250–350 LOC of `no_std` + `alloc` Rust) into DLR-FT's `Store`.
3. **In-place executor:** Add a single `0xF0` match arm dispatching directly against `store.memory_store` and the operand stack. Multi-value `mem.read_ptr` (`(handle, i32)`) and 4-operand `mem.write_ptr` are trivial on a plain operand stack.
4. **`call_ref` + `funcref` casts:** DLR-FT targets Wasm 2.0 (`call_indirect`), so add a small store-wide flat function table (~100 LOC) to support `funcref.to_i32`/`from_i32` and typed `call_ref`.

### Trade-off
Cleanest route to a **tiny, auditable, `no_std`/bare-metal Rust Optrich runtime**, but as an in-place bytecode interpreter it will be slower than `optrich-vm-03`'s C++ computed-goto VM.

---

## Path 3: Native Fork of `Wasmi 2.x` (Moderate–Hard — ~1–3 weeks)

Wasmi 2.x has a deeper compiler-interpreter pipeline (`wasmparser` → `wasmi_ir` → translator → 4 dispatch backends: direct-threaded, indirect-threaded, switch-loop, call-loop).

### Avoiding a `wasmparser` Fork
- **Full binary fork (~2–3 weeks):** Fork `wasmparser` to accept `0x6E` as `handle` (note: `0x6E` collides with WasmGC `anyref`, so GC must remain disabled) and `0xF0 <subop>`, then plumb them through Wasmi's validator and translator.
- **Intrinsic-intercept shortcut (~1–1.5 weeks):** Reuse Path 1's Wasm 2.0 lowering (`handle` → `i32`, `0xF0` ops → `"__optrich"` calls), **skip forking `wasmparser` completely**, and have **Wasmi's translator intercept calls to `"__optrich"` imports and emit native Wasmi IR instructions inline**.

### Architectural Fit & Gotchas
- **Natural fit:**
  - Wasmi 2.x's **fixed 64-bit stack cells** match `optrich-vm-03`'s 8-byte untagged `Value` slots 1-to-1.
  - `MemoryStore` attaches cleanly to `StoreInner`, and `call_ref` can ride on Wasmi's lock-free `CodeMap`.
- **Tricky parts:**
  - **IR & dispatch macros (`wasmi_ir`):** Adding ~35 IR instructions across all 4 dispatch modes (especially direct-threaded) requires updating Wasmi's instruction macro definitions and handlers.
  - **Wide-arity ops (`mem.read_ptr`, `mem.write_ptr`, `mem.copy`, `mem.cmp`):** `mem.write_ptr` takes 4 operands, `mem.copy` takes 5, and `mem.read_ptr` returns 2 values `(handle, i32)`. In a register/accumulator IR, instructions with >3 operands or >1 result need either register-span/auxiliary-slot encoding or splitting into simpler IR ops.

### Trade-off
Highest engineering effort, but **highest runtime throughput**—with native IR opcodes, accumulator registers, and direct-threaded dispatch, a forked Wasmi 2.x could rival `optrich-vm-03`'s C++ computed-goto interpreter while providing Rust memory safety, fuel metering, and a Wasmtime-style API.

---

## Summary

| Approach | Engine | Effort | Runtime Speed | Best For |
| :--- | :--- | :--- | :--- | :--- |
| **Zero-fork lowering** (`"__optrich"` host imports) | Wasmi 2.x or DLR-FT | **1–2 days** | Slow (host call per load/store) | Quick prototyping, testing, zero maintenance |
| **Native fork** (`0xF0` in executor) | **DLR-FT/wasm-interpreter** | **3–7 days** | Moderate (in-place interpreter) | `no_std`, minimal footprint, easy-to-hack Rust VM |
| **Intrinsic-intercept fork** (skip `wasmparser` fork) | **Wasmi 2.x** | **1–1.5 weeks** | **Fast** (threaded + accumulators) | Production-speed Rust Optrich interpreter |
| **Full binary fork** (incl. `wasmparser`) | **Wasmi 2.x** | **2–3 weeks** | **Fast** | Native `.wasm` (`0xF0`) loading without lowering |
