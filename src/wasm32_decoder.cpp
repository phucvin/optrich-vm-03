#include "optrich/wasm32_decoder.hpp"

#include <cstring>
#include <string>

namespace optrich {

namespace {

class BinaryReader {
public:
    BinaryReader(const uint8_t* data, size_t size)
        : data_(data), size_(size), pos_(0) {}

    size_t pos() const noexcept { return pos_; }
    size_t size() const noexcept { return size_; }
    bool eof() const noexcept { return pos_ >= size_; }
    size_t remaining() const noexcept { return size_ - pos_; }

    uint8_t readU8() {
        if (pos_ >= size_) {
            throw CompileError("wasm32 decode error: unexpected end of binary at offset " + std::to_string(pos_));
        }
        return data_[pos_++];
    }

    uint8_t peekU8() const {
        if (pos_ >= size_) {
            throw CompileError("wasm32 decode error: unexpected end of binary at offset " + std::to_string(pos_));
        }
        return data_[pos_];
    }

    uint32_t readFixedU32() {
        if (remaining() < 4) {
            throw CompileError("wasm32 decode error: truncated u32 at offset " + std::to_string(pos_));
        }
        uint32_t v = 0;
        std::memcpy(&v, data_ + pos_, 4);
        pos_ += 4;
        return v;
    }

    uint64_t readFixedU64() {
        if (remaining() < 8) {
            throw CompileError("wasm32 decode error: truncated u64 at offset " + std::to_string(pos_));
        }
        uint64_t v = 0;
        std::memcpy(&v, data_ + pos_, 8);
        pos_ += 8;
        return v;
    }

    uint32_t readVarU32() {
        uint32_t result = 0;
        uint32_t shift = 0;
        for (int i = 0; i < 5; ++i) {
            uint8_t b = readU8();
            result |= static_cast<uint32_t>(b & 0x7Fu) << shift;
            if ((b & 0x80u) == 0) {
                return result;
            }
            shift += 7;
        }
        throw CompileError("wasm32 decode error: varuint32 overflow at offset " + std::to_string(pos_));
    }

    int32_t readVarS32() {
        uint32_t result = 0;
        uint32_t shift = 0;
        uint8_t b = 0;
        for (int i = 0; i < 5; ++i) {
            b = readU8();
            result |= static_cast<uint32_t>(b & 0x7Fu) << shift;
            shift += 7;
            if ((b & 0x80u) == 0) {
                if (shift < 32 && (b & 0x40u)) {
                    result |= (~0u << shift);
                }
                return static_cast<int32_t>(result);
            }
        }
        throw CompileError("wasm32 decode error: varint32 overflow at offset " + std::to_string(pos_));
    }

    int64_t readVarS64() {
        uint64_t result = 0;
        uint32_t shift = 0;
        uint8_t b = 0;
        for (int i = 0; i < 10; ++i) {
            b = readU8();
            result |= static_cast<uint64_t>(b & 0x7Fu) << shift;
            shift += 7;
            if ((b & 0x80u) == 0) {
                if (shift < 64 && (b & 0x40u)) {
                    result |= (~0ull << shift);
                }
                return static_cast<int64_t>(result);
            }
        }
        throw CompileError("wasm32 decode error: varint64 overflow at offset " + std::to_string(pos_));
    }

    int64_t readVarS33() {
        uint64_t result = 0;
        uint32_t shift = 0;
        uint8_t b = 0;
        for (int i = 0; i < 5; ++i) {
            b = readU8();
            result |= static_cast<uint64_t>(b & 0x7Fu) << shift;
            shift += 7;
            if ((b & 0x80u) == 0) {
                if (shift < 64 && (b & 0x40u)) {
                    result |= (~0ull << shift);
                }
                return static_cast<int64_t>(result);
            }
        }
        throw CompileError("wasm32 decode error: varint33 overflow at offset " + std::to_string(pos_));
    }

    std::string readName() {
        uint32_t len = readVarU32();
        if (remaining() < len) {
            throw CompileError("wasm32 decode error: truncated string at offset " + std::to_string(pos_));
        }
        std::string s(reinterpret_cast<const char*>(data_ + pos_), len);
        pos_ += len;
        return s;
    }

    std::vector<uint8_t> readBytes(uint32_t len) {
        if (remaining() < len) {
            throw CompileError("wasm32 decode error: truncated byte slice at offset " + std::to_string(pos_));
        }
        std::vector<uint8_t> out(data_ + pos_, data_ + pos_ + len);
        pos_ += len;
        return out;
    }

