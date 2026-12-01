#include "segmem/llvm2wat.hpp"
#include "segmem/llvm_parser.hpp"
#include "segmem/minify.hpp"
#include "segmem/runtime.hpp"
#include "segmem/wasm_binary.hpp"

#include <algorithm>
#include <atomic>
#include <cassert>
#include <filesystem>
#include <fstream>
#include <functional>
#include <iostream>
#include <mutex>
#include <sstream>
#include <string>
#include <thread>
#include <vector>

namespace fs = std::filesystem;
using namespace segmem;

static std::string readText(const fs::path& p) {
    std::ifstream in(p);
    if (!in) throw std::runtime_error("cannot open " + p.string());
    std::ostringstream ss;
    ss << in.rdbuf();
    return ss.str();
}

static void formatTypedValue(std::ostream& out, const TypedValue& tv) {
    switch (tv.type) {
        case ValType::I32:     out << tv.val.i32; break;
        case ValType::I64:     out << tv.val.i64; break;
        case ValType::F32:     out << tv.val.f32; break;
        case ValType::F64:     out << tv.val.f64; break;
        case ValType::Ptr:     out << "ptr(" << (tv.val.u64 >> 32) << "+" << static_cast<uint32_t>(tv.val.u64) << ")"; break;
        case ValType::FuncRef: out << "funcref(" << tv.val.funcref << ")"; break;
    }
}

static std::atomic<int> g_failures{0};
static std::mutex g_ioMutex;
static bool g_regenWat = false;
static bool g_regenExpected = false;
static bool g_emitWasmOnly = false;
static bool g_useJit = false;

static void writeWasmFile(const fs::path& llPath, const std::vector<uint8_t>& wasm) {
    fs::path wasmPath = llPath;
    wasmPath.replace_extension(".wasm");
    std::ofstream out(wasmPath, std::ios::binary);
    if (!out) throw std::runtime_error("cannot write " + wasmPath.string());
    out.write(reinterpret_cast<const char*>(wasm.data()), static_cast<std::streamsize>(wasm.size()));
}

static void checkOrRegenWatSnapshot(const fs::path& llPath, const std::string& wat) {
    fs::path watPath = llPath;
    watPath.replace_extension(".wat");
    if (g_regenWat) {
        bool needWrite = !fs::exists(watPath) || readText(watPath) != wat;
        if (needWrite) {
            std::ofstream out(watPath, std::ios::binary);
            if (!out) throw std::runtime_error("cannot write " + watPath.string());
            out << wat;
            std::lock_guard<std::mutex> lk(g_ioMutex);
            std::cout << "REGEN " << watPath.string() << "\n";
        }
        return;
    }
    if (!fs::exists(watPath)) {
        std::lock_guard<std::mutex> lk(g_ioMutex);
        std::cerr << "FAIL missing WAT snapshot: " << watPath.string()
                  << " (run 'make regen-wat')\n";
        ++g_failures;
        return;
    }
    std::string onDisk = readText(watPath);
    if (onDisk != wat) {
        std::lock_guard<std::mutex> lk(g_ioMutex);
        std::cerr << "FAIL stale WAT snapshot: " << watPath.string()
                  << " differs from current llvm2wat output (run 'make regen-wat')\n";
        ++g_failures;
    }
}

// Normalizes runtime-assigned handle IDs (h=N -> h#<order>) so we strictly verify:
//   - exact values, strings, and full 7-field trace_mem_stats on every trace line
//   - exact same-handle identity across modules (h#1 == h#1) and exact off/len
static std::string normalizeGolden(const std::string& text) {
    std::istringstream in(text);
    std::ostringstream out;
    std::string line;
    std::unordered_map<std::string, int> handleMap;
    int nextHandle = 1;

    while (std::getline(in, line)) {
        // Normalize "h=<digits>"
        size_t hp = line.find("h=");
        if (hp != std::string::npos) {
            size_t end = hp + 2;
            while (end < line.size() && std::isdigit(static_cast<unsigned char>(line[end]))) ++end;
            if (end > hp + 2) {
                std::string rawId = line.substr(hp + 2, end - (hp + 2));
                auto [it, inserted] = handleMap.emplace(rawId, nextHandle);
                if (inserted) ++nextHandle;
                line.replace(hp + 2, end - (hp + 2), "#" + std::to_string(it->second));
            }
        }
        out << line << "\n";
    }
    return out.str();
}

