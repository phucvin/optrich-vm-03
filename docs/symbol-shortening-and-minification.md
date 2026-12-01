# Symbol Shortening & Whole-Graph Minification

`segmem-vm-01` compiles multi-module Rust, C, and C++ programs into `.wat` and `.wasm` artifacts that compose at runtime. Because compilers emit long mangled symbol names (e.g. 45–115 byte Rust v0 `_RNv...` identifiers) into Wasm import and export tables, `segmem-vm-01` provides **two complementary mechanisms**:

1. **Stateless Symbol Shortening (enabled by default in `llvm2wat`)** — designed for **dynamic runtime composition**, where modules are compiled, distributed, and upgraded independently with zero build-time coordination.
2. **Whole-Graph Minification (`--minify-dir`)** — designed for **closed-world bundles**, where all modules are known at build time and maximum size reduction is desired.

Implementation: [`include/segmem/minify.hpp`](../include/segmem/minify.hpp), [`src/minify.cpp`](../src/minify.cpp), [`src/llvm2wat.cpp`](../src/llvm2wat.cpp), [`src/llvm2wat_main.cpp`](../src/llvm2wat_main.cpp), [`src/runtime.cpp`](../src/runtime.cpp).

---

## 1. Stateless Symbol Shortening (Default)

### Format & Defaults
Any symbol name longer than `maxLen` (default **8**) is deterministically rewritten to:

```text
<leaf>~<base62_hash>
```

* **Default parameters:** `maxLen = 8`, `hashLen = 3` (up to 4-char human-readable leaf + `~` + 3-char base-62 hash).
* **Short names unchanged:** Names with length `<= maxLen` (and containing no `~`) such as `main`, `add`, `trap_oob`, `signals`, `pricing` are returned as-is.
* **Collision separation:** Because unshortened names do not contain `~`, a shortened identifier can never collide with an unshortened short name.
* **Hash space:** 3 base-62 characters provide $62^3 = 238{,}328$ buckets **per leaf prefix**, computed with FNV-1a 64-bit followed by a SplitMix64 finalizer over the full original symbol string.

### Examples (`maxLen=8, hashLen=3`)

| Original Symbol | Extracted Leaf | Shortened |
| :--- | :--- | :--- |
| `_RNvCs9fI7AFi5XNT_7signals15alloc_memo_slot` | `alloc_memo_slot` | `allo~gcQ` |
| `_RNvCs9fI7AFi5XNT_7signals12alloc_signal` | `alloc_signal` | `allo~H94` |
| `_RNvMCshRt2DG9pIpg_7pricingNtB2_12PricingModel3new` | `new` | `new~n9D` |
| `_RNvMs6_...9drop_slowCsapUEd6f1toS_4main` | `drop_slow` | `drop~kGi` |
| `trace_str` | `trace_str` | `trac~GHI` |
| `trap_double_free` | `trap_double_free` | `trap~dfo` |
| `main` / `trap_oob` | *(already `<= 8`)* | `main` / `trap_oob` |

### Leaf Extraction (`extractSymbolLeaf`)
* **Rust v0 (`_R...`):** Scans length-prefixed `<len><ident>` segments while skipping crate root disambiguators (`Cs<base62>_<len><crate>`) and backref/disambiguator tags (`B..._`, `s..._`), returning the last item/method segment.
* **Itanium C++ / Rust legacy (`_Z...`):** Scans length-prefixed `<len><ident>` segments (ignoring trailing `17h<16hex>` Rust legacy hashes) and returns the last segment.
* **Plain / qualified names:** Takes the final component after `::` or `.`, strips leading `_`, truncates to `maxLen - hashLen - 1` identifier characters, and trims any trailing `_`.

### Compile-Time Collision Check
Both `Llvm2WatCompiler` (`src/llvm2wat.cpp`) and `shortenWatModule` / `shortenCompiledModule` (`src/minify.cpp`) track all emitted exports within a module and immediately throw `CompileError` if two distinct exports ever map to the same shortened name. If a very large module needs extra headroom, increase `--hash-len` (e.g., `--max-sym-len 10 --hash-len 4` for 14.7M buckets per leaf).

### Transparent `Runtime` & CLI Fallback
Because all symbols `> 8` chars (including plain C/`#[no_mangle]` exports and `"host"` imports) are shortened by default, `Runtime` ([`src/runtime.cpp`](../src/runtime.cpp)) and the CLI ([`src/main.cpp`](../src/main.cpp)) handle full-name interop transparently:

* **Alias registration (`registerLinkedAliases`):** Every `Runtime::registerHostFunc` and guest module export in `Runtime::instantiate` is indexed under both its exact `(mod, field)` and its shortened alias(es).
* **Fallback lookup (`findLinkedFunc`, `exportedFuncRef`, `getGlobal`, CLI):** Exact lookup runs first; on a miss, `Runtime` and `segmem` automatically fall back to `shortenIdentifier(name)`.

This makes all four interop patterns work with zero changes to host code, tests, or hand-written `.wat` files:
1. **Compiled `.ll`/`.wasm` ↔ Compiled `.ll`/`.wasm`:** Exact match on shortened names.
2. **Hand-written `.wat` ↔ Compiled `.ll`/`.wasm`:** Both directions link seamlessly via exact + shortened aliases.
3. **Host C++ / CLI `invoke("trap_double_free")`:** Resolves to `"trap~dfo"` automatically.
4. **Built-in namespaces (`host` and `rust_alloc`):** `Runtime` automatically registers default stateless shortened aliases (`maxLen=8, hashLen=3`) for both `host` functions (e.g., `("host", "trace_str")` and `("host", "trac~GHI")`) and built-in `rust_alloc` exports (auto-loading `rust_alloc` whether imported as `"rust_alloc"` or its shortened form).

