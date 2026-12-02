# Running Full Rust `std` on SegMem VM *(Experimental — Needs More Work)*

> [!WARNING]
> **Status: Experimental / Needs More Work.** Full Rust `std` support is currently an early prototype and is **not yet at the desired state**. Key gaps still need future work (e.g., cleaner separation of `std`/`alloc`/`core` collections from user modules, fixing Binaryen optimization compatibility so `--no-binaryen` is not required, and broader `std` surface coverage beyond `Vec`/`String`/`BTreeMap`/`HashMap` + `std_pal`).

`segmem-vm-01` has experimental support for compiling and running **standard Rust (`std`)**—without `#![no_std]`—including `Vec`, `String`, `BTreeMap`, `HashMap`, and host I/O, clock, and RNG primitives. Rust code is compiled with standard `rustc --target wasm32-unknown-unknown`, lowered from LLVM IR to SegMem Wasm bytecode (`0x6E` `ptr` + `0xF0` memory opcodes) by `llvm2wat`, and executed in both the computed-goto VM interpreter and the AArch64 baseline `--jit`.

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

## Modules Produced & Runtime Footprint

### Default (single user `.wasm`)

By default, `rustc` monomorphizes Rust generics (`Vec<i32>`, `BTreeMap<&str, i32>`, `HashMap<u32, String>`) directly into `main.ll`, so `llvm2wat` produces **1** user `.wasm` module and `segmem` loads **2** guest modules at runtime (plus **1** native C++ host module):

| Module | Type | Produced on disk? | Size | Role |
| :--- | :--- | :--- | :--- | :--- |
| **`std_collections`** | Guest `.wasm` (or `.wat`) | Yes (by `llvm2wat`) | **17,928 bytes (~17.5 KiB)** `.wasm`<br>*(248,316 bytes / ~242.5 KiB `.wat`)* | `main` plus the monomorphized `Vec`, `String`, `BTreeMap`, and `HashMap` code |
| **`rust_alloc`** *(imported as `rust~vjr`)* | Built-in guest WAT | No (embedded in `segmem`) | **3,710 bytes (~3.6 KiB)** WAT | Shared `RawVec` growth helper (`raw_vec_grow_one`), auto-loaded from [`runtime/rust_alloc.wat`](../runtime/rust_alloc.wat) |
| **`std_pal`** | Native C++ host module | No (built into `Runtime`) | N/A | Host imports (`fill_random`, `write_stdout`, `monotonic_time_ns`) |

### Splitting Generics into Shared Modules (`--mono-cache-dir`)

To extract cross-crate generic instantiations (`alloc`, `hashbrown`, etc.) into separate reusable `.wasm` modules, pass `--mono-cache-dir <dir>` to `llvm2wat` and `-L <dir>` to `segmem`:

```bash
mkdir -p /tmp/mono_cache
./build/llvm2wat --no-binaryen --emit-wasm --mono-cache-dir /tmp/mono_cache \
  examples/llvm_rust_std/01_std_collections/main.ll \
  -o /tmp/mono_cache/main.wasm
./build/segmem -L /tmp/mono_cache /tmp/mono_cache/main.wasm
```

For `01_std_collections`, this produces **5 `.wasm` files** (loaded on demand alongside built-in `rust_alloc` and host `std_pal`):

| File | Size | Contents |
| :--- | ---: | :--- |
| `main.wasm` | **13,172 bytes (~12.9 KiB)** | `main` + inlined `Vec`/`String` code + closure-bearing helpers |
| `mono_hashbrown_WQ9nOuTd.wasm` | **2,164 bytes** | `HashMap<u32, String>::insert` |
| `mono_hashbrown_HpDE2tQr.wasm` | **1,725 bytes** | `HashMap<u32, String>::get` |
| `mono_alloc_TcsTdVwV.wasm` | **825 bytes** | `alloc` / `BTreeMap` specialization |
| `mono_alloc_UiThYdM9.wasm` | **351 bytes** | `alloc` specialization |

Other user modules compiled against the same `--mono-cache-dir` reuse these `mono_*.wasm` modules instead of re-emitting them.

