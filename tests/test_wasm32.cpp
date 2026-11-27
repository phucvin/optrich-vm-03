#include "optrich/runtime.hpp"
#include "optrich/wasm32_decoder.hpp"
#include "optrich/wasm32_transpiler.hpp"

#include <cassert>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <iostream>
#include <limits>
#include <sstream>
#include <string>
#include <vector>

using namespace optrich;

namespace {

// Minimal binary Wasm builder for constructing exact wasm32 test fixtures
struct WasmBuf {
    std::vector<uint8_t> b;

    void u8(uint8_t v) { b.push_back(v); }
    void bytes(const std::vector<uint8_t>& v) { b.insert(b.end(), v.begin(), v.end()); }
    void str(const std::string& s) {
        u32(static_cast<uint32_t>(s.size()));
        b.insert(b.end(), s.begin(), s.end());
    }
    void u32(uint32_t v) {
        do {
            uint8_t byte = static_cast<uint8_t>(v & 0x7Fu);
            v >>= 7;
            if (v != 0) byte |= 0x80u;
            b.push_back(byte);
        } while (v != 0);
    }
    void s32(int32_t v) {
        bool more = true;
        while (more) {
            uint8_t byte = static_cast<uint8_t>(v & 0x7F);
            v >>= 7;
            if ((v == 0 && (byte & 0x40) == 0) || (v == -1 && (byte & 0x40) != 0)) {
                more = false;
            } else {
                byte |= 0x80u;
            }
            b.push_back(byte);
        }
    }
    void f32(float v) {
        uint8_t raw[4];
        std::memcpy(raw, &v, 4);
        b.insert(b.end(), raw, raw + 4);
    }
    void f64(double v) {
        uint8_t raw[8];
        std::memcpy(raw, &v, 8);
        b.insert(b.end(), raw, raw + 8);
    }
    void header() {
        bytes({0x00, 0x61, 0x73, 0x6D, 0x01, 0x00, 0x00, 0x00});
    }
    void section(uint8_t id, const WasmBuf& body) {
        u8(id);
        u32(static_cast<uint32_t>(body.b.size()));
        bytes(body.b);
    }
};

template <typename Fn>
void expectTrap(Fn&& fn, const char* label) {
    try {
        fn();
        std::cerr << "FAIL: expected TrapError for " << label << "\n";
        std::abort();
    } catch (const TrapError&) {
        // expected
    }
}

template <typename Fn>
void expectCompileError(Fn&& fn, const char* label) {
    try {
        fn();
        std::cerr << "FAIL: expected CompileError for " << label << "\n";
        std::abort();
    } catch (const CompileError&) {
        // expected
    }
}

// 1. Decoder error handling & basic sections
void testDecoderErrors() {
    expectCompileError([] { decodeWasm32({0x00, 0x61}); }, "short header");
    expectCompileError([] { decodeWasm32({0x01, 0x02, 0x03, 0x04, 1, 0, 0, 0}); }, "bad magic");
    expectCompileError([] { decodeWasm32({0x00, 0x61, 0x73, 0x6D, 2, 0, 0, 0}); }, "bad version");
}

// 2. Linear memory loads/stores, 64-bit non-wrapping EA trap, non-trapping memory.grow, bulk ops
void testMemoryAndSpecInvariants() {
    WasmBuf m;
    m.header();

    // Types:
    // t0: (i32) -> (i32)
    // t1: (i32, i32) -> ()
    // t2: () -> (i32)
    // t3: (i32, i32, i32) -> ()
    {
        WasmBuf s;
        s.u32(4);
        s.u8(0x60); s.u32(1); s.u8(0x7F); s.u32(1); s.u8(0x7F);
        s.u8(0x60); s.u32(2); s.u8(0x7F); s.u8(0x7F); s.u32(0);
        s.u8(0x60); s.u32(0); s.u32(1); s.u8(0x7F);
        s.u8(0x60); s.u32(3); s.u8(0x7F); s.u8(0x7F); s.u8(0x7F); s.u32(0);
        m.section(1, s);
    }

    // Funcs:
    // f0: read_at_off32(addr) -> i32  (i32.load offset=32)
    // f1: grow(delta) -> i32          (memory.grow 0)
    // f2: size() -> i32               (memory.size 0)
    // f3: store_i32(addr, val)        (i32.store offset=0)
    // f4: read_i32(addr) -> i32       (i32.load offset=0)
    // f5: init_passive(dst, src, len) (memory.init 1 0)
    // f6: drop_passive() -> i32       (data.drop 1; i32.const 1)
    {
        WasmBuf s;
        s.u32(7);
        s.u32(0); s.u32(0); s.u32(2); s.u32(1); s.u32(0); s.u32(3); s.u32(2);
        m.section(3, s);
    }

    // Memory: min=1, max=3
    {
        WasmBuf s;
        s.u32(1);
        s.u8(0x01); s.u32(1); s.u32(3);
        m.section(5, s);
    }

    // Exports
    {
        WasmBuf s;
        s.u32(8);
        s.str("memory");       s.u8(2); s.u32(0);
        s.str("read_off32");   s.u8(0); s.u32(0);
        s.str("grow");         s.u8(0); s.u32(1);
        s.str("size");         s.u8(0); s.u32(2);
        s.str("store_i32");    s.u8(0); s.u32(3);
        s.str("read_i32");     s.u8(0); s.u32(4);
        s.str("init_passive"); s.u8(0); s.u32(5);
        s.str("drop_passive"); s.u8(0); s.u32(6);
        m.section(7, s);
    }

    // DataCount = 2
    {
        WasmBuf s;
        s.u32(2);
        m.section(12, s);
    }

    // Code
    {
        WasmBuf s;
        s.u32(7);

        auto addBody = [&](const WasmBuf& code) {
            s.u32(static_cast<uint32_t>(code.b.size()));
            s.bytes(code.b);
        };

        // f0: local.get 0; i32.load align=2 offset=32; end
        { WasmBuf c; c.u32(0); c.u8(0x20); c.u32(0); c.u8(0x28); c.u32(2); c.u32(32); c.u8(0x0B); addBody(c); }
        // f1: local.get 0; memory.grow 0; end
        { WasmBuf c; c.u32(0); c.u8(0x20); c.u32(0); c.u8(0x40); c.u32(0); c.u8(0x0B); addBody(c); }
        // f2: memory.size 0; end
        { WasmBuf c; c.u32(0); c.u8(0x3F); c.u32(0); c.u8(0x0B); addBody(c); }
        // f3: local.get 0; local.get 1; i32.store align=2 offset=0; end
        { WasmBuf c; c.u32(0); c.u8(0x20); c.u32(0); c.u8(0x20); c.u32(1); c.u8(0x36); c.u32(2); c.u32(0); c.u8(0x0B); addBody(c); }
        // f4: local.get 0; i32.load align=2 offset=0; end
        { WasmBuf c; c.u32(0); c.u8(0x20); c.u32(0); c.u8(0x28); c.u32(2); c.u32(0); c.u8(0x0B); addBody(c); }
        // f5: local.get 0; local.get 1; local.get 2; memory.init 1 0; end
        { WasmBuf c; c.u32(0); c.u8(0x20); c.u32(0); c.u8(0x20); c.u32(1); c.u8(0x20); c.u32(2); c.u8(0xFC); c.u32(8); c.u32(1); c.u32(0); c.u8(0x0B); addBody(c); }
        // f6: data.drop 1; i32.const 1; end
        { WasmBuf c; c.u32(0); c.u8(0xFC); c.u32(9); c.u32(1); c.u8(0x41); c.s32(1); c.u8(0x0B); addBody(c); }

        m.section(10, s);
    }

    // Data: seg 0 active at offset 16 = 0x12345678, seg 1 passive = "ABCD"
    {
        WasmBuf s;
        s.u32(2);
        // active seg 0
        s.u32(0);
        s.u8(0x41); s.s32(16); s.u8(0x0B);
        s.u32(4); s.bytes({0x78, 0x56, 0x34, 0x12});
        // passive seg 1
        s.u32(1);
        s.u32(4); s.bytes({'A', 'B', 'C', 'D'});
        m.section(11, s);
    }

    Runtime rt;
    auto& inst = rt.instantiateWasm("memtest", m.b);

    // Active data initialized automatically by (start $__wasm_init)
    assert(inst.invoke("read_i32", {TypedValue::i32(16)})[0].val.i32 == 0x12345678);

    // Non-wrapping 64-bit effective address: 0xFFFFFFF0 + 32 = 0x1_0000_0010 -> MUST TRAP (not wrap to 16!)
    expectTrap([&] {
        inst.invoke("read_off32", {TypedValue::i32(static_cast<int32_t>(0xFFFFFFF0u))});
    }, "64-bit non-wrapping effective address OOB");

    // Non-trapping memory.grow: 1 -> 3 succeeds (returns 1), 3 -> 4 fails (returns -1)
    assert(inst.invoke("size")[0].val.i32 == 1);
    assert(inst.invoke("grow", {TypedValue::i32(2)})[0].val.i32 == 1);
    assert(inst.invoke("size")[0].val.i32 == 3);
    // Newly grown page 2 must be zero-initialized
    assert(inst.invoke("read_i32", {TypedValue::i32(2 * 65536)})[0].val.i32 == 0);
    // Exceeding max=3 returns -1 (must NOT trap)
    assert(inst.invoke("grow", {TypedValue::i32(1)})[0].val.i32 == -1);
    assert(inst.invoke("size")[0].val.i32 == 3);

    // Passive memory.init + data.drop
    inst.invoke("init_passive", {TypedValue::i32(100), TypedValue::i32(0), TypedValue::i32(4)});
    assert(inst.invoke("read_i32", {TypedValue::i32(100)})[0].val.i32 == 0x44434241); // "ABCD" LE
    inst.invoke("drop_passive");
    // Zero-length init after drop succeeds
    inst.invoke("init_passive", {TypedValue::i32(100), TypedValue::i32(0), TypedValue::i32(0)});
    // Non-zero init after drop traps OOB
    expectTrap([&] {
        inst.invoke("init_passive", {TypedValue::i32(100), TypedValue::i32(0), TypedValue::i32(1)});
    }, "memory.init after data.drop");
}

// 3. Saturating float-to-int (0xFC 0..7)
void testTruncSat() {
    WasmBuf m;
    m.header();
    // t0: (f64) -> (i32), t1: (f64) -> (i64)
    {
        WasmBuf s;
        s.u32(2);
        s.u8(0x60); s.u32(1); s.u8(0x7C); s.u32(1); s.u8(0x7F);
        s.u8(0x60); s.u32(1); s.u8(0x7C); s.u32(1); s.u8(0x7E);
        m.section(1, s);
    }
    // f0: i32.trunc_sat_f64_s, f1: i32.trunc_sat_f64_u, f2: i64.trunc_sat_f64_s
    { WasmBuf s; s.u32(3); s.u32(0); s.u32(0); s.u32(1); m.section(3, s); }
    {
        WasmBuf s;
        s.u32(3);
        s.str("sat_i32_s"); s.u8(0); s.u32(0);
        s.str("sat_i32_u"); s.u8(0); s.u32(1);
        s.str("sat_i64_s"); s.u8(0); s.u32(2);
        m.section(7, s);
    }
    {
        WasmBuf s;
        s.u32(3);
        auto emit1 = [&](uint32_t sub) {
            WasmBuf c; c.u32(0); c.u8(0x20); c.u32(0); c.u8(0xFC); c.u32(sub); c.u8(0x0B);
            s.u32(static_cast<uint32_t>(c.b.size())); s.bytes(c.b);
        };
        emit1(2); // i32.trunc_sat_f64_s
        emit1(3); // i32.trunc_sat_f64_u
        emit1(6); // i64.trunc_sat_f64_s
        m.section(10, s);
    }

    Runtime rt;
    auto& inst = rt.instantiateWasm("truncsat", m.b);
    assert(inst.invoke("sat_i32_s", {TypedValue::f64(std::numeric_limits<double>::quiet_NaN())})[0].val.i32 == 0);
    assert(inst.invoke("sat_i32_s", {TypedValue::f64(1e20)})[0].val.i32 == std::numeric_limits<int32_t>::max());
    assert(inst.invoke("sat_i32_s", {TypedValue::f64(-1e20)})[0].val.i32 == std::numeric_limits<int32_t>::min());
    assert(inst.invoke("sat_i32_u", {TypedValue::f64(-5.0)})[0].val.u32 == 0u);
    assert(inst.invoke("sat_i32_u", {TypedValue::f64(1e20)})[0].val.u32 == std::numeric_limits<uint32_t>::max());
    assert(inst.invoke("sat_i64_s", {TypedValue::f64(1e30)})[0].val.i64 == std::numeric_limits<int64_t>::max());
}

// 4. Tables & call_indirect (valid dispatch + OOB/null/sig-mismatch traps)
void testCallIndirectAndTables() {
    WasmBuf m;
    m.header();
    // t0: (i32) -> (i32), t1: (i32, i32) -> (i32)
    {
        WasmBuf s;
        s.u32(2);
        s.u8(0x60); s.u32(1); s.u8(0x7F); s.u32(1); s.u8(0x7F);
        s.u8(0x60); s.u32(2); s.u8(0x7F); s.u8(0x7F); s.u32(1); s.u8(0x7F);
        m.section(1, s);
    }
    // f0: double(x), f1: add(a,b), f2: dispatch1(idx, x), f3: tbl_size()
    { WasmBuf s; s.u32(4); s.u32(0); s.u32(1); s.u32(1); s.u32(0); m.section(3, s); }
    // Table 0: funcref min=4 max=8
    { WasmBuf s; s.u32(1); s.u8(0x70); s.u8(0x01); s.u32(4); s.u32(8); m.section(4, s); }
    // Exports
    {
        WasmBuf s;
        s.u32(2);
        s.str("dispatch1"); s.u8(0); s.u32(2);
        s.str("tbl_size");  s.u8(0); s.u32(3);
        m.section(7, s);
    }
    // Elem: active at table 0 offset 1: [f0, f1] (slot 0 and 3 remain null!)
    {
        WasmBuf s;
        s.u32(1);
        s.u32(0); // flags=0
        s.u8(0x41); s.s32(1); s.u8(0x0B);
        s.u32(2); s.u32(0); s.u32(1);
        m.section(9, s);
    }
    // Code
    {
        WasmBuf s;
        s.u32(4);
        auto addBody = [&](const WasmBuf& c) {
            s.u32(static_cast<uint32_t>(c.b.size())); s.bytes(c.b);
        };
        // f0: x * 2
        { WasmBuf c; c.u32(0); c.u8(0x20); c.u32(0); c.u8(0x41); c.s32(2); c.u8(0x6C); c.u8(0x0B); addBody(c); }
        // f1: a + b
        { WasmBuf c; c.u32(0); c.u8(0x20); c.u32(0); c.u8(0x20); c.u32(1); c.u8(0x6A); c.u8(0x0B); addBody(c); }
        // f2(idx, x): local.get 1; local.get 0; call_indirect type=0 table=0
        { WasmBuf c; c.u32(0); c.u8(0x20); c.u32(1); c.u8(0x20); c.u32(0); c.u8(0x11); c.u32(0); c.u32(0); c.u8(0x0B); addBody(c); }
        // f3(unused): table.size 0
        { WasmBuf c; c.u32(0); c.u8(0xFC); c.u32(16); c.u32(0); c.u8(0x0B); addBody(c); }
        m.section(10, s);
    }

    Runtime rt;
    auto& inst = rt.instantiateWasm("tbltest", m.b);
    assert(inst.invoke("tbl_size", {TypedValue::i32(0)})[0].val.i32 == 4);
    assert(inst.invoke("dispatch1", {TypedValue::i32(1), TypedValue::i32(21)})[0].val.i32 == 42);
    // Null slot 0 traps
    expectTrap([&] { inst.invoke("dispatch1", {TypedValue::i32(0), TypedValue::i32(5)}); }, "call_indirect null");
    // Signature mismatch at slot 2 (f1 has 2 params) traps
    expectTrap([&] { inst.invoke("dispatch1", {TypedValue::i32(2), TypedValue::i32(5)}); }, "call_indirect sig mismatch");
    // OOB slot 4 and wrap-around slot 0x40000001 trap
    expectTrap([&] { inst.invoke("dispatch1", {TypedValue::i32(4), TypedValue::i32(5)}); }, "call_indirect OOB");
    expectTrap([&] { inst.invoke("dispatch1", {TypedValue::i32(0x40000001), TypedValue::i32(5)}); }, "call_indirect wrap OOB");
}

// 5. Zero-copy "optrich" intrinsics (externref->handle, get_self_mem, fn_to_funcref, call_ref)
void testOptrichIntrinsicsAndCrossModuleClosures() {
    // Module A (.wasm): exports run(bias, x) which uses optrich.fn_to_funcref(1) and calls runner.apply_twice
    WasmBuf prod;
    prod.header();
    // t0: (i32) -> (funcref)               [optrich.fn_to_funcref]
    // t1: (funcref, i32, i32) -> (i32)     [runner.apply_twice]
    // t2: () -> (externref)                [optrich.get_self_mem]
    // t3: (i32, i32) -> (i32)              [add_with_bias & run]
    // t4: (externref, i32, i32) -> (i32)   [consumer.sum_bytes]
    {
        WasmBuf s;
        s.u32(5);
        s.u8(0x60); s.u32(1); s.u8(0x7F); s.u32(1); s.u8(0x70);
        s.u8(0x60); s.u32(3); s.u8(0x70); s.u8(0x7F); s.u8(0x7F); s.u32(1); s.u8(0x7F);
        s.u8(0x60); s.u32(0); s.u32(1); s.u8(0x6F);
        s.u8(0x60); s.u32(2); s.u8(0x7F); s.u8(0x7F); s.u32(1); s.u8(0x7F);
        s.u8(0x60); s.u32(3); s.u8(0x6F); s.u8(0x7F); s.u8(0x7F); s.u32(1); s.u8(0x7F);
        prod.section(1, s);
    }
    // Imports:
    // f0: optrich.fn_to_funcref : t0
    // f1: optrich.get_self_mem  : t2
    // f2: runner.apply_twice    : t1
    // f3: consumer.sum_bytes    : t4
    {
        WasmBuf s;
        s.u32(4);
        s.str("optrich");  s.str("fn_to_funcref"); s.u8(0); s.u32(0);
        s.str("optrich");  s.str("get_self_mem");  s.u8(0); s.u32(2);
        s.str("runner");   s.str("apply_twice");   s.u8(0); s.u32(1);
        s.str("consumer"); s.str("sum_bytes");     s.u8(0); s.u32(4);
        prod.section(2, s);
    }
    // Defined funcs: f4 = add_with_bias (t3), f5 = run_closure (t3), f6 = run_slice (t3)
    { WasmBuf s; s.u32(3); s.u32(3); s.u32(3); s.u32(3); prod.section(3, s); }
    // Table 0: funcref min=2
    { WasmBuf s; s.u32(1); s.u8(0x70); s.u8(0x00); s.u32(2); prod.section(4, s); }
    // Memory 0: min=1
    { WasmBuf s; s.u32(1); s.u8(0x00); s.u32(1); prod.section(5, s); }
    // Exports
    {
        WasmBuf s;
        s.u32(2);
        s.str("run_closure"); s.u8(0); s.u32(5);
        s.str("run_slice");   s.u8(0); s.u32(6);
        prod.section(7, s);
    }
    // Elem: table 0 offset 1 -> [f4]
    {
        WasmBuf s;
        s.u32(1);
        s.u32(0); s.u8(0x41); s.s32(1); s.u8(0x0B);
        s.u32(1); s.u32(4);
        prod.section(9, s);
    }
    // Code
    {
        WasmBuf s;
        s.u32(3);
        auto addBody = [&](const WasmBuf& c) {
            s.u32(static_cast<uint32_t>(c.b.size())); s.bytes(c.b);
        };
        // f4(ctx_ptr, x): x + i32.load(ctx_ptr)
        {
            WasmBuf c; c.u32(0);
            c.u8(0x20); c.u32(1);
            c.u8(0x20); c.u32(0); c.u8(0x28); c.u32(2); c.u32(0);
            c.u8(0x6A); c.u8(0x0B);
            addBody(c);
        }
        // f5(bias, x): store bias at 64; call runner.apply_twice(fn_to_funcref(1), 64, x)
        {
            WasmBuf c; c.u32(0);
            c.u8(0x41); c.s32(64); c.u8(0x20); c.u32(0); c.u8(0x36); c.u32(2); c.u32(0);
            c.u8(0x41); c.s32(1); c.u8(0x10); c.u32(0); // optrich.fn_to_funcref(1)
            c.u8(0x41); c.s32(64);
            c.u8(0x20); c.u32(1);
            c.u8(0x10); c.u32(2); // runner.apply_twice
            c.u8(0x0B);
            addBody(c);
        }
        // f6(off, len): call consumer.sum_bytes(get_self_mem(), off, len)
        {
            WasmBuf c; c.u32(0);
            c.u8(0x10); c.u32(1); // optrich.get_self_mem()
            c.u8(0x20); c.u32(0);
            c.u8(0x20); c.u32(1);
            c.u8(0x10); c.u32(3); // consumer.sum_bytes
            c.u8(0x0B);
            addBody(c);
        }
        prod.section(10, s);
    }
    // Data: active at 128 = [10, 20, 30, 40]
    {
        WasmBuf s;
        s.u32(1);
        s.u32(0); s.u8(0x41); s.s32(128); s.u8(0x0B);
        s.u32(4); s.bytes({10, 20, 30, 40});
        prod.section(11, s);
    }

    // Native Optrich runner WAT (uses call_ref on the funcref from wasm32!)
    const char* runnerWat = R"(
      (module
        (type $cb_sig (func (param i32 i32) (result i32)))
        (func (export "apply_twice") (param $cb funcref) (param $ctx i32) (param $x i32) (result i32)
          (local $tmp i32)
          (local.set $tmp (call_ref (type $cb_sig) (local.get $ctx) (local.get $x) (local.get $cb)))
          (call_ref (type $cb_sig) (local.get $ctx) (local.get $tmp) (local.get $cb))
        )
      )
    )";