### Why Module Names Stay Unshortened by Default
`llvm2wat` does **not** shorten module names during normal compilation because:
1. **`segmem` resolves dependencies by filename** (`<depName>.wasm` / `<depName>.wat`), so keeping module names 1:1 with filenames (`signals.wasm`, `plugin_add.wasm`) preserves zero-config dynamic loading.
2. **Hashing a module's export list into its module name** would break backwards-compatible runtime upgrades (adding one new export to a library would invalidate all already-compiled callers).

Module-name shortening is still available explicitly via `--shorten-dir` and `--minify-dir` when producing self-contained output directories.

---

## 2. Whole-Graph Minification (`--minify-dir`)

When all modules in an application are bundled together at build time, `minifyWatGraph` / `minifyCompiledGraph` performs **collision-safe sequential renaming** across the entire module graph:

1. **Compact ID generator (`encodeCompactId`):** Deterministic sequence `a..z`, `A..Z`, `a0..a9`, `aa..` (first char in `[a-zA-Z]`, rest in `[0-9a-zA-Z]`).
2. **Phase 1 — Module names:** Reserves `preserveModules` (default `{"host", "rust_alloc"}`) and `entryModule` (e.g. `"main"`), sorts all graph module names lexicographically, and assigns each non-preserved module the next unused compact ID.
3. **Phase 2 — Per-module exports:** For each module, reserves `preserveExports` (default `{"main"}`, scoped to `entryModule` if set), sorts exported names, and assigns the next unused compact ID.
4. **Phase 3 — In-place rewrite:** Updates each module's own name, its exports, and every in-graph import `(module, field)`. External/host imports are left untouched.

Because preserved names are reserved before assigning IDs, collisions are impossible even if a module already has a preserved export literally named `"a"`.

> **Note on `host` and `rust_alloc` in whole-graph minification:** Because `host` (C++ host functions) and external `rust_alloc` (auto-loaded by `Runtime`) live outside the minified module graph, whole-graph minification cannot assign them arbitrary sequential IDs (`"a"`, `"b"`) without breaking runtime linking. To shrink them in minified bundles:
> - **Bundled `rust_alloc`:** Include `runtime/rust_alloc.wat` inside the graph passed to `minifyWatGraph` and remove `"rust_alloc"` from `preserveModules` so it is minified to 1-byte IDs alongside user modules.
> - **External `host` / `rust_alloc`:** Either pass the `MinifyMap` (or a fixed compact built-in alias table) into `Runtime`, or apply stateless shortening (`shortenWatModule`) to external `host` / `rust_alloc` imports.

---

## 3. CLI & C++ API Reference

### `llvm2wat` CLI

```bash
# Default: stateless symbol shortening enabled (maxLen=8, hashLen=3)
./build/llvm2wat input.ll -L dep_dir -b -o out.wasm

# Customize length / hash width, or disable shortening
./build/llvm2wat input.ll --max-sym-len 10 --hash-len 4 -o out.wat
./build/llvm2wat input.ll --no-shorten-symbols -o out.wat

# Batch-shorten a directory of .ll/.bc modules (also shortens module filenames > maxLen)
./build/llvm2wat --shorten-dir examples/llvm_rust/16_reactive_signals -o out_dir

# Whole-graph minification of a closed bundle (renames modules & symbols to a, b, c, ...)
./build/llvm2wat --minify-dir examples/llvm_rust/16_reactive_signals -o out_dir \
  [--entry main] [--preserve-export custom_entry]

# Run output directly (segmem auto-resolves sibling .wasm files)
./build/segmem out_dir/main.wasm
```

### C++ API
* **Single-file compilation (`include/segmem/llvm2wat.hpp`):**
  * `Llvm2WatOptions::{shortenSymbols, maxSymbolLen, symbolHashLen}` (defaults: `true`, `8`, `3`).
* **Stateless shortening (`include/segmem/minify.hpp`):**
  * `extractSymbolLeaf(name)`
  * `shortenIdentifier(name, maxLen = 8, hashLen = 3)`
  * `shortenWatModule(mod, modName, ShortenOptions)`
  * `shortenCompiledModule(mod, modName, ShortenOptions)`
* **Whole-graph minification (`include/segmem/minify.hpp`):**
  * `encodeCompactId(index)`
  * `minifyWatGraph(graph, MinifyOptions)` → `MinifyMap`
  * `minifyCompiledGraph(graph, MinifyOptions)` → `MinifyMap`

---

## 4. Comparison

| Property | Stateless Shortening (Default) | Whole-Graph Minification (`--minify-dir`) |
| :--- | :--- | :--- |
| **Dynamic runtime composition** | Yes (zero coordination) | No (requires full graph at build time) |
| **Independent module upgrades** | Yes | No (IDs shift if exports change) |
| **Symbol length** | `<= 8` chars (`allo~gcQ`) | 1–2 chars (`a`, `b`, `c`) |
| **Readable hints in `.wat` / errors** | Yes (`leaf~hash`) | No (requires `MinifyMap`) |
| **Host & hand-written `.wat` interop** | Transparent via `Runtime` fallback | Preserves `host` + `preserveExports` |
| **Size savings (`16_reactive_signals`)** | ~13% `.wasm` reduction | ~14–15% `.wasm` reduction |
