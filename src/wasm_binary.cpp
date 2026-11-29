#include "optrich/wasm_binary.hpp"

#include <charconv>
#include <cmath>
#include <cstdlib>
#include <cstring>
#include <limits>
#include <optional>
#include <string>
#include <unordered_map>
#include <vector>

namespace optrich {

using namespace wasm_bin;

bool isWasmBinary(const uint8_t* data, size_t size) noexcept {
    return size >= 4 && data[0] == 0x00 && data[1] == 0x61 && data[2] == 0x73 && data[3] == 0x6D;
}

bool isWasmBinary(std::string_view bytes) noexcept {
    return isWasmBinary(reinterpret_cast<const uint8_t*>(bytes.data()), bytes.size());
}

namespace {

// ============================================================================
// LEB128 & Binary Helpers
// ============================================================================
uint8_t encodeValType(ValType t) {
    switch (t) {
        case ValType::I32:     return kValTypeI32;
        case ValType::I64:     return kValTypeI64;
        case ValType::F32:     return kValTypeF32;
        case ValType::F64:     return kValTypeF64;
        case ValType::FuncRef: return kValTypeFuncRef;
        case ValType::Handle:  return kValTypeHandle;
    }
    throw CompileError("wasm binary: unknown ValType");
}

ValType decodeValType(uint8_t b) {
    switch (b) {
        case kValTypeI32:     return ValType::I32;
        case kValTypeI64:     return ValType::I64;
        case kValTypeF32:     return ValType::F32;
        case kValTypeF64:     return ValType::F64;
        case kValTypeFuncRef: return ValType::FuncRef;
        case kValTypeHandle:  return ValType::Handle;
        default:
            throw CompileError("wasm binary: invalid valtype byte 0x" + std::to_string(b));
    }
}

class BinWriter {
public:
    std::vector<uint8_t> buf;

    void u8(uint8_t v) { buf.push_back(v); }

    void bytes(const void* p, size_t n) {
        const auto* b = static_cast<const uint8_t*>(p);
        buf.insert(buf.end(), b, b + n);
    }

    void u32(uint32_t v) {
        do {
            uint8_t byte = static_cast<uint8_t>(v & 0x7Fu);
            v >>= 7;
            if (v != 0) byte |= 0x80u;
            buf.push_back(byte);
        } while (v != 0);
    }

    void i32(int32_t v) {
        bool more = true;
        while (more) {
            uint8_t byte = static_cast<uint8_t>(v & 0x7F);
            v >>= 7;
            bool signBit = (byte & 0x40) != 0;
            if ((v == 0 && !signBit) || (v == -1 && signBit)) {
                more = false;
            } else {
                byte |= 0x80u;
            }
            buf.push_back(byte);
        }
    }

    void i64(int64_t v) {
        bool more = true;
        while (more) {
            uint8_t byte = static_cast<uint8_t>(v & 0x7F);
            v >>= 7;
            bool signBit = (byte & 0x40) != 0;
            if ((v == 0 && !signBit) || (v == -1 && signBit)) {
                more = false;
            } else {
                byte |= 0x80u;
            }
            buf.push_back(byte);
        }
    }

    void f32(float v) {
        uint32_t bits = 0;
        std::memcpy(&bits, &v, 4);
        bytes(&bits, 4);
    }

    void f64(double v) {
        uint64_t bits = 0;
        std::memcpy(&bits, &v, 8);
        bytes(&bits, 8);
    }

    void str(std::string_view s) {
        u32(static_cast<uint32_t>(s.size()));
        bytes(s.data(), s.size());
    }

    void section(uint8_t id, const std::vector<uint8_t>& payload) {
        u8(id);
        u32(static_cast<uint32_t>(payload.size()));
        bytes(payload.data(), payload.size());
    }
};

class BinReader {
public:
    BinReader(const uint8_t* data, size_t size) : data_(data), size_(size) {}

    size_t pos() const noexcept { return pos_; }
    size_t size() const noexcept { return size_; }
    bool   eof() const noexcept { return pos_ >= size_; }

    uint8_t u8() {
        if (pos_ >= size_) throw CompileError("wasm binary: unexpected EOF");
        return data_[pos_++];
    }

    uint8_t peek() const {
        if (pos_ >= size_) throw CompileError("wasm binary: unexpected EOF");
        return data_[pos_];
    }

    void skip(size_t n) {
        if (n > size_ - pos_) throw CompileError("wasm binary: unexpected EOF");
        pos_ += n;
    }

    void readBytes(void* dst, size_t n) {
        if (n > size_ - pos_) throw CompileError("wasm binary: unexpected EOF");
        if (n > 0) std::memcpy(dst, data_ + pos_, n);
        pos_ += n;
    }

    uint32_t u32() {
        uint32_t result = 0;
        uint32_t shift = 0;
        for (int i = 0; i < 5; ++i) {
            uint8_t byte = u8();
            result |= static_cast<uint32_t>(byte & 0x7Fu) << shift;
            if ((byte & 0x80u) == 0) return result;
            shift += 7;
        }
        throw CompileError("wasm binary: malformed u32 LEB128");
    }

    int32_t i32() {
        int32_t result = 0;
        uint32_t shift = 0;
        uint8_t byte = 0;
        for (int i = 0; i < 5; ++i) {
            byte = u8();
            result |= static_cast<int32_t>(byte & 0x7Fu) << shift;
            shift += 7;
            if ((byte & 0x80u) == 0) {
                if (shift < 32 && (byte & 0x40u)) {
                    result |= (~0 << shift);
                }
                return result;
            }
        }
        throw CompileError("wasm binary: malformed i32 LEB128");
    }

    int64_t i64() {
        int64_t result = 0;
        uint32_t shift = 0;
        uint8_t byte = 0;
        for (int i = 0; i < 10; ++i) {
            byte = u8();
            result |= static_cast<int64_t>(byte & 0x7Fu) << shift;
            shift += 7;
            if ((byte & 0x80u) == 0) {
                if (shift < 64 && (byte & 0x40u)) {
                    result |= (~0LL << shift);
                }
                return result;
            }
        }
        throw CompileError("wasm binary: malformed i64 LEB128");
    }

    uint32_t f32Bits() {
        uint32_t bits = 0;
        readBytes(&bits, 4);
        return bits;
    }

    uint64_t f64Bits() {
        uint64_t bits = 0;
        readBytes(&bits, 8);
        return bits;
    }