static void runSingleLl(const fs::path& llPath) {
    std::string fname = llPath.filename().string();
    std::string stem = fname.substr(0, fname.size() - 3); // strip ".ll"
    fs::path expPath = llPath.parent_path() / (stem + ".expected.txt");
    if (!fs::exists(expPath)) return;

    std::string expected = readText(expPath);
    std::string irText = readText(llPath);
    Llvm2WatOptions opts;
    if (g_emitWasmOnly) {
        writeWasmFile(llPath, compileLlvmIrTextToWasm(irText, opts));
        return;
    }
    std::string wat = compileLlvmIrTextToWat(irText, opts);
    checkOrRegenWatSnapshot(llPath, wat);

    for (bool useWasmBin : {false, true}) {
        std::ostringstream out;
        Runtime rt;
        rt.setJitEnabled(g_useJit);
        rt.registerHostFuncs(out);

        LinkedInstance& inst = useWasmBin
            ? rt.instantiate("__main__", compileWasmBinary(encodeWatToWasm(wat)))
            : rt.instantiateWat("__main__", wat);
        auto res = inst.invoke("main");
        out << "return:";
        for (const auto& tv : res) {
            out << " ";
            formatTypedValue(out, tv);
        }
        out << "\n";

        std::string actual = out.str();
        if (g_regenExpected && !useWasmBin) {
            if (normalizeGolden(actual) != normalizeGolden(expected)) {
                std::ofstream eout(expPath, std::ios::binary);
                if (!eout) throw std::runtime_error("cannot write " + expPath.string());
                eout << actual;
                expected = actual;
                std::cout << "REGEN " << expPath.string() << "\n";
            }
        }
        if (normalizeGolden(actual) != normalizeGolden(expected)) {
            std::lock_guard<std::mutex> lk(g_ioMutex);
            std::cerr << "FAIL llvm2wat" << (useWasmBin ? " [wasm-bin] " : " ") << llPath
                      << ":\n--- expected ---\n" << expected
                      << "--- actual ---\n" << actual;
            ++g_failures;
            return;
        }
    }
    {
        std::lock_guard<std::mutex> lk(g_ioMutex);
        std::cout << "PASS llvm2wat (wat + wasm-bin) " << llPath.string() << "\n";
    }
}