    // Second wasm32 consumer module using externref->handle + optrich.mem_read_u8!
    WasmBuf cons;
    cons.header();
    // t0: (externref, i32) -> (i32)       [optrich.mem_read_u8]
    // t1: (externref, i32, i32) -> (i32)  [sum_bytes]
    {
        WasmBuf s;
        s.u32(2);
        s.u8(0x60); s.u32(2); s.u8(0x6F); s.u8(0x7F); s.u32(1); s.u8(0x7F);
        s.u8(0x60); s.u32(3); s.u8(0x6F); s.u8(0x7F); s.u8(0x7F); s.u32(1); s.u8(0x7F);
        cons.section(1, s);
    }
    // Import f0: optrich.mem_read_u8
    {
        WasmBuf s;
        s.u32(1);
        s.str("optrich"); s.str("mem_read_u8"); s.u8(0); s.u32(0);
        cons.section(2, s);
    }
    // Defined f1: sum_bytes(h, off, len) -> i32
    { WasmBuf s; s.u32(1); s.u32(1); cons.section(3, s); }
    { WasmBuf s; s.u32(1); s.str("sum_bytes"); s.u8(0); s.u32(1); cons.section(7, s); }
    {
        WasmBuf s;
        s.u32(1);
        // locals: 3 = i (i32), 4 = sum (i32)
        WasmBuf c;
        c.u32(1); c.u32(2); c.u8(0x7F);
        c.u8(0x02); c.u8(0x40); // block
        c.u8(0x03); c.u8(0x40); // loop
        c.u8(0x20); c.u32(3); c.u8(0x20); c.u32(2); c.u8(0x4F); c.u8(0x0D); c.u32(1); // br_if 1 (i >= len)
        // sum += mem_read_u8(h, off + i)
        c.u8(0x20); c.u32(4);
        c.u8(0x20); c.u32(0);
        c.u8(0x20); c.u32(1); c.u8(0x20); c.u32(3); c.u8(0x6A);
        c.u8(0x10); c.u32(0); // optrich.mem_read_u8
        c.u8(0x6A); c.u8(0x21); c.u32(4);
        // i += 1
        c.u8(0x20); c.u32(3); c.u8(0x41); c.s32(1); c.u8(0x6A); c.u8(0x21); c.u32(3);
        c.u8(0x0C); c.u32(0); // br 0
        c.u8(0x0B); c.u8(0x0B); // end loop, end block
        c.u8(0x20); c.u32(4); c.u8(0x0B);
        s.u32(static_cast<uint32_t>(c.b.size())); s.bytes(c.b);
        cons.section(10, s);
    }

