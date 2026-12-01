# Running Full Rust `std` on SegMem VM

`segmem-vm-01` supports compiling and running **full standard Rust (`std`)**—without `#![no_std]`—including `Vec`, `String`, `BTreeMap`, `HashMap`, and host I/O, clock, and RNG primitives. Rust code is compiled with standard `rustc --target wasm32-unknown-unknown`, lowered from LLVM IR to SegMem Wasm bytecode (`0x6E` `ptr` + `0xF0` memory opcodes) by `llvm2wat`, and executed in both the computed-goto VM interpreter and the AArch64 baseline `--jit`.

---

## Quick Start: Running `01_std_collections`

The reference example [`examples/llvm_rust_std/01_std_collections/main.rs`](../examples/llvm_rust_std/01_std_collections/main.rs) uses standard `Vec`, `String`, `BTreeMap`, `HashMap`, and the `std_pal` host interface (`write_stdout`, `monotonic_time_ns`).

First, make sure the CLI tools are built:

```bash
make build/llvm2wat build/segmem
```

### 1. From the checked-in `main.ll` (fastest)

```bash
./build/llvm2wat --no-binaryen --emit-wasm \
  examples/llvm_rust_std/01_std_collections/main.ll \
  -o /tmp/std_collections.wasm && \
./build/segmem /tmp/std_collections.wasm
```

Pass `--jit` to run with the AArch64 baseline JIT, or `--mem-stats` to inspect allocation statistics after execution:

```bash
./build/segmem --jit --mem-stats /tmp/std_collections.wasm
```

### 2. Full pipeline starting from `main.rs`

```bash
rustc --target wasm32-unknown-unknown --edition=2021 \
  -C opt-level=2 -C panic=abort -C overflow-checks=off \
  -C llvm-args=-vectorize-loops=false -C llvm-args=-vectorize-slp=false \
  --crate-type=lib --emit=llvm-ir \
  examples/llvm_rust_std/01_std_collections/main.rs \
  -o /tmp/std_collections.ll && \
./build/llvm2wat --no-binaryen --emit-wasm /tmp/std_collections.ll -o /tmp/std_collections.wasm && \
./build/segmem /tmp/std_collections.wasm
```

**Expected output:**

```text
hello from Rust std!
segmem zero-copy
213
```

You can also run the automated test covering this example (both VM and JIT modes) via:

```bash
make test-llvm2wat
```

> [!NOTE]
> **`--no-binaryen` is currently required** when compiling `01_std_collections/main.ll`. Running `./build/segmem examples/llvm_rust_std/01_std_collections/main.ll` directly enables Binaryen optimization on `.ll` inputs by default and currently fails with `CompileError: unknown value type 'nullref'`. The automated test (`testPhase8FullStdAndPal` in [`tests/test_llvm2wat.cpp`](../tests/test_llvm2wat.cpp)) likewise sets `opts.optimizeWithBinaryen = false`.

---

## How It Works Internally

Supporting unmodified Rust `std` without per-module linear memory relies on five layers working together across `llvm2wat` and `Runtime`:

### 1. `wasm32-unknown-unknown` LLVM IR → Segmented `ptr` Lowering

`rustc --target wasm32-unknown-unknown` emits standard 32-bit LLVM IR where pointers and `usize` are 4 bytes (`p:32:32`). `llvm2wat` ([`src/llvm2wat.cpp`](../src/llvm2wat.cpp)) lowers all LLVM `ptr` values directly to SegMem's opaque 32-bit `ptr` value type (`0x6E`) and lowers loads, stores, GEPs, and stack allocations (`alloca`) to SegMem's `0xF0` extension opcodes (`ptr.read_*`, `ptr.write_*`, `ptr.add`, `ptr.frame_alloc`, `ptr.frame_free`).

Because pointers carry segment identity and bounds across module boundaries, Rust values like `&str`, `&[T]`, `Vec<T>`, and `String` can be passed between modules with **zero copying**.

To cover the full IR emitted by `std` collections (`BTreeMap`, `HashMap`, `RawTable`), `llvm2wat` also implements:
- Full `i128` lowering (constants, loads/stores, arithmetic, shifts, comparisons, casts, and on-demand `$__segmem_udivrem128`).
- Rust/LLVM intrinsics used by `core`/`alloc`/`std`: overflow arithmetic (`llvm.smul.with.overflow.*`), saturating ops (`uadd`/`usub`/`sadd`/`ssub.sat`), `scmp`/`ucmp`, `abs`, `bswap`, `bitreverse`, `fshl`/`fshr`, narrow/`i128` `ctlz`/`cttz`/`ctpop`, and float intrinsics (`copysign`, `minnum`/`maxnum`, `minimum`/`maximum`, `round`/`rint`/`nearbyint`, `fma`).
- Scalarized lowering of `<N x T>` SIMD vectors (`splat`, arithmetic, comparisons, `select`, `extractelement`, `insertelement`, `shufflevector`), which `hashbrown` uses for control-byte probing.

