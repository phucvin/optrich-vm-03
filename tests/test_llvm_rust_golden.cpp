#include "optrich/runtime.hpp"

#include <algorithm>
#include <cassert>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <limits>
#include <sstream>
#include <string>
#include <vector>

namespace fs = std::filesystem;
using namespace optrich;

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
        case ValType::Handle:  out << "handle(" << tv.val.handle << ")"; break;
        case ValType::FuncRef: out << "funcref(" << tv.val.funcref << ")"; break;
    }
}

static void testVmPrimitives() {
    // 1. handle.to_i32 / handle.from_i32 roundtrip + 64-bit ptrtoint/inttoptr packing
    {
        const char* wat = R"(
            (module
              (func (export "roundtrip") (result i32)
                (local $h handle)
                (local $packed i64)
                (local $h2 handle)
                (local $off2 i32)
                (local.set $h (mem.alloc (i32.const 16)))
                (mem.write_i32 (local.get $h) (i32.const 8) (i32.const 12345))
                ;; ptrtoint: (handle << 32) | 8
                (local.set $packed
                  (i64.or
                    (i64.shl (i64.extend_i32_u (handle.to_i32 (local.get $h))) (i64.const 32))
                    (i64.const 8)))
                ;; low-bit tag & untag (bits 0..1)
                (local.set $packed (i64.and (i64.or (local.get $packed) (i64.const 1)) (i64.const -4)))
                ;; inttoptr
                (local.set $h2 (handle.from_i32 (i32.wrap_i64 (i64.shr_u (local.get $packed) (i64.const 32)))))
                (local.set $off2 (i32.wrap_i64 (local.get $packed)))
                (mem.read_i32 (local.get $h2) (local.get $off2))
                (mem.free (local.get $h2))
              )
            )
        )";
        Runtime rt;
        auto& inst = rt.instantiateWat("m", wat);
        auto res = inst.invoke("roundtrip");
        assert(res.size() == 1 && res[0].val.i32 == 12345);
        assert(rt.memory().liveBlockCount() == 0);
    }

    // 2. Host safety: forged handle via handle.from_i32 traps on read and free
    {
        const char* wat = R"(
            (module
              (func (export "bad_read") (result i32)
                (mem.read_i32 (handle.from_i32 (i32.const 999)) (i32.const 0)))
              (func (export "bad_free")
                (mem.free (handle.from_i32 (i32.const 999))))
            )
        )";
        Runtime rt;
        auto& inst = rt.instantiateWat("m", wat);
        bool trappedRead = false;
        try { inst.invoke("bad_read"); } catch (const TrapError&) { trappedRead = true; }
        assert(trappedRead);
        bool trappedFree = false;
        try { inst.invoke("bad_free"); } catch (const TrapError&) { trappedFree = true; }
        assert(trappedFree);
    }

    // 3. funcref.to_i32 / funcref.from_i32 roundtrip + forged/wrong-sig call_ref traps
    {
        const char* wat = R"(
            (module
              (type $unary (func (param i32) (result i32)))
              (type $binary (func (param i32 i32) (result i32)))
              (func $triple (param $x i32) (result i32)
                (i32.mul (local.get $x) (i32.const 3)))
              (func (export "ok") (param $x i32) (result i32)
                (local $id i32)
                (local.set $id (funcref.to_i32 (ref.func $triple)))
                (call_ref (type $unary) (local.get $x) (funcref.from_i32 (local.get $id))))
              (func (export "bad_id") (result i32)
                (call_ref (type $unary) (i32.const 5) (funcref.from_i32 (i32.const 777))))
              (func (export "bad_sig") (result i32)
                (local $id i32)
                (local.set $id (funcref.to_i32 (ref.func $triple)))
                (call_ref (type $binary) (i32.const 5) (i32.const 6) (funcref.from_i32 (local.get $id))))
            )
        )";
        Runtime rt;
        auto& inst = rt.instantiateWat("m", wat);
        auto res = inst.invoke("ok", {TypedValue::i32(14)});
        assert(res.size() == 1 && res[0].val.i32 == 42);

        bool trappedId = false;
        try { inst.invoke("bad_id"); } catch (const TrapError&) { trappedId = true; }
        assert(trappedId);

        bool trappedSig = false;
        try { inst.invoke("bad_sig"); } catch (const TrapError&) { trappedSig = true; }
        assert(trappedSig);
    }

    // 4. Saturating float-to-int trunc_sat opcodes (NaN -> 0, +inf -> max, -inf -> min/0)
    {
        const char* wat = R"(
            (module
              (func (export "i32s_hi") (result i32) (i32.trunc_sat_f64_s (f64.const 1e20)))
              (func (export "i32s_lo") (result i32) (i32.trunc_sat_f64_s (f64.const -1e20)))
              (func (export "i32s_nan") (result i32) (i32.trunc_sat_f64_s (f64.div (f64.const 0.0) (f64.const 0.0))))
              (func (export "i32u_neg") (result i32) (i32.trunc_sat_f32_u (f32.const -5.5)))
              (func (export "i32u_hi") (result i32) (i32.trunc_sat_f64_u (f64.const 1e20)))
              (func (export "i64s_hi") (result i64) (i64.trunc_sat_f64_s (f64.const 1e30)))
              (func (export "i64s_lo") (result i64) (i64.trunc_sat_f64_s (f64.const -1e30)))
              (func (export "i64u_neg") (result i64) (i64.trunc_sat_f64_u (f64.const -1.0)))
              (func (export "i64u_hi") (result i64) (i64.trunc_sat_f64_u (f64.const 1e30)))
              (func (export "i32s_norm") (result i32) (i32.trunc_sat_f64_s (f64.const -42.9)))
            )
        )";
        Runtime rt;
        auto& inst = rt.instantiateWat("m", wat);
        assert(inst.invoke("i32s_hi")[0].val.i32 == std::numeric_limits<int32_t>::max());
        assert(inst.invoke("i32s_lo")[0].val.i32 == std::numeric_limits<int32_t>::min());
        assert(inst.invoke("i32s_nan")[0].val.i32 == 0);
        assert(inst.invoke("i32u_neg")[0].val.u32 == 0u);
        assert(inst.invoke("i32u_hi")[0].val.u32 == std::numeric_limits<uint32_t>::max());
        assert(inst.invoke("i64s_hi")[0].val.i64 == std::numeric_limits<int64_t>::max());
        assert(inst.invoke("i64s_lo")[0].val.i64 == std::numeric_limits<int64_t>::min());
        assert(inst.invoke("i64u_neg")[0].val.u64 == 0ull);
        assert(inst.invoke("i64u_hi")[0].val.u64 == std::numeric_limits<uint64_t>::max());
        assert(inst.invoke("i32s_norm")[0].val.i32 == -42);
    }

    std::cout << "PASS testVmPrimitives (handle/funcref casts, host-safety traps, trunc_sat)\n";
}