    Runtime rt;
    rt.instantiateWat("runner", runnerWat);
    rt.instantiateWasm("consumer", cons.b);
    auto& pInst = rt.instantiateWasm("producer", prod.b);

    // Stateful closure: bias=7, x=10 -> apply_twice -> 10 + 7 + 7 = 24
    assert(pInst.invoke("run_closure", {TypedValue::i32(7), TypedValue::i32(10)})[0].val.i32 == 24);
    // Zero-copy slice sum across two wasm32 modules: 10+20+30+40 = 100
    assert(pInst.invoke("run_slice", {TypedValue::i32(128), TypedValue::i32(4)})[0].val.i32 == 100);
}

// 6. Wasm Multi-Memory + --emit-wat roundtrip
void testMultiMemoryAndEmitWatRoundtrip() {
    WasmBuf m;
    m.header();
    // t0: () -> (i32)
    { WasmBuf s; s.u32(1); s.u8(0x60); s.u32(0); s.u32(1); s.u8(0x7F); m.section(1, s); }
    { WasmBuf s; s.u32(1); s.u32(0); m.section(3, s); }
    // 2 memories: mem 0 (1 page), mem 1 (1 page)
    { WasmBuf s; s.u32(2); s.u8(0); s.u32(1); s.u8(0); s.u32(1); m.section(5, s); }
    { WasmBuf s; s.u32(1); s.str("run"); s.u8(0); s.u32(0); m.section(7, s); }
    // Code: copy 4 bytes from mem 0 off 0 to mem 1 off 8, then load from mem 1 off 8
    {
        WasmBuf s;
        s.u32(1);
        WasmBuf c;
        c.u32(0);
        // memory.copy dst=1 src=0: dst_off=8, src_off=0, len=4
        c.u8(0x41); c.s32(8); c.u8(0x41); c.s32(0); c.u8(0x41); c.s32(4);
        c.u8(0xFC); c.u32(10); c.u32(1); c.u32(0);
        // i32.load mem=1 align=2 offset=8 (addr=0)
        c.u8(0x41); c.s32(0);
        c.u8(0x28); c.u32(2 | 0x40); c.u32(1); c.u32(8);
        c.u8(0x0B);
        s.u32(static_cast<uint32_t>(c.b.size())); s.bytes(c.b);
        m.section(10, s);
    }
    // Active data in mem 0 at offset 0: 0xCAFEBABE
    {
        WasmBuf s;
        s.u32(1);
        s.u32(0); s.u8(0x41); s.s32(0); s.u8(0x0B);
        s.u32(4); s.bytes({0xBE, 0xBA, 0xFE, 0xCA});
        m.section(11, s);
    }

    // Direct path
    {
        Runtime rt;
        auto& inst = rt.instantiateWasm("multimem", m.b);
        assert(static_cast<uint32_t>(inst.invoke("run")[0].val.i32) == 0xCAFEBABEu);
    }
    // Text WAT roundtrip path (--emit-wat -> instantiateWat)
    {
        std::string wat = transpileWasm32ToWat(m.b);
        Runtime rt;
        auto& inst = rt.instantiateWat("multimem_wat", wat);
        assert(static_cast<uint32_t>(inst.invoke("run")[0].val.i32) == 0xCAFEBABEu);
    }
}