    std::string str() {
        uint32_t len = u32();
        if (len > size_ - pos_) throw CompileError("wasm binary: string exceeds section bounds");
        std::string s(reinterpret_cast<const char*>(data_ + pos_), len);
        pos_ += len;
        return s;
    }

private:
    const uint8_t* data_;
    size_t size_;
    size_t pos_ = 0;
};

// ============================================================================
// Standard Wasm Opcode Tables (shared between Encoder and Decoder)
// ============================================================================
struct StdNumericEntry {
    const char* name;
    uint8_t     byte;
    Op          op;
    ValType     inT;
    ValType     outT;
    uint8_t     arity;
};

static const StdNumericEntry kStdNumericTable[] = {
    // i32
    {"i32.eqz",    0x45, Op::I32Eqz,    ValType::I32, ValType::I32, 1},
    {"i32.eq",     0x46, Op::I32Eq,     ValType::I32, ValType::I32, 2},
    {"i32.ne",     0x47, Op::I32Ne,     ValType::I32, ValType::I32, 2},
    {"i32.lt_s",   0x48, Op::I32LtS,    ValType::I32, ValType::I32, 2},
    {"i32.lt_u",   0x49, Op::I32LtU,    ValType::I32, ValType::I32, 2},
    {"i32.gt_s",   0x4A, Op::I32GtS,    ValType::I32, ValType::I32, 2},
    {"i32.gt_u",   0x4B, Op::I32GtU,    ValType::I32, ValType::I32, 2},
    {"i32.le_s",   0x4C, Op::I32LeS,    ValType::I32, ValType::I32, 2},
    {"i32.le_u",   0x4D, Op::I32LeU,    ValType::I32, ValType::I32, 2},
    {"i32.ge_s",   0x4E, Op::I32GeS,    ValType::I32, ValType::I32, 2},
    {"i32.ge_u",   0x4F, Op::I32GeU,    ValType::I32, ValType::I32, 2},

    // i64 cmp
    {"i64.eqz",    0x50, Op::I64Eqz,    ValType::I64, ValType::I32, 1},
    {"i64.eq",     0x51, Op::I64Eq,     ValType::I64, ValType::I32, 2},
    {"i64.ne",     0x52, Op::I64Ne,     ValType::I64, ValType::I32, 2},
    {"i64.lt_s",   0x53, Op::I64LtS,    ValType::I64, ValType::I32, 2},
    {"i64.lt_u",   0x54, Op::I64LtU,    ValType::I64, ValType::I32, 2},
    {"i64.gt_s",   0x55, Op::I64GtS,    ValType::I64, ValType::I32, 2},
    {"i64.gt_u",   0x56, Op::I64GtU,    ValType::I64, ValType::I32, 2},
    {"i64.le_s",   0x57, Op::I64LeS,    ValType::I64, ValType::I32, 2},
    {"i64.le_u",   0x58, Op::I64LeU,    ValType::I64, ValType::I32, 2},
    {"i64.ge_s",   0x59, Op::I64GeS,    ValType::I64, ValType::I32, 2},
    {"i64.ge_u",   0x5A, Op::I64GeU,    ValType::I64, ValType::I32, 2},

    // f32 cmp
    {"f32.eq",     0x5B, Op::F32Eq,     ValType::F32, ValType::I32, 2},
    {"f32.ne",     0x5C, Op::F32Ne,     ValType::F32, ValType::I32, 2},
    {"f32.lt",     0x5D, Op::F32Lt,     ValType::F32, ValType::I32, 2},
    {"f32.gt",     0x5E, Op::F32Gt,     ValType::F32, ValType::I32, 2},
    {"f32.le",     0x5F, Op::F32Le,     ValType::F32, ValType::I32, 2},
    {"f32.ge",     0x60, Op::F32Ge,     ValType::F32, ValType::I32, 2},

    // f64 cmp
    {"f64.eq",     0x61, Op::F64Eq,     ValType::F64, ValType::I32, 2},
    {"f64.ne",     0x62, Op::F64Ne,     ValType::F64, ValType::I32, 2},
    {"f64.lt",     0x63, Op::F64Lt,     ValType::F64, ValType::I32, 2},
    {"f64.gt",     0x64, Op::F64Gt,     ValType::F64, ValType::I32, 2},
    {"f64.le",     0x65, Op::F64Le,     ValType::F64, ValType::I32, 2},
    {"f64.ge",     0x66, Op::F64Ge,     ValType::F64, ValType::I32, 2},

    // i32 arith
    {"i32.clz",    0x67, Op::I32Clz,    ValType::I32, ValType::I32, 1},
    {"i32.ctz",    0x68, Op::I32Ctz,    ValType::I32, ValType::I32, 1},
    {"i32.popcnt", 0x69, Op::I32Popcnt, ValType::I32, ValType::I32, 1},
    {"i32.add",    0x6A, Op::I32Add,    ValType::I32, ValType::I32, 2},
    {"i32.sub",    0x6B, Op::I32Sub,    ValType::I32, ValType::I32, 2},
    {"i32.mul",    0x6C, Op::I32Mul,    ValType::I32, ValType::I32, 2},
    {"i32.div_s",  0x6D, Op::I32DivS,   ValType::I32, ValType::I32, 2},
    {"i32.div_u",  0x6E, Op::I32DivU,   ValType::I32, ValType::I32, 2},
    {"i32.rem_s",  0x6F, Op::I32RemS,   ValType::I32, ValType::I32, 2},
    {"i32.rem_u",  0x70, Op::I32RemU,   ValType::I32, ValType::I32, 2},
    {"i32.and",    0x71, Op::I32And,    ValType::I32, ValType::I32, 2},
    {"i32.or",     0x72, Op::I32Or,     ValType::I32, ValType::I32, 2},
    {"i32.xor",    0x73, Op::I32Xor,    ValType::I32, ValType::I32, 2},
    {"i32.shl",    0x74, Op::I32Shl,    ValType::I32, ValType::I32, 2},
    {"i32.shr_s",  0x75, Op::I32ShrS,   ValType::I32, ValType::I32, 2},
    {"i32.shr_u",  0x76, Op::I32ShrU,   ValType::I32, ValType::I32, 2},
    {"i32.rotl",   0x77, Op::I32Rotl,   ValType::I32, ValType::I32, 2},
    {"i32.rotr",   0x78, Op::I32Rotr,   ValType::I32, ValType::I32, 2},

    // i64 arith
    {"i64.clz",    0x79, Op::I64Clz,    ValType::I64, ValType::I64, 1},
    {"i64.ctz",    0x7A, Op::I64Ctz,    ValType::I64, ValType::I64, 1},
    {"i64.popcnt", 0x7B, Op::I64Popcnt, ValType::I64, ValType::I64, 1},
    {"i64.add",    0x7C, Op::I64Add,    ValType::I64, ValType::I64, 2},
    {"i64.sub",    0x7D, Op::I64Sub,    ValType::I64, ValType::I64, 2},
    {"i64.mul",    0x7E, Op::I64Mul,    ValType::I64, ValType::I64, 2},
    {"i64.div_s",  0x7F, Op::I64DivS,   ValType::I64, ValType::I64, 2},
    {"i64.div_u",  0x80, Op::I64DivU,   ValType::I64, ValType::I64, 2},
    {"i64.rem_s",  0x81, Op::I64RemS,   ValType::I64, ValType::I64, 2},
    {"i64.rem_u",  0x82, Op::I64RemU,   ValType::I64, ValType::I64, 2},
    {"i64.and",    0x83, Op::I64And,    ValType::I64, ValType::I64, 2},
    {"i64.or",     0x84, Op::I64Or,     ValType::I64, ValType::I64, 2},
    {"i64.xor",    0x85, Op::I64Xor,    ValType::I64, ValType::I64, 2},
    {"i64.shl",    0x86, Op::I64Shl,    ValType::I64, ValType::I64, 2},
    {"i64.shr_s",  0x87, Op::I64ShrS,   ValType::I64, ValType::I64, 2},
    {"i64.shr_u",  0x88, Op::I64ShrU,   ValType::I64, ValType::I64, 2},
    {"i64.rotl",   0x89, Op::I64Rotl,   ValType::I64, ValType::I64, 2},
    {"i64.rotr",   0x8A, Op::I64Rotr,   ValType::I64, ValType::I64, 2},

    // f32 arith
    {"f32.abs",      0x8B, Op::F32Abs,      ValType::F32, ValType::F32, 1},
    {"f32.neg",      0x8C, Op::F32Neg,      ValType::F32, ValType::F32, 1},
    {"f32.ceil",     0x8D, Op::F32Ceil,     ValType::F32, ValType::F32, 1},
    {"f32.floor",    0x8E, Op::F32Floor,    ValType::F32, ValType::F32, 1},
    {"f32.trunc",    0x8F, Op::F32Trunc,    ValType::F32, ValType::F32, 1},
    {"f32.nearest",  0x90, Op::F32Nearest,  ValType::F32, ValType::F32, 1},
    {"f32.sqrt",     0x91, Op::F32Sqrt,     ValType::F32, ValType::F32, 1},
    {"f32.add",      0x92, Op::F32Add,      ValType::F32, ValType::F32, 2},
    {"f32.sub",      0x93, Op::F32Sub,      ValType::F32, ValType::F32, 2},
    {"f32.mul",      0x94, Op::F32Mul,      ValType::F32, ValType::F32, 2},
    {"f32.div",      0x95, Op::F32Div,      ValType::F32, ValType::F32, 2},
    {"f32.min",      0x96, Op::F32Min,      ValType::F32, ValType::F32, 2},
    {"f32.max",      0x97, Op::F32Max,      ValType::F32, ValType::F32, 2},
    {"f32.copysign", 0x98, Op::F32Copysign, ValType::F32, ValType::F32, 2},

    // f64 arith
    {"f64.abs",      0x99, Op::F64Abs,      ValType::F64, ValType::F64, 1},
    {"f64.neg",      0x9A, Op::F64Neg,      ValType::F64, ValType::F64, 1},
    {"f64.ceil",     0x9B, Op::F64Ceil,     ValType::F64, ValType::F64, 1},
    {"f64.floor",    0x9C, Op::F64Floor,    ValType::F64, ValType::F64, 1},
    {"f64.trunc",    0x9D, Op::F64Trunc,    ValType::F64, ValType::F64, 1},
    {"f64.nearest",  0x9E, Op::F64Nearest,  ValType::F64, ValType::F64, 1},
    {"f64.sqrt",     0x9F, Op::F64Sqrt,     ValType::F64, ValType::F64, 1},
    {"f64.add",      0xA0, Op::F64Add,      ValType::F64, ValType::F64, 2},
    {"f64.sub",      0xA1, Op::F64Sub,      ValType::F64, ValType::F64, 2},
    {"f64.mul",      0xA2, Op::F64Mul,      ValType::F64, ValType::F64, 2},
    {"f64.div",      0xA3, Op::F64Div,      ValType::F64, ValType::F64, 2},
    {"f64.min",      0xA4, Op::F64Min,      ValType::F64, ValType::F64, 2},
    {"f64.max",      0xA5, Op::F64Max,      ValType::F64, ValType::F64, 2},
    {"f64.copysign", 0xA6, Op::F64Copysign, ValType::F64, ValType::F64, 2},

    // conversions
    {"i32.wrap_i64",        0xA7, Op::I32WrapI64,        ValType::I64, ValType::I32, 1},
    {"i32.trunc_f32_s",     0xA8, Op::I32TruncF32S,      ValType::F32, ValType::I32, 1},
    {"i32.trunc_f32_u",     0xA9, Op::I32TruncF32U,      ValType::F32, ValType::I32, 1},
    {"i32.trunc_f64_s",     0xAA, Op::I32TruncF64S,      ValType::F64, ValType::I32, 1},
    {"i32.trunc_f64_u",     0xAB, Op::I32TruncF64U,      ValType::F64, ValType::I32, 1},
    {"i64.extend_i32_s",    0xAC, Op::I64ExtendI32S,     ValType::I32, ValType::I64, 1},
    {"i64.extend_i32_u",    0xAD, Op::I64ExtendI32U,     ValType::I32, ValType::I64, 1},
    {"i64.trunc_f32_s",     0xAE, Op::I64TruncF32S,      ValType::F32, ValType::I64, 1},
    {"i64.trunc_f32_u",     0xAF, Op::I64TruncF32U,      ValType::F32, ValType::I64, 1},
    {"i64.trunc_f64_s",     0xB0, Op::I64TruncF64S,      ValType::F64, ValType::I64, 1},
    {"i64.trunc_f64_u",     0xB1, Op::I64TruncF64U,      ValType::F64, ValType::I64, 1},
    {"f32.convert_i32_s",   0xB2, Op::F32ConvertI32S,    ValType::I32, ValType::F32, 1},
    {"f32.convert_i32_u",   0xB3, Op::F32ConvertI32U,    ValType::I32, ValType::F32, 1},
    {"f32.convert_i64_s",   0xB4, Op::F32ConvertI64S,    ValType::I64, ValType::F32, 1},
    {"f32.convert_i64_u",   0xB5, Op::F32ConvertI64U,    ValType::I64, ValType::F32, 1},
    {"f32.demote_f64",      0xB6, Op::F32DemoteF64,      ValType::F64, ValType::F32, 1},
    {"f64.convert_i32_s",   0xB7, Op::F64ConvertI32S,    ValType::I32, ValType::F64, 1},
    {"f64.convert_i32_u",   0xB8, Op::F64ConvertI32U,    ValType::I32, ValType::F64, 1},
    {"f64.convert_i64_s",   0xB9, Op::F64ConvertI64S,    ValType::I64, ValType::F64, 1},
    {"f64.convert_i64_u",   0xBA, Op::F64ConvertI64U,    ValType::I64, ValType::F64, 1},
    {"f64.promote_f32",     0xBB, Op::F64PromoteF32,     ValType::F32, ValType::F64, 1},
    {"i32.reinterpret_f32", 0xBC, Op::I32ReinterpretF32, ValType::F32, ValType::I32, 1},
    {"i64.reinterpret_f64", 0xBD, Op::I64ReinterpretF64, ValType::F64, ValType::I64, 1},
    {"f32.reinterpret_i32", 0xBE, Op::F32ReinterpretI32, ValType::I32, ValType::F32, 1},
    {"f64.reinterpret_i64", 0xBF, Op::F64ReinterpretI64, ValType::I64, ValType::F64, 1},
    {"i32.extend8_s",       0xC0, Op::I32Extend8S,       ValType::I32, ValType::I32, 1},
    {"i32.extend16_s",      0xC1, Op::I32Extend16S,      ValType::I32, ValType::I32, 1},
    {"i64.extend8_s",       0xC2, Op::I64Extend8S,       ValType::I64, ValType::I64, 1},
    {"i64.extend16_s",      0xC3, Op::I64Extend16S,      ValType::I64, ValType::I64, 1},
    {"i64.extend32_s",      0xC4, Op::I64Extend32S,      ValType::I64, ValType::I64, 1},
};

struct FcTruncSatEntry {
    const char* name;
    uint8_t     subop;
    Op          op;
    ValType     inT;
    ValType     outT;
};

static const FcTruncSatEntry kFcTruncSatTable[] = {
    {"i32.trunc_sat_f32_s", 0x00, Op::I32TruncSatF32S, ValType::F32, ValType::I32},
    {"i32.trunc_sat_f32_u", 0x01, Op::I32TruncSatF32U, ValType::F32, ValType::I32},
    {"i32.trunc_sat_f64_s", 0x02, Op::I32TruncSatF64S, ValType::F64, ValType::I32},
    {"i32.trunc_sat_f64_u", 0x03, Op::I32TruncSatF64U, ValType::F64, ValType::I32},
    {"i64.trunc_sat_f32_s", 0x04, Op::I64TruncSatF32S, ValType::F32, ValType::I64},
    {"i64.trunc_sat_f32_u", 0x05, Op::I64TruncSatF32U, ValType::F32, ValType::I64},
    {"i64.trunc_sat_f64_s", 0x06, Op::I64TruncSatF64S, ValType::F64, ValType::I64},
    {"i64.trunc_sat_f64_u", 0x07, Op::I64TruncSatF64U, ValType::F64, ValType::I64},
};

// ============================================================================
// WAT -> Optrich Wasm Binary Encoder
// ============================================================================
std::string stripUnderscores(const std::string& s) {
    std::string out;
    out.reserve(s.size());
    for (char c : s) {
        if (c != '_') out.push_back(c);
    }
    return out;
}

int32_t parseI32Lit(const std::string& raw, uint32_t line) {
    std::string s = stripUnderscores(raw);
    if (s.empty()) throw CompileError("empty i32 literal at line " + std::to_string(line));
    char* end = nullptr;
    errno = 0;
    if (s[0] == '-') {
        long long v = std::strtoll(s.c_str(), &end, 0);
        if (errno != 0 || end != s.c_str() + s.size()) {
            throw CompileError("invalid i32 literal '" + raw + "'");
        }
        return static_cast<int32_t>(v);
    }
    unsigned long long v = std::strtoull(s.c_str(), &end, 0);
    if (errno != 0 || end != s.c_str() + s.size()) {
        throw CompileError("invalid i32 literal '" + raw + "'");
    }
    return static_cast<int32_t>(static_cast<uint32_t>(v));
}

int64_t parseI64Lit(const std::string& raw, uint32_t line) {
    std::string s = stripUnderscores(raw);
    if (s.empty()) throw CompileError("empty i64 literal at line " + std::to_string(line));
    char* end = nullptr;
    errno = 0;
    if (s[0] == '-') {
        long long v = std::strtoll(s.c_str(), &end, 0);
        if (errno != 0 || end != s.c_str() + s.size()) {
            throw CompileError("invalid i64 literal '" + raw + "'");
        }
        return static_cast<int64_t>(v);
    }
    unsigned long long v = std::strtoull(s.c_str(), &end, 0);
    if (errno != 0 || end != s.c_str() + s.size()) {
        throw CompileError("invalid i64 literal '" + raw + "'");
    }
    return static_cast<int64_t>(static_cast<uint64_t>(v));
}

float parseF32Lit(const std::string& raw) {
    std::string s = stripUnderscores(raw);
    if (s == "inf" || s == "+inf") return std::numeric_limits<float>::infinity();
    if (s == "-inf") return -std::numeric_limits<float>::infinity();
    if (s == "nan" || s == "+nan") return std::numeric_limits<float>::quiet_NaN();
    if (s == "-nan") return -std::numeric_limits<float>::quiet_NaN();
    return std::strtof(s.c_str(), nullptr);
}

double parseF64Lit(const std::string& raw) {
    std::string s = stripUnderscores(raw);
    if (s == "inf" || s == "+inf") return std::numeric_limits<double>::infinity();
    if (s == "-inf") return -std::numeric_limits<double>::infinity();
    if (s == "nan" || s == "+nan") return std::numeric_limits<double>::quiet_NaN();
    if (s == "-nan") return -std::numeric_limits<double>::quiet_NaN();
    return std::strtod(s.c_str(), nullptr);
}

uint32_t resolveIdxOrName(const std::string& tok,
                          const std::unordered_map<std::string, uint32_t>& names,
                          size_t limit,
                          const char* kind) {
    if (!tok.empty() && tok[0] == '$') {
        auto it = names.find(tok);
        if (it == names.end()) {
            throw CompileError(std::string("wasm encoder: unknown ") + kind + " '" + tok + "'");
        }
        return it->second;
    }
    uint32_t idx = 0;
    auto [ptr, ec] = std::from_chars(tok.data(), tok.data() + tok.size(), idx);
    if (ec != std::errc() || ptr != tok.data() + tok.size() || idx >= limit) {
        throw CompileError(std::string("wasm encoder: invalid ") + kind + " '" + tok + "'");
    }
    return idx;
}

class WatBinaryEncoder {
public:
    explicit WatBinaryEncoder(const WatModule& wat) : wat_(wat) {
        for (const auto& td : wat_.types) {
            types_.push_back(td.sig);
        }
        for (const auto& e : kStdNumericTable) {
            stdOpByName_[e.name] = e.byte;
        }
        for (const auto& e : kFcTruncSatTable) {
            fcOpByName_[e.name] = e.subop;
        }
        optrichOpByName_ = {
            {"handle.null",      OptrichSubOp::HandleNull},
            {"handle.to_i32",    OptrichSubOp::HandleToI32},
            {"handle.from_i32",  OptrichSubOp::HandleFromI32},
            {"funcref.to_i32",   OptrichSubOp::FuncRefToI32},
            {"funcref.from_i32", OptrichSubOp::FuncRefFromI32},
            {"mem.alloc",        OptrichSubOp::MemAlloc},
            {"mem.free",         OptrichSubOp::MemFree},
            {"mem.frame_alloc",  OptrichSubOp::MemFrameAlloc},
            {"mem.frame_free",   OptrichSubOp::MemFrameFree},
            {"mem.realloc",      OptrichSubOp::MemRealloc},
            {"mem.len",          OptrichSubOp::MemLen},
            {"mem.is_null",      OptrichSubOp::MemIsNull},
            {"mem.eq",           OptrichSubOp::MemEq},
            {"mem.read_u8",      OptrichSubOp::MemReadU8},
            {"mem.read_i8",      OptrichSubOp::MemReadI8},
            {"mem.read_u16",     OptrichSubOp::MemReadU16},
            {"mem.read_i16",     OptrichSubOp::MemReadI16},
            {"mem.read_i32",     OptrichSubOp::MemReadI32},
            {"mem.read_i64",     OptrichSubOp::MemReadI64},
            {"mem.read_f32",     OptrichSubOp::MemReadF32},
            {"mem.read_f64",     OptrichSubOp::MemReadF64},
            {"mem.read_handle",  OptrichSubOp::MemReadHandle},
            {"mem.read_func",    OptrichSubOp::MemReadFunc},
            {"mem.read_ptr",     OptrichSubOp::MemReadPtr},
            {"mem.write_u8",     OptrichSubOp::MemWriteU8},
            {"mem.write_u16",    OptrichSubOp::MemWriteU16},
            {"mem.write_i32",    OptrichSubOp::MemWriteI32},
            {"mem.write_i64",    OptrichSubOp::MemWriteI64},
            {"mem.write_f32",    OptrichSubOp::MemWriteF32},
            {"mem.write_f64",    OptrichSubOp::MemWriteF64},
            {"mem.write_handle", OptrichSubOp::MemWriteHandle},
            {"mem.write_func",   OptrichSubOp::MemWriteFunc},
            {"mem.write_ptr",    OptrichSubOp::MemWritePtr},
            {"mem.copy",         OptrichSubOp::MemCopy},
            {"mem.fill",         OptrichSubOp::MemFill},
            {"mem.cmp",          OptrichSubOp::MemCmp},
            {"ptr.add",          OptrichSubOp::PtrAdd},
            {"ptr.alloc",        OptrichSubOp::PtrAlloc},
            {"ptr.free",         OptrichSubOp::PtrFree},
            {"ptr.frame_alloc",  OptrichSubOp::PtrFrameAlloc},
            {"ptr.frame_free",   OptrichSubOp::PtrFrameFree},
            {"ptr.realloc",      OptrichSubOp::PtrRealloc},
            {"ptr.len",          OptrichSubOp::PtrLen},
            {"ptr.read_u8",      OptrichSubOp::PtrReadU8},
            {"ptr.read_i8",      OptrichSubOp::PtrReadI8},
            {"ptr.read_u16",     OptrichSubOp::PtrReadU16},
            {"ptr.read_i16",     OptrichSubOp::PtrReadI16},
            {"ptr.read_i32",     OptrichSubOp::PtrReadI32},
            {"ptr.read_i64",     OptrichSubOp::PtrReadI64},
            {"ptr.read_f32",     OptrichSubOp::PtrReadF32},
            {"ptr.read_f64",     OptrichSubOp::PtrReadF64},
            {"ptr.write_u8",     OptrichSubOp::PtrWriteU8},
            {"ptr.write_u16",    OptrichSubOp::PtrWriteU16},
            {"ptr.write_i32",    OptrichSubOp::PtrWriteI32},
            {"ptr.write_i64",    OptrichSubOp::PtrWriteI64},
            {"ptr.write_f32",    OptrichSubOp::PtrWriteF32},
            {"ptr.write_f64",    OptrichSubOp::PtrWriteF64},
            {"ptr.copy",         OptrichSubOp::PtrCopy},
            {"ptr.fill",         OptrichSubOp::PtrFill},
            {"ptr.cmp",          OptrichSubOp::PtrCmp},
        };
    }

