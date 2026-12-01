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
        case ValType::Ptr:     out << "ptr(" << tv.val.u32 << ")"; break;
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
        "clang --target=wasm32-unknown-unknown -O2 -fno-vectorize -fno-slp-vectorize "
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
target datalayout = "e-m:e-p:32:32-p10:8:8-p20:8:8-i64:64-n32:64-S128-ni:1:10:20"
target triple = "wasm32-unknown-unknown"

declare dso_local void @_RNvMs8_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner8grow_one(ptr, i32, i32)
declare dso_local { i32, i32 } @_RNvMs8_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner14grow_amortized(ptr, i32, i32, i32, i32)
declare dso_local void @_RNvCsdYfpy0cm6B4_7___rustc14___rust_dealloc(ptr, i32, i32)
declare dso_local void @_RNvNtCs1kk4FBGAjRi_5alloc7raw_vec12handle_error(i32, i32)

; Accidental rlib core helper export that must be internalized by --internalize-std
define dso_local i32 @_RNvNtCsdYfpy0cm6B4_4core3num10helper_add(i32 %a, i32 %b) {
entry:
  %r = add i32 %a, %b
  ret i32 %r
}

; Un-pre-sized Vec<i32>::new() + push 0..n-1 (growing 0 -> 4 -> 8 -> 16 -> 32), then reserve +10, sum & free.
define dso_local i32 @push_and_sum(i32 %n) {
entry:
  %rv = alloca [8 x i8], align 4
  store i32 0, ptr %rv, align 4
  %ptr_slot = getelementptr inbounds i8, ptr %rv, i32 4
  store ptr null, ptr %ptr_slot, align 4
  br label %loop

loop:
  %i = phi i32 [ 0, %entry ], [ %next_i, %after_push ]
  %cond = icmp slt i32 %i, %n
  br i1 %cond, label %body, label %reserve_step

body:
  %cap = load i32, ptr %rv, align 4
  %need_grow = icmp eq i32 %i, %cap
  br i1 %need_grow, label %do_grow, label %write_elem

do_grow:
  call void @_RNvMs8_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner8grow_one(ptr %rv, i32 4, i32 4)
  br label %write_elem

write_elem:
  %buf = load ptr, ptr %ptr_slot, align 4
  %byte_off = shl i32 %i, 2
  %elem_ptr = getelementptr inbounds i8, ptr %buf, i32 %byte_off
  store i32 %i, ptr %elem_ptr, align 4
  br label %after_push

after_push:
  %next_i = call i32 @_RNvNtCsdYfpy0cm6B4_4core3num10helper_add(i32 %i, i32 1)
  br label %loop

reserve_step:
  %res = call { i32, i32 } @_RNvMs8_NtCs1kk4FBGAjRi_5alloc7raw_vecNtB5_11RawVecInner14grow_amortized(ptr %rv, i32 %n, i32 10, i32 4, i32 4)
  %tag = extractvalue { i32, i32 } %res, 0
  %ok = icmp eq i32 %tag, -1
  br i1 %ok, label %sum_init, label %err

err:
  %payload = extractvalue { i32, i32 } %res, 1
  call void @_RNvNtCs1kk4FBGAjRi_5alloc7raw_vec12handle_error(i32 %tag, i32 %payload)
  unreachable

sum_init:
  %final_buf = load ptr, ptr %ptr_slot, align 4
  %final_cap = load i32, ptr %rv, align 4
  br label %sum_loop

sum_loop:
  %j = phi i32 [ 0, %sum_init ], [ %j_next, %sum_body ]
  %acc = phi i32 [ 0, %sum_init ], [ %acc_next, %sum_body ]
  %j_cond = icmp slt i32 %j, %n
  br i1 %j_cond, label %sum_body, label %done

sum_body:
  %j_off = shl i32 %j, 2
  %j_ptr = getelementptr inbounds i8, ptr %final_buf, i32 %j_off
  %val = load i32, ptr %j_ptr, align 4
  %acc_next = add i32 %acc, %val
  %j_next = add i32 %j, 1
  br label %sum_loop

done:
  %cap_bytes = shl i32 %final_cap, 2
  call void @_RNvCsdYfpy0cm6B4_7___rustc14___rust_dealloc(ptr %final_buf, i32 %cap_bytes, i32 4)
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

static void testPhase5IrCoverage() {
    // 1. i128 arithmetic, shifts, division/remainder, and comparisons
    const char* i128Ir = R"(
define i64 @test_i128_ops() {
entry:
  %a = zext i64 1000000000000 to i128
  %b = zext i64 1000000000000 to i128
  %prod = mul i128 %a, %b                 ; 10^24 (exceeds u64!)
  %div = udiv i128 %prod, 1000000000000000000 ; 10^24 / 10^18 = 1000000
  %rem = urem i128 %prod, 97              ; 10^24 % 97 = 75
  %sh = shl i128 1, 70
  %shr = lshr i128 %sh, 64                ; 64
  %sum = add i128 %div, %rem              ; 1000075
  %sum2 = add i128 %sum, %shr             ; 1000139
  %cmp = icmp ugt i128 %prod, %div        ; 1
  %cmpz = zext i1 %cmp to i128
  %fin = add i128 %sum2, %cmpz            ; 1000140
  %out = trunc i128 %fin to i64
  ret i64 %out
}

declare { i32, i1 } @llvm.smul.with.overflow.i32(i32, i32)
declare i32 @llvm.uadd.sat.i32(i32, i32)
declare i32 @llvm.bswap.i32(i32)
declare i32 @llvm.fshl.i32(i32, i32, i32)
declare double @llvm.fma.f64(double, double, double)

define i32 @test_intrinsics() {
entry:
  %ov = call { i32, i1 } @llvm.smul.with.overflow.i32(i32 100000, i32 100000)
  %ovf = extractvalue { i32, i1 } %ov, 1  ; 1 (overflow)
  %sat = call i32 @llvm.uadd.sat.i32(i32 -10, i32 25) ; 0xFFFFFFFF (-1)
  %bs = call i32 @llvm.bswap.i32(i32 305419896) ; 0x12345678 -> 0x78563412
  %rot = call i32 @llvm.fshl.i32(i32 1, i32 1, i32 4) ; 16
  %fm = call double @llvm.fma.f64(double 3.0, double 4.0, double 5.0) ; 17.0
  %fmi = fptosi double %fm to i32
  %ok1 = icmp eq i32 %sat, -1
  %ok2 = icmp eq i32 %bs, 2018915346
  %ok3 = icmp eq i32 %rot, 16
  %ok4 = icmp eq i32 %fmi, 17
  %a1 = and i1 %ovf, %ok1
  %a2 = and i1 %a1, %ok2
  %a3 = and i1 %a2, %ok3
  %a4 = and i1 %a3, %ok4
  %res = zext i1 %a4 to i32
  ret i32 %res
}

define i32 @test_simd_vectors() {
entry:
  %v1 = insertelement <4 x i32> <i32 1, i32 2, i32 3, i32 4>, i32 10, i32 0
  %v2 = add <4 x i32> %v1, splat (i32 5) ; <15, 7, 8, 9>
  %shuf = shufflevector <4 x i32> %v2, <4 x i32> <i32 100, i32 200, i32 300, i32 400>, <4 x i32> <i32 0, i32 3, i32 4, i32 7>
  ; <15, 9, 100, 400>
  %e0 = extractelement <4 x i32> %shuf, i32 0
  %e1 = extractelement <4 x i32> %shuf, i32 1
  %e2 = extractelement <4 x i32> %shuf, i32 2
  %e3 = extractelement <4 x i32> %shuf, i32 3
  %s0 = add i32 %e0, %e1
  %s1 = add i32 %s0, %e2
  %s2 = add i32 %s1, %e3
  ret i32 %s2
}
)";
    Llvm2WatOptions opts;
    auto wasm = compileLlvmIrTextToWasm(i128Ir, opts);
    Runtime rt;
    auto& inst = rt.instantiateWasm("phase5_ir", wasm);
    int64_t r128 = inst.invoke("test_i128_ops")[0].val.i64;
    int32_t rint = inst.invoke("test_intrinsics")[0].val.i32;
    int32_t rvec = inst.invoke("test_simd_vectors")[0].val.i32;
    if (r128 != 1000140 || rint != 1 || rvec != 524) {
        std::lock_guard<std::mutex> lk(g_ioMutex);
        std::cerr << "FAIL Phase 5 IR coverage: r128=" << r128
                  << " (exp 1000140), rint=" << rint << " (exp 1), rvec=" << rvec
                  << " (exp 524)\n";
        ++g_failures;
        return;
    }
    std::lock_guard<std::mutex> lk(g_ioMutex);
    std::cout << "PASS llvm2wat Phase 5 IR coverage (i128 + intrinsics + SIMD vector scalarization)\n";
}