// 7. Multi-value block params & typed select in WAT compiler
void testStage40WatFeatures() {
    const char* wat = R"(
      (module
        (type $pair_to_sum (func (param i32 i32) (result i32)))
        (global $base i32 (i32.const 100))
        (global $derived i32 (global.get $base))

        (func (export "block_params") (param $a i32) (param $b i32) (result i32)
          (local.get $a)
          (local.get $b)
          (block (type $pair_to_sum)
            i32.add
          )
        )

        (func (export "select_handle") (param $c i32) (result i32)
          (local $h1 handle)
          (local $h2 handle)
          (local $chosen handle)
          (local.set $h1 (mem.alloc (i32.const 16)))
          (local.set $h2 (mem.alloc (i32.const 32)))
          (local.set $chosen (select (result handle) (local.get $h1) (local.get $h2) (local.get $c)))
          (mem.len (local.get $chosen))
        )

        (func (export "derived_global") (result i32)
          (global.get $derived)
        )
      )
    )";
    Runtime rt;
    auto& inst = rt.instantiateWat("s40", wat);
    assert(inst.invoke("block_params", {TypedValue::i32(19), TypedValue::i32(23)})[0].val.i32 == 42);
    assert(inst.invoke("select_handle", {TypedValue::i32(1)})[0].val.i32 == 16);
    assert(inst.invoke("select_handle", {TypedValue::i32(0)})[0].val.i32 == 32);
    assert(inst.invoke("derived_global")[0].val.i32 == 100);
}

} // namespace

int main() {
    testDecoderErrors();
    testMemoryAndSpecInvariants();
    testTruncSat();
    testCallIndirectAndTables();
    testOptrichIntrinsicsAndCrossModuleClosures();
    testMultiMemoryAndEmitWatRoundtrip();
    testStage40WatFeatures();
    std::cout << "[Phase 4] All 7 wasm32 decoder/transpiler/interop tests passed!\n";
    return 0;
}