    std::vector<uint8_t> encode() {
        // Encode all function bodies first so any multi-value block types get interned in types_.
        std::vector<std::vector<uint8_t>> encodedBodies;
        encodedBodies.reserve(wat_.funcs.size());
        for (const auto& fn : wat_.funcs) {
            encodedBodies.push_back(encodeFuncBody(fn));
        }

        BinWriter out;
        // Magic + version 1
        static constexpr uint8_t kHeader[8] = {0x00, 0x61, 0x73, 0x6D, 0x01, 0x00, 0x00, 0x00};
        out.bytes(kHeader, 8);

        // Section 1: Type
        if (!types_.empty()) {
            BinWriter sec;
            sec.u32(static_cast<uint32_t>(types_.size()));
            for (const auto& sig : types_) {
                sec.u8(0x60);
                sec.u32(static_cast<uint32_t>(sig.params.size()));
                for (ValType t : sig.params) sec.u8(encodeValType(t));
                sec.u32(static_cast<uint32_t>(sig.results.size()));
                for (ValType t : sig.results) sec.u8(encodeValType(t));
            }
            out.section(1, sec.buf);
        }

        // Section 2: Import
        if (!wat_.imports.empty()) {
            BinWriter sec;
            sec.u32(static_cast<uint32_t>(wat_.imports.size()));
            for (const auto& imp : wat_.imports) {
                sec.str(imp.module);
                sec.str(imp.field);
                sec.u8(0x00); // func import
                sec.u32(imp.typeIdx);
            }
            out.section(2, sec.buf);
        }

        // Section 3: Function
        if (!wat_.funcs.empty()) {
            BinWriter sec;
            sec.u32(static_cast<uint32_t>(wat_.funcs.size()));
            for (const auto& fn : wat_.funcs) {
                sec.u32(fn.typeIdx);
            }
            out.section(3, sec.buf);
        }

        // Section 6: Global
        if (!wat_.globals.empty()) {
            BinWriter sec;
            sec.u32(static_cast<uint32_t>(wat_.globals.size()));
            for (const auto& g : wat_.globals) {
                sec.u8(encodeValType(g.type));
                sec.u8(g.isMutable ? 0x01 : 0x00);
                encodeGlobalInit(g, sec);
                sec.u8(0x0B); // end
            }
            out.section(6, sec.buf);
        }

        // Section 7: Export
        if (!wat_.exports.empty()) {
            BinWriter sec;
            sec.u32(static_cast<uint32_t>(wat_.exports.size()));
            for (const auto& ex : wat_.exports) {
                sec.str(ex.name);
                if (ex.kind == WatExport::Kind::Func) {
                    sec.u8(0x00);
                    sec.u32(resolveIdxOrName(ex.target, wat_.funcNames, wat_.totalFuncCount(), "function"));
                } else {
                    sec.u8(0x03);
                    sec.u32(resolveIdxOrName(ex.target, wat_.globalNames, wat_.globals.size(), "global"));
                }
            }
            out.section(7, sec.buf);
        }

        // Section 8: Start
        if (wat_.startFunc.has_value()) {
            BinWriter sec;
            sec.u32(resolveIdxOrName(*wat_.startFunc, wat_.funcNames, wat_.totalFuncCount(), "start function"));
            out.section(8, sec.buf);
        }

        // Section 10: Code
        if (!encodedBodies.empty()) {
            BinWriter sec;
            sec.u32(static_cast<uint32_t>(encodedBodies.size()));
            for (const auto& body : encodedBodies) {
                sec.u32(static_cast<uint32_t>(body.size()));
                sec.bytes(body.data(), body.size());
            }
            out.section(10, sec.buf);
        }

        // Section 11: Data (passive segments: flag 0x01 + len + bytes)
        if (!wat_.dataSegments.empty()) {
            BinWriter sec;
            sec.u32(static_cast<uint32_t>(wat_.dataSegments.size()));
            for (const auto& d : wat_.dataSegments) {
                sec.u8(0x01); // passive data segment
                sec.u32(static_cast<uint32_t>(d.bytes.size()));
                sec.bytes(d.bytes.data(), d.bytes.size());
            }
            out.section(11, sec.buf);
        }

        return std::move(out.buf);
    }

private:
    uint32_t internType(const FuncType& sig) {
        for (uint32_t i = 0; i < types_.size(); ++i) {
            if (types_[i] == sig) return i;
        }
        uint32_t idx = static_cast<uint32_t>(types_.size());
        types_.push_back(sig);
        return idx;
    }