static void testPhase6MonoCacheExtraction() {
    // Two separate user crates (`app_a` and `app_b`) both instantiate the same
    // cross-crate generic `my_sorter::sort::<u32>` with different crate suffixes,
    // and `types_mod` instantiates `my_sorter::sort_custom` which calls back into
    // `types_mod::cmp_key` (testing cyclic linking between user module and mono cache).
    const char* appAIr = R"(
define internal i32 @_RNvINvCsAAA111_9my_sorter4sortmECs111AAA_5app_a(i32 %x) {
entry:
  %v1 = add i32 %x, 1
  %v2 = mul i32 %v1, 2
  %v3 = add i32 %v2, 3
  %v4 = xor i32 %v3, 7
  %v5 = add i32 %v4, 11
  ret i32 %v5
}
define i32 @run_a(i32 %x) {
entry:
  %r = call i32 @_RNvINvCsAAA111_9my_sorter4sortmECs111AAA_5app_a(i32 %x)
  ret i32 %r
}
)";
    const char* appBIr = R"(
define internal i32 @_RNvINvCsAAA111_9my_sorter4sortmECs222BBB_5app_b(i32 %x) {
entry:
  %v1 = add i32 %x, 1
  %v2 = mul i32 %v1, 2
  %v3 = add i32 %v2, 3
  %v4 = xor i32 %v3, 7
  %v5 = add i32 %v4, 11
  ret i32 %v5
}
define i32 @run_b(i32 %x) {
entry:
  %r = call i32 @_RNvINvCsAAA111_9my_sorter4sortmECs222BBB_5app_b(i32 %x)
  ret i32 %r
}
)";
    const char* typesModIr = R"(