static void runMultiLl(const fs::path& dir) {
    fs::path mainLlPath = dir / "main.ll";
    fs::path expPath    = dir / "expected.txt";
    if (!fs::exists(mainLlPath) || !fs::exists(expPath)) return;

    std::string expected = readText(expPath);

    // Pass 1: parse all sibling *.ll files in the directory and index their exported symbols.
    std::vector<fs::path> llFiles;
    for (const auto& e : fs::directory_iterator(dir)) {
        if (e.is_regular_file() && e.path().extension() == ".ll") {
            llFiles.push_back(e.path());
        }
    }
    std::sort(llFiles.begin(), llFiles.end());

    std::unordered_map<std::string, LlvmModule> parsedMods;
    std::unordered_map<std::string, fs::path> modPaths;
    Llvm2WatOptions opts;
    for (const auto& p : llFiles) {
        std::string stem = p.stem().string();
        LlvmModule parsed = parseLlvmIr(readText(p));
        if (stem != "main") {
            registerModuleExports(parsed, stem, opts.importMap);
        }
        modPaths[stem] = p;
        parsedMods.emplace(std::move(stem), std::move(parsed));
    }

    const LlvmModule& mainMod = parsedMods.at("main");
    Llvm2WatOptions mainOpts = opts;
    mainOpts.moduleName = "main";
    if (g_emitWasmOnly) {
        std::ostringstream sink;
        Runtime rt;
        rt.setJitEnabled(g_useJit);
        rt.registerHostFuncs(sink);
        auto resolver = [&](std::string_view depName) -> CompiledModule {
            std::string key(depName);
            Llvm2WatOptions depOpts = opts;
            depOpts.moduleName = key;
            auto bytes = compileLlvmToWasm(parsedMods.at(key), depOpts);
            writeWasmFile(modPaths.at(key), bytes);
            return compileWasmBinary(bytes);
        };
        auto mainBytes = compileLlvmToWasm(mainMod, mainOpts);
        writeWasmFile(mainLlPath, mainBytes);
        rt.instantiateWithResolver("__main__", compileWasmBinary(mainBytes), resolver);
        return;
    }

    // Pass 2: verify both WAT text (with checked-in .wat snapshots) and SegMem Wasm binary pipelines.
    std::string mainWat = compileLlvmToWat(mainMod, mainOpts);
    checkOrRegenWatSnapshot(mainLlPath, mainWat);
    std::unordered_map<std::string, std::string> depWats;

    for (bool useWasmBin : {false, true}) {
        std::ostringstream out;
        Runtime rt;
        rt.setJitEnabled(g_useJit);
        rt.registerHostFuncs(out);

        auto resolver = [&](std::string_view depName) -> CompiledModule {
            std::string key(depName);
            auto it = depWats.find(key);
            if (it == depWats.end()) {
                Llvm2WatOptions depOpts = opts;
                depOpts.moduleName = key;
                std::string dw = compileLlvmToWat(parsedMods.at(key), depOpts);
                checkOrRegenWatSnapshot(modPaths.at(key), dw);
                it = depWats.emplace(key, std::move(dw)).first;
            }
            return useWasmBin ? compileWasmBinary(encodeWatToWasm(it->second))
                              : compileWat(it->second);
        };

        auto& mainInst = useWasmBin
            ? rt.instantiateWithResolver("__main__", compileWasmBinary(encodeWatToWasm(mainWat)), resolver)
            : rt.instantiateWithResolver("__main__", compileWat(mainWat), resolver);
        auto res = mainInst.invoke("main");
        out << "return:";
        for (const auto& tv : res) {
            out << " ";
            formatTypedValue(out, tv);
        }
        out << "\n";

        std::string actual = out.str();
        if (g_regenExpected && !useWasmBin) {
            if (normalizeGolden(actual) != normalizeGolden(expected)) {
                std::ofstream eout(expPath, std::ios::binary);
                if (!eout) throw std::runtime_error("cannot write " + expPath.string());
                eout << actual;
                expected = actual;
                std::cout << "REGEN " << expPath.string() << "\n";
            }
        }
        if (normalizeGolden(actual) != normalizeGolden(expected)) {
            std::lock_guard<std::mutex> lk(g_ioMutex);
            std::cerr << "FAIL llvm2wat" << (useWasmBin ? " [wasm-bin] " : " ") << dir
                      << ":\n--- expected ---\n" << expected
                      << "--- actual ---\n" << actual;
            ++g_failures;
            return;
        }
    }
    {
        std::lock_guard<std::mutex> lk(g_ioMutex);
        std::cout << "PASS llvm2wat (wat + wasm-bin) " << dir.string() << "\n";
    }
}