    void encodeGlobalInit(const WatGlobal& wg, BinWriter& w) {
        std::string op;
        std::string imm;
        uint32_t line = wg.initExpr[0].line;
        if (wg.initExpr.size() == 1 && wg.initExpr[0].isList() && !wg.initExpr[0].list.empty()) {
            op = wg.initExpr[0].list[0].text;
            if (wg.initExpr[0].list.size() >= 2) imm = wg.initExpr[0].list[1].text;
        } else {
            op = wg.initExpr[0].text;
            if (wg.initExpr.size() >= 2) imm = wg.initExpr[1].text;
        }
        if (op == "i32.const") {
            w.u8(0x41); w.i32(parseI32Lit(imm, line));
        } else if (op == "i64.const") {
            w.u8(0x42); w.i64(parseI64Lit(imm, line));
        } else if (op == "f32.const") {
            w.u8(0x43); w.f32(parseF32Lit(imm));
        } else if (op == "f64.const") {
            w.u8(0x44); w.f64(parseF64Lit(imm));
        } else if (op == "handle.null") {
            w.u8(kOptrichPrefix); w.u8(static_cast<uint8_t>(OptrichSubOp::HandleNull));
        } else if (op == "ref.null") {
            w.u8(0xD0); w.u8(kValTypeFuncRef);
        } else if (op == "ref.func") {
            w.u8(0xD2);
            w.u32(resolveIdxOrName(imm, wat_.funcNames, wat_.totalFuncCount(), "function"));
        } else if (op == "mem.data") {
            w.u8(kOptrichPrefix);
            w.u8(static_cast<uint8_t>(OptrichSubOp::MemData));
            w.u32(resolveIdxOrName(imm, wat_.dataNames, wat_.dataSegments.size(), "data segment"));
        } else if (op == "ptr.data") {
            w.u8(kOptrichPrefix);
            w.u8(static_cast<uint8_t>(OptrichSubOp::PtrData));
            w.u32(resolveIdxOrName(imm, wat_.dataNames, wat_.dataSegments.size(), "data segment"));
        } else {
            throw CompileError("wasm encoder: unsupported global init '" + op + "'");
        }
    }

    struct FuncEncCtx {
        std::unordered_map<std::string, uint32_t> localNames;
        uint32_t localCount = 0;
        std::vector<std::string> labelStack; // index 0 = function root, back() = innermost
    };

    uint32_t resolveLabelDepth(const FuncEncCtx& ctx, const std::string& tok) {
        if (!tok.empty() && tok[0] == '$') {
            for (size_t depth = 0; depth < ctx.labelStack.size(); ++depth) {
                size_t idx = ctx.labelStack.size() - 1 - depth;
                if (ctx.labelStack[idx] == tok) return static_cast<uint32_t>(depth);
            }
            throw CompileError("wasm encoder: unknown label '" + tok + "'");
        }
        uint32_t d = 0;
        auto [ptr, ec] = std::from_chars(tok.data(), tok.data() + tok.size(), d);
        if (ec != std::errc() || ptr != tok.data() + tok.size() || d >= ctx.labelStack.size()) {
            throw CompileError("wasm encoder: invalid label depth '" + tok + "'");
        }
        return d;
    }

    void encodeBlockType(const std::vector<ValType>& results, BinWriter& w) {
        if (results.empty()) {
            w.u8(0x40);
        } else if (results.size() == 1) {
            w.u8(encodeValType(results[0]));
        } else {
            FuncType sig;
            sig.results = results;
            uint32_t tidx = internType(sig);
            w.i32(static_cast<int32_t>(tidx));
        }
    }

    std::vector<uint8_t> encodeFuncBody(const WatFunc& wf) {
        FuncEncCtx ctx;
        ctx.localCount = static_cast<uint32_t>(wf.sig.params.size() + wf.locals.size());
        for (uint32_t i = 0; i < wf.sig.params.size(); ++i) {
            if (i < wf.paramNames.size() && !wf.paramNames[i].empty()) {
                ctx.localNames[wf.paramNames[i]] = i;
            }
        }
        for (uint32_t i = 0; i < wf.locals.size(); ++i) {
            if (!wf.locals[i].name.empty()) {
                ctx.localNames[wf.locals[i].name] = static_cast<uint32_t>(wf.sig.params.size()) + i;
            }
        }
        ctx.labelStack.push_back(""); // function frame

        BinWriter body;
        // Run-length encode non-param locals
        std::vector<std::pair<uint32_t, ValType>> groups;
        for (const auto& loc : wf.locals) {
            if (!groups.empty() && groups.back().second == loc.type) {
                groups.back().first++;
            } else {
                groups.emplace_back(1, loc.type);
            }
        }
        body.u32(static_cast<uint32_t>(groups.size()));
        for (const auto& [cnt, ty] : groups) {
            body.u32(cnt);
            body.u8(encodeValType(ty));
        }

        encodeSequence(wf.body, 0, wf.body.size(), ctx, body);
        body.u8(0x0B); // function end
        return std::move(body.buf);
    }

    size_t parseBlockHeader(const std::vector<SExpr>& seq,
                            size_t pos,
                            std::string& outLabel,
                            std::vector<ValType>& outResults) {
        if (pos < seq.size() && seq[pos].isAtom() && !seq[pos].text.empty() && seq[pos].text[0] == '$') {
            outLabel = seq[pos].text;
            ++pos;
        }
        while (pos < seq.size() && seq[pos].isList() && !seq[pos].list.empty() &&
               seq[pos].list[0].isAtom() && seq[pos].list[0].text == "result") {
            for (size_t k = 1; k < seq[pos].list.size(); ++k) {
                outResults.push_back(parseValType(seq[pos].list[k].text));
            }
            ++pos;
        }
        return pos;
    }

    void encodeSequence(const std::vector<SExpr>& seq,
                        size_t start,
                        size_t end,
                        FuncEncCtx& ctx,
                        BinWriter& w) {
        size_t i = start;
        while (i < end) {
            const SExpr& node = seq[i];
            if (node.isList()) {
                encodeFolded(node, ctx, w);
                ++i;
            } else {
                i = encodeFlat(seq, i, end, ctx, w);
            }
        }
    }

    void encodeFolded(const SExpr& node, FuncEncCtx& ctx, BinWriter& w) {
        const std::string& op = node.list[0].text;
        uint32_t line = node.line;

        if (op == "block" || op == "loop") {
            std::string label;
            std::vector<ValType> results;
            size_t pos = parseBlockHeader(node.list, 1, label, results);
            w.u8(op == "block" ? 0x02 : 0x03);
            encodeBlockType(results, w);
            ctx.labelStack.push_back(label);
            encodeSequence(node.list, pos, node.list.size(), ctx, w);
            ctx.labelStack.pop_back();
            w.u8(0x0B);
            return;
        }

        if (op == "if") {
            std::string label;
            std::vector<ValType> results;
            size_t pos = parseBlockHeader(node.list, 1, label, results);
            size_t thenIdx = node.list.size();
            size_t elseIdx = node.list.size();
            for (size_t k = pos; k < node.list.size(); ++k) {
                if (node.list[k].isList() && !node.list[k].list.empty() && node.list[k].list[0].isAtom()) {
                    if (node.list[k].list[0].text == "then" && thenIdx == node.list.size()) thenIdx = k;
                    else if (node.list[k].list[0].text == "else" && elseIdx == node.list.size()) elseIdx = k;
                }
            }
            if (thenIdx == node.list.size()) {
                throw CompileError("wasm encoder: folded (if ...) missing (then ...)");
            }
            // Condition expressions precede (then ...)
            encodeSequence(node.list, pos, thenIdx, ctx, w);
            w.u8(0x04);
            encodeBlockType(results, w);
            ctx.labelStack.push_back(label);
            encodeSequence(node.list[thenIdx].list, 1, node.list[thenIdx].list.size(), ctx, w);
            if (elseIdx != node.list.size()) {
                w.u8(0x05);
                encodeSequence(node.list[elseIdx].list, 1, node.list[elseIdx].list.size(), ctx, w);
            }
            ctx.labelStack.pop_back();
            w.u8(0x0B);
            return;
        }

        // Standard folded instruction: collect immediates, evaluate nested operands, emit op
        size_t pos = 1;
        std::vector<std::string> imms;
        if (op == "call_ref") {
            if (pos < node.list.size() && node.list[pos].isList() && !node.list[pos].list.empty() &&
                node.list[pos].list[0].isAtom() && node.list[pos].list[0].text == "type") {
                imms.push_back(node.list[pos].list[1].text);
                ++pos;
            } else if (pos < node.list.size() && node.list[pos].isAtom()) {
                imms.push_back(node.list[pos].text);
                ++pos;
            }
        } else if (op == "br_table") {
            while (pos < node.list.size() && node.list[pos].isAtom()) {
                imms.push_back(node.list[pos].text);
                ++pos;
            }
        } else if (op == "local.get" || op == "local.set" || op == "local.tee" ||
                   op == "global.get" || op == "global.set" ||
                   op == "call" || op == "br" || op == "br_if" ||
                   op == "i32.const" || op == "i64.const" ||
                   op == "f32.const" || op == "f64.const" ||
                   op == "ref.null" || op == "ref.func" || op == "mem.data" || op == "ptr.data") {
            if (pos < node.list.size() && node.list[pos].isAtom()) {
                imms.push_back(node.list[pos].text);
                ++pos;
            }
        }

        encodeSequence(node.list, pos, node.list.size(), ctx, w);
        emitOpcode(op, imms, line, ctx, w);
    }