define i32 @cmp_key(i32 %a) {
entry:
  %r = mul i32 %a, 3
  ret i32 %r
}
define internal i32 @_RNvINvCsAAA111_9my_sorter11sort_customNtCs333CCC_9types_mod5OrderECs333CCC_9types_mod(i32 %x) {
entry:
  %c = call i32 @cmp_key(i32 %x)
  %v1 = add i32 %c, 1
  %v2 = add i32 %v1, 2
  %v3 = add i32 %v2, 3
  %v4 = add i32 %v3, 4
  ret i32 %v4
}
define i32 @run_types(i32 %x) {
entry:
  %r = call i32 @_RNvINvCsAAA111_9my_sorter11sort_customNtCs333CCC_9types_mod5OrderECs333CCC_9types_mod(i32 %x)
  ret i32 %r
}
)";

    fs::path cacheDir = fs::temp_directory_path() / "segmem_test_mono_cache_p6";
    std::error_code ec;
    fs::remove_all(cacheDir, ec);
    fs::create_directories(cacheDir);

    Llvm2WatOptions optsA;
    optsA.moduleName = "app_a";
    optsA.monoCacheDir = cacheDir.string();
    optsA.monoMinInsts = 5;
    std::string watA = compileLlvmIrTextToWat(appAIr, optsA);

    Llvm2WatOptions optsB = optsA;
    optsB.moduleName = "app_b";
    std::string watB = compileLlvmIrTextToWat(appBIr, optsB);

    // Both app_a and app_b should share the exact same single mono_my_sorter_*.wasm file
    size_t monoFilesAfterAB = 0;
    for (const auto& entry : fs::directory_iterator(cacheDir)) {
        if (entry.path().extension() == ".wasm") ++monoFilesAfterAB;
    }

    Llvm2WatOptions optsT = optsA;
    optsT.moduleName = "types_mod";
    std::string watT = compileLlvmIrTextToWat(typesModIr, optsT);

    auto loadMono = [&](std::string_view dep) -> CompiledModule {
        fs::path p = cacheDir / (std::string(dep) + ".wasm");
        std::ifstream in(p, std::ios::binary);
        if (!in) throw TrapError("missing mono cache module: " + p.string());
        std::vector<uint8_t> bytes((std::istreambuf_iterator<char>(in)),
                                   std::istreambuf_iterator<char>());
        return compileWasmBinary(bytes);
    };

    Runtime rt;
    auto& instA = rt.instantiateWithResolver("app_a", compileWat(watA), loadMono);
    auto& instB = rt.instantiateWithResolver("app_b", compileWat(watB), loadMono);
    auto& instT = rt.instantiateWithResolver("types_mod", compileWat(watT), loadMono);

    int32_t ra = instA.invoke("run_a", {TypedValue::i32(10)})[0].val.i32;
    int32_t rb = instB.invoke("run_b", {TypedValue::i32(10)})[0].val.i32;
    int32_t rtVal = instT.invoke("run_types", {TypedValue::i32(7)})[0].val.i32;
    // (10+1)*2+3 = 25; 25^7 = 30; 30+11 = 41
    // 7*3 + 1 + 2 + 3 + 4 = 31
    fs::remove_all(cacheDir, ec);

    if (monoFilesAfterAB != 1 || ra != 41 || rb != 41 || rtVal != 31 ||
        watA.find("(import \"mono_my_sorter_") == std::string::npos ||
        watB.find("(import \"mono_my_sorter_") == std::string::npos) {
        std::lock_guard<std::mutex> lk(g_ioMutex);
        std::cerr << "FAIL Phase 6 mono cache: files=" << monoFilesAfterAB
                  << " ra=" << ra << " rb=" << rb << " rtVal=" << rtVal << "\n";
        ++g_failures;
        return;
    }
    std::lock_guard<std::mutex> lk(g_ioMutex);
    std::cout << "PASS llvm2wat Phase 6 mono-cache generic extraction + cyclic callback\n";
}