**Why `main.wasm` still keeps ~12.9 KiB with `--mono-cache-dir`:**
- **`rustc -C opt-level=2` inlining:** Small `Vec` and `String` methods are inlined directly into `main()` by LLVM before `llvm2wat` runs.
- **Closure-parameterized generics:** Instantiations containing anonymous closures (`NC...` in Rust v0 mangling, such as `hashbrown::raw::RawTable::reserve_rehash<make_hasher::{closure#0}>` and `LazyStorage::initialize<{closure#0}>`) are kept local because closure types are not shareable across crates.
- **Non-generic `core`/`alloc`/`std` shards (`--shard-std-dir`):** Loaded only when `main.ll` contains external `declare`s into `core`/`alloc`/`std` (e.g., `core::fmt`, `core::str`); `01_std_collections/main.ll` has none, so no `rust_core_*` shards are needed.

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

## Current Gaps & Why More Work Is Needed

While the current prototype proves that `std` collections (`Vec`, `String`, `BTreeMap`, `HashMap`) can execute on SegMem's segmented `ptr` model, three major gaps remain before Rust `std` support reaches the intended state:

1. **`std` / `alloc` code is not cleanly separated from user modules:**
   - By default, a 49-line `main.rs` compiles to **~18 KB** because `rustc` monomorphizes `Vec`, `String`, `BTreeMap`, and `HashMap` directly into `main.ll` (only `raw_vec_grow_one` is split out to `rust_alloc`).
   - Even with `--mono-cache-dir`, `main.wasm` only drops from ~18 KB to ~13 KB because `rustc -C opt-level=2` aggressively inlines `Vec`/`String`/`BTreeMap` into `main()`, and closure-parameterized generics (`RawTable::reserve_rehash<make_hasher::{closure#0}>`, `LazyStorage::initialize`) cannot be extracted across crates.
   - `--shard-std-dir` is not even triggered on `01_std_collections` because `main.ll` contains no external `core`/`alloc`/`std` `declare`s—so the goal of genuinely tiny user modules backed by shared `std` modules is not yet achieved in practice.

2. **Not idiomatic `std` yet (manual FFI instead of a real `std::sys` PAL):**
   - [`01_std_collections/main.rs`](../examples/llvm_rust_std/01_std_collections/main.rs) cannot use `println!()`, `format!()`, or `std::time::Instant::now()`; it manually declares `#[link(wasm_import_module = "std_pal")] extern "C" { fn write_stdout(...); fn monotonic_time_ns(); }`.
   - It must be compiled as `--crate-type=lib` with `#[no_mangle] pub extern "C" fn main() -> i32` rather than a normal binary crate with `fn main()`.
   - Under the hood, `std` bridging currently relies on a few symbol-matching shims in `llvm2wat` (`hashmap_random_keys`, `Fallibility`) rather than a real `std::sys` PAL (e.g., via `-Z build-std` or a custom target) wiring `std::io`, `std::fmt`, `std::time`, `std::env`, etc. to `std_pal`.

3. **Toolchain & Binaryen rough edges:**
   - Running `./build/segmem examples/llvm_rust_std/01_std_collections/main.ll` directly fails with `CompileError: unknown value type 'nullref'` because Binaryen optimization breaks on the lowered WAT, forcing a manual 2-step `llvm2wat --no-binaryen` → `segmem` workflow.
   - `--mono-cache-dir` and `--shard-std-dir` are manual opt-in flags rather than an automatic, cohesive build and runtime workflow.

---

## Related Documentation

- [Shared Rust Runtime & Phases 5–8 Design](shared-rust-runtime-module.md) — Detailed architecture of `rust_alloc`, cyclic linking, mono-cache extraction, `std` sharding, and `std_pal`.
- [LLVM IR → SegMem WAT Backend](llvm-ir-backend.md) — Complete `llvm2wat` pipeline, CFG lowering, and SegMem Wasm binary format.
- [Targeting `wasm32-unknown-unknown`](targeting-wasm32.md) — 32-bit `ptr` layout and `wasm32` ABI details.