    size_t encodeFlat(const std::vector<SExpr>& seq,
                      size_t pos,
                      size_t end,
                      FuncEncCtx& ctx,
                      BinWriter& w) {
        const std::string& op = seq[pos].text;
        uint32_t line = seq[pos].line;
        ++pos;

        if (op == "block" || op == "loop") {
            std::string label;
            std::vector<ValType> results;
            pos = parseBlockHeader(seq, pos, label, results);
            w.u8(op == "block" ? 0x02 : 0x03);
            encodeBlockType(results, w);
            ctx.labelStack.push_back(label);
            return pos;
        }
        if (op == "if") {
            std::string label;
            std::vector<ValType> results;
            pos = parseBlockHeader(seq, pos, label, results);
            w.u8(0x04);
            encodeBlockType(results, w);
            ctx.labelStack.push_back(label);
            return pos;
        }
        if (op == "else") {
            w.u8(0x05);
            if (pos < end && seq[pos].isAtom() && !seq[pos].text.empty() && seq[pos].text[0] == '$') ++pos;
            return pos;
        }
        if (op == "end") {
            ctx.labelStack.pop_back();
            w.u8(0x0B);
            if (pos < end && seq[pos].isAtom() && !seq[pos].text.empty() && seq[pos].text[0] == '$') ++pos;
            return pos;
        }

        std::vector<std::string> imms;
        if (op == "call_ref") {
            if (pos < end && seq[pos].isList() && !seq[pos].list.empty() &&
                seq[pos].list[0].isAtom() && seq[pos].list[0].text == "type") {
                imms.push_back(seq[pos].list[1].text);
                ++pos;
            } else if (pos < end && seq[pos].isAtom()) {
                imms.push_back(seq[pos].text);
                ++pos;
            }
        } else if (op == "br_table") {
            while (pos < end && seq[pos].isAtom()) {
                const std::string& t = seq[pos].text;
                bool isLbl = (!t.empty() && t[0] == '$') || (!t.empty() && std::isdigit(static_cast<unsigned char>(t[0])));
                if (!isLbl) break;
                imms.push_back(t);
                ++pos;
            }
        } else if (op == "local.get" || op == "local.set" || op == "local.tee" ||
                   op == "global.get" || op == "global.set" ||
                   op == "call" || op == "br" || op == "br_if" ||
                   op == "i32.const" || op == "i64.const" ||
                   op == "f32.const" || op == "f64.const" ||
                   op == "ref.null" || op == "ref.func" || op == "mem.data" || op == "ptr.data") {
            if (pos < end && seq[pos].isAtom()) {
                imms.push_back(seq[pos].text);
                ++pos;
            }
        }

        emitOpcode(op, imms, line, ctx, w);
        return pos;
    }

    void emitOpcode(const std::string& op,
                    const std::vector<std::string>& imms,
                    uint32_t line,
                    FuncEncCtx& ctx,
                    BinWriter& w) {
        if (op == "unreachable") { w.u8(0x00); return; }
        if (op == "nop")         { w.u8(0x01); return; }
        if (op == "br")          { w.u8(0x0C); w.u32(resolveLabelDepth(ctx, imms.at(0))); return; }
        if (op == "br_if")       { w.u8(0x0D); w.u32(resolveLabelDepth(ctx, imms.at(0))); return; }
        if (op == "br_table") {
            w.u8(0x0E);
            w.u32(static_cast<uint32_t>(imms.size() - 1));
            for (const auto& lbl : imms) w.u32(resolveLabelDepth(ctx, lbl));
            return;
        }
        if (op == "return")      { w.u8(0x0F); return; }
        if (op == "call") {
            w.u8(0x10);
            w.u32(resolveIdxOrName(imms.at(0), wat_.funcNames, wat_.totalFuncCount(), "function"));
            return;
        }
        if (op == "call_ref") {
            w.u8(0x14);
            w.u32(resolveIdxOrName(imms.at(0), wat_.typeNames, wat_.types.size(), "type"));
            return;
        }
        if (op == "drop")        { w.u8(0x1A); return; }
        if (op == "select")      { w.u8(0x1B); return; }
        if (op == "local.get")   { w.u8(0x20); w.u32(resolveIdxOrName(imms.at(0), ctx.localNames, ctx.localCount, "local")); return; }
        if (op == "local.set")   { w.u8(0x21); w.u32(resolveIdxOrName(imms.at(0), ctx.localNames, ctx.localCount, "local")); return; }
        if (op == "local.tee")   { w.u8(0x22); w.u32(resolveIdxOrName(imms.at(0), ctx.localNames, ctx.localCount, "local")); return; }
        if (op == "global.get")  { w.u8(0x23); w.u32(resolveIdxOrName(imms.at(0), wat_.globalNames, wat_.globals.size(), "global")); return; }
        if (op == "global.set")  { w.u8(0x24); w.u32(resolveIdxOrName(imms.at(0), wat_.globalNames, wat_.globals.size(), "global")); return; }
        if (op == "i32.const")   { w.u8(0x41); w.i32(parseI32Lit(imms.at(0), line)); return; }
        if (op == "i64.const")   { w.u8(0x42); w.i64(parseI64Lit(imms.at(0), line)); return; }
        if (op == "f32.const")   { w.u8(0x43); w.f32(parseF32Lit(imms.at(0))); return; }
        if (op == "f64.const")   { w.u8(0x44); w.f64(parseF64Lit(imms.at(0))); return; }
        if (op == "ref.null")    { w.u8(0xD0); w.u8(kValTypeFuncRef); return; }
        if (op == "ref.is_null") { w.u8(0xD1); return; }
        if (op == "ref.func") {
            w.u8(0xD2);
            w.u32(resolveIdxOrName(imms.at(0), wat_.funcNames, wat_.totalFuncCount(), "function"));
            return;
        }
        if (op == "mem.data") {
            w.u8(kOptrichPrefix);
            w.u8(static_cast<uint8_t>(OptrichSubOp::MemData));
            w.u32(resolveIdxOrName(imms.at(0), wat_.dataNames, wat_.dataSegments.size(), "data segment"));
            return;
        }
        if (op == "ptr.data") {
            w.u8(kOptrichPrefix);
            w.u8(static_cast<uint8_t>(OptrichSubOp::PtrData));
            w.u32(resolveIdxOrName(imms.at(0), wat_.dataNames, wat_.dataSegments.size(), "data segment"));
            return;
        }

        if (auto it = stdOpByName_.find(op); it != stdOpByName_.end()) {
            w.u8(it->second);
            return;
        }
        if (auto it = fcOpByName_.find(op); it != fcOpByName_.end()) {
            w.u8(0xFC);
            w.u32(it->second);
            return;
        }
        if (auto it = optrichOpByName_.find(op); it != optrichOpByName_.end()) {
            w.u8(kOptrichPrefix);
            w.u8(static_cast<uint8_t>(it->second));
            return;
        }

        throw CompileError("wasm encoder: unknown instruction '" + op + "' at line " + std::to_string(line));
    }

    const WatModule& wat_;
    std::vector<FuncType> types_;
    std::unordered_map<std::string, uint8_t> stdOpByName_;
    std::unordered_map<std::string, uint8_t> fcOpByName_;
    std::unordered_map<std::string, OptrichSubOp> optrichOpByName_;
};

// ============================================================================
// Optrich Wasm Binary -> CompiledModule Direct Decoder & Validator
// ============================================================================
class WasmFuncDecoder {
public:
    WasmFuncDecoder(const CompiledModule& mod, uint32_t definedIdx, uint32_t typeIdx)
        : mod_(mod), definedIdx_(definedIdx) {
        out_.name        = "$f" + std::to_string(mod.imports.size() + definedIdx);
        out_.sig         = mod.types.at(typeIdx);
        out_.typeIdx     = typeIdx;
        out_.paramCount  = static_cast<uint32_t>(out_.sig.params.size());
        out_.resultCount = static_cast<uint32_t>(out_.sig.results.size());
        localTypes_      = out_.sig.params;
    }