static void runTrapSuite(const fs::path& dir) {
    fs::path trapsLl = dir / "traps.ll";
    if (!fs::exists(trapsLl)) return;

    Llvm2WatOptions trapOpts;
    if (g_emitWasmOnly) {
        writeWasmFile(trapsLl, compileLlvmIrTextToWasm(readText(trapsLl), trapOpts));
        return;
    }
    std::string wat = compileLlvmIrTextToWat(readText(trapsLl), trapOpts);
    checkOrRegenWatSnapshot(trapsLl, wat);

    struct TrapCase {
        const char* fnName;
        const char* expFile;
    };
    const TrapCase cases[] = {
        {"trap_oob",            "01_oob_slice.trap.expected.txt"},
        {"trap_forged_handle",  "02_forged_handle.trap.expected.txt"},
        {"trap_forged_funcref", "03_forged_funcref.trap.expected.txt"},
        {"trap_double_free",    "04_double_free.trap.expected.txt"},
    };

    for (const auto& tc : cases) {
        std::string expected = readText(dir / tc.expFile);
        Runtime rt;
        rt.setJitEnabled(g_useJit);
        std::ostringstream out;
        rt.registerHostFuncs(out);

        auto& inst = rt.instantiateWat("__traps__", wat);
        bool trapped = false;
        std::string trapMsg;
        try {
            inst.invoke(tc.fnName);
        } catch (const TrapError& e) {
            trapped = true;
            trapMsg = std::string("TrapError: ") + e.what() + "\n";
        }
        if (!trapped) {
            std::lock_guard<std::mutex> lk(g_ioMutex);
            std::cerr << "FAIL llvm2wat " << tc.fnName << ": expected TrapError\n";
            ++g_failures;
            continue;
        }
        if (trapMsg != expected) {
            std::lock_guard<std::mutex> lk(g_ioMutex);
            std::cerr << "FAIL llvm2wat " << tc.fnName << ":\n--- expected ---\n" << expected
                      << "--- actual ---\n" << trapMsg;
            ++g_failures;
            continue;
        }
        {
            std::lock_guard<std::mutex> lk(g_ioMutex);
            std::cout << "PASS llvm2wat " << (dir / tc.expFile).string() << " (trap)\n";
        }
    }
}

static void collectSuiteTasks(const fs::path& root, std::vector<std::function<void()>>& tasks) {
    if (!fs::exists(root)) return;
    std::vector<fs::path> entries;
    for (const auto& e : fs::directory_iterator(root)) {
        entries.push_back(e.path());
    }
    std::sort(entries.begin(), entries.end());

    for (const auto& p : entries) {
        if (fs::is_regular_file(p) && p.filename().string().ends_with(".ll")) {
            tasks.push_back([p]() { runSingleLl(p); });
        } else if (fs::is_directory(p)) {
            if (fs::exists(p / "main.ll") && fs::exists(p / "expected.txt")) {
                tasks.push_back([p]() { runMultiLl(p); });
            } else if (fs::exists(p / "traps.ll")) {
                tasks.push_back([p]() { runTrapSuite(p); });
            } else {
                std::vector<fs::path> sub;
                for (const auto& se : fs::directory_iterator(p)) sub.push_back(se.path());
                std::sort(sub.begin(), sub.end());
                for (const auto& sp : sub) {
                    if (fs::is_regular_file(sp) && sp.filename().string().ends_with(".ll")) {
                        tasks.push_back([sp]() { runSingleLl(sp); });
                    }
                }
            }
        }
    }
}

