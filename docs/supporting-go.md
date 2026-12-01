# Supporting Go (TinyGo) on SegMem VM 01

> [!NOTE]
> **ISA & Target Update (32-bit `ptr` / `wasm32`):** `segmem-vm-01` now uses a unified 32-bit `ptr` (`0x6E`) value type (`ptr.alloc`, `ptr.free`, `ptr.to_i32` / `ptr.from_i32`) targeting **`wasm32-unknown-unknown`**. That simplifies TinyGo integration considerably: TinyGo's built-in 32-bit `wasm-unknown` / `wasm32` target matches `segmem-vm-01`'s pointer width directly without needing a custom 64-bit `wasm64` target spec. Where the design notes below say `mem.alloc` / `mem.free` / `(handle, i32)`, read `ptr.alloc` / `ptr.free` / `ptr`.

**TinyGo** is the most practical path for compiling Go to `segmem-vm-01`: it compiles Go directly to **LLVM IR** (which can feed into `llvm2wat`) and replaces the heavy standard Go runtime with a modular, embedded/Wasm-friendly runtime that supports pluggable garbage collectors (`-gc=none`, `-gc=leaking`, `-gc=custom`, `-gc=conservative`, `-gc=precise`) and single-threaded execution (`-scheduler=none`).

Unlike Embedded Swift—which manages heap memory with deterministic ARC and needs no stack scanning—Go is fundamentally a **tracing-GC language** (slices, maps, strings, interfaces, closures, and cyclic graphs are GC-managed). Running Go on `segmem-vm-01`'s flat `(handle, i32)` memory model therefore centers on three design choices: **64-bit LLVM IR emission**, **non-contiguous handle-based GC vs. slab GC**, and **root discovery** (portable shadow stack vs. `vm.visit_stack_handles`).

---

## Standard Go (`gc`) vs. TinyGo (and `gollvm`)