    CompiledFunc decode(BinReader& r, size_t bodyEnd, bool enablePeephole) {
        uint32_t groupCount = r.u32();
        for (uint32_t g = 0; g < groupCount; ++g) {
            uint32_t cnt = r.u32();
            ValType vt = decodeValType(r.u8());
            for (uint32_t k = 0; k < cnt; ++k) {
                localTypes_.push_back(vt);
            }
        }
        out_.localCount = static_cast<uint32_t>(localTypes_.size());

        // Build lookup tables for numeric ops
        const StdNumericEntry* stdByByte[256] = {};
        for (const auto& e : kStdNumericTable) stdByByte[e.byte] = &e;

        ControlFrame root;
        root.kind = ControlKind::Function;
        root.results = out_.sig.results;
        root.stackHeight = 0;
        ctrl_.push_back(root);

        while (r.pos() < bodyEnd) {
            uint8_t b = r.u8();
            if (b == 0x0B) { // end
                ControlFrame cf = std::move(ctrl_.back());
                validateFrameEnd(cf);
                uint32_t endPc = static_cast<uint32_t>(out_.code.size());
                if (cf.kind == ControlKind::If) {
                    if (!cf.hasElse) {
                        if (!cf.results.empty()) {
                            throw CompileError("wasm binary: if without else cannot produce results");
                        }
                        out_.code[cf.ifJumpIfZeroPc].b = endPc;
                    } else {
                        out_.code[cf.ifThenEndJumpPc].b = endPc;
                    }
                }
                for (uint32_t bIdx : cf.endBranches) out_.branches[bIdx].targetPc = endPc;
                for (uint32_t jPc : cf.endJumps) out_.code[jPc].b = endPc;

                ctrl_.pop_back();
                if (ctrl_.empty()) {
                    emit(Op::Return);
                    break;
                }
                valStack_.resize(cf.stackHeight);
                for (ValType rt : cf.results) pushType(rt);
                continue;
            }

            if (b == 0x05) { // else
                ControlFrame& cf = ctrl_.back();
                if (cf.kind != ControlKind::If || cf.hasElse) {
                    throw CompileError("wasm binary: misplaced else");
                }
                validateFrameEnd(cf);
                cf.ifThenEndJumpPc = static_cast<uint32_t>(out_.code.size());
                emit(Op::Jump, 0, 0);
                out_.code[cf.ifJumpIfZeroPc].b = static_cast<uint32_t>(out_.code.size());
                cf.hasElse = true;
                cf.unreachable = false;
                valStack_.resize(cf.stackHeight);
                continue;
            }

            if (b == 0x02 || b == 0x03 || b == 0x04) { // block, loop, if
                std::vector<ValType> results = readBlockType(r);
                if (b == 0x04) {
                    popExpect(ValType::I32);
                }
                ControlFrame cf;
                cf.kind = (b == 0x02) ? ControlKind::Block
                        : (b == 0x03) ? ControlKind::Loop
                                      : ControlKind::If;
                cf.results = std::move(results);
                cf.stackHeight = valStack_.size();
                if (b == 0x03) {
                    cf.loopStartPc = static_cast<uint32_t>(out_.code.size());
                } else if (b == 0x04) {
                    cf.ifJumpIfZeroPc = static_cast<uint32_t>(out_.code.size());
                    emit(Op::JumpIfZero, 0, 0);
                }
                ctrl_.push_back(std::move(cf));
                continue;
            }

            switch (b) {
                case 0x00: // unreachable
                    emit(Op::Unreachable);
                    markUnreachable();
                    break;
                case 0x01: // nop
                    break;
                case 0x0C: { // br
                    uint32_t depth = r.u32();
                    uint32_t bIdx = emitBranchTo(depth);
                    emit(Op::Br, 0, bIdx);
                    markUnreachable();
                    break;
                }
                case 0x0D: { // br_if
                    uint32_t depth = r.u32();
                    popExpect(ValType::I32);
                    uint32_t bIdx = emitBranchTo(depth);
                    emit(Op::BrIf, 0, bIdx);
                    break;
                }
                case 0x0E: { // br_table
                    uint32_t cnt = r.u32();
                    std::vector<uint32_t> depths;
                    depths.reserve(cnt + 1);
                    for (uint32_t i = 0; i <= cnt; ++i) depths.push_back(r.u32());
                    popExpect(ValType::I32);
                    BrTableInfo tbl;
                    for (uint32_t i = 0; i < cnt; ++i) {
                        tbl.branchIndices.push_back(emitBranchTo(depths[i]));
                    }
                    tbl.defaultBranchIdx = emitBranchTo(depths[cnt]);
                    uint32_t tblIdx = static_cast<uint32_t>(out_.brTables.size());
                    out_.brTables.push_back(std::move(tbl));
                    emit(Op::BrTable, 0, tblIdx);
                    markUnreachable();
                    break;
                }
                case 0x0F: { // return
                    const auto& res = ctrl_.front().results;
                    for (size_t k = res.size(); k-- > 0;) popExpect(res[k]);
                    emit(Op::Return);
                    markUnreachable();
                    break;
                }
                case 0x10: { // call
                    uint32_t fIdx = r.u32();
                    const FuncType& sig = mod_.funcSig(fIdx);
                    for (size_t k = sig.params.size(); k-- > 0;) popExpect(sig.params[k]);
                    if (fIdx < mod_.imports.size()) {
                        emit(Op::CallImport, 0, fIdx);
                    } else {
                        emit(Op::CallLocal, 0, fIdx - static_cast<uint32_t>(mod_.imports.size()));
                    }
                    for (ValType rt : sig.results) pushType(rt);
                    break;
                }
                case 0x14: { // call_ref
                    uint32_t tIdx = r.u32();
                    const FuncType& sig = mod_.types.at(tIdx);
                    popExpect(ValType::FuncRef);
                    for (size_t k = sig.params.size(); k-- > 0;) popExpect(sig.params[k]);
                    emit(Op::CallRef, 0, tIdx);
                    for (ValType rt : sig.results) pushType(rt);
                    break;
                }
                case 0x1A: // drop
                    popAny();
                    emit(Op::Drop);
                    break;
                case 0x1B: { // select
                    popExpect(ValType::I32);
                    StackSlot v2 = popAny();
                    StackSlot v1 = popAny();
                    ValType resT = v1.value_or(v2.value_or(ValType::I32));
                    if (v1.has_value() && v2.has_value() && *v1 != *v2) {
                        throw CompileError("wasm binary: select operand type mismatch");
                    }
                    emit(Op::Select);
                    pushType(resT);
                    break;
                }
                case 0x20: { // local.get
                    uint32_t idx = r.u32();
                    emit(Op::LocalGet, 0, idx);
                    pushType(localTypes_.at(idx));
                    break;
                }
                case 0x21: { // local.set
                    uint32_t idx = r.u32();
                    popExpect(localTypes_.at(idx));
                    emit(Op::LocalSet, 0, idx);
                    break;
                }
                case 0x22: { // local.tee
                    uint32_t idx = r.u32();
                    ValType lt = localTypes_.at(idx);
                    popExpect(lt);
                    emit(Op::LocalTee, 0, idx);
                    pushType(lt);
                    break;
                }
                case 0x23: { // global.get
                    uint32_t idx = r.u32();
                    emit(Op::GlobalGet, 0, idx);
                    pushType(mod_.globals.at(idx).type);
                    break;
                }
                case 0x24: { // global.set
                    uint32_t idx = r.u32();
                    const auto& g = mod_.globals.at(idx);
                    if (!g.isMutable) throw CompileError("wasm binary: global.set on immutable global");
                    popExpect(g.type);
                    emit(Op::GlobalSet, 0, idx);
                    break;
                }
                case 0x41: { // i32.const
                    int32_t v = r.i32();
                    emit(Op::I32Const, 0, static_cast<uint32_t>(v));
                    pushType(ValType::I32);
                    break;
                }
                case 0x42: { // i64.const
                    int64_t v = r.i64();
                    uint32_t cidx = addConst64(static_cast<uint64_t>(v));
                    emit(Op::I64Const, 0, cidx);
                    pushType(ValType::I64);
                    break;
                }
                case 0x43: { // f32.const
                    uint32_t bits = r.f32Bits();
                    emit(Op::F32Const, 0, bits);
                    pushType(ValType::F32);
                    break;
                }
                case 0x44: { // f64.const
                    uint64_t bits = r.f64Bits();
                    uint32_t cidx = addConst64(bits);
                    emit(Op::F64Const, 0, cidx);
                    pushType(ValType::F64);
                    break;
                }
                case 0xD0: { // ref.null
                    uint8_t ht = r.u8();
                    if (ht != kValTypeFuncRef) throw CompileError("wasm binary: unsupported ref.null heap type");
                    emit(Op::RefNullFunc);
                    pushType(ValType::FuncRef);
                    break;
                }
                case 0xD1: // ref.is_null
                    popExpect(ValType::FuncRef);
                    emit(Op::RefIsNull);
                    pushType(ValType::I32);
                    break;
                case 0xD2: { // ref.func
                    uint32_t fIdx = r.u32();
                    if (fIdx >= mod_.totalFuncCount()) throw CompileError("wasm binary: ref.func out of range");
                    emit(Op::RefFunc, 0, fIdx);
                    pushType(ValType::FuncRef);
                    break;
                }
                case 0xFC: { // saturating trunc_sat
                    uint32_t sub = r.u32();
                    if (sub >= 8) throw CompileError("wasm binary: unknown 0xFC sub-opcode " + std::to_string(sub));
                    const auto& e = kFcTruncSatTable[sub];
                    popExpect(e.inT);
                    emit(e.op);
                    pushType(e.outT);
                    break;
                }
                case kOptrichPrefix: {
                    decodeOptrichOp(r);
                    break;
                }
                default: {
                    if (const StdNumericEntry* e = stdByByte[b]) {
                        if (e->arity == 2) popExpect(e->inT);
                        popExpect(e->inT);
                        emit(e->op);
                        pushType(e->outT);
                    } else {
                        throw CompileError("wasm binary: unsupported opcode 0x" + std::to_string(b));
                    }
                    break;
                }
            }
        }

        if (!ctrl_.empty()) {
            throw CompileError("wasm binary: unclosed control block in function body");
        }
        if (enablePeephole) {
            optimizeCompiledFunc(out_);
        }
        return std::move(out_);
    }

private:
    enum class ControlKind : uint8_t { Function, Block, Loop, If };

    struct ControlFrame {
        ControlKind kind = ControlKind::Block;
        std::vector<ValType> results;
        size_t stackHeight = 0;
        bool unreachable = false;
        uint32_t loopStartPc = 0;
        uint32_t ifJumpIfZeroPc = 0;
        uint32_t ifThenEndJumpPc = 0;
        bool hasElse = false;
        std::vector<uint32_t> endBranches;
        std::vector<uint32_t> endJumps;
    };

    using StackSlot = std::optional<ValType>;

    void emit(Op op, uint16_t a = 0, uint32_t b = 0) {
        out_.code.push_back(Instr{op, a, b});
    }

    uint32_t addConst64(uint64_t bits) {
        uint32_t idx = static_cast<uint32_t>(out_.constPool.size());
        out_.constPool.push_back(bits);
        return idx;
    }

    void pushType(ValType t) {
        valStack_.push_back(t);
        if (valStack_.size() > out_.maxStack) {
            out_.maxStack = static_cast<uint32_t>(valStack_.size());
        }
    }

    StackSlot popAny() {
        ControlFrame& cf = ctrl_.back();
        if (valStack_.size() == cf.stackHeight) {
            if (cf.unreachable) return std::nullopt;
            throw CompileError("wasm binary: stack underflow");
        }
        StackSlot top = valStack_.back();
        valStack_.pop_back();
        return top;
    }

    void popExpect(ValType expected) {
        StackSlot s = popAny();
        if (s.has_value() && *s != expected) {
            throw CompileError(std::string("wasm binary: type mismatch: expected ") +
                               valTypeName(expected) + ", got " + valTypeName(*s));
        }
    }

    void markUnreachable() {
        ctrl_.back().unreachable = true;
        valStack_.resize(ctrl_.back().stackHeight);
    }

    void validateFrameEnd(const ControlFrame& cf) {
        if (cf.unreachable) {
            for (size_t k = cf.results.size(); k-- > 0;) popExpect(cf.results[k]);
            return;
        }
        size_t expectedSize = cf.stackHeight + cf.results.size();
        if (valStack_.size() != expectedSize) {
            throw CompileError("wasm binary: block stack height mismatch");
        }
        for (size_t k = 0; k < cf.results.size(); ++k) {
            StackSlot s = valStack_[cf.stackHeight + k];
            if (s.has_value() && *s != cf.results[k]) {
                throw CompileError("wasm binary: block result type mismatch");
            }
        }
    }

    std::vector<ValType> readBlockType(BinReader& r) {
        uint8_t p = r.peek();
        if (p == 0x40) { r.u8(); return {}; }
        if (p == kValTypeI32 || p == kValTypeI64 || p == kValTypeF32 ||
            p == kValTypeF64 || p == kValTypeFuncRef || p == kValTypeHandle) {
            r.u8();
            return {decodeValType(p)};
        }
        int32_t tidx = r.i32();
        if (tidx < 0 || static_cast<size_t>(tidx) >= mod_.types.size()) {
            throw CompileError("wasm binary: invalid block type index");
        }
        return mod_.types[static_cast<size_t>(tidx)].results;
    }