### 2. Allocator & Shared `rust_alloc` Integration

- **Direct segmented allocations:** Calls to `__rust_alloc`, `__rust_alloc_zeroed`, `__rust_realloc`, and `__rust_dealloc` are lowered directly to `ptr.alloc`, `ptr.realloc`, and `ptr.free`. Each heap allocation becomes its own flat byte segment in `MemoryStore` with per-allocation bounds and use-after-free checks (in `vaddr` and `packed` modes) or guard-paged TLSF segments (in `mmap` mode).
- **Shared `RawVec` runtime ([`runtime/rust_alloc.wat`](../runtime/rust_alloc.wat)):** `llvm2wat` recognizes `alloc::raw_vec::RawVecInner` growth helpers (`grow_one`, `grow_amortized`, `finish_grow`) and routes them to the built-in `rust_alloc` module, which `segmem` registers automatically (disable with `--no-rust-alloc`).

### 3. Thin Host Platform Abstraction Layer (`std_pal`)

`Runtime::registerStdPalFuncs()` ([`src/runtime.cpp`](../src/runtime.cpp))—auto-registered by the `segmem` CLI ([`src/main.cpp`](../src/main.cpp))—provides a minimal host PAL under the `"std_pal"` import module:

| Export | Signature | Behavior |
| :--- | :--- | :--- |
| `write_stdout` | `(ptr, i32) -> i32` | Reads `len` bytes from `ptr` and writes to host stdout |
| `write_stderr` | `(ptr, i32) -> i32` | Reads `len` bytes from `ptr` and writes to host stderr |
| `fill_random` | `(ptr, i32) -> i32` | Fills `len` bytes at `ptr` using deterministic SplitMix64 (or host `std::random_device` when seeded with `0`) |
| `monotonic_time_ns` | `() -> i64` | Returns `std::chrono::steady_clock` nanoseconds |
| `system_time_ns` | `() -> i64` | Returns `std::chrono::system_clock` nanoseconds |
| `abort` | `() -> ()` | Throws `TrapError("std_pal::abort")` |

Guest Rust code can also import these directly:

```rust
#[link(wasm_import_module = "std_pal")]
extern "C" {
    fn write_stdout(ptr: *const u8, len: u32) -> i32;
    fn monotonic_time_ns() -> i64;
}
```

### 4. `std` Lowering Shims & Single-Threaded Globals

A few `std` internals are bridged directly by `llvm2wat` ([`src/llvm2wat.cpp`](../src/llvm2wat.cpp)):

- **`HashMap` seeding (`hashmap_random_keys`):** Calls to `std::sys::random::*::hashmap_random_keys` are lowered to `std_pal::fill_random(sret, 16)`, automatically adding the `std_pal::fill_random` import only when needed.
- **`hashbrown::raw::Fallibility`:** Calls to `Fallibility::alloc_err` and `Fallibility::capacity_overflow` trap (`unreachable`) for infallible allocations and return an error tuple for fallible ones.
- **Single-threaded `thread_local` globals:** External `thread_local` storage referenced by `std` (such as `std::hash::random::RandomState::new::KEYS`) is zero-initialized as static `ptr.data` segments for single-threaded `wasm32`.

### 5. Shared `std` Shards, Mono-Cache, and Cyclic Linking

To avoid statically duplicating `core`/`alloc`/`std` into every user `.wasm` module:

- **Two-phase cyclic linking ([`src/runtime.cpp`](../src/runtime.cpp)):** `Runtime::instantiateWithResolver` collects transitive dependencies and links them in three phases (allocate instances & publish defined exports → bind cross-module imports & globals → run `(start ...)` in post-order), enabling mutually recursive modules and cross-shard cycles (e.g., `rust_core_str ↔ rust_core_fmt`).
- **Subsystem sharding (`--shard-std-dir` & [`scripts/build_std_shards.sh`](../scripts/build_std_shards.sh)):** Partitions non-internal `core`/`alloc`/`std` definitions into on-demand `.wasm` shards (`rust_core_fmt`, `rust_core_str`, `rust_alloc_string`, etc.). External `core`/`alloc`/`std` declarations are routed to their shard names by default and resolved via `segmem -L <shard_dir>`.
- **Generic specialization cache (`--mono-cache-dir`):** Extracts large cross-crate monomorphizations into shared `mono_<crate>_<hash>.wasm` modules so multiple user modules reuse the same compiled generic code.

---

## Related Documentation

- [Shared Rust Runtime & Phases 5–8 Design](shared-rust-runtime-module.md) — Detailed architecture of `rust_alloc`, cyclic linking, mono-cache extraction, `std` sharding, and `std_pal`.
- [LLVM IR → SegMem WAT Backend](llvm-ir-backend.md) — Complete `llvm2wat` pipeline, CFG lowering, and SegMem Wasm binary format.
- [Targeting `wasm32-unknown-unknown`](targeting-wasm32.md) — 32-bit `ptr` layout and `wasm32` ABI details.