static void testLlvmBitcodeSupport() {
    // 1. Magic detection
    const uint8_t rawMagic[4]  = {0x42, 0x43, 0xC0, 0xDE};
    const uint8_t wrapMagic[4] = {0xDE, 0xC0, 0x17, 0x0B};
    const uint8_t wasmMagic[4] = {0x00, 0x61, 0x73, 0x6D};
    if (!isLlvmBitcode(rawMagic, 4) || !isLlvmBitcode(wrapMagic, 4) ||
        isLlvmBitcode(wasmMagic, 4) || isLlvmBitcode("define i32 @f()")) {
        std::cerr << "FAIL llvm2wat bitcode magic detection\n";
        ++g_failures;
        return;
    }

    // 2. Malformed bitcode throws CompileError cleanly
    {
        std::string badBc(reinterpret_cast<const char*>(rawMagic), 4);
        badBc.append("\xFF\xFF\xFF\xFF", 4);
        bool caught = false;
        try {
            (void)parseLlvmIr(badBc);
        } catch (const CompileError&) {
            caught = true;
        }
        if (!caught) {
            std::cerr << "FAIL llvm2wat malformed bitcode did not throw CompileError\n";
            ++g_failures;
            return;
        }
    }

    // 3. End-to-end C -> .bc -> compileLlvmIrTextToModule + Rust main.ll interop
    fs::path bcPath = fs::temp_directory_path() / "segmem_test_scale.bc";
    std::string cmd =
        "clang --target=wasm64-unknown-unknown -O2 -fno-vectorize -fno-slp-vectorize "
        "-c -emit-llvm examples/llvm_multilang/01_rust_c_slice_interop/scale.c -o " +
        bcPath.string() + " >/dev/null 2>&1";
    int rc = std::system(cmd.c_str());
    if (rc != 0) {
        std::cerr << "FAIL llvm2wat bitcode test: clang -c -emit-llvm failed (rc=" << rc << ")\n";
        ++g_failures;
        return;
    }

    std::ifstream in(bcPath, std::ios::binary);
    std::ostringstream ss;
    ss << in.rdbuf();
    std::string bcBytes = ss.str();
    fs::remove(bcPath);

    if (!isLlvmBitcode(bcBytes)) {
        std::cerr << "FAIL llvm2wat bitcode test: clang output did not have bitcode magic\n";
        ++g_failures;
        return;
    }

    Llvm2WatOptions opts;
    LlvmModule scaleMod = parseLlvmIr(bcBytes);
    registerModuleExports(scaleMod, "scale", opts.importMap);
    CompiledModule scaleCompiled = compileLlvmToModule(scaleMod, opts);

    std::string mainIr = readText("examples/llvm_multilang/01_rust_c_slice_interop/main.ll");
    CompiledModule mainCompiled = compileLlvmIrTextToModule(mainIr, opts);

    std::ostringstream out;
    Runtime rt;
    rt.setJitEnabled(g_useJit);
    rt.registerHostFuncs(out);
    rt.instantiate("scale", std::move(scaleCompiled));
    auto& mainInst = rt.instantiate("__main__", std::move(mainCompiled));
    auto res = mainInst.invoke("main");
    out << "return:";
    for (const auto& tv : res) {
        out << " ";
        formatTypedValue(out, tv);
    }
    out << "\n";

    std::string expected = readText("examples/llvm_multilang/01_rust_c_slice_interop/expected.txt");
    if (normalizeGolden(out.str()) != normalizeGolden(expected)) {
        std::cerr << "FAIL llvm2wat bitcode interop:\n--- expected ---\n" << expected
                  << "--- actual ---\n" << out.str();
        ++g_failures;
        return;
    }
    std::cout << "PASS llvm2wat bitcode (.bc) magic, error handling, and Rust+C interop\n";
}