    uint32_t emitBranchTo(uint32_t depth) {
        if (depth >= ctrl_.size()) throw CompileError("wasm binary: branch depth out of range");
        ControlFrame& target = ctrl_[ctrl_.size() - 1 - depth];
        const std::vector<ValType> empty;
        const std::vector<ValType>& branchTypes = (target.kind == ControlKind::Loop) ? empty : target.results;
        const uint32_t arity = static_cast<uint32_t>(branchTypes.size());

        // Validate branch operands without permanently consuming (caller may be br_if)
        std::vector<StackSlot> saved;
        saved.reserve(arity);
        for (size_t k = arity; k-- > 0;) {
            StackSlot s = popAny();
            if (s.has_value() && *s != branchTypes[k]) {
                throw CompileError("wasm binary: branch operand type mismatch");
            }
            saved.push_back(s);
        }
        for (size_t k = saved.size(); k-- > 0;) {
            valStack_.push_back(saved[k]);
        }

        uint32_t dropCount = 0;
        if (!ctrl_.back().unreachable) {
            size_t curHeight = valStack_.size();
            if (curHeight >= target.stackHeight + arity) {
                dropCount = static_cast<uint32_t>(curHeight - target.stackHeight - arity);
            }
        }

        uint32_t bIdx = static_cast<uint32_t>(out_.branches.size());
        BranchInfo bi;
        bi.dropCount = dropCount;
        bi.arity = arity;
        if (target.kind == ControlKind::Loop) {
            bi.targetPc = target.loopStartPc;
        } else {
            bi.targetPc = 0;
            target.endBranches.push_back(bIdx);
        }
        out_.branches.push_back(bi);
        return bIdx;
    }

    void decodeOptrichOp(BinReader& r) {
        auto sub = static_cast<OptrichSubOp>(r.u8());
        switch (sub) {
            case OptrichSubOp::HandleNull:
                emit(Op::HandleNull); pushType(ValType::Handle); break;
            case OptrichSubOp::HandleToI32:
                popExpect(ValType::Handle); emit(Op::HandleToI32); pushType(ValType::I32); break;
            case OptrichSubOp::HandleFromI32:
                popExpect(ValType::I32); emit(Op::HandleFromI32); pushType(ValType::Handle); break;
            case OptrichSubOp::FuncRefToI32:
                popExpect(ValType::FuncRef); emit(Op::FuncRefToI32); pushType(ValType::I32); break;
            case OptrichSubOp::FuncRefFromI32:
                popExpect(ValType::I32); emit(Op::FuncRefFromI32); pushType(ValType::FuncRef); break;

            case OptrichSubOp::MemAlloc:
                popExpect(ValType::I32); emit(Op::MemAlloc); pushType(ValType::Handle); break;
            case OptrichSubOp::MemFree:
                popExpect(ValType::Handle); emit(Op::MemFree); break;
            case OptrichSubOp::MemFrameAlloc:
                popExpect(ValType::I32); emit(Op::MemFrameAlloc); pushType(ValType::Handle); break;
            case OptrichSubOp::MemFrameFree:
                popExpect(ValType::Handle); emit(Op::MemFrameFree); break;
            case OptrichSubOp::MemRealloc:
                popExpect(ValType::I32); popExpect(ValType::Handle); emit(Op::MemRealloc); pushType(ValType::Handle); break;
            case OptrichSubOp::MemLen:
                popExpect(ValType::Handle); emit(Op::MemLen); pushType(ValType::I32); break;
            case OptrichSubOp::MemIsNull:
                popExpect(ValType::Handle); emit(Op::MemIsNull); pushType(ValType::I32); break;
            case OptrichSubOp::MemEq:
                popExpect(ValType::Handle); popExpect(ValType::Handle); emit(Op::MemEq); pushType(ValType::I32); break;
            case OptrichSubOp::MemData: {
                uint32_t dIdx = r.u32();
                if (dIdx >= mod_.dataSegments.size()) {
                    throw CompileError("wasm binary: mem.data index out of range");
                }
                emit(Op::MemData, 0, dIdx);
                pushType(ValType::Handle);
                break;
            }

            case OptrichSubOp::MemReadU8:     popExpect(ValType::I32); popExpect(ValType::Handle); emit(Op::MemReadU8);  pushType(ValType::I32); break;
            case OptrichSubOp::MemReadI8:     popExpect(ValType::I32); popExpect(ValType::Handle); emit(Op::MemReadI8);  pushType(ValType::I32); break;
            case OptrichSubOp::MemReadU16:    popExpect(ValType::I32); popExpect(ValType::Handle); emit(Op::MemReadU16); pushType(ValType::I32); break;
            case OptrichSubOp::MemReadI16:    popExpect(ValType::I32); popExpect(ValType::Handle); emit(Op::MemReadI16); pushType(ValType::I32); break;
            case OptrichSubOp::MemReadI32:    popExpect(ValType::I32); popExpect(ValType::Handle); emit(Op::MemReadI32); pushType(ValType::I32); break;
            case OptrichSubOp::MemReadI64:    popExpect(ValType::I32); popExpect(ValType::Handle); emit(Op::MemReadI64); pushType(ValType::I64); break;
            case OptrichSubOp::MemReadF32:    popExpect(ValType::I32); popExpect(ValType::Handle); emit(Op::MemReadI32); pushType(ValType::F32); break;
            case OptrichSubOp::MemReadF64:    popExpect(ValType::I32); popExpect(ValType::Handle); emit(Op::MemReadI64); pushType(ValType::F64); break;
            case OptrichSubOp::MemReadHandle: popExpect(ValType::I32); popExpect(ValType::Handle); emit(Op::MemReadI32); pushType(ValType::Handle); break;
            case OptrichSubOp::MemReadFunc:   popExpect(ValType::I32); popExpect(ValType::Handle); emit(Op::MemReadI32); pushType(ValType::FuncRef); break;
            case OptrichSubOp::MemReadPtr:
                popExpect(ValType::I32); popExpect(ValType::Handle);
                emit(Op::MemReadPtr);
                pushType(ValType::Handle); pushType(ValType::I32);
                break;

            case OptrichSubOp::MemWriteU8:     popExpect(ValType::I32);     popExpect(ValType::I32); popExpect(ValType::Handle); emit(Op::MemWriteU8); break;
            case OptrichSubOp::MemWriteU16:    popExpect(ValType::I32);     popExpect(ValType::I32); popExpect(ValType::Handle); emit(Op::MemWriteU16); break;
            case OptrichSubOp::MemWriteI32:    popExpect(ValType::I32);     popExpect(ValType::I32); popExpect(ValType::Handle); emit(Op::MemWriteI32); break;
            case OptrichSubOp::MemWriteI64:    popExpect(ValType::I64);     popExpect(ValType::I32); popExpect(ValType::Handle); emit(Op::MemWriteI64); break;
            case OptrichSubOp::MemWriteF32:    popExpect(ValType::F32);     popExpect(ValType::I32); popExpect(ValType::Handle); emit(Op::MemWriteI32); break;
            case OptrichSubOp::MemWriteF64:    popExpect(ValType::F64);     popExpect(ValType::I32); popExpect(ValType::Handle); emit(Op::MemWriteI64); break;
            case OptrichSubOp::MemWriteHandle: popExpect(ValType::Handle);  popExpect(ValType::I32); popExpect(ValType::Handle); emit(Op::MemWriteI32); break;
            case OptrichSubOp::MemWriteFunc:   popExpect(ValType::FuncRef); popExpect(ValType::I32); popExpect(ValType::Handle); emit(Op::MemWriteI32); break;
            case OptrichSubOp::MemWritePtr:
                popExpect(ValType::I32); popExpect(ValType::Handle);
                popExpect(ValType::I32); popExpect(ValType::Handle);
                emit(Op::MemWritePtr);
                break;

            case OptrichSubOp::MemCopy:
                popExpect(ValType::I32); popExpect(ValType::I32); popExpect(ValType::Handle);
                popExpect(ValType::I32); popExpect(ValType::Handle);
                emit(Op::MemCopy);
                break;
            case OptrichSubOp::MemFill:
                popExpect(ValType::I32); popExpect(ValType::I32);
                popExpect(ValType::I32); popExpect(ValType::Handle);
                emit(Op::MemFill);
                break;
            case OptrichSubOp::MemCmp:
                popExpect(ValType::I32); popExpect(ValType::I32); popExpect(ValType::Handle);
                popExpect(ValType::I32); popExpect(ValType::Handle);
                emit(Op::MemCmp);
                pushType(ValType::I32);
                break;

            case OptrichSubOp::PtrAdd:
                popExpect(ValType::I32); popExpect(ValType::I64); emit(Op::PtrAdd); pushType(ValType::I64); break;
            case OptrichSubOp::PtrAlloc:
                popExpect(ValType::I32); emit(Op::PtrAlloc); pushType(ValType::I64); break;
            case OptrichSubOp::PtrFree:
                popExpect(ValType::I64); emit(Op::PtrFree); break;
            case OptrichSubOp::PtrFrameAlloc:
                popExpect(ValType::I32); emit(Op::PtrFrameAlloc); pushType(ValType::I64); break;
            case OptrichSubOp::PtrFrameFree:
                popExpect(ValType::I64); emit(Op::PtrFrameFree); break;
            case OptrichSubOp::PtrRealloc:
                popExpect(ValType::I32); popExpect(ValType::I64); emit(Op::PtrRealloc); pushType(ValType::I64); break;
            case OptrichSubOp::PtrLen:
                popExpect(ValType::I64); emit(Op::PtrLen); pushType(ValType::I32); break;
            case OptrichSubOp::PtrData: {
                uint32_t dIdx = r.u32();
                if (dIdx >= mod_.dataSegments.size()) {
                    throw CompileError("wasm binary: ptr.data index out of range");
                }
                emit(Op::PtrData, 0, dIdx);
                pushType(ValType::I64);
                break;
            }
            case OptrichSubOp::PtrReadU8:  popExpect(ValType::I32); popExpect(ValType::I64); emit(Op::PtrReadU8);  pushType(ValType::I32); break;
            case OptrichSubOp::PtrReadI8:  popExpect(ValType::I32); popExpect(ValType::I64); emit(Op::PtrReadI8);  pushType(ValType::I32); break;
            case OptrichSubOp::PtrReadU16: popExpect(ValType::I32); popExpect(ValType::I64); emit(Op::PtrReadU16); pushType(ValType::I32); break;
            case OptrichSubOp::PtrReadI16: popExpect(ValType::I32); popExpect(ValType::I64); emit(Op::PtrReadI16); pushType(ValType::I32); break;
            case OptrichSubOp::PtrReadI32: popExpect(ValType::I32); popExpect(ValType::I64); emit(Op::PtrReadI32); pushType(ValType::I32); break;
            case OptrichSubOp::PtrReadI64: popExpect(ValType::I32); popExpect(ValType::I64); emit(Op::PtrReadI64); pushType(ValType::I64); break;
            case OptrichSubOp::PtrReadF32: popExpect(ValType::I32); popExpect(ValType::I64); emit(Op::PtrReadI32); pushType(ValType::F32); break;
            case OptrichSubOp::PtrReadF64: popExpect(ValType::I32); popExpect(ValType::I64); emit(Op::PtrReadI64); pushType(ValType::F64); break;
            case OptrichSubOp::PtrWriteU8:  popExpect(ValType::I32); popExpect(ValType::I32); popExpect(ValType::I64); emit(Op::PtrWriteU8);  break;
            case OptrichSubOp::PtrWriteU16: popExpect(ValType::I32); popExpect(ValType::I32); popExpect(ValType::I64); emit(Op::PtrWriteU16); break;
            case OptrichSubOp::PtrWriteI32: popExpect(ValType::I32); popExpect(ValType::I32); popExpect(ValType::I64); emit(Op::PtrWriteI32); break;
            case OptrichSubOp::PtrWriteI64: popExpect(ValType::I64); popExpect(ValType::I32); popExpect(ValType::I64); emit(Op::PtrWriteI64); break;
            case OptrichSubOp::PtrWriteF32: popExpect(ValType::F32); popExpect(ValType::I32); popExpect(ValType::I64); emit(Op::PtrWriteI32); break;
            case OptrichSubOp::PtrWriteF64: popExpect(ValType::F64); popExpect(ValType::I32); popExpect(ValType::I64); emit(Op::PtrWriteI64); break;
            case OptrichSubOp::PtrCopy:
                popExpect(ValType::I32); popExpect(ValType::I64); popExpect(ValType::I64);
                emit(Op::PtrCopy);
                break;
            case OptrichSubOp::PtrFill:
                popExpect(ValType::I32); popExpect(ValType::I32); popExpect(ValType::I64);
                emit(Op::PtrFill);
                break;
            case OptrichSubOp::PtrCmp:
                popExpect(ValType::I32); popExpect(ValType::I64); popExpect(ValType::I64);
                emit(Op::PtrCmp);
                pushType(ValType::I32);
                break;
            default:
                throw CompileError("wasm binary: unknown 0xF0 sub-opcode " + std::to_string(static_cast<int>(sub)));
        }
    }