    BinaryReader subReader(uint32_t len) {
        if (remaining() < len) {
            throw CompileError("wasm32 decode error: truncated section at offset " + std::to_string(pos_));
        }
        BinaryReader sub(data_ + pos_, len);
        pos_ += len;
        return sub;
    }

    void skip(uint32_t len) {
        if (remaining() < len) {
            throw CompileError("wasm32 decode error: truncated skip at offset " + std::to_string(pos_));
        }
        pos_ += len;
    }

private:
    const uint8_t* data_;
    size_t size_;
    size_t pos_;
};

WasmValType decodeValType(uint8_t b, size_t offset) {
    switch (b) {
        case 0x7F: return WasmValType::I32;
        case 0x7E: return WasmValType::I64;
        case 0x7D: return WasmValType::F32;
        case 0x7C: return WasmValType::F64;
        case 0x70: return WasmValType::FuncRef;
        case 0x6F: return WasmValType::ExternRef;
        default:
            throw CompileError("wasm32 decode error: unsupported value type 0x" +
                               std::to_string(b) + " at offset " + std::to_string(offset));
    }
}

WasmLimits decodeLimits(BinaryReader& r) {
    uint8_t flags = r.readU8();
    WasmLimits lim;
    lim.min = r.readVarU32();
    if (flags & 0x01u) {
        lim.max = r.readVarU32();
    }
    return lim;
}

WasmBlockType decodeBlockType(BinaryReader& r) {
    WasmBlockType bt;
    uint8_t first = r.peekU8();
    if (first == 0x40) {
        r.readU8();
        bt.kind = WasmBlockType::Kind::Empty;
        return bt;
    }
    if (first == 0x7F || first == 0x7E || first == 0x7D || first == 0x7C ||
        first == 0x70 || first == 0x6F) {
        bt.kind = WasmBlockType::Kind::ValType;
        bt.valType = decodeValType(r.readU8(), r.pos());
        return bt;
    }
    int64_t idx = r.readVarS33();
    if (idx < 0) {
        throw CompileError("wasm32 decode error: invalid block type index");
    }
    bt.kind = WasmBlockType::Kind::TypeIdx;
    bt.typeIdx = static_cast<uint32_t>(idx);
    return bt;
}

// Decode an instruction sequence until matching 0x0B end (depth 0).
std::vector<WasmInstr> decodeExpr(BinaryReader& r) {
    std::vector<WasmInstr> out;
    uint32_t depth = 1;

    while (depth > 0) {
        uint8_t op = r.readU8();
        WasmInstr ins;
        ins.opcode = op;

        switch (op) {
            // Control
            case 0x00: // unreachable
            case 0x01: // nop
            case 0x05: // else
            case 0x0F: // return
                break;

            case 0x02: // block
            case 0x03: // loop
            case 0x04: // if
                ins.blockType = decodeBlockType(r);
                ++depth;
                break;

            case 0x0B: // end
                --depth;
                break;

            case 0x0C: // br
            case 0x0D: // br_if
            case 0x10: // call
                ins.u32_a = r.readVarU32();
                break;

            case 0x0E: { // br_table
                uint32_t count = r.readVarU32();
                ins.brTableTargets.reserve(count);
                for (uint32_t i = 0; i < count; ++i) {
                    ins.brTableTargets.push_back(r.readVarU32());
                }
                ins.brTableDefault = r.readVarU32();
                break;
            }

            case 0x11: // call_indirect
                ins.u32_a = r.readVarU32(); // typeIdx
                ins.u32_b = r.readVarU32(); // tableIdx
                break;

            // Parametric
            case 0x1A: // drop
            case 0x1B: // select
                break;
            case 0x1C: { // select t*
                uint32_t count = r.readVarU32();
                ins.selectTypes.reserve(count);
                for (uint32_t i = 0; i < count; ++i) {
                    ins.selectTypes.push_back(decodeValType(r.readU8(), r.pos()));
                }
                break;
            }

            // Variables & Table
            case 0x20: // local.get
            case 0x21: // local.set
            case 0x22: // local.tee
            case 0x23: // global.get
            case 0x24: // global.set
            case 0x25: // table.get
            case 0x26: // table.set
                ins.u32_a = r.readVarU32();
                break;

            // Memory loads & stores (0x28..0x3E)
            case 0x28: case 0x29: case 0x2A: case 0x2B:
            case 0x2C: case 0x2D: case 0x2E: case 0x2F:
            case 0x30: case 0x31: case 0x32: case 0x33:
            case 0x34: case 0x35:
            case 0x36: case 0x37: case 0x38: case 0x39:
            case 0x3A: case 0x3B: case 0x3C: case 0x3D:
            case 0x3E: {
                uint32_t align = r.readVarU32();
                uint32_t memIdx = 0;
                if (align & 0x40u) {
                    // Multi-memory proposal encoding: bit 6 set -> memIdx follows
                    align &= ~0x40u;
                    memIdx = r.readVarU32();
                }
                uint32_t offset = r.readVarU32();
                ins.u32_a = align;
                ins.u32_b = offset;
                ins.u32_c = memIdx;
                break;
            }

            case 0x3F: // memory.size
            case 0x40: // memory.grow
                ins.u32_a = r.readVarU32(); // memIdx
                break;

            // Constants
            case 0x41: // i32.const
                ins.i64_v = r.readVarS32();
                break;
            case 0x42: // i64.const
                ins.i64_v = r.readVarS64();
                break;
            case 0x43: // f32.const
                ins.f_bits = r.readFixedU32();
                break;
            case 0x44: // f64.const
                ins.f_bits = r.readFixedU64();
                break;

            // Reference ops
            case 0xD0: // ref.null heaptype
                ins.u32_a = static_cast<uint32_t>(decodeValType(r.readU8(), r.pos()));
                break;
            case 0xD1: // ref.is_null
                break;
            case 0xD2: // ref.func
                ins.u32_a = r.readVarU32();
                break;

            // 0xFC prefix ops (saturating trunc, bulk memory, table ops)
            case 0xFC: {
                uint32_t sub = r.readVarU32();
                ins.fcSubOp = sub;
                switch (sub) {
                    case 0: case 1: case 2: case 3:
                    case 4: case 5: case 6: case 7:
                        // trunc_sat: no immediates
                        break;
                    case 8: // memory.init dataIdx memIdx
                        ins.u32_a = r.readVarU32();
                        ins.u32_b = r.readVarU32();
                        break;
                    case 9: // data.drop dataIdx
                        ins.u32_a = r.readVarU32();
                        break;
                    case 10: // memory.copy dstMemIdx srcMemIdx
                        ins.u32_a = r.readVarU32();
                        ins.u32_b = r.readVarU32();
                        break;
                    case 11: // memory.fill memIdx
                        ins.u32_a = r.readVarU32();
                        break;
                    case 12: // table.init elemIdx tableIdx
                        ins.u32_a = r.readVarU32();
                        ins.u32_b = r.readVarU32();
                        break;
                    case 13: // elem.drop elemIdx
                        ins.u32_a = r.readVarU32();
                        break;
                    case 14: // table.copy dstTableIdx srcTableIdx
                        ins.u32_a = r.readVarU32();
                        ins.u32_b = r.readVarU32();
                        break;
                    case 15: // table.grow tableIdx
                    case 16: // table.size tableIdx
                    case 17: // table.fill tableIdx
                        ins.u32_a = r.readVarU32();
                        break;
                    default:
                        throw CompileError("wasm32 decode error: unsupported 0xFC sub-opcode " +
                                           std::to_string(sub));
                }
                break;
            }

            default:
                // All standard numeric ops 0x45..0xC4 have no immediates
                if (op >= 0x45 && op <= 0xC4) {
                    break;
                }
                throw CompileError("wasm32 decode error: unsupported opcode 0x" +
                                   std::to_string(op) + " at offset " + std::to_string(r.pos()));
        }

        out.push_back(std::move(ins));
    }

    return out;
}

void decodeNameSection(BinaryReader& r, WasmModule& mod) {
    while (!r.eof()) {
        uint8_t subId = r.readU8();
        uint32_t subLen = r.readVarU32();
        BinaryReader sub = r.subReader(subLen);
        if (subId == 1 || subId == 7 || subId == 9) {
            uint32_t count = sub.readVarU32();
            auto& targetMap = (subId == 1) ? mod.funcNames
                              : (subId == 7 ? mod.globalNames : mod.dataNames);
            for (uint32_t i = 0; i < count && !sub.eof(); ++i) {
                uint32_t idx = sub.readVarU32();
                std::string nm = sub.readName();
                targetMap[idx] = std::move(nm);
            }
        }
    }
}

} // namespace

WasmModule decodeWasm32(const uint8_t* data, size_t size) {
    if (size < 8) {
        throw CompileError("wasm32 decode error: binary shorter than 8-byte header");
    }
    if (!isWasmBinary(data, size)) {
        throw CompileError("wasm32 decode error: invalid magic header (expected \\0asm)");
    }
    uint32_t version = 0;
    std::memcpy(&version, data + 4, 4);
    if (version != 1) {
        throw CompileError("wasm32 decode error: unsupported version " + std::to_string(version));
    }

    BinaryReader r(data + 8, size - 8);
    WasmModule mod;

    while (!r.eof()) {
        uint8_t secId = r.readU8();
        uint32_t secLen = r.readVarU32();
        BinaryReader sec = r.subReader(secLen);

        switch (secId) {
            case 0: { // Custom section
                std::string name = sec.readName();
                if (name == "name") {
                    try {
                        decodeNameSection(sec, mod);
                    } catch (...) {
                        // Name section is purely informational; ignore malformed debug names
                    }
                }
                break;
            }
            case 1: { // Type section
                uint32_t count = sec.readVarU32();
                mod.types.reserve(count);
                for (uint32_t i = 0; i < count; ++i) {
                    uint8_t form = sec.readU8();
                    if (form != 0x60) {
                        throw CompileError("wasm32 decode error: expected functype 0x60");
                    }
                    WasmFuncType ft;
                    uint32_t nParams = sec.readVarU32();
                    ft.params.reserve(nParams);
                    for (uint32_t j = 0; j < nParams; ++j) {
                        ft.params.push_back(decodeValType(sec.readU8(), sec.pos()));
                    }
                    uint32_t nResults = sec.readVarU32();
                    ft.results.reserve(nResults);
                    for (uint32_t j = 0; j < nResults; ++j) {
                        ft.results.push_back(decodeValType(sec.readU8(), sec.pos()));
                    }
                    mod.types.push_back(std::move(ft));
                }
                break;
            }
            case 2: { // Import section
                uint32_t count = sec.readVarU32();
                mod.imports.reserve(count);
                for (uint32_t i = 0; i < count; ++i) {
                    WasmImport im;
                    im.module = sec.readName();
                    im.field  = sec.readName();
                    uint8_t kind = sec.readU8();
                    switch (kind) {
                        case 0x00:
                            im.kind = WasmExternKind::Func;
                            im.typeIdx = sec.readVarU32();
                            break;
                        case 0x01:
                            im.kind = WasmExternKind::Table;
                            im.elemType = decodeValType(sec.readU8(), sec.pos());
                            im.limits = decodeLimits(sec);
                            break;
                        case 0x02:
                            im.kind = WasmExternKind::Memory;
                            im.limits = decodeLimits(sec);
                            break;
                        case 0x03:
                            im.kind = WasmExternKind::Global;
                            im.globalType = decodeValType(sec.readU8(), sec.pos());
                            im.globalMutable = (sec.readU8() != 0);
                            break;
                        default:
                            throw CompileError("wasm32 decode error: invalid import kind");
                    }
                    mod.imports.push_back(std::move(im));
                }
                break;
            }
            case 3: { // Function section
                uint32_t count = sec.readVarU32();
                mod.funcTypeIndices.reserve(count);
                for (uint32_t i = 0; i < count; ++i) {
                    mod.funcTypeIndices.push_back(sec.readVarU32());
                }
                break;
            }
            case 4: { // Table section
                uint32_t count = sec.readVarU32();
                mod.tables.reserve(count);
                for (uint32_t i = 0; i < count; ++i) {
                    WasmTable t;
                    t.elemType = decodeValType(sec.readU8(), sec.pos());
                    t.limits   = decodeLimits(sec);
                    mod.tables.push_back(t);
                }
                break;
            }
            case 5: { // Memory section
                uint32_t count = sec.readVarU32();
                mod.memories.reserve(count);
                for (uint32_t i = 0; i < count; ++i) {
                    WasmMemory m;
                    m.limits = decodeLimits(sec);
                    mod.memories.push_back(m);
                }
                break;
            }
            case 6: { // Global section
                uint32_t count = sec.readVarU32();
                mod.globals.reserve(count);
                for (uint32_t i = 0; i < count; ++i) {
                    WasmGlobal g;
                    g.type = decodeValType(sec.readU8(), sec.pos());
                    g.isMutable = (sec.readU8() != 0);
                    g.initExpr = decodeExpr(sec);
                    mod.globals.push_back(std::move(g));
                }
                break;
            }
            case 7: { // Export section
                uint32_t count = sec.readVarU32();
                mod.exports.reserve(count);
                for (uint32_t i = 0; i < count; ++i) {
                    WasmExport ex;
                    ex.name = sec.readName();
                    uint8_t kind = sec.readU8();
                    if (kind > 3) {
                        throw CompileError("wasm32 decode error: invalid export kind");
                    }
                    ex.kind = static_cast<WasmExternKind>(kind);
                    ex.index = sec.readVarU32();
                    mod.exports.push_back(std::move(ex));
                }
                break;
            }
            case 8: { // Start section
                mod.startFunc = sec.readVarU32();
                break;
            }
            case 9: { // Element section (all 8 Wasm 2.0 flags)
                uint32_t count = sec.readVarU32();
                mod.elemSegments.reserve(count);
                for (uint32_t i = 0; i < count; ++i) {
                    uint32_t flags = sec.readVarU32();
                    WasmElemSegment seg;
                    bool isPassiveOrDecl = (flags & 1u) != 0;
                    bool hasTableIdxOrDecl = (flags & 2u) != 0;
                    bool usesExprs = (flags & 4u) != 0;

                    if (!isPassiveOrDecl) {
                        seg.mode = WasmElemSegment::Mode::Active;
                        seg.tableIdx = hasTableIdxOrDecl ? sec.readVarU32() : 0;
                        seg.offsetExpr = decodeExpr(sec);
                    } else {
                        seg.mode = hasTableIdxOrDecl ? WasmElemSegment::Mode::Declarative
                                                     : WasmElemSegment::Mode::Passive;
                    }

                    if (isPassiveOrDecl || hasTableIdxOrDecl) {
                        if (usesExprs) {
                            seg.elemType = decodeValType(sec.readU8(), sec.pos());
                        } else {
                            uint8_t elemKind = sec.readU8();
                            if (elemKind != 0x00) {
                                throw CompileError("wasm32 decode error: unsupported elemkind");
                            }
                            seg.elemType = WasmValType::FuncRef;
                        }
                    } else {
                        seg.elemType = WasmValType::FuncRef;
                    }

                    uint32_t elemCount = sec.readVarU32();
                    seg.useExprs = usesExprs;
                    if (usesExprs) {
                        seg.elemExprs.reserve(elemCount);
                        for (uint32_t j = 0; j < elemCount; ++j) {
                            seg.elemExprs.push_back(decodeExpr(sec));
                        }
                    } else {
                        seg.funcIndices.reserve(elemCount);
                        for (uint32_t j = 0; j < elemCount; ++j) {
                            seg.funcIndices.push_back(sec.readVarU32());
                        }
                    }
                    mod.elemSegments.push_back(std::move(seg));
                }
                break;
            }
            case 12: { // DataCount section
                mod.dataCount = sec.readVarU32();
                break;
            }
            case 10: { // Code section
                uint32_t count = sec.readVarU32();
                mod.codes.reserve(count);
                for (uint32_t i = 0; i < count; ++i) {
                    uint32_t bodySize = sec.readVarU32();
                    BinaryReader bodyR = sec.subReader(bodySize);
                    WasmFuncBody fb;
                    uint32_t localDeclCount = bodyR.readVarU32();
                    for (uint32_t j = 0; j < localDeclCount; ++j) {
                        uint32_t rep = bodyR.readVarU32();
                        WasmValType lt = decodeValType(bodyR.readU8(), bodyR.pos());
                        for (uint32_t k = 0; k < rep; ++k) {
                            fb.locals.push_back(lt);
                        }
                    }
                    fb.code = decodeExpr(bodyR);
                    mod.codes.push_back(std::move(fb));
                }
                break;
            }
            case 11: { // Data section
                uint32_t count = sec.readVarU32();
                mod.dataSegments.reserve(count);
                for (uint32_t i = 0; i < count; ++i) {
                    uint32_t flags = sec.readVarU32();
                    WasmDataSegment seg;
                    if (flags == 0) {
                        seg.isPassive = false;
                        seg.memIdx = 0;
                        seg.offsetExpr = decodeExpr(sec);
                    } else if (flags == 1) {
                        seg.isPassive = true;
                        seg.memIdx = 0;
                    } else if (flags == 2) {
                        seg.isPassive = false;
                        seg.memIdx = sec.readVarU32();
                        seg.offsetExpr = decodeExpr(sec);
                    } else {
                        throw CompileError("wasm32 decode error: unsupported data segment flags " +
                                           std::to_string(flags));
                    }
                    uint32_t byteLen = sec.readVarU32();
                    seg.bytes = sec.readBytes(byteLen);
                    mod.dataSegments.push_back(std::move(seg));
                }
                break;
            }
            default:
                throw CompileError("wasm32 decode error: unknown section id " + std::to_string(secId));
        }
    }

    if (mod.funcTypeIndices.size() != mod.codes.size()) {
        throw CompileError("wasm32 decode error: function section count (" +
                           std::to_string(mod.funcTypeIndices.size()) + ") != code section count (" +
                           std::to_string(mod.codes.size()) + ")");
    }

    return mod;
}

WasmModule decodeWasm32(const std::vector<uint8_t>& bytes) {
    return decodeWasm32(bytes.data(), bytes.size());
}

} // namespace optrich