// Standalone `--crate-type=lib` test: un-pre-sized `Vec::new()` + repeated `Vec::push()`
// calling external `declare`s of `alloc::raw_vec::RawVecInner::grow_one` and
// `alloc::raw_vec::RawVecInner::grow_amortized`, plus verifying `core`/`alloc`
// internalization removes accidental exports.
static void testSharedRustRuntimeStandaloneVecPush() {
    const std::string ir = R"(
target datalayout = "e-m:e-p:64:64-i64:64-n32:64-S128"
target triple = "wasm64-unknown-unknown"

declare dso_local void @_RNvMs8_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner8grow_one(ptr, i64, i64)
declare dso_local { i64, i64 } @_RNvMs8_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner14grow_amortized(ptr, i64, i64, i64, i64)
declare dso_local void @_RNvCsdYfpy0cm6B4_7___rustc14___rust_dealloc(ptr, i64, i64)
declare dso_local void @_RNvNtCs1kk4FBGAjRi_5alloc7raw_vec12handle_error(i64, i64)

; Accidental rlib core helper export that must be internalized by --internalize-std
define dso_local i32 @_RNvNtCsdYfpy0cm6B4_4core3num10helper_add(i32 %a, i32 %b) {
entry:
  %r = add i32 %a, %b
  ret i32 %r
}

; Un-pre-sized Vec<i32>::new() + push 0..n-1 (growing 0 -> 4 -> 8 -> 16 -> 32), then reserve +10, sum & free.
define dso_local i32 @push_and_sum(i32 %n) {
entry:
  %rv = alloca [16 x i8], align 8
  store i64 0, ptr %rv, align 8
  %ptr_slot = getelementptr inbounds i8, ptr %rv, i64 8
  store ptr null, ptr %ptr_slot, align 8
  br label %loop

loop:
  %i = phi i32 [ 0, %entry ], [ %next_i, %after_push ]
  %cond = icmp slt i32 %i, %n
  br i1 %cond, label %body, label %reserve_step

body:
  %cap = load i64, ptr %rv, align 8
  %i64 = sext i32 %i to i64
  %need_grow = icmp eq i64 %i64, %cap
  br i1 %need_grow, label %do_grow, label %write_elem

do_grow:
  call void @_RNvMs8_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner8grow_one(ptr %rv, i64 4, i64 4)
  br label %write_elem

write_elem:
  %buf = load ptr, ptr %ptr_slot, align 8
  %byte_off = shl i64 %i64, 2
  %elem_ptr = getelementptr inbounds i8, ptr %buf, i64 %byte_off
  store i32 %i, ptr %elem_ptr, align 4
  br label %after_push

after_push:
  %next_i = call i32 @_RNvNtCsdYfpy0cm6B4_4core3num10helper_add(i32 %i, i32 1)
  br label %loop

reserve_step:
  %n64 = sext i32 %n to i64
  %res = call { i64, i64 } @_RNvMs8_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner14grow_amortized(ptr %rv, i64 %n64, i64 10, i64 4, i64 4)
  %tag = extractvalue { i64, i64 } %res, 0
  %ok = icmp eq i64 %tag, -1
  br i1 %ok, label %sum_init, label %err

err:
  %payload = extractvalue { i64, i64 } %res, 1
  call void @_RNvNtCs1kk4FBGAjRi_5alloc7raw_vec12handle_error(i64 %tag, i64 %payload)
  unreachable

sum_init:
  %final_buf = load ptr, ptr %ptr_slot, align 8
  %final_cap = load i64, ptr %rv, align 8
  br label %sum_loop

sum_loop:
  %j = phi i32 [ 0, %sum_init ], [ %j_next, %sum_body ]
  %acc = phi i32 [ 0, %sum_init ], [ %acc_next, %sum_body ]
  %j_cond = icmp slt i32 %j, %n
  br i1 %j_cond, label %sum_body, label %done

sum_body:
  %j64 = sext i32 %j to i64
  %j_off = shl i64 %j64, 2
  %j_ptr = getelementptr inbounds i8, ptr %final_buf, i64 %j_off
  %val = load i32, ptr %j_ptr, align 4
  %acc_next = add i32 %acc, %val
  %j_next = add i32 %j, 1
  br label %sum_loop

done:
  %cap_bytes = shl i64 %final_cap, 2
  call void @_RNvCsdYfpy0cm6B4_7___rustc14___rust_dealloc(ptr %final_buf, i64 %cap_bytes, i64 4)
  ret i32 %acc
}
)";

    Llvm2WatOptions opts;
    opts.sharedRustRuntime = true;
    opts.internalizeStd = true;
    std::string wat = compileLlvmIrTextToWat(ir, opts);

    // Must import from rust_alloc (with shortened module and field names) and must NOT export the internalized core::num helper
    std::string shortRustAlloc = shortenIdentifier("rust_alloc");
    std::string shortGrowOne = shortenIdentifier("raw_vec_grow_one");
    std::string shortGrowAmort = shortenIdentifier("raw_vec_grow_amortized");
    if (wat.find("(import \"" + shortRustAlloc + "\" \"" + shortGrowOne + "\"") == std::string::npos ||
        wat.find("(import \"" + shortRustAlloc + "\" \"" + shortGrowAmort + "\"") == std::string::npos) {
        std::lock_guard<std::mutex> lk(g_ioMutex);
        std::cerr << "FAIL shared rust runtime: missing rust_alloc imports in WAT:\n" << wat;
        ++g_failures;
        return;
    }
    if (wat.find("export \"helper") != std::string::npos) {
        std::lock_guard<std::mutex> lk(g_ioMutex);
        std::cerr << "FAIL internalizeStd: core::num helper was unexpectedly exported:\n" << wat;
        ++g_failures;
        return;
    }

    // Run in both WAT and Wasm binary paths (respecting --jit flag)
    for (bool useWasmBin : {false, true}) {
        Runtime rt;
        rt.setJitEnabled(g_useJit);
        auto& inst = useWasmBin
            ? rt.instantiateWasm("standalone_vec", encodeWatToWasm(wat))
            : rt.instantiateWat("standalone_vec", wat);
        auto res = inst.invoke("push_and_sum", {TypedValue::i32(25)});
        // sum(0..24) = 24 * 25 / 2 = 300
        if (res.size() != 1 || res[0].val.i32 != 300) {
            std::lock_guard<std::mutex> lk(g_ioMutex);
            std::cerr << "FAIL shared rust runtime standalone Vec::push: expected 300, got "
                      << (res.empty() ? -1 : res[0].val.i32) << "\n";
            ++g_failures;
            return;
        }
        if (rt.memory().stats().liveBlocks != 0) {
            std::lock_guard<std::mutex> lk(g_ioMutex);
            std::cerr << "FAIL shared rust runtime standalone Vec::push: leaked "
                      << rt.memory().stats().liveBlocks << " blocks\n";
            ++g_failures;
            return;
        }
    }
    std::lock_guard<std::mutex> lk(g_ioMutex);
    std::cout << "PASS llvm2wat shared rust_alloc standalone Vec::push + core/alloc internalization\n";
}