static void testPhase7StdSharding() {
    // Simulated libcore/liballoc IR with a cross-shard cycle (`rust_core_str` <-> `rust_core_fmt`)
    // plus an `alloc::string` shard (`rust_alloc_string`).
    const char* stdBundleIr = R"(
define i32 @_RNvNtCsAAAA111_4core3str12utf8_validate(i32 %x) {
entry:
  %c = icmp eq i32 %x, 0
  br i1 %c, label %done, label %rec
done:
  ret i32 42
rec:
  %n = sub i32 %x, 1
  %r = call i32 @_RNvNtCsAAAA111_4core3fmt11write_piece(i32 %n)
  %s = add i32 %r, 1
  ret i32 %s
}

define i32 @_RNvNtCsAAAA111_4core3fmt11write_piece(i32 %x) {
entry:
  %r = call i32 @_RNvNtCsAAAA111_4core3str12utf8_validate(i32 %x)
  %s = add i32 %r, 2
  ret i32 %s
}

define i32 @_RNvNtCsBBBB222_5alloc6string10from_utf16(i32 %x) {
entry:
  %r = call i32 @_RNvNtCsAAAA111_4core3fmt11write_piece(i32 %x)
  %s = mul i32 %r, 2
  ret i32 %s
}
)";
    const char* userIr = R"(
