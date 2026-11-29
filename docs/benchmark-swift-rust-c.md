# Language Benchmark: Embedded Swift vs. Rust vs. C on Optrich VM 03

> **Note (Removed / Archived):** Embedded Swift support (`examples/llvm_swift/`, `swift_rt`, and `benchmarks/lang_compare/bench_swift.swift`) was **removed from `optrich-vm-03`** because Swift itself (the toolchain, ARC/CoW runtime overhead, and compiled `.wasm` binary size shown below) is relatively heavy. This benchmark report is kept for historical reference; `make bench-lang` now compares C vs. Rust.

This document compares **compiled Optrich `.wasm` binary size** and **execution performance** (Interpreter and AArch64 Baseline JIT) across **C**, **Rust**, and **Embedded Swift** running the same four workloads on `optrich-vm-03`.

## Benchmark Source & Reproduction

All benchmark sources and the timing harness live in [`benchmarks/lang_compare/`](../benchmarks/lang_compare/):

* **C:** [`benchmarks/lang_compare/bench_c.c`](../benchmarks/lang_compare/bench_c.c) (`clang --target=wasm64-unknown-unknown -O2`)
* **Rust:** [`benchmarks/lang_compare/bench_rs.rs`](../benchmarks/lang_compare/bench_rs.rs) (`no_std + alloc`, `rustc -C opt-level=2 -C panic=abort -C overflow-checks=off`)
* **Embedded Swift:** [`benchmarks/lang_compare/bench_swift.swift`](../benchmarks/lang_compare/bench_swift.swift) (`swiftc -target wasm64-unknown-none-wasm -enable-experimental-feature Embedded -wmo -O` and `-Osize`, both standalone and linked against shared [`examples/llvm_swift/swift_rt.c`](../examples/llvm_swift/swift_rt.c))
* **Runner & C++ Harness:** [`benchmarks/lang_compare/run.sh`](../benchmarks/lang_compare/run.sh), [`benchmarks/lang_compare/bench_lang.cpp`](../benchmarks/lang_compare/bench_lang.cpp)

Reproduce with:
```bash
make bench-lang
```

*(All modules are lowered through `./build/llvm2wat --emit-wasm` with the default Binaryen `-O3` optimization bridge enabled. Every benchmark verifies identical return values across all languages and asserts `0` leaked heap blocks via `MemoryStore::stats().liveBlocks`.)*

---

## Workloads

1. **`collatz(5000)`** *(result: `387968`)* — Pure scalar integer ALU & tight branching loop (total Collatz steps for `1..5000`, zero heap allocations).
2. **`sieve(10000)`** *(result: `1229`)* — Sieve of Eratosthenes on a heap-allocated byte array of size `10001`, counting primes up to `10000`.
3. **`vec_sort(1000)`** *(result: `-283212896`)* — Dynamic array growth (`Array<Int32>` / `Vec<i32>` / `malloc`+`realloc`) of `1000` LCG pseudo-random `int32`s, identical in-place heapsort, and weighted checksum.
4. **`tree(depth=10)`** *(result: `2096128`)* — Heap allocation of a 2,047-node binary tree (`final class Node` with ARC in Swift, `Box<Node>` in Rust, `malloc`/`free` struct in C), recursive sum, and full deterministic deallocation.

---

## 1. Compiled Optrich `.wasm` Binary Size

Measured on Linux `aarch64` with `swift-6.2-RELEASE`, `rustc`, `clang`, and `llvm2wat` (Binaryen `-O3`):

| Module (all 4 benchmarks combined) | `.wasm` Size | Relative to C |
| :--- | ---: | ---: |
| **C** (`-O2`) | **1,582 B** (1.5 KB) | 1.00× |
| **Rust** (`no_std + alloc`, `-C opt-level=2`) | **2,094 B** (2.0 KB) | 1.32× |
| **Embedded Swift (`-Osize`, shared `swift_rt`)** | **8,719 B** (8.5 KB) | 5.51× |
| **Embedded Swift (`-Osize`, standalone)** | **9,161 B** (8.9 KB) | 5.79× |
| **Embedded Swift (`-O`, shared `swift_rt`)** | **9,849 B** (9.6 KB) | 6.23× |
| **Embedded Swift (`-O`, standalone)** | **10,980 B** (10.7 KB) | 6.94× |
| *Shared `swift_rt.wasm` (amortized across Swift modules)* | *1,370 B* (1.3 KB) | — |

---

## 2. Execution Performance (ms, lower is better)

### Interpreter (`collatz`: 20 iters; `sieve`/`vec_sort`/`tree`: 50 iters)

| Benchmark | C | Rust | Swift (standalone) | Swift (shared `swift_rt`) | Swift (`rt`) vs. C |
| :--- | ---: | ---: | ---: | ---: | ---: |
| `collatz(5000)` | 1,221.16 ms | 1,111.35 ms | 1,102.61 ms | **1,096.93 ms** | **0.90×** |
| `sieve(10000)` | 378.97 ms | **328.00 ms** | 469.78 ms | 392.70 ms | 1.04× |
| `vec_sort(1000)` | **533.62 ms** | 694.16 ms | 753.08 ms | 726.02 ms | 1.36× |
| `tree(depth=10)` | 310.11 ms | **298.09 ms** | 1,075.96 ms | 972.24 ms | 3.14× |

### AArch64 Baseline JIT (`collatz`: 100 iters; `sieve`/`vec_sort`/`tree`: 200 iters)

| Benchmark | C | Rust | Swift (standalone) | Swift (shared `swift_rt`) | Swift (`rt`) vs. C |
| :--- | ---: | ---: | ---: | ---: | ---: |
| `collatz(5000)` | **647.03 ms** | 653.07 ms | 654.86 ms | 656.30 ms | **1.01×** |
| `sieve(10000)` | **97.21 ms** | 98.76 ms | 142.81 ms | 141.76 ms | 1.46× |
| `vec_sort(1000)` | **307.61 ms** | 388.98 ms | 948.60 ms | 912.14 ms | 2.97× |
| `tree(depth=10)` | 435.16 ms | **420.86 ms** | 1,006.17 ms | 888.34 ms | 2.04× |

---

## Key Takeaways

* **Scalar compute parity:** On tight integer loops (`collatz`), Embedded Swift matches C and Rust within ~1% on the AArch64 baseline JIT and slightly outperforms C on the interpreter.
* **Array bounds & CoW checks (`sieve`, `vec_sort`):** Swift's `Array` performs per-index bounds checks and Copy-on-Write uniqueness checks (`swift_isUniquelyReferenced_nonNull_native`), costing ~1.04–1.36× on the interpreter and ~1.46–2.97× on the JIT relative to unchecked C pointers (with Rust `Vec` at ~1.26× on `vec_sort`).
* **ARC overhead (`tree`):** Per-node ARC `retain`/`release` and `call_ref` destructor dispatch makes heavy short-lived object churn ~2.0× slower than C/Rust `malloc`/`Box` on JIT (~3.1× on interpreter), in exchange for automatic memory management and deterministic `deinit`.
* **Shared `swift_rt` improves both size and speed:** Linking the 1.37 KB C `swift_rt.wasm` trims ~1.1 KB off each Swift module and speeds up allocation-heavy workloads (`sieve`, `tree`) by ~10–16% vs. Swift's inline embedded runtime.