    const CompiledModule& mod_;
    uint32_t definedIdx_ = 0;
    CompiledFunc out_;
    std::vector<ValType> localTypes_;
    std::vector<StackSlot> valStack_;
    std::vector<ControlFrame> ctrl_;
};

} // namespace

std::vector<uint8_t> encodeWatModuleToWasm(const WatModule& wat) {
    WatBinaryEncoder enc(wat);
    return enc.encode();
}

std::vector<uint8_t> encodeWatToWasm(std::string_view watSrc) {
    WatModule wat = parseWatModule(watSrc);
    return encodeWatModuleToWasm(wat);
}

CompiledModule compileWasmBinary(const uint8_t* data, size_t size, CompileOptions opts) {
    if (size < 8 || !isWasmBinary(data, size)) {
        throw CompileError("wasm binary: invalid magic header (expected \\0asm)");
    }
    if (data[4] != 1 || data[5] != 0 || data[6] != 0 || data[7] != 0) {
        throw CompileError("wasm binary: unsupported version (expected 1)");
    }

    BinReader r(data, size);
    r.skip(8);

    CompiledModule cm;
    std::vector<uint32_t> funcTypeIndices;
    // Defer Code section decoding until Data section is read so mem.data bounds checks succeed!
    std::pair<size_t, size_t> codeSectionRange{0, 0};
    bool hasCodeSection = false;

    while (!r.eof()) {
        uint8_t secId = r.u8();
        uint32_t secSize = r.u32();
        size_t secStart = r.pos();
        size_t secEnd = secStart + secSize;
        if (secEnd > size) {
            throw CompileError("wasm binary: section exceeds file size");
        }

        switch (secId) {
            case 0: // Custom section (skip)
                r.skip(secSize);
                break;
            case 1: { // Type
                uint32_t count = r.u32();
                cm.types.reserve(count);
                for (uint32_t i = 0; i < count; ++i) {
                    if (r.u8() != 0x60) throw CompileError("wasm binary: expected functype 0x60");
                    FuncType ft;
                    uint32_t np = r.u32();
                    ft.params.reserve(np);
                    for (uint32_t j = 0; j < np; ++j) ft.params.push_back(decodeValType(r.u8()));
                    uint32_t nr = r.u32();
                    ft.results.reserve(nr);
                    for (uint32_t j = 0; j < nr; ++j) ft.results.push_back(decodeValType(r.u8()));
                    cm.types.push_back(std::move(ft));
                }
                break;
            }
            case 2: { // Import
                uint32_t count = r.u32();
                cm.imports.reserve(count);
                for (uint32_t i = 0; i < count; ++i) {
                    std::string modName = r.str();
                    std::string fieldName = r.str();
                    uint8_t kind = r.u8();
                    if (kind != 0x00) throw CompileError("wasm binary: only func imports are supported");
                    uint32_t tIdx = r.u32();
                    cm.imports.push_back(CompiledImport{
                        std::move(modName), std::move(fieldName), "", cm.types.at(tIdx), tIdx
                    });
                }
                break;
            }
            case 3: { // Function
                uint32_t count = r.u32();
                funcTypeIndices.reserve(count);
                for (uint32_t i = 0; i < count; ++i) funcTypeIndices.push_back(r.u32());
                break;
            }
            case 6: { // Global
                uint32_t count = r.u32();
                cm.globals.reserve(count);
                for (uint32_t i = 0; i < count; ++i) {
                    CompiledGlobal g;
                    g.type = decodeValType(r.u8());
                    g.isMutable = (r.u8() != 0);
                    uint8_t op = r.u8();
                    if (op == 0x41) {
                        g.initKind = CompiledGlobal::InitKind::ConstSlot;
                        g.initSlot = Slot::fromI32(r.i32());
                    } else if (op == 0x42) {
                        g.initKind = CompiledGlobal::InitKind::ConstSlot;
                        g.initSlot = Slot::fromI64(r.i64());
                    } else if (op == 0x43) {
                        g.initKind = CompiledGlobal::InitKind::ConstSlot;
                        g.initSlot.u32 = r.f32Bits();
                    } else if (op == 0x44) {
                        g.initKind = CompiledGlobal::InitKind::ConstSlot;
                        g.initSlot.u64 = r.f64Bits();
                    } else if (op == 0xD0) {
                        (void)r.u8();
                        g.initKind = CompiledGlobal::InitKind::ConstSlot;
                        g.initSlot = Slot::fromFuncRef(kNullFuncRef);
                    } else if (op == 0xD2) {
                        g.initKind = CompiledGlobal::InitKind::RefFunc;
                        g.initIndex = r.u32();
                    } else if (op == kOptrichPrefix) {
                        auto sub = static_cast<OptrichSubOp>(r.u8());
                        if (sub == OptrichSubOp::HandleNull) {
                            g.initKind = CompiledGlobal::InitKind::ConstSlot;
                            g.initSlot = Slot::fromHandle(kNullHandle);
                        } else if (sub == OptrichSubOp::MemData) {
                            g.initKind = CompiledGlobal::InitKind::MemData;
                            g.initIndex = r.u32();
                        } else if (sub == OptrichSubOp::PtrData) {
                            g.initKind = CompiledGlobal::InitKind::PtrData;
                            g.initIndex = r.u32();
                        } else {
                            throw CompileError("wasm binary: unsupported Optrich global init");
                        }
                    } else {
                        throw CompileError("wasm binary: unsupported global init opcode");
                    }
                    if (r.u8() != 0x0B) throw CompileError("wasm binary: expected 0x0B at end of global init");
                    cm.globals.push_back(std::move(g));
                }
                break;
            }
            case 7: { // Export
                uint32_t count = r.u32();
                for (uint32_t i = 0; i < count; ++i) {
                    std::string name = r.str();
                    uint8_t kind = r.u8();
                    uint32_t idx = r.u32();
                    if (kind == 0x00) {
                        cm.exportedFuncs.emplace(std::move(name), idx);
                    } else if (kind == 0x03) {
                        cm.exportedGlobals.emplace(std::move(name), idx);
                    } else {
                        throw CompileError("wasm binary: unsupported export kind");
                    }
                }
                break;
            }
            case 8: { // Start
                cm.startFunc = r.u32();
                break;
            }
            case 10: { // Code (save range to decode after Data section)
                codeSectionRange = {secStart, secEnd};
                hasCodeSection = true;
                r.skip(secSize);
                break;
            }
            case 11: { // Data
                uint32_t count = r.u32();
                cm.dataSegments.reserve(count);
                for (uint32_t i = 0; i < count; ++i) {
                    uint8_t flag = r.u8();
                    if (flag != 0x01) {
                        throw CompileError("wasm binary: expected passive data segment (0x01)");
                    }
                    uint32_t len = r.u32();
                    CompiledData d;
                    d.name = "$d" + std::to_string(i);
                    d.bytes.resize(len);
                    r.readBytes(d.bytes.data(), len);
                    cm.dataSegments.push_back(std::move(d));
                }
                break;
            }
            default:
                throw CompileError("wasm binary: unsupported section id " + std::to_string(secId));
        }

        if (r.pos() != secEnd) {
            throw CompileError("wasm binary: section size mismatch for section " + std::to_string(secId));
        }
    }

    // Reserve function stubs so mod_.funcSig() works during Code decoding
    cm.funcs.resize(funcTypeIndices.size());
    for (uint32_t i = 0; i < funcTypeIndices.size(); ++i) {
        cm.funcs[i].typeIdx = funcTypeIndices[i];
        cm.funcs[i].sig = cm.types.at(funcTypeIndices[i]);
    }

    if (hasCodeSection) {
        BinReader cr(data + codeSectionRange.first, codeSectionRange.second - codeSectionRange.first);
        uint32_t bodyCount = cr.u32();
        if (bodyCount != funcTypeIndices.size()) {
            throw CompileError("wasm binary: code body count does not match function section");
        }
        for (uint32_t i = 0; i < bodyCount; ++i) {
            uint32_t bodySize = cr.u32();
            size_t bodyEnd = cr.pos() + bodySize;
            if (bodyEnd > cr.size()) {
                throw CompileError("wasm binary: function body exceeds code section");
            }
            WasmFuncDecoder dec(cm, i, funcTypeIndices[i]);
            cm.funcs[i] = dec.decode(cr, bodyEnd, opts.enablePeephole);
            if (cr.pos() != bodyEnd) {
                throw CompileError("wasm binary: trailing bytes in function body");
            }
        }
    }

    return cm;
}

CompiledModule compileWasmBinary(const std::vector<uint8_t>& bytes, CompileOptions opts) {
    return compileWasmBinary(bytes.data(), bytes.size(), opts);
}

} // namespace optrich