static void runSingleGolden(const fs::path& watPath) {
    std::string fname = watPath.filename().string();
    bool isTrap = fname.ends_with(".trap.guessed.wat");
    std::string stem = fname.substr(0, fname.size() - std::string(".guessed.wat").size());
    fs::path expPath = watPath.parent_path() / (stem + ".expected.txt");
    if (!fs::exists(expPath)) return;

    std::string expected = readText(expPath);
    std::ostringstream out;
    Runtime rt;
    rt.registerDefaultHostFuncs(out);
    rt.registerTraceHostFuncs(out);

    if (isTrap) {
        bool trapped = false;
        std::string trapMsg;
        try {
            auto& inst = rt.instantiateWat("__main__", readText(watPath));
            inst.invoke("main");
        } catch (const TrapError& e) {
            trapped = true;
            trapMsg = std::string("TrapError: ") + e.what() + "\n";
        }
        if (!trapped) {
            std::cerr << "FAIL " << watPath << ": expected TrapError\n";
            std::exit(1);
        }
        std::string actual = out.str() + trapMsg;
        if (actual != expected) {
            std::cerr << "FAIL " << watPath << ":\n--- expected ---\n" << expected
                      << "--- actual ---\n" << actual;
            std::exit(1);
        }
        std::cout << "PASS " << watPath.string() << " (trap)\n";
        return;
    }

    auto& inst = rt.instantiateWat("__main__", readText(watPath));
    auto res = inst.invoke("main");
    out << "return:";
    for (const auto& tv : res) {
        out << " ";
        formatTypedValue(out, tv);
    }
    out << "\n";

    std::string actual = out.str();
    if (actual != expected) {
        std::cerr << "FAIL " << watPath << ":\n--- expected ---\n" << expected
                  << "--- actual ---\n" << actual;
        std::exit(1);
    }
    std::cout << "PASS " << watPath.string() << "\n";
}

static void runMultiGolden(const fs::path& dir) {
    fs::path modListPath = dir / "modules.txt";
    fs::path expPath = dir / "expected.txt";
    if (!fs::exists(modListPath) || !fs::exists(expPath)) return;

    std::string expected = readText(expPath);
    std::ostringstream out;
    Runtime rt;
    rt.registerDefaultHostFuncs(out);
    rt.registerTraceHostFuncs(out);

    std::ifstream in(modListPath);
    std::string line;
    while (std::getline(in, line)) {
        if (line.empty() || line[0] == '#') continue;
        size_t eq = line.find('=');
        if (eq == std::string::npos) throw std::runtime_error("bad modules.txt line: " + line);
        std::string modName = line.substr(0, eq);
        std::string modFile = line.substr(eq + 1);
        rt.instantiateWat(modName, readText(dir / modFile));
    }

    auto& mainInst = rt.instantiateWat("__main__", readText(dir / "main.guessed.wat"));
    auto res = mainInst.invoke("main");
    out << "return:";
    for (const auto& tv : res) {
        out << " ";
        formatTypedValue(out, tv);
    }
    out << "\n";

    std::string actual = out.str();
    if (actual != expected) {
        std::cerr << "FAIL " << dir << ":\n--- expected ---\n" << expected
                  << "--- actual ---\n" << actual;
        std::exit(1);
    }
    std::cout << "PASS " << dir.string() << "\n";
}

int main() {
    testVmPrimitives();

    fs::path root = "examples/llvm_rust";
    if (!fs::exists(root)) {
        std::cout << "(no examples/llvm_rust directory yet)\n";
        return 0;
    }

    std::vector<fs::path> entries;
    for (const auto& e : fs::directory_iterator(root)) {
        entries.push_back(e.path());
    }
    std::sort(entries.begin(), entries.end());

    for (const auto& p : entries) {
        if (fs::is_regular_file(p) && p.filename().string().ends_with(".guessed.wat")) {
            runSingleGolden(p);
        } else if (fs::is_directory(p)) {
            if (fs::exists(p / "modules.txt")) {
                runMultiGolden(p);
            } else {
                // Directory containing multiple .trap.guessed.wat sub-cases
                std::vector<fs::path> sub;
                for (const auto& s : fs::directory_iterator(p)) sub.push_back(s.path());
                std::sort(sub.begin(), sub.end());
                for (const auto& sp : sub) {
                    if (fs::is_regular_file(sp) && sp.filename().string().ends_with(".guessed.wat")) {
                        runSingleGolden(sp);
                    }
                }
            }
        }
    }
    return 0;
}