| Feature | Standard Go (`gc`) | `gollvm` | TinyGo |
|---|---|---|---|
| **Backend / IR** | Custom Go SSA → native / `wasm32` (no LLVM IR) | LLVM IR (via `gofrontend`) | **LLVM IR** (via Go SSA → LLVM) |
| **Runtime library** | Full Go runtime (~1.5–2 MB min binary) | Heavy `libgo` + split-stack / POSIX deps (largely unmaintained) | **Compact modular runtime** (~10–50 KB for minimal programs; grows if `reflect`/`fmt` are used) |
| **Garbage collector** | Concurrent tri-color mark-sweep + write barriers + OS threads | Conservative / `libgo` GC | **Pluggable** (`-gc=none`, `leaking`, `custom`, `conservative`, `precise`) |
| **Goroutines / Scheduler** | M:N work-stealing scheduler, growable stacks, preemptive signals | OS threads / `ucontext` | **Optional:** `-scheduler=none` (single-threaded, zero stack-switching) or cooperative tasks/asyncify |
| **Target flexibility** | Fixed `GOOS`/`GOARCH` matrix (Wasm is `wasm32` only) | Linux-centric | **Built-in `wasm-unknown` (`wasm32`) & custom JSON target specs** (matches `segmem-vm-01`'s 32-bit `p:32:32` directly) |
| **Fit for `segmem-vm-01`** | Incompatible (no LLVM IR, `wasm32`, OS-thread runtime) | Poor (heavy `libgo`, POSIX deps) | **Best fit** (clean LLVM IR, pluggable GC, `-scheduler=none`) |

---

## How Go (TinyGo) Maps to `segmem-vm-01`

### 1. 64-Bit Target & LLVM IR Emission (`p:64:64`)
`segmem-vm-01`'s `llvm2wat` backend requires **64-bit little-endian LLVM IR (`p:64:64`, `sizeof(ptr) == 8`)** so that Go pointers, `uintptr`, and struct layouts match SegMem's 8-byte `(handle, i32)` representation with zero layout rewriting.

* **The `wasm32` catch:** TinyGo's built-in WebAssembly targets (`-target=wasm`, `-target=wasi`, `-target=wasip1`, `-target=wasip2`) emit 32-bit pointers (`p:32:32`), which `llvm2wat` rejects.
* **32-bit `wasm-unknown` / custom target JSON (`segmem-wasm32.json`):** TinyGo natively targets `wasm32-unknown-unknown` (`p:32:32`, 4-byte pointers) with `-scheduler=none` and `-gc=custom` or `-gc=leaking`, emitting LLVM IR directly via:
  ```bash
  tinygo build -target=wasm-unknown -gc=custom -scheduler=none -opt=2 -o out.ll .
  ```
* **32-bit `unsafe.Pointer` & `uintptr`:** Because `ptr` is an opaque 32-bit value bit-identical to `ptr.to_i32` / `ptr.from_i32` across all three `MemoryMode` backends (`vaddr`, `packed`, `mmap`), Go's `unsafe.Pointer` ↔ `uintptr` conversions, `unsafe.Add`, alignment masking, and low-bit tagging in TinyGo's interface/typecode machinery work naturally—as long as pointer arithmetic stays within the same allocation block.

### 2. Garbage Collection Strategies on `segmem-vm-01`
TinyGo's built-in `-gc=conservative` and `-gc=precise` collectors assume a **single contiguous linear heap (`heapStart..heapEnd`)** with a block-state bitmap and pointer-range checks (`ptr >= heapStart && ptr < heapEnd`). On `segmem-vm-01`, every `mem.alloc` returns an independent `(handle, 0)` block—there is **no contiguous address range across handles**, and subtracting pointers across unrelated blocks is meaningless.

Four concrete GC strategies fit `segmem-vm-01`:

| Strategy | TinyGo Flags | VM Changes | Shadow Stack? | Per-Obj UAF/Bounds | Best Use Case |
|---|---|---|---|---|---|
| **A. Arena / Leaking** | `-gc=leaking` or `-gc=custom` | None | No | Yes (`mem.alloc`) | Short-lived request handlers, plugins, initial bring-up |
| **B1. Slab-Backed Linear Heap** | `-gc=conservative` / `-gc=precise` | None | Yes (TinyGo `stackObjects`) | Slab-level only | Fastest path to unmodified TinyGo mark-sweep |
| **B2. Per-Handle Mark-Sweep (`go_rt`)** | `-gc=custom` | None | Yes (TinyGo `stackObjects`) | **Yes (per object)** | General Go with zero-copy Rust/C interop & full SegMem isolation |
| **C. Per-Handle GC + `vm.visit_stack_handles`** | `-gc=custom` | ~50–100 LoC (Option 5) | **No** | **Yes (per object)** | Long-term tracing GC with zero mutator shadow-stack cost |

#### Strategy A: `-gc=leaking` / Request-Scoped Arena (`-gc=custom`, Zero VM Changes)
* `runtime.alloc(size, layout)` calls `mem.alloc(size)` (and optionally appends `h` to a per-request handle list in `go_rt`).
* At the end of a request or invocation, `go_rt_reset_arena()` calls `mem.free(h)` on every recorded handle.
* **Pros:** ~30–50 LoC runtime, zero GC pauses, zero shadow-stack overhead, trivial Rust/C interop.
* **Cons:** Unsuitable for long-lived stateful loops without periodic resets.

#### Strategy B1: Slab-Backed Linear Heap (Zero VM Changes)
* Allocate one (or more) large `mem.alloc` slabs (e.g., 1–16 MB) to serve as TinyGo's `heapStart..heapEnd`.
* TinyGo's existing `gc_conservative.go` / `gc_precise.go` works almost unmodified inside `(slab_handle, off)` offsets, using TinyGo's portable shadow stack (`gc_stack_portable.go` / `transform/gc` `stackObjects` pass) to root locals without native C-stack scanning.
* **Pros:** Minimal custom GC code; reuses TinyGo's existing allocator and sweep logic.
* **Cons:** Loses per-object bounds/UAF checking inside the slab (still 100% host-safe), fixed/growing slab fragmentation, and foreign Rust/C handles live outside the slab range.

#### Strategy B2: Per-Handle Mark-Sweep in `go_rt` (`-gc=custom`, Zero VM Changes — Recommended Zero-VM-Change Design)
* Every `runtime.alloc(size, layout)` calls `mem.alloc(size)` and registers `(handle.to_i32(h), size, layout)` in a `go_rt` table (plus a live-handle bitset indexed by `handle.to_i32`).
* **Root discovery:**
  * **Stack roots:** Reuse TinyGo's `stackObjects` / `gc_stack_portable` shadow-stack transform, where functions spill live pointer locals into a `mem.frame_alloc` linked frame chain.
  * **Global roots:** Walk TinyGo's emitted global root list (`gc_globals`).
* **Marking:** For each root or heap pointer `(h, off)`, check whether `handle.to_i32(h)` is in `go_rt`'s managed bitset (ignoring foreign Rust/C handles and null/funcref handles with `h == 0`). If unmarked, set its mark bit and scan its payload—either **precisely** using TinyGo's `layout` pointer bitmap, or **conservatively** by reading 8-byte aligned words and checking `(word >> 32)` against the managed handle bitset.
* **Sweeping:** Call `mem.free(h)` on every managed handle whose mark bit is `0`, then clear the mark bits.
* **Pros:** Preserves per-object SegMem bounds/UAF traps, objects **never move** (natural zero-copy Rust/C interop), and freed memory returns immediately to SegMem's `MemoryStore`.
* **Cons:** One `MemoryStore` block per heap allocation, plus shadow-stack push/pop overhead in mutator frames.

#### Strategy C: Per-Handle Mark-Sweep + `vm.visit_stack_handles` (Option 5 in [`supporting-gc.md`](supporting-gc.md))
* Replaces TinyGo's shadow-stack `stackObjects` pass with SegMem's proposed `vm.visit_stack_handles(cb: funcref)` primitive.
* **Why it pairs especially well with Go:**
  * Go slices `{ ptr, len, cap }`, strings `{ ptr, len }`, and interfaces `{ typecode, ptr }` keep their data pointer as a typed `handle` local when in SSA, so `vm.visit_stack_handles` discovers them directly with **zero steady-state mutator overhead**.
  * If Go passes a `[]byte` into a Rust/C function and that function calls back into Go and triggers GC, `vm.visit_stack_handles` **automatically roots the `handle` sitting on the Rust/C call frame** without any manual pinning protocol.

### 3. Concurrency & Scheduler (`-scheduler=none`)
* Standard Go's goroutines rely on preemptive scheduling, OS threads, and raw stack-pointer switching, none of which exist in `segmem-vm-01`.
* Compiling with **`-scheduler=none`** disables `go` statements and blocking channel operations, producing clean, single-threaded LLVM IR with zero stack-switching or Binaryen Asyncify transforms—matching `segmem-vm-01`'s single-threaded execution model (just as Embedded Swift does).
* *(Future option: TinyGo's cooperative `-scheduler=tasks` or stackless coroutine lowering could be explored later, but is unnecessary for library/plugin/compute modules.)*

### 4. Go Language Features & `llvm2wat` Lowering
* **Slices (`[]T`) & Strings (`string`):** On 64-bit targets, `[]T` is `{ ptr (8B), len (i64), cap (i64) }` (24 bytes) and `string` is `{ ptr (8B), len (i64) }` (16 bytes). They lower cleanly to standard `llvm2wat` structs and `(handle, off)` pointers.
* **Maps (`map[K]V`):** TinyGo implements maps as pure-Go hash-bucket structs allocated via `runtime.alloc`—no special VM support needed beyond `runtime.alloc` and `mem.copy`/`mem.cmp`.
* **`defer`:** TinyGo lowers `defer` to normal LLVM IR control flow (inline or linked defer frames), avoiding C++ `invoke`/`landingpad` unwind tables entirely.
* **`panic` / `recover`:** Unrecovered `panic` lowers to a runtime trap helper (`runtime.runtimePanic` → `(unreachable)`).
* **Package `init()`:** TinyGo aggregates package initializers into a single `runtime.initAll()` function, which can be called from `__segmem_init` (or an explicit `init` export).
* **Closures & Function Values:** TinyGo represents Go function values as `{ fn_ptr, context_ptr }` (or thin function pointers when non-capturing). `llvm2wat` encodes `fn_ptr` as `(0, funcref_id)` and invokes it via `call_ref`.

---

## Zero-Copy Interop: Go ↔ Rust ↔ C and Go ↔ Go

### Go ↔ Rust ↔ C
* `//export foo` (or `//go:wasmexport`) and `//go:wasmimport` (or `extern` C declarations) map onto `segmem-vm-01`'s cross-module exports and imports.
* **Zero-copy slices:** Because per-handle GC (Strategies A, B2, C) never moves objects, passing a Go `[]int32` or `[]byte` to Rust or C is simply passing `(&s[0], len(s))` → `(handle, off, len)` with zero copying and zero marshaling.
* **GC safety across FFI:**
  * While a Rust/C callee runs without re-entering Go, no GC can run, so borrowed `(handle, off, len)` slices are trivially safe.
  * If Rust/C calls *back* into Go and triggers GC: under Strategy B2, the Go caller's shadow stack still roots the slice; under Strategy C, `vm.visit_stack_handles` roots it directly on the Rust/C frame.
  * If Rust/C *retains* a Go pointer past the call return, Go must pin it in a `go_rt` handle-pin table until Rust/C releases it.

### Go ↔ Go (Two Independently Compiled TinyGo Modules)
Two independently compiled TinyGo modules (**Module A** and **Module B**) that import the same shared **`go_rt`** module share one `MemoryStore`, one `funcref` registry, and one managed-handle GC table:

#### Three Interop Tiers
1. **C-ABI slices & flat structs (`//export` + `(*T, int)`):** ABI-stable, zero-copy `(handle, off, len)`, also directly compatible with Rust, C, and Zig.
2. **Shared-heap Go object handoff via shared `go_rt`:** Module A allocates a `[]byte`, `string`, or Go struct via `go_rt.alloc` and passes `(handle, off)` to Module B. Because both modules register allocations and shadow-stack/global roots with the same `go_rt`, a GC cycle triggered in Module B traces roots across *both* modules and only frees objects unreachable from both.
3. **Cross-module callbacks & closures (`funcref`):** Because `llvm2wat` encodes function pointers as runtime-global `(0, funcref_id)` pairs, a callback or closure struct created in Module A can be invoked directly by Module B via `call_ref` with zero wrappers.

#### Subtlety: Interface Typecodes Across Modules
* TinyGo assigns compact integer **typecodes** to concrete types during whole-program compilation to implement `any` / `interface{}` type assertions and dynamic dispatch.
* Two independently compiled TinyGo modules will assign **different typecodes** to the same Go type—so raw Go `interface` values (`any`, `io.Reader`) cannot be passed directly across independently compiled modules without an explicit C-ABI / `funcref` vtable wrapper (analogous to Swift's canonical class metadata requirement for `as?`).

---

## Binary Size & Performance Expectations

Learning from the Embedded Swift evaluation (see [`docs/benchmark-swift-rust-c.md`](benchmark-swift-rust-c.md) and [`docs/supporting-embedded-swift.md`](supporting-embedded-swift.md)), it is worth measuring footprint and overhead early:

* **Binary size:** TinyGo with `-scheduler=none -opt=z` emits significantly smaller IR than standard Go or full Swift, especially for numeric, slice, and struct code that avoids `fmt`, `reflect`, and `encoding/json`. Importing `fmt` or `reflect` pulls in reflection/type-descriptor tables and inflates `.wasm` size substantially.
* **Runtime overhead:**
  * Every slice index and pointer dereference carries Go's bounds/nil checks (some eliminated by LLVM, some remaining).
  * Under Strategy B2, shadow-stack maintenance adds a small per-call cost and `runtime.alloc` + mark-sweep GC adds allocation/pause overhead compared to manual C/Rust.
  * Under Strategy A (`-gc=leaking` / request arena), allocation cost is just `mem.alloc`, making short-lived Go modules competitive with C/Rust while keeping Go ergonomics.

---

## Phased Implementation Plan

### Phase 1: Toolchain Setup & Real IR Reconnaissance
1. **Install TinyGo** (latest release matching the host Go toolchain) and verify `tinygo version` + `tinygo env`.
2. **Configure a `wasm32` target spec (`wasm-unknown` or `segmem-wasm32.json`):**
   * Target `wasm32-unknown-unknown` with `"scheduler": "none"` and `"gc": "leaking"` / `"gc": "custom"`.
   * Verify `tinygo build -target=wasm-unknown -gc=leaking -scheduler=none -opt=2 -o probe.ll` emits clean `e-...-p:32:32...` LLVM IR.
3. **Inspect real `.ll` output** from minimal Go probes (slices, `append`, strings, maps, `defer`, interfaces, closures, `//export`, `//go:wasmimport`) to catalog:
   * Exact runtime symbols emitted (`runtime.alloc`, `runtime.gcLayout`, `runtime.sliceAppend`, `runtime.hashmap*`, `runtime.runtimePanic`, `runtime.initAll`, `stackObjects` hooks).
   * Any LLVM IR constructs or intrinsics not yet handled by `src/llvm_parser.cpp` / `src/llvm2wat.cpp`.

### Phase 2: `llvm_parser` & `llvm2wat` Enhancements (Zero VM Changes)
`src/llvm_parser.cpp` and `src/llvm2wat.cpp` already support 64-bit opaque `ptr`, `mem.frame_alloc`, `atomicrmw`/`cmpxchg`/`fence`, `comdat`, and `wasm_import_module`-style module imports. Remaining backend checks/additions:

1. **TinyGo-specific IR forms & intrinsics:**
   * Audit and lower any missing LLVM intrinsics uncovered in Phase 1 (e.g., `llvm.stacksave`/`llvm.stackrestore`, bit-manipulation or overflow intrinsics, or `gc` function attributes if present).
   * Verify `//go:wasmimport <module> <name>` metadata/attributes so `llvm2wat` routes external imports to the right SegMem module name.
2. **Runtime routing & initialization:**
   * Route `runtime.alloc` / `go_rt_*` hooks cleanly to a shared `"go_rt"` module (via `registerModuleExports`).
   * Ensure `runtime.initAll` / package `init()` integrates cleanly with `__segmem_init` (and trap helpers like `runtime.runtimePanic` lower to `(unreachable)`).

### Phase 3: Shared `go_rt` Runtime Module
Implement a freestanding `go_rt` module (written in C and compiled via `clang --target=wasm32-unknown-unknown` through `llvm2wat`):

1. **Stage 1 — Arena / Leaking `go_rt` (~50 LoC):**
   * `go_rt_alloc(size, layout)` → `mem.alloc(size)` + record `handle` in a growable arena list.
   * `go_rt_reset_arena()` → `mem.free(h)` for all recorded handles (verifying `live_blocks == 0`).
2. **Stage 2 — Per-Handle Mark-Sweep `go_rt` (~200–300 LoC):**
   * Track managed handles in a table + bitset indexed by `handle.to_i32`.
   * Trace roots from TinyGo's `stackObjects` shadow stack + global root table (`gc_globals`), mark reachable handles via `layout` bitmaps (or conservative 8-byte `(word >> 32)` scan), and `mem.free(h)` unmarked handles.
   * Expose `go_rt_gc()` (for `runtime.GC()`) and `go_rt_pin` / `go_rt_unpin` for FFI retention.
3. *(Optional Stage 3)* Evaluate Option 5 (`vm.visit_stack_handles`) to drop TinyGo's shadow-stack pass and measure the mutator speedup.

### Phase 4: End-to-End Validation Suite & Benchmarks
Create `examples/llvm_go/` following the repo's golden-test convention (`.go` + checked-in `.ll` + `.wat` snapshot + `.expected.txt`):

1. **`01_slices_maps_and_gc` (single-module + `go_rt`):**
   * Slices (`append`), strings, `map[string]int32`, `defer`, closures, and cyclic structs.
   * Trigger `runtime.GC()` (or arena reset) and verify reclaimed allocations + `live_blocks=0` via `host::trace_mem_stats`.
2. **`02_go_go_shared_gc` (two Go modules + shared `go_rt`):**
   * Module A allocates a slice/struct and hands it to Module B; Module B triggers `runtime.GC()` while holding references from both modules, verifying live objects survive and unreachable objects are freed across module boundaries.
   * Cross-module Go callback invocation via `call_ref`.
3. **`03_go_rust_c_slice_interop` (Go ↔ Rust ↔ C):**
   * Zero-copy `(handle, off, len)` slice passing from Go `[]int32` to C and Rust modules, verified with `host::trace_handle` (identical handle ID across all 3 languages) and `live_blocks=0`.
4. **Benchmark & size gate (before committing permanently):**
   * Measure `.wasm` binary size and runtime throughput against C and Rust (following [`docs/benchmark-swift-rust-c.md`](benchmark-swift-rust-c.md)) to decide whether Go/TinyGo meets `segmem-vm-01`'s footprint and performance goals.

---

## Toolchain & `llvm2wat` Prototyping Checklist

* [ ] **Install TinyGo** and verify `tinygo build -o foo.ll` LLVM IR output.
* [ ] **Configure `wasm-unknown` / `segmem-wasm32.json` target spec** emitting 32-bit little-endian IR (`p:32:32`) with `-scheduler=none`.
* [ ] **IR reconnaissance:** Compile minimal Go probes (slices, maps, interfaces, closures, `defer`, `//export`, `//go:wasmimport`) and verify `llvm_parser` / `llvm2wat` compatibility.
* [ ] **Stage 1 `go_rt` (Arena / Leaking):** Implement ~50 LoC `go_rt.c` over `mem.alloc`/`mem.free` and run a first Go module end-to-end on `segmem-vm-01`.
* [ ] **Stage 2 `go_rt` (Per-Handle Mark-Sweep):** Wire TinyGo `stackObjects` + `gc_globals` into `go_rt` mark-sweep and verify cycle collection with `live_blocks=0`.
* [ ] **End-to-end validation (`examples/llvm_go/`):** `01_slices_maps_and_gc`, `02_go_go_shared_gc`, and `03_go_rust_c_slice_interop`.
* [ ] **Benchmark vs. C & Rust:** Compare `.wasm` size, allocation throughput, and GC pause overhead before deciding on permanent repo integration.