int main(int argc, char** argv) {
    for (int i = 1; i < argc; ++i) {
        if (std::string_view(argv[i]) == "--regen") {
            g_regenWat = true;
        } else if (std::string_view(argv[i]) == "--regen-expected") {
            g_regenExpected = true;
        } else if (std::string_view(argv[i]) == "--emit-wasm") {
            g_emitWasmOnly = true;
        } else if (std::string_view(argv[i]) == "--jit") {
            g_useJit = true;
        }
    }
    if (!fs::exists("examples/llvm_rust")) {
        std::cerr << "Missing examples/llvm_rust directory\n";
        return 1;
    }

    std::vector<std::function<void()>> tasks;
    collectSuiteTasks("examples/llvm_rust", tasks);
    collectSuiteTasks("examples/llvm_multilang", tasks);
    if (!g_emitWasmOnly) {
        tasks.push_back([]() { testLlvmBitcodeSupport(); });
        tasks.push_back([]() { testSharedRustRuntimeStandaloneVecPush(); });
    }

    unsigned hw = std::thread::hardware_concurrency();
    size_t numWorkers = std::min<size_t>(tasks.size(), hw ? hw : 4);
    std::atomic<size_t> nextIdx{0};
    std::vector<std::thread> workers;
    workers.reserve(numWorkers);
    for (size_t w = 0; w < numWorkers; ++w) {
        workers.emplace_back([&]() {
            while (true) {
                size_t idx = nextIdx.fetch_add(1);
                if (idx >= tasks.size()) break;
                tasks[idx]();
            }
        });
    }
    for (auto& t : workers) t.join();
    return g_failures == 0 ? 0 : 1;
}