declare i32 @_RNvNtCsBBBB222_5alloc6string10from_utf16(i32)
define i32 @run_user(i32 %x) {
entry:
  %r = call i32 @_RNvNtCsBBBB222_5alloc6string10from_utf16(i32 %x)
  ret i32 %r
}
)";

    fs::path shardDir = fs::temp_directory_path() / "segmem_test_std_shards_p7";
    std::error_code ec;
    fs::remove_all(shardDir, ec);

    Llvm2WatOptions sopts;
    auto shards = shardStdLlvmToDir(parseLlvmIr(stdBundleIr), shardDir.string(), sopts);

    Llvm2WatOptions uopts;
    uopts.routeStdShards = true;
    std::string userWat = compileLlvmIrTextToWat(userIr, uopts);

    auto loadShard = [&](std::string_view dep) -> CompiledModule {
        fs::path p = shardDir / (std::string(dep) + ".wasm");
        std::ifstream in(p, std::ios::binary);
        if (!in) throw TrapError("missing shard: " + p.string());
        std::vector<uint8_t> bytes((std::istreambuf_iterator<char>(in)),
                                   std::istreambuf_iterator<char>());
        return compileWasmBinary(bytes);
    };

    Runtime rt;
    auto& inst = rt.instantiateWithResolver("user", compileWat(userWat), loadShard);
    // x=2 -> write_piece(2) -> utf8_validate(2) -> write_piece(1) -> utf8_validate(1) -> write_piece(0) -> utf8_validate(0)=42
    // unwind: 42 + 2 = 44; +1 = 45; +2 = 47; +1 = 48; +2 = 50; *2 = 100
    int32_t res = inst.invoke("run_user", {TypedValue::i32(2)})[0].val.i32;
    fs::remove_all(shardDir, ec);

    if (shards.size() != 3 || res != 100 ||
        userWat.find("(import \"rust_alloc_string\"") == std::string::npos) {
        std::lock_guard<std::mutex> lk(g_ioMutex);
        std::cerr << "FAIL Phase 7 std sharding: shards=" << shards.size()
                  << " res=" << res << " (exp 100)\n";
        ++g_failures;
        return;
    }
    std::lock_guard<std::mutex> lk(g_ioMutex);
    std::cout << "PASS llvm2wat Phase 7 automated libcore/liballoc sharding + cyclic shard linking\n";
}

static void testPhase8FullStdAndPal() {
    fs::path stdLl = "examples/llvm_rust_std/01_std_collections/main.ll";
    if (!fs::exists(stdLl)) return;

    Llvm2WatOptions opts;
    opts.optimizeWithBinaryen = false; // fast compilation for large BTreeMap/HashMap IR
    auto wasm = compileLlvmIrTextToWasm(readText(stdLl), opts);

    for (bool jit : {false, true}) {
        std::ostringstream out, err;
        Runtime rt;
        rt.setJitEnabled(jit);
        rt.registerHostFuncs(out);
        rt.registerStdPalFuncs(out, err);
        auto& inst = rt.instantiateWasm("std_main", wasm);
        int32_t rv = inst.invoke("main")[0].val.i32;
        if (rv != 213 || out.str() != "hello from Rust std!\nsegmem zero-copy\n") {
            std::lock_guard<std::mutex> lk(g_ioMutex);
            std::cerr << "FAIL Phase 8 full Rust std (jit=" << jit << "): rv=" << rv
                      << " out=" << out.str() << "\n";
            ++g_failures;
            return;
        }
    }
    std::lock_guard<std::mutex> lk(g_ioMutex);
    std::cout << "PASS llvm2wat Phase 8 full Rust std (Vec + BTreeMap + HashMap + String + std_pal, VM + JIT)\n";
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
        tasks.push_back([]() { testPhase5IrCoverage(); });
        tasks.push_back([]() { testPhase6MonoCacheExtraction(); });
        tasks.push_back([]() { testPhase7StdSharding(); });
        tasks.push_back([]() { testPhase8FullStdAndPal(); });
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
