#include "optrich/jit.hpp"

#include <cstddef>
#include <cstring>
#include <sys/mman.h>
#include <unistd.h>

namespace optrich {

JitCodeChunk::~JitCodeChunk() {
    if (mem && size > 0) {
        ::munmap(mem, size);
    }
}

JitCodeChunk::JitCodeChunk(JitCodeChunk&& other) noexcept
    : mem(other.mem), size(other.size) {
    other.mem  = nullptr;
    other.size = 0;
}

JitCodeChunk& JitCodeChunk::operator=(JitCodeChunk&& other) noexcept {
    if (this != &other) {
        if (mem && size > 0) {
            ::munmap(mem, size);
        }
        mem        = other.mem;
        size       = other.size;
        other.mem  = nullptr;
        other.size = 0;
    }
    return *this;
}

#if defined(__aarch64__) && defined(__linux__)

bool isJitSupported() noexcept { return true; }

namespace {

static_assert(offsetof(JitContext, blocksPtr)      == 0);
static_assert(offsetof(JitContext, blockFlagsPtr)  == 8);
static_assert(offsetof(JitContext, blocksLen)      == 16);
static_assert(offsetof(JitContext, callDepth)      == 20);
static_assert(offsetof(JitContext, globalsPtr)     == 24);
static_assert(offsetof(JitContext, dataHandlesPtr) == 32);
static_assert(offsetof(JitContext, funcRefsPtr)    == 40);
static_assert(offsetof(JitContext, jitFuncsPtr)    == 48);
static_assert(offsetof(JitContext, helpers)        == 56);
static_assert(offsetof(JitContext, stackEnd)       == 64);
static_assert(offsetof(JitContext, maxCallDepth)   == 96);
static_assert(sizeof(Block) == 16);
static_assert(offsetof(Block, data) == 0);
static_assert(offsetof(Block, size) == 8);
static_assert(sizeof(Slot) == 8);

// Condition codes (AArch64)
constexpr uint32_t kCondEQ = 0x0;
constexpr uint32_t kCondNE = 0x1;
constexpr uint32_t kCondHS = 0x2; // unsigned >=
constexpr uint32_t kCondLO = 0x3; // unsigned <
constexpr uint32_t kCondHI = 0x8; // unsigned >
constexpr uint32_t kCondLS = 0x9; // unsigned <=
constexpr uint32_t kCondGE = 0xA; // signed >=
constexpr uint32_t kCondLT = 0xB; // signed <
constexpr uint32_t kCondGT = 0xC; // signed >
constexpr uint32_t kCondLE = 0xD; // signed <=
constexpr uint32_t kCondMI = 0x4; // FP <

// Register constants
constexpr uint32_t X0 = 0, X1 = 1, X2 = 2, X3 = 3, X4 = 4, X5 = 5, X6 = 6, X7 = 7;
constexpr uint32_t X8 = 8, X9 = 9, X10 = 10, X11 = 11, X12 = 12, X16 = 16;
constexpr uint32_t X19 = 19, X20 = 20, X21 = 21, X22 = 22;
constexpr uint32_t X29 = 29, X30 = 30, SP = 31, XZR = 31;

struct Fixup {
    size_t   instIdx;
    uint32_t targetPc; // bytecode pc, or UINT32_MAX for epilogue, UINT32_MAX-1 for trapExit
    enum class Kind : uint8_t { B26, BCond19, CBZ32, CBNZ32, CBZ64, CBNZ64 } kind;
    uint32_t condOrReg;
};

constexpr uint32_t kLabelEpilogue = 0xFFFFFFFFu;
constexpr uint32_t kLabelTrapExit = 0xFFFFFFFEu;

class A64Emitter {
public:
    std::vector<uint32_t> code;
    std::vector<Fixup>    fixups;

    size_t pos() const noexcept { return code.size(); }
    void emit(uint32_t insn) { code.push_back(insn); }

    // Moves & immediates
    void movX(uint32_t rd, uint32_t rm) { emit(0xAA0003E0u | (rm << 16) | rd); }
    void movW(uint32_t rd, uint32_t rm) { emit(0x2A0003E0u | (rm << 16) | rd); }

    void movImm32(uint32_t rd, uint32_t v) {
        emit(0x52800000u | ((v & 0xFFFFu) << 5) | rd);
        uint32_t hi = (v >> 16) & 0xFFFFu;
        if (hi != 0) {
            emit(0x72A00000u | (hi << 5) | rd);
        }
    }

    void movImm64(uint32_t rd, uint64_t v) {
        emit(0xD2800000u | ((static_cast<uint32_t>(v) & 0xFFFFu) << 5) | rd);
        for (uint32_t hw = 1; hw < 4; ++hw) {
            uint32_t chunk = static_cast<uint32_t>((v >> (hw * 16)) & 0xFFFFu);
            if (chunk != 0) {
                emit(0xF2800000u | (hw << 21) | (chunk << 5) | rd);
            }
        }
    }

    // Arithmetic / logic
    void addXImm(uint32_t rd, uint32_t rn, uint32_t imm12) {
        emit(0x91000000u | ((imm12 & 0xFFFu) << 10) | (rn << 5) | rd);
    }
    void subXImm(uint32_t rd, uint32_t rn, uint32_t imm12) {
        emit(0xD1000000u | ((imm12 & 0xFFFu) << 10) | (rn << 5) | rd);
    }
    void addX(uint32_t rd, uint32_t rn, uint32_t rm, uint32_t lsl = 0) {
        emit(0x8B000000u | (rm << 16) | ((lsl & 63u) << 10) | (rn << 5) | rd);
    }
    void subX(uint32_t rd, uint32_t rn, uint32_t rm) {
        emit(0xCB000000u | (rm << 16) | (rn << 5) | rd);
    }
    void addW(uint32_t rd, uint32_t rn, uint32_t rm) { emit(0x0B000000u | (rm << 16) | (rn << 5) | rd); }
    void subW(uint32_t rd, uint32_t rn, uint32_t rm) { emit(0x4B000000u | (rm << 16) | (rn << 5) | rd); }
    void mulW(uint32_t rd, uint32_t rn, uint32_t rm) { emit(0x1B007C00u | (rm << 16) | (rn << 5) | rd); }
    void mulX(uint32_t rd, uint32_t rn, uint32_t rm) { emit(0x9B007C00u | (rm << 16) | (rn << 5) | rd); }
    void sdivW(uint32_t rd, uint32_t rn, uint32_t rm) { emit(0x1AC00C00u | (rm << 16) | (rn << 5) | rd); }
    void udivW(uint32_t rd, uint32_t rn, uint32_t rm) { emit(0x1AC00800u | (rm << 16) | (rn << 5) | rd); }
    void sdivX(uint32_t rd, uint32_t rn, uint32_t rm) { emit(0x9AC00C00u | (rm << 16) | (rn << 5) | rd); }
    void udivX(uint32_t rd, uint32_t rn, uint32_t rm) { emit(0x9AC00800u | (rm << 16) | (rn << 5) | rd); }
    void msubW(uint32_t rd, uint32_t rn, uint32_t rm, uint32_t ra) {
        emit(0x1B008000u | (rm << 16) | (ra << 10) | (rn << 5) | rd);
    }
    void msubX(uint32_t rd, uint32_t rn, uint32_t rm, uint32_t ra) {
        emit(0x9B008000u | (rm << 16) | (ra << 10) | (rn << 5) | rd);
    }

    void andW(uint32_t rd, uint32_t rn, uint32_t rm) { emit(0x0A000000u | (rm << 16) | (rn << 5) | rd); }
    void orrW(uint32_t rd, uint32_t rn, uint32_t rm) { emit(0x2A000000u | (rm << 16) | (rn << 5) | rd); }
    void eorW(uint32_t rd, uint32_t rn, uint32_t rm) { emit(0x4A000000u | (rm << 16) | (rn << 5) | rd); }
    void andX(uint32_t rd, uint32_t rn, uint32_t rm) { emit(0x8A000000u | (rm << 16) | (rn << 5) | rd); }
    void orrX(uint32_t rd, uint32_t rn, uint32_t rm) { emit(0xAA000000u | (rm << 16) | (rn << 5) | rd); }
    void eorX(uint32_t rd, uint32_t rn, uint32_t rm) { emit(0xCA000000u | (rm << 16) | (rn << 5) | rd); }

    void lslW(uint32_t rd, uint32_t rn, uint32_t rm) { emit(0x1AC02000u | (rm << 16) | (rn << 5) | rd); }
    void lsrW(uint32_t rd, uint32_t rn, uint32_t rm) { emit(0x1AC02400u | (rm << 16) | (rn << 5) | rd); }
    void asrW(uint32_t rd, uint32_t rn, uint32_t rm) { emit(0x1AC02800u | (rm << 16) | (rn << 5) | rd); }
    void rorW(uint32_t rd, uint32_t rn, uint32_t rm) { emit(0x1AC02C00u | (rm << 16) | (rn << 5) | rd); }
    void lslX(uint32_t rd, uint32_t rn, uint32_t rm) { emit(0x9AC02000u | (rm << 16) | (rn << 5) | rd); }
    void lsrX(uint32_t rd, uint32_t rn, uint32_t rm) { emit(0x9AC02400u | (rm << 16) | (rn << 5) | rd); }
    void lslX32(uint32_t rd, uint32_t rn) { emit(0xD3607C00u | (rn << 5) | rd); } // UBFM Xd, Xn, #32, #31
    void lsrX32(uint32_t rd, uint32_t rn) { emit(0xD360FC00u | (rn << 5) | rd); } // UBFM Xd, Xn, #32, #63
    void bfiLow32(uint32_t rd, uint32_t rn) { emit(0xB3407C00u | (rn << 5) | rd); } // BFM Xd, Xn, #0, #31
    void asrX(uint32_t rd, uint32_t rn, uint32_t rm) { emit(0x9AC02800u | (rm << 16) | (rn << 5) | rd); }
    void rorX(uint32_t rd, uint32_t rn, uint32_t rm) { emit(0x9AC02C00u | (rm << 16) | (rn << 5) | rd); }

    void clzW(uint32_t rd, uint32_t rn)  { emit(0x5AC01000u | (rn << 5) | rd); }
    void rbitW(uint32_t rd, uint32_t rn) { emit(0x5AC00000u | (rn << 5) | rd); }
    void clzX(uint32_t rd, uint32_t rn)  { emit(0xDAC01000u | (rn << 5) | rd); }
    void rbitX(uint32_t rd, uint32_t rn) { emit(0xDAC00000u | (rn << 5) | rd); }

    void sxtbW(uint32_t rd, uint32_t rn) { emit(0x13001C00u | (rn << 5) | rd); }
    void sxthW(uint32_t rd, uint32_t rn) { emit(0x13003C00u | (rn << 5) | rd); }
    void sxtbX(uint32_t rd, uint32_t rn) { emit(0x93401C00u | (rn << 5) | rd); }
    void sxthX(uint32_t rd, uint32_t rn) { emit(0x93403C00u | (rn << 5) | rd); }
    void sxtwX(uint32_t rd, uint32_t rn) { emit(0x93407C00u | (rn << 5) | rd); }

    void cmpW(uint32_t rn, uint32_t rm) { emit(0x6B00001Fu | (rm << 16) | (rn << 5)); }
    void cmpX(uint32_t rn, uint32_t rm) { emit(0xEB00001Fu | (rm << 16) | (rn << 5)); }
    void cmpWImm(uint32_t rn, uint32_t imm12) { emit(0x7100001Fu | ((imm12 & 0xFFFu) << 10) | (rn << 5)); }
    void cmpXImm(uint32_t rn, uint32_t imm12) { emit(0xF100001Fu | ((imm12 & 0xFFFu) << 10) | (rn << 5)); }
    void csetW(uint32_t rd, uint32_t cond) { emit(0x1A9F07E0u | (((cond ^ 1u) & 0xFu) << 12) | rd); }
    void cselX(uint32_t rd, uint32_t rn, uint32_t rm, uint32_t cond) {
        emit(0x9A800000u | (rm << 16) | ((cond & 0xFu) << 12) | (rn << 5) | rd);
    }

    // Loads & stores (unsigned scaled immediate)
    void ldrX(uint32_t rt, uint32_t rn, uint32_t byteOff = 0) {
        emit(0xF9400000u | (((byteOff >> 3) & 0xFFFu) << 10) | (rn << 5) | rt);
    }
    void strX(uint32_t rt, uint32_t rn, uint32_t byteOff = 0) {
        emit(0xF9000000u | (((byteOff >> 3) & 0xFFFu) << 10) | (rn << 5) | rt);
    }
    void ldrW(uint32_t rt, uint32_t rn, uint32_t byteOff = 0) {
        emit(0xB9400000u | (((byteOff >> 2) & 0xFFFu) << 10) | (rn << 5) | rt);
    }
    void strW(uint32_t rt, uint32_t rn, uint32_t byteOff = 0) {
        emit(0xB9000000u | (((byteOff >> 2) & 0xFFFu) << 10) | (rn << 5) | rt);
    }

    // Loads & stores (register offset [Xn, Xm])
    void ldrbReg(uint32_t rt, uint32_t rn, uint32_t rm)  { emit(0x38606800u | (rm << 16) | (rn << 5) | rt); }
    void ldrsbReg(uint32_t rt, uint32_t rn, uint32_t rm) { emit(0x38E06800u | (rm << 16) | (rn << 5) | rt); }
    void ldrhReg(uint32_t rt, uint32_t rn, uint32_t rm)  { emit(0x78606800u | (rm << 16) | (rn << 5) | rt); }
    void ldrshReg(uint32_t rt, uint32_t rn, uint32_t rm) { emit(0x78E06800u | (rm << 16) | (rn << 5) | rt); }
    void ldrWReg(uint32_t rt, uint32_t rn, uint32_t rm)  { emit(0xB8606800u | (rm << 16) | (rn << 5) | rt); }
    void ldrXReg(uint32_t rt, uint32_t rn, uint32_t rm)  { emit(0xF8606800u | (rm << 16) | (rn << 5) | rt); }
    void strbReg(uint32_t rt, uint32_t rn, uint32_t rm)  { emit(0x38206800u | (rm << 16) | (rn << 5) | rt); }
    void strhReg(uint32_t rt, uint32_t rn, uint32_t rm)  { emit(0x78206800u | (rm << 16) | (rn << 5) | rt); }
    void strWReg(uint32_t rt, uint32_t rn, uint32_t rm)  { emit(0xB8206800u | (rm << 16) | (rn << 5) | rt); }
    void strXReg(uint32_t rt, uint32_t rn, uint32_t rm)  { emit(0xF8206800u | (rm << 16) | (rn << 5) | rt); }

    void ldpX(uint32_t rt1, uint32_t rt2, uint32_t rn, int32_t byteOff = 0) {
        uint32_t imm7 = static_cast<uint32_t>((byteOff / 8) & 0x7F);
        emit(0xA9400000u | (imm7 << 15) | (rt2 << 10) | (rn << 5) | rt1);
    }
    void stpXPre(uint32_t rt1, uint32_t rt2, uint32_t rn, int32_t byteOff) {
        uint32_t imm7 = static_cast<uint32_t>((byteOff / 8) & 0x7F);
        emit(0xA9800000u | (imm7 << 15) | (rt2 << 10) | (rn << 5) | rt1);
    }
    void stpX(uint32_t rt1, uint32_t rt2, uint32_t rn, int32_t byteOff) {
        uint32_t imm7 = static_cast<uint32_t>((byteOff / 8) & 0x7F);
        emit(0xA9000000u | (imm7 << 15) | (rt2 << 10) | (rn << 5) | rt1);
    }
    void ldpXPost(uint32_t rt1, uint32_t rt2, uint32_t rn, int32_t byteOff) {
        uint32_t imm7 = static_cast<uint32_t>((byteOff / 8) & 0x7F);
        emit(0xA8C00000u | (imm7 << 15) | (rt2 << 10) | (rn << 5) | rt1);
    }

    // Operand stack push/pop on x21 (sp)
    void pushX(uint32_t rt) { emit(0xF8008400u | (X21 << 5) | rt); } // STR Xt, [x21], #8
    void popX(uint32_t rt)  { emit(0xF85F8C00u | (X21 << 5) | rt); } // LDR Xt, [x21, #-8]!

    // Local load/store (handles arbitrary localIdx even > 4095)
    void loadLocal(uint32_t rt, uint32_t localIdx) {
        if (localIdx < 4096) {
            ldrX(rt, X20, localIdx * 8);
        } else {
            movImm32(X12, localIdx * 8);
            ldrXReg(rt, X20, X12);
        }
    }
    void storeLocal(uint32_t rt, uint32_t localIdx) {
        if (localIdx < 4096) {
            strX(rt, X20, localIdx * 8);
        } else {
            movImm32(X12, localIdx * 8);
            strXReg(rt, X20, X12);
        }
    }

    // Floating-point
    void fmovSFromW(uint32_t sd, uint32_t wn) { emit(0x1E270000u | (wn << 5) | sd); }
    void fmovWFromS(uint32_t wd, uint32_t sn) { emit(0x1E260000u | (sn << 5) | wd); }
    void fmovDFromX(uint32_t dd, uint32_t xn) { emit(0x9E670000u | (xn << 5) | dd); }
    void fmovXFromD(uint32_t xd, uint32_t dn) { emit(0x9E660000u | (dn << 5) | xd); }

    void faddS(uint32_t d, uint32_t n, uint32_t m) { emit(0x1E202800u | (m << 16) | (n << 5) | d); }
    void fsubS(uint32_t d, uint32_t n, uint32_t m) { emit(0x1E203800u | (m << 16) | (n << 5) | d); }
    void fmulS(uint32_t d, uint32_t n, uint32_t m) { emit(0x1E200800u | (m << 16) | (n << 5) | d); }
    void fdivS(uint32_t d, uint32_t n, uint32_t m) { emit(0x1E201800u | (m << 16) | (n << 5) | d); }
    void fabsS(uint32_t d, uint32_t n) { emit(0x1E20C000u | (n << 5) | d); }
    void fnegS(uint32_t d, uint32_t n) { emit(0x1E214000u | (n << 5) | d); }
    void fsqrtS(uint32_t d, uint32_t n) { emit(0x1E21C000u | (n << 5) | d); }
    void fcmpS(uint32_t n, uint32_t m) { emit(0x1E202000u | (m << 16) | (n << 5)); }

    void faddD(uint32_t d, uint32_t n, uint32_t m) { emit(0x1E602800u | (m << 16) | (n << 5) | d); }
    void fsubD(uint32_t d, uint32_t n, uint32_t m) { emit(0x1E603800u | (m << 16) | (n << 5) | d); }
    void fmulD(uint32_t d, uint32_t n, uint32_t m) { emit(0x1E600800u | (m << 16) | (n << 5) | d); }
    void fdivD(uint32_t d, uint32_t n, uint32_t m) { emit(0x1E601800u | (m << 16) | (n << 5) | d); }
    void fabsD(uint32_t d, uint32_t n) { emit(0x1E60C000u | (n << 5) | d); }
    void fnegD(uint32_t d, uint32_t n) { emit(0x1E614000u | (n << 5) | d); }
    void fsqrtD(uint32_t d, uint32_t n) { emit(0x1E61C000u | (n << 5) | d); }
    void fcmpD(uint32_t n, uint32_t m) { emit(0x1E602000u | (m << 16) | (n << 5)); }

    void fcvtDFromS(uint32_t d, uint32_t s) { emit(0x1E22C000u | (s << 5) | d); }
    void fcvtSFromD(uint32_t s, uint32_t d) { emit(0x1E624000u | (d << 5) | s); }
    void scvtfDFromW(uint32_t d, uint32_t w) { emit(0x1E620000u | (w << 5) | d); }
    void ucvtfDFromW(uint32_t d, uint32_t w) { emit(0x1E630000u | (w << 5) | d); }
    void scvtfDFromX(uint32_t d, uint32_t x) { emit(0x9E620000u | (x << 5) | d); }
    void ucvtfDFromX(uint32_t d, uint32_t x) { emit(0x9E630000u | (x << 5) | d); }
    void scvtfSFromW(uint32_t s, uint32_t w) { emit(0x1E220000u | (w << 5) | s); }
    void ucvtfSFromW(uint32_t s, uint32_t w) { emit(0x1E230000u | (w << 5) | s); }
    void scvtfSFromX(uint32_t s, uint32_t x) { emit(0x9E220000u | (x << 5) | s); }
    void ucvtfSFromX(uint32_t s, uint32_t x) { emit(0x9E230000u | (x << 5) | s); }

    // Control flow
    void blr(uint32_t rn) { emit(0xD63F0000u | (rn << 5)); }
    void ret()            { emit(0xD65F03C0u); }

    void bRel(int32_t insnOffset) { emit(0x14000000u | (static_cast<uint32_t>(insnOffset) & 0x03FFFFFFu)); }
    void bCondRel(uint32_t cond, int32_t insnOffset) {
        emit(0x54000000u | ((static_cast<uint32_t>(insnOffset) & 0x7FFFFu) << 5) | (cond & 0xFu));
    }
    void cbzWRel(uint32_t rt, int32_t insnOffset) {
        emit(0x34000000u | ((static_cast<uint32_t>(insnOffset) & 0x7FFFFu) << 5) | rt);
    }
    void cbnzWRel(uint32_t rt, int32_t insnOffset) {
        emit(0x35000000u | ((static_cast<uint32_t>(insnOffset) & 0x7FFFFu) << 5) | rt);
    }
    void cbzXRel(uint32_t rt, int32_t insnOffset) {
        emit(0xB4000000u | ((static_cast<uint32_t>(insnOffset) & 0x7FFFFu) << 5) | rt);
    }
    void cbnzXRel(uint32_t rt, int32_t insnOffset) {
        emit(0xB5000000u | ((static_cast<uint32_t>(insnOffset) & 0x7FFFFu) << 5) | rt);
    }
    void tbnzWRel(uint32_t rt, uint32_t bit, int32_t insnOffset) {
        emit(0x37000000u | ((bit & 31u) << 19) | ((static_cast<uint32_t>(insnOffset) & 0x3FFFu) << 5) | rt);
    }

    // Labelled branches (patched after all instructions emitted)
    void bLabel(uint32_t targetPc) {
        fixups.push_back({code.size(), targetPc, Fixup::Kind::B26, 0});
        emit(0x14000000u);
    }
    void bCondLabel(uint32_t cond, uint32_t targetPc) {
        fixups.push_back({code.size(), targetPc, Fixup::Kind::BCond19, cond});
        emit(0x54000000u | cond);
    }
    void cbzWLabel(uint32_t rt, uint32_t targetPc) {
        fixups.push_back({code.size(), targetPc, Fixup::Kind::CBZ32, rt});
        emit(0x34000000u | rt);
    }
    void cbnzWLabel(uint32_t rt, uint32_t targetPc) {
        fixups.push_back({code.size(), targetPc, Fixup::Kind::CBNZ32, rt});
        emit(0x35000000u | rt);
    }

    // Patch a single-instruction forward branch emitted at `idx` to current pos()
    void patchHere(size_t idx) {
        int32_t delta = static_cast<int32_t>(code.size()) - static_cast<int32_t>(idx);
        uint32_t insn = code[idx];
        uint32_t top6 = insn >> 26;
        if (top6 == 0x05u) { // B
            code[idx] = (insn & 0xFC000000u) | (static_cast<uint32_t>(delta) & 0x03FFFFFFu);
        } else if ((insn & 0x7E000000u) == 0x36000000u) { // TBZ/TBNZ
            code[idx] = (insn & 0xFFF8001Fu) | ((static_cast<uint32_t>(delta) & 0x3FFFu) << 5);
        } else { // B.cond / CBZ / CBNZ
            code[idx] = (insn & 0xFF00001Fu) | ((static_cast<uint32_t>(delta) & 0x7FFFFu) << 5);
        }
    }

    // Emit call to helper at `helpersOffset` in JitHelpers; checks w0 != 0 -> trapExit
    void callHelperCheckTrap(uint32_t helpersByteOff) {
        ldrX(X16, X19, offsetof(JitContext, helpers));
        ldrX(X16, X16, helpersByteOff);
        blr(X16);
        cbnzWLabel(X0, kLabelTrapExit);
    }

    // Emit a trap with static message pointer
    void emitTrapMsg(const char* msg) {
        movX(X0, X19);
        movImm64(X1, reinterpret_cast<uint64_t>(msg));
        callHelperCheckTrap(offsetof(JitHelpers, trapMsg));
    }

    // Emit branch unwind (dropCount slots, preserving arity slots) then jump to targetPc
    void emitBranchTo(const BranchInfo& bi) {
        if (bi.dropCount > 0) {
            if (bi.arity == 0) {
                uint32_t bytes = bi.dropCount * 8;
                if (bytes < 4096) {
                    subXImm(X21, X21, bytes);
                } else {
                    movImm32(X9, bytes);
                    subX(X21, X21, X9);
                }
            } else {
                // Copy arity slots down by dropCount slots
                uint32_t srcShift = bi.arity * 8;
                uint32_t dstShift = (bi.dropCount + bi.arity) * 8;
                movImm32(X9, srcShift);
                subX(X10, X21, X9); // src = sp - arity*8
                movImm32(X9, dstShift);
                subX(X11, X21, X9); // dst = sp - (drop + arity)*8
                for (uint32_t k = 0; k < bi.arity; ++k) {
                    ldrX(X12, X10, k * 8);
                    strX(X12, X11, k * 8);
                }
                movImm32(X9, bi.dropCount * 8);
                subX(X21, X21, X9);
            }
        }
        bLabel(bi.targetPc);
    }

    // Inline MemoryStore bounds-checked read fast path:
    // Input: W0 = handle, W1 = offset (zero-extended in X0, X1).
    // Output: X0 = loaded value (zero/sign-extended per width).
    // On any check failure, calls trapMemRead(ctx, h, off, width) -> trapExit.
    void emitInlineMemRead(uint32_t width, bool signExt) {
        // Zero-extend W0 -> X0, W1 -> X1
        movW(X0, X0);
        movW(X1, X1);
        ldrW(X2, X19, offsetof(JitContext, blocksLen));
        cmpW(X0, X2);
        size_t fIdOob = pos(); bCondRel(kCondHS, 0);
        ldrX(X3, X19, offsetof(JitContext, blocksPtr));
        addX(X3, X3, X0, 4); // &blocks[h] (sizeof(Block) == 16)
        ldpX(X4, X5, X3, 0); // X4 = data, W5 = size (X5 low 32 bits)
        movW(X5, X5);        // zero-extend size to 64-bit X5
        addXImm(X6, X1, width); // 64-bit off + width; catches null (size==0), freed (size==0), and OOB
        cmpX(X6, X5);
        size_t fOob = pos(); bCondRel(kCondHI, 0);

        // Fast-path native load!
        if (width == 1) {
            if (signExt) ldrsbReg(X0, X4, X1); else ldrbReg(X0, X4, X1);
        } else if (width == 2) {
            if (signExt) ldrshReg(X0, X4, X1); else ldrhReg(X0, X4, X1);
        } else if (width == 4) {
            ldrWReg(X0, X4, X1);
        } else {
            ldrXReg(X0, X4, X1);
        }
        size_t fDone = pos(); bRel(0);

        // Slow-path trap
        patchHere(fIdOob);
        patchHere(fOob);
        movW(X2, X1); // off -> arg2 (w2)
        movW(X1, X0); // h   -> arg1 (w1)
        movX(X0, X19);
        movImm32(X3, width);
        callHelperCheckTrap(offsetof(JitHelpers, trapMemRead));

        patchHere(fDone);
    }

    // Inline MemoryStore bounds-checked + read-only-checked write fast path:
    // Input: W0 = handle, W1 = offset, X2 = value to store.
    void emitInlineMemWrite(uint32_t width) {
        movW(X0, X0);
        movW(X1, X1);
        ldrW(X3, X19, offsetof(JitContext, blocksLen));
        cmpW(X0, X3);
        size_t fIdOob = pos(); bCondRel(kCondHS, 0);
        ldrX(X3, X19, offsetof(JitContext, blocksPtr));
        addX(X3, X3, X0, 4);
        ldpX(X4, X5, X3, 0); // X4 = data, W5 = size
        movW(X5, X5);
        ldrX(X6, X19, offsetof(JitContext, blockFlagsPtr));
        ldrbReg(X6, X6, X0);
        size_t fRo = pos(); tbnzWRel(X6, MemoryStore::kReadOnlyFlagBit, 0);
        addXImm(X6, X1, width); // catches null (size==0), freed (size==0), and OOB
        cmpX(X6, X5);
        size_t fOob = pos(); bCondRel(kCondHI, 0);

        // Fast-path native store!
        if (width == 1)      strbReg(X2, X4, X1);
        else if (width == 2) strhReg(X2, X4, X1);
        else if (width == 4) strWReg(X2, X4, X1);
        else                 strXReg(X2, X4, X1);
        size_t fDone = pos(); bRel(0);

        // Slow-path trap
        patchHere(fIdOob);
        patchHere(fRo);
        patchHere(fOob);
        movW(X2, X1);
        movW(X1, X0);
        movX(X0, X19);
        movImm32(X3, width);
        callHelperCheckTrap(offsetof(JitHelpers, trapMemWrite));

        patchHere(fDone);
    }
};

// Returns false if `fn` uses an opcode we leave to the interpreter fallback.
bool compileFuncA64(const CompiledModule& mod,
                    const CompiledFunc& fn,
                    A64Emitter& e) {
    // Prologue: save x29, x30, x19, x20, x21, x22 (48 bytes)
    e.stpXPre(X29, X30, SP, -48);
    e.stpX(X19, X20, SP, 16);
    e.stpX(X21, X22, SP, 32);

    e.movX(X19, X0); // ctx
    e.movX(X20, X1); // locals

    // Check operand stack overflow: locals + (localCount + maxStack) <= ctx->stackEnd
    uint32_t frameBytes = (fn.localCount + fn.maxStack) * 8;
    e.movImm32(X9, frameBytes);
    e.addX(X10, X20, X9);
    e.ldrX(X11, X19, offsetof(JitContext, stackEnd));
    e.cmpX(X10, X11);
    size_t stackOk = e.pos(); e.bCondRel(kCondLS, 0);
    e.emitTrapMsg("operand stack overflow");
    e.patchHere(stackOk);

    // Zero-initialize non-param locals [paramCount .. localCount)
    for (uint32_t i = fn.paramCount; i < fn.localCount; ++i) {
        e.storeLocal(XZR, i);
    }

    // Set sp (X21) = locals + localCount * 8
    uint32_t localsBytes = fn.localCount * 8;
    if (localsBytes < 4096) {
        e.addXImm(X21, X20, localsBytes);
    } else {
        e.movImm32(X9, localsBytes);
        e.addX(X21, X20, X9);
    }

    // Cache constPool pointer in X22
    e.movImm64(X22, reinterpret_cast<uint64_t>(fn.constPool.data()));

    std::vector<size_t> pcToInsn(fn.code.size() + 1, 0);

    for (uint32_t pc = 0; pc < fn.code.size(); ++pc) {
        pcToInsn[pc] = e.pos();
        const Instr ins = fn.code[pc];

        switch (ins.op) {
            case Op::Nop:
                break;

            case Op::Unreachable:
                e.emitTrapMsg("unreachable executed");
                break;

            case Op::Jump:
                e.bLabel(ins.b);
                break;

            case Op::JumpIfZero:
                e.popX(X0);
                e.cbzWLabel(X0, ins.b);
                break;

            case Op::JumpIfNonZero:
                e.popX(X0);
                e.cbnzWLabel(X0, ins.b);
                break;

            case Op::Br:
                e.emitBranchTo(fn.branches[ins.b]);
                break;

            case Op::BrIf: {
                e.popX(X0);
                size_t skip = e.pos(); e.cbzWRel(X0, 0);
                e.emitBranchTo(fn.branches[ins.b]);
                e.patchHere(skip);
                break;
            }

            case Op::BrTable: {
                const BrTableInfo& bt = fn.brTables[ins.b];
                e.popX(X0); // W0 = selector
                for (uint32_t idx = 0; idx < bt.branchIndices.size(); ++idx) {
                    e.movImm32(X1, idx);
                    e.cmpW(X0, X1);
                    size_t next = e.pos(); e.bCondRel(kCondNE, 0);
                    e.emitBranchTo(fn.branches[bt.branchIndices[idx]]);
                    e.patchHere(next);
                }
                e.emitBranchTo(fn.branches[bt.defaultBranchIdx]);
                break;
            }

            case Op::Return:
                e.bLabel(kLabelEpilogue);
                break;

            case Op::CallLocal: {
                const CompiledFunc& callee = mod.funcs[ins.b];
                // Check call depth
                e.ldrW(X9, X19, offsetof(JitContext, callDepth));
                e.ldrW(X10, X19, offsetof(JitContext, maxCallDepth));
                e.cmpW(X9, X10);
                size_t depthOk = e.pos(); e.bCondRel(kCondLO, 0);
                e.emitTrapMsg("call stack exhausted");
                e.patchHere(depthOk);
                // Increment callDepth
                e.addXImm(X9, X9, 1);
                e.strW(X9, X19, offsetof(JitContext, callDepth));

                // calleeLocals = sp - paramCount * 8
                uint32_t argBytes = callee.paramCount * 8;
                if (argBytes == 0) {
                    e.movX(X1, X21);
                } else if (argBytes < 4096) {
                    e.subXImm(X1, X21, argBytes);
                } else {
                    e.movImm32(X9, argBytes);
                    e.subX(X1, X21, X9);
                }
                // Save calleeLocals across call? Update X21 = calleeLocals + resultCount * 8 right after!
                // Wait: X21 is callee-saved, so we can set X21 = calleeLocals + resultCount * 8 BEFORE the call!
                uint32_t resBytes = callee.resultCount * 8;
                if (resBytes == 0) {
                    e.movX(X21, X1);
                } else if (resBytes < 4096) {
                    e.addXImm(X21, X1, resBytes);
                } else {
                    e.movImm32(X9, resBytes);
                    e.addX(X21, X1, X9);
                }

                // Load jitFuncsPtr[ins.b]
                e.ldrX(X16, X19, offsetof(JitContext, jitFuncsPtr));
                if (ins.b < 4096) {
                    e.ldrX(X16, X16, ins.b * 8);
                } else {
                    e.movImm32(X9, ins.b * 8);
                    e.ldrXReg(X16, X16, X9);
                }
                size_t fallback = e.pos(); e.cbzXRel(X16, 0);
                e.movX(X0, X19);
                e.blr(X16);
                size_t afterCall = e.pos(); e.bRel(0);

                // Interpreter fallback if callee wasn't JIT-compiled
                e.patchHere(fallback);
                e.movX(X2, X1);      // calleeLocals
                e.movImm32(X1, ins.b);
                e.movX(X0, X19);
                e.ldrX(X16, X19, offsetof(JitContext, helpers));
                e.ldrX(X16, X16, offsetof(JitHelpers, callLocalInterp));
                e.blr(X16);

                e.patchHere(afterCall);
                // Decrement callDepth
                e.ldrW(X9, X19, offsetof(JitContext, callDepth));
                e.subXImm(X9, X9, 1);
                e.strW(X9, X19, offsetof(JitContext, callDepth));
                e.cbnzWLabel(X0, kLabelTrapExit);
                break;
            }

            case Op::CallImport: {
                const FuncType& sig = mod.imports[ins.b].sig;
                e.movX(X0, X19);
                e.movImm32(X1, ins.b);
                e.movX(X2, X21);
                e.callHelperCheckTrap(offsetof(JitHelpers, callImport));
                // Adjust sp: sp = sp - params*8 + results*8
                int32_t delta = (static_cast<int32_t>(sig.results.size()) -
                                 static_cast<int32_t>(sig.params.size())) * 8;
                if (delta > 0) {
                    e.addXImm(X21, X21, static_cast<uint32_t>(delta));
                } else if (delta < 0) {
                    e.subXImm(X21, X21, static_cast<uint32_t>(-delta));
                }
                break;
            }

            case Op::CallRef: {
                const FuncType& sig = mod.types[ins.b];
                e.movX(X0, X19);
                e.movImm32(X1, ins.b);
                e.movX(X2, X21);
                e.callHelperCheckTrap(offsetof(JitHelpers, callRef));
                // callRef pops 1 funcref + params, pushes results
                int32_t delta = (static_cast<int32_t>(sig.results.size()) -
                                 static_cast<int32_t>(sig.params.size()) - 1) * 8;
                if (delta > 0) {
                    e.addXImm(X21, X21, static_cast<uint32_t>(delta));
                } else if (delta < 0) {
                    e.subXImm(X21, X21, static_cast<uint32_t>(-delta));
                }
                break;
            }

            case Op::Drop:
                e.subXImm(X21, X21, 8);
                break;

            case Op::Select:
                e.popX(X2); // cond
                e.popX(X1); // v2 (false)
                e.popX(X0); // v1 (true)
                e.cmpWImm(X2, 0);
                e.cselX(X0, X0, X1, kCondNE);
                e.pushX(X0);
                break;

            case Op::I32Const:
            case Op::F32Const:
                e.movImm32(X0, ins.b);
                e.pushX(X0);
                break;

            case Op::I64Const:
            case Op::F64Const:
                if (ins.b < 4096) {
                    e.ldrX(X0, X22, ins.b * 8);
                } else {
                    e.movImm32(X9, ins.b * 8);
                    e.ldrXReg(X0, X22, X9);
                }
                e.pushX(X0);
                break;

            case Op::HandleNull:
            case Op::RefNullFunc:
                e.pushX(XZR);
                break;

            case Op::RefFunc:
                e.ldrX(X9, X19, offsetof(JitContext, funcRefsPtr));
                e.movImm32(X10, ins.b * 4);
                e.ldrWReg(X0, X9, X10);
                e.pushX(X0);
                break;

            case Op::RefIsNull:
            case Op::MemIsNull:
            case Op::I32Eqz:
                e.popX(X0);
                e.cmpWImm(X0, 0);
                e.csetW(X0, kCondEQ);
                e.pushX(X0);
                break;

            case Op::LocalGet:
                e.loadLocal(X0, ins.b);
                e.pushX(X0);
                break;

            case Op::LocalSet:
                e.popX(X0);
                e.storeLocal(X0, ins.b);
                break;

            case Op::LocalTee:
                e.ldrX(X0, X21, 0); // wait: top is [x21 - 8]!
                // Overwrite the previous wrong line? No, emit properly using sub+ldr:
                e.code.pop_back();
                e.subXImm(X9, X21, 8);
                e.ldrX(X0, X9, 0);
                e.storeLocal(X0, ins.b);
                break;

            case Op::GlobalGet:
                e.ldrX(X9, X19, offsetof(JitContext, globalsPtr));
                e.ldrX(X0, X9, ins.b * 8);
                e.pushX(X0);
                break;

            case Op::GlobalSet:
                e.popX(X0);
                e.ldrX(X9, X19, offsetof(JitContext, globalsPtr));
                e.strX(X0, X9, ins.b * 8);
                break;

            // ---- i32 comparisons ----
            case Op::I32Eq: case Op::MemEq:
            case Op::I32Ne: case Op::I32LtS: case Op::I32LtU:
            case Op::I32GtS: case Op::I32GtU: case Op::I32LeS: case Op::I32LeU:
            case Op::I32GeS: case Op::I32GeU: {
                uint32_t cond = kCondEQ;
                switch (ins.op) {
                    case Op::I32Eq: case Op::MemEq: cond = kCondEQ; break;
                    case Op::I32Ne:  cond = kCondNE; break;
                    case Op::I32LtS: cond = kCondLT; break;
                    case Op::I32LtU: cond = kCondLO; break;
                    case Op::I32GtS: cond = kCondGT; break;
                    case Op::I32GtU: cond = kCondHI; break;
                    case Op::I32LeS: cond = kCondLE; break;
                    case Op::I32LeU: cond = kCondLS; break;
                    case Op::I32GeS: cond = kCondGE; break;
                    case Op::I32GeU: cond = kCondHS; break;
                    default: break;
                }
                e.popX(X1);
                e.popX(X0);
                e.cmpW(X0, X1);
                e.csetW(X0, cond);
                e.pushX(X0);
                break;
            }

            case Op::I32Clz:
                e.popX(X0);
                e.clzW(X0, X0);
                e.pushX(X0);
                break;
            case Op::I32Ctz:
                e.popX(X0);
                e.rbitW(X0, X0);
                e.clzW(X0, X0);
                e.pushX(X0);
                break;
            case Op::I32Popcnt:
                e.popX(X0);
                e.ldrX(X16, X19, offsetof(JitContext, helpers));
                e.ldrX(X16, X16, offsetof(JitHelpers, popcnt32));
                e.blr(X16);
                e.pushX(X0);
                break;

            // ---- i32 binary ----
            case Op::I32Add: e.popX(X1); e.popX(X0); e.addW(X0, X0, X1); e.pushX(X0); break;
            case Op::I32Sub: e.popX(X1); e.popX(X0); e.subW(X0, X0, X1); e.pushX(X0); break;
            case Op::I32Mul: e.popX(X1); e.popX(X0); e.mulW(X0, X0, X1); e.pushX(X0); break;
            case Op::I32And: e.popX(X1); e.popX(X0); e.andW(X0, X0, X1); e.pushX(X0); break;
            case Op::I32Or:  e.popX(X1); e.popX(X0); e.orrW(X0, X0, X1); e.pushX(X0); break;
            case Op::I32Xor: e.popX(X1); e.popX(X0); e.eorW(X0, X0, X1); e.pushX(X0); break;
            case Op::I32Shl: e.popX(X1); e.popX(X0); e.lslW(X0, X0, X1); e.pushX(X0); break;
            case Op::I32ShrS: e.popX(X1); e.popX(X0); e.asrW(X0, X0, X1); e.pushX(X0); break;
            case Op::I32ShrU: e.popX(X1); e.popX(X0); e.lsrW(X0, X0, X1); e.pushX(X0); break;
            case Op::I32Rotr: e.popX(X1); e.popX(X0); e.rorW(X0, X0, X1); e.pushX(X0); break;
            case Op::I32Rotl:
                e.popX(X1); e.popX(X0);
                e.subW(X1, XZR, X1); // rotl(x, k) == ror(x, -k) on AArch64 (mod 32)
                e.rorW(X0, X0, X1);
                e.pushX(X0);
                break;

            case Op::I32DivS: {
                e.popX(X1); e.popX(X0);
                size_t nz = e.pos(); e.cbnzWRel(X1, 0);
                e.emitTrapMsg("integer divide by zero");
                e.patchHere(nz);
                // Check INT32_MIN / -1
                e.movImm32(X2, 0x80000000u);
                e.cmpW(X0, X2);
                size_t ok1 = e.pos(); e.bCondRel(kCondNE, 0);
                e.movImm32(X2, 0xFFFFFFFFu);
                e.cmpW(X1, X2);
                size_t ok2 = e.pos(); e.bCondRel(kCondNE, 0);
                e.emitTrapMsg("integer overflow in i32.div_s");
                e.patchHere(ok1);
                e.patchHere(ok2);
                e.sdivW(X0, X0, X1);
                e.pushX(X0);
                break;
            }
            case Op::I32DivU: {
                e.popX(X1); e.popX(X0);
                size_t nz = e.pos(); e.cbnzWRel(X1, 0);
                e.emitTrapMsg("integer divide by zero");
                e.patchHere(nz);
                e.udivW(X0, X0, X1);
                e.pushX(X0);
                break;
            }
            case Op::I32RemS: {
                e.popX(X1); e.popX(X0);
                size_t nz = e.pos(); e.cbnzWRel(X1, 0);
                e.emitTrapMsg("integer divide by zero");
                e.patchHere(nz);
                // INT32_MIN % -1 == 0
                e.movImm32(X2, 0xFFFFFFFFu);
                e.cmpW(X1, X2);
                size_t normal = e.pos(); e.bCondRel(kCondNE, 0);
                e.movImm32(X0, 0);
                size_t done = e.pos(); e.bRel(0);
                e.patchHere(normal);
                e.sdivW(X2, X0, X1);
                e.msubW(X0, X2, X1, X0);
                e.patchHere(done);
                e.pushX(X0);
                break;
            }
            case Op::I32RemU: {
                e.popX(X1); e.popX(X0);
                size_t nz = e.pos(); e.cbnzWRel(X1, 0);
                e.emitTrapMsg("integer divide by zero");
                e.patchHere(nz);
                e.udivW(X2, X0, X1);
                e.msubW(X0, X2, X1, X0);
                e.pushX(X0);
                break;
            }

            // ---- i64 comparisons & unary ----
            case Op::I64Eqz:
                e.popX(X0);
                e.cmpXImm(X0, 0);
                e.csetW(X0, kCondEQ);
                e.pushX(X0);
                break;
            case Op::I64Eq: case Op::I64Ne: case Op::I64LtS: case Op::I64LtU:
            case Op::I64GtS: case Op::I64GtU: case Op::I64LeS: case Op::I64LeU:
            case Op::I64GeS: case Op::I64GeU: {
                uint32_t cond = kCondEQ;
                switch (ins.op) {
                    case Op::I64Eq:  cond = kCondEQ; break;
                    case Op::I64Ne:  cond = kCondNE; break;
                    case Op::I64LtS: cond = kCondLT; break;
                    case Op::I64LtU: cond = kCondLO; break;
                    case Op::I64GtS: cond = kCondGT; break;
                    case Op::I64GtU: cond = kCondHI; break;
                    case Op::I64LeS: cond = kCondLE; break;
                    case Op::I64LeU: cond = kCondLS; break;
                    case Op::I64GeS: cond = kCondGE; break;
                    case Op::I64GeU: cond = kCondHS; break;
                    default: break;
                }
                e.popX(X1); e.popX(X0);
                e.cmpX(X0, X1);
                e.csetW(X0, cond);
                e.pushX(X0);
                break;
            }
            case Op::I64Clz:
                e.popX(X0); e.clzX(X0, X0); e.pushX(X0); break;
            case Op::I64Ctz:
                e.popX(X0); e.rbitX(X0, X0); e.clzX(X0, X0); e.pushX(X0); break;
            case Op::I64Popcnt:
                e.popX(X0);
                e.ldrX(X16, X19, offsetof(JitContext, helpers));
                e.ldrX(X16, X16, offsetof(JitHelpers, popcnt64));
                e.blr(X16);
                e.pushX(X0);
                break;

            // ---- i64 binary ----
            case Op::I64Add: e.popX(X1); e.popX(X0); e.addX(X0, X0, X1); e.pushX(X0); break;
            case Op::I64Sub: e.popX(X1); e.popX(X0); e.subX(X0, X0, X1); e.pushX(X0); break;
            case Op::I64Mul: e.popX(X1); e.popX(X0); e.mulX(X0, X0, X1); e.pushX(X0); break;
            case Op::I64And: e.popX(X1); e.popX(X0); e.andX(X0, X0, X1); e.pushX(X0); break;
            case Op::I64Or:  e.popX(X1); e.popX(X0); e.orrX(X0, X0, X1); e.pushX(X0); break;
            case Op::I64Xor: e.popX(X1); e.popX(X0); e.eorX(X0, X0, X1); e.pushX(X0); break;
            case Op::I64Shl: e.popX(X1); e.popX(X0); e.lslX(X0, X0, X1); e.pushX(X0); break;
            case Op::I64ShrS: e.popX(X1); e.popX(X0); e.asrX(X0, X0, X1); e.pushX(X0); break;
            case Op::I64ShrU: e.popX(X1); e.popX(X0); e.lsrX(X0, X0, X1); e.pushX(X0); break;
            case Op::I64Rotr: e.popX(X1); e.popX(X0); e.rorX(X0, X0, X1); e.pushX(X0); break;
            case Op::I64Rotl:
                e.popX(X1); e.popX(X0);
                e.subX(X1, XZR, X1);
                e.rorX(X0, X0, X1);
                e.pushX(X0);
                break;

            case Op::I64DivS: {
                e.popX(X1); e.popX(X0);
                size_t nz = e.pos(); e.cbnzXRel(X1, 0);
                e.emitTrapMsg("integer divide by zero");
                e.patchHere(nz);
                e.movImm64(X2, 0x8000000000000000ULL);
                e.cmpX(X0, X2);
                size_t ok1 = e.pos(); e.bCondRel(kCondNE, 0);
                e.movImm64(X2, 0xFFFFFFFFFFFFFFFFULL);
                e.cmpX(X1, X2);
                size_t ok2 = e.pos(); e.bCondRel(kCondNE, 0);
                e.emitTrapMsg("integer overflow in i64.div_s");
                e.patchHere(ok1);
                e.patchHere(ok2);
                e.sdivX(X0, X0, X1);
                e.pushX(X0);
                break;
            }
            case Op::I64DivU: {
                e.popX(X1); e.popX(X0);
                size_t nz = e.pos(); e.cbnzXRel(X1, 0);
                e.emitTrapMsg("integer divide by zero");
                e.patchHere(nz);
                e.udivX(X0, X0, X1);
                e.pushX(X0);
                break;
            }
            case Op::I64RemS: {
                e.popX(X1); e.popX(X0);
                size_t nz = e.pos(); e.cbnzXRel(X1, 0);
                e.emitTrapMsg("integer divide by zero");
                e.patchHere(nz);
                e.movImm64(X2, 0xFFFFFFFFFFFFFFFFULL);
                e.cmpX(X1, X2);
                size_t normal = e.pos(); e.bCondRel(kCondNE, 0);
                e.movImm64(X0, 0);
                size_t done = e.pos(); e.bRel(0);
                e.patchHere(normal);
                e.sdivX(X2, X0, X1);
                e.msubX(X0, X2, X1, X0);
                e.patchHere(done);
                e.pushX(X0);
                break;
            }
            case Op::I64RemU: {
                e.popX(X1); e.popX(X0);
                size_t nz = e.pos(); e.cbnzXRel(X1, 0);
                e.emitTrapMsg("integer divide by zero");
                e.patchHere(nz);
                e.udivX(X2, X0, X1);
                e.msubX(X0, X2, X1, X0);
                e.pushX(X0);
                break;
            }

            // ---- f32 / f64 arithmetic & comparisons ----
            case Op::F32Add: case Op::F32Sub: case Op::F32Mul: case Op::F32Div:
                e.popX(X1); e.popX(X0);
                e.fmovSFromW(0, X0); e.fmovSFromW(1, X1);
                if (ins.op == Op::F32Add) e.faddS(0, 0, 1);
                else if (ins.op == Op::F32Sub) e.fsubS(0, 0, 1);
                else if (ins.op == Op::F32Mul) e.fmulS(0, 0, 1);
                else e.fdivS(0, 0, 1);
                e.fmovWFromS(X0, 0);
                e.pushX(X0);
                break;
            case Op::F32Abs: case Op::F32Neg: case Op::F32Sqrt:
                e.popX(X0); e.fmovSFromW(0, X0);
                if (ins.op == Op::F32Abs) e.fabsS(0, 0);
                else if (ins.op == Op::F32Neg) e.fnegS(0, 0);
                else e.fsqrtS(0, 0);
                e.fmovWFromS(X0, 0);
                e.pushX(X0);
                break;
            case Op::F32Eq: case Op::F32Ne: case Op::F32Lt:
            case Op::F32Gt: case Op::F32Le: case Op::F32Ge: {
                uint32_t cond = kCondEQ;
                switch (ins.op) {
                    case Op::F32Eq: cond = kCondEQ; break;
                    case Op::F32Ne: cond = kCondNE; break;
                    case Op::F32Lt: cond = kCondMI; break;
                    case Op::F32Gt: cond = kCondGT; break;
                    case Op::F32Le: cond = kCondLS; break;
                    case Op::F32Ge: cond = kCondGE; break;
                    default: break;
                }
                e.popX(X1); e.popX(X0);
                e.fmovSFromW(0, X0); e.fmovSFromW(1, X1);
                e.fcmpS(0, 1);
                e.csetW(X0, cond);
                e.pushX(X0);
                break;
            }
            case Op::F64Add: case Op::F64Sub: case Op::F64Mul: case Op::F64Div:
                e.popX(X1); e.popX(X0);
                e.fmovDFromX(0, X0); e.fmovDFromX(1, X1);
                if (ins.op == Op::F64Add) e.faddD(0, 0, 1);
                else if (ins.op == Op::F64Sub) e.fsubD(0, 0, 1);
                else if (ins.op == Op::F64Mul) e.fmulD(0, 0, 1);
                else e.fdivD(0, 0, 1);
                e.fmovXFromD(X0, 0);
                e.pushX(X0);
                break;
            case Op::F64Abs: case Op::F64Neg: case Op::F64Sqrt:
                e.popX(X0); e.fmovDFromX(0, X0);
                if (ins.op == Op::F64Abs) e.fabsD(0, 0);
                else if (ins.op == Op::F64Neg) e.fnegD(0, 0);
                else e.fsqrtD(0, 0);
                e.fmovXFromD(X0, 0);
                e.pushX(X0);
                break;
            case Op::F64Eq: case Op::F64Ne: case Op::F64Lt:
            case Op::F64Gt: case Op::F64Le: case Op::F64Ge: {
                uint32_t cond = kCondEQ;
                switch (ins.op) {
                    case Op::F64Eq: cond = kCondEQ; break;
                    case Op::F64Ne: cond = kCondNE; break;
                    case Op::F64Lt: cond = kCondMI; break;
                    case Op::F64Gt: cond = kCondGT; break;
                    case Op::F64Le: cond = kCondLS; break;
                    case Op::F64Ge: cond = kCondGE; break;
                    default: break;
                }
                e.popX(X1); e.popX(X0);
                e.fmovDFromX(0, X0); e.fmovDFromX(1, X1);
                e.fcmpD(0, 1);
                e.csetW(X0, cond);
                e.pushX(X0);
                break;
            }

            // ---- Conversions ----
            case Op::I32WrapI64:
            case Op::I64ExtendI32U:
                e.popX(X0); e.movW(X0, X0); e.pushX(X0); break;
            case Op::I64ExtendI32S:
            case Op::I64Extend32S:
                e.popX(X0); e.sxtwX(X0, X0); e.pushX(X0); break;
            case Op::I32Extend8S:
                e.popX(X0); e.sxtbW(X0, X0); e.pushX(X0); break;
            case Op::I32Extend16S:
                e.popX(X0); e.sxthW(X0, X0); e.pushX(X0); break;
            case Op::I64Extend8S:
                e.popX(X0); e.sxtbX(X0, X0); e.pushX(X0); break;
            case Op::I64Extend16S:
                e.popX(X0); e.sxthX(X0, X0); e.pushX(X0); break;
            case Op::F32ConvertI32S: e.popX(X0); e.scvtfSFromW(0, X0); e.fmovWFromS(X0, 0); e.pushX(X0); break;
            case Op::F32ConvertI32U: e.popX(X0); e.ucvtfSFromW(0, X0); e.fmovWFromS(X0, 0); e.pushX(X0); break;
            case Op::F32ConvertI64S: e.popX(X0); e.scvtfSFromX(0, X0); e.fmovWFromS(X0, 0); e.pushX(X0); break;
            case Op::F32ConvertI64U: e.popX(X0); e.ucvtfSFromX(0, X0); e.fmovWFromS(X0, 0); e.pushX(X0); break;
            case Op::F32DemoteF64:   e.popX(X0); e.fmovDFromX(0, X0); e.fcvtSFromD(0, 0); e.fmovWFromS(X0, 0); e.pushX(X0); break;
            case Op::F64ConvertI32S: e.popX(X0); e.scvtfDFromW(0, X0); e.fmovXFromD(X0, 0); e.pushX(X0); break;
            case Op::F64ConvertI32U: e.popX(X0); e.ucvtfDFromW(0, X0); e.fmovXFromD(X0, 0); e.pushX(X0); break;
            case Op::F64ConvertI64S: e.popX(X0); e.scvtfDFromX(0, X0); e.fmovXFromD(X0, 0); e.pushX(X0); break;
            case Op::F64ConvertI64U: e.popX(X0); e.ucvtfDFromX(0, X0); e.fmovXFromD(X0, 0); e.pushX(X0); break;
            case Op::F64PromoteF32:  e.popX(X0); e.fmovSFromW(0, X0); e.fcvtDFromS(0, 0); e.fmovXFromD(X0, 0); e.pushX(X0); break;

            case Op::I32ReinterpretF32:
            case Op::I64ReinterpretF64:
            case Op::F32ReinterpretI32:
            case Op::F64ReinterpretI64:
            case Op::HandleToI32:
            case Op::HandleFromI32:
            case Op::FuncRefToI32:
            case Op::FuncRefFromI32:
                // Runtime no-ops on the 8-byte Slot
                break;

            // ---- Optrich Memory Lifecycle ----
            case Op::MemAlloc:
                e.popX(X1); // size
                e.movX(X0, X19);
                e.movX(X2, X21); // write HandleId directly into [sp]
                e.strX(XZR, X21, 0);
                e.callHelperCheckTrap(offsetof(JitHelpers, memAlloc));
                e.addXImm(X21, X21, 8);
                break;
            case Op::MemFree:
                e.popX(X1);
                e.movX(X0, X19);
                e.callHelperCheckTrap(offsetof(JitHelpers, memFree));
                break;
            case Op::MemFrameAlloc:
                e.popX(X1);
                e.movX(X0, X19);
                e.movX(X2, X21);
                e.strX(XZR, X21, 0);
                e.callHelperCheckTrap(offsetof(JitHelpers, memFrameAlloc));
                e.addXImm(X21, X21, 8);
                break;
            case Op::MemFrameFree:
                e.popX(X1);
                e.movX(X0, X19);
                e.callHelperCheckTrap(offsetof(JitHelpers, memFrameFree));
                break;
            case Op::MemRealloc:
                e.popX(X2); // newSize
                e.popX(X1); // h
                e.movX(X0, X19);
                e.movX(X3, X21);
                e.strX(XZR, X21, 0);
                e.callHelperCheckTrap(offsetof(JitHelpers, memRealloc));
                e.addXImm(X21, X21, 8);
                break;
            case Op::MemLen:
                e.popX(X1);
                e.movX(X0, X19);
                e.movX(X2, X21);
                e.strX(XZR, X21, 0);
                e.callHelperCheckTrap(offsetof(JitHelpers, memLen));
                e.addXImm(X21, X21, 8);
                break;
            case Op::MemData:
                e.ldrX(X9, X19, offsetof(JitContext, dataHandlesPtr));
                e.movImm32(X10, ins.b * 4);
                e.ldrWReg(X0, X9, X10);
                e.pushX(X0);
                break;

            // ---- Inline fast-path typed loads ----
            case Op::MemReadU8:     e.popX(X1); e.popX(X0); e.emitInlineMemRead(1, false); e.pushX(X0); break;
            case Op::MemReadI8:     e.popX(X1); e.popX(X0); e.emitInlineMemRead(1, true);  e.pushX(X0); break;
            case Op::MemReadU16:    e.popX(X1); e.popX(X0); e.emitInlineMemRead(2, false); e.pushX(X0); break;
            case Op::MemReadI16:    e.popX(X1); e.popX(X0); e.emitInlineMemRead(2, true);  e.pushX(X0); break;
            case Op::MemReadI32:    e.popX(X1); e.popX(X0); e.emitInlineMemRead(4, false); e.pushX(X0); break;
            case Op::MemReadI64:    e.popX(X1); e.popX(X0); e.emitInlineMemRead(8, false); e.pushX(X0); break;
            case Op::MemReadPtr:
                e.popX(X1); e.popX(X0);
                e.emitInlineMemRead(8, false);
                e.movImm32(X9, 32);
                e.lsrX(X1, X0, X9);
                e.movW(X0, X0);
                e.pushX(X1);
                e.pushX(X0);
                break;

            // ---- Inline fast-path typed stores ----
            case Op::MemWriteU8:    e.popX(X2); e.popX(X1); e.popX(X0); e.emitInlineMemWrite(1); break;
            case Op::MemWriteU16:   e.popX(X2); e.popX(X1); e.popX(X0); e.emitInlineMemWrite(2); break;
            case Op::MemWriteI32:   e.popX(X2); e.popX(X1); e.popX(X0); e.emitInlineMemWrite(4); break;
            case Op::MemWriteI64:   e.popX(X2); e.popX(X1); e.popX(X0); e.emitInlineMemWrite(8); break;
            case Op::MemWritePtr:
                e.popX(X3); // voff
                e.popX(X2); // vh
                e.popX(X1); // off
                e.popX(X0); // h
                e.movImm32(X9, 32);
                e.lslX(X2, X2, X9);
                e.movW(X3, X3);
                e.orrX(X2, X2, X3);
                e.emitInlineMemWrite(8);
                break;

            // ---- Bulk memory ops ----
            case Op::MemCopy:
                e.popX(X5); // len
                e.popX(X4); // srcOff
                e.popX(X3); // src
                e.popX(X2); // dstOff
                e.popX(X1); // dst
                e.movX(X0, X19);
                e.callHelperCheckTrap(offsetof(JitHelpers, memCopy));
                break;
            case Op::MemFill:
                e.popX(X4); // len
                e.popX(X3); // val
                e.popX(X2); // dstOff
                e.popX(X1); // dst
                e.movX(X0, X19);
                e.callHelperCheckTrap(offsetof(JitHelpers, memFill));
                break;
            case Op::MemCmp:
                e.popX(X5); // len
                e.popX(X4); // bOff
                e.popX(X3); // b
                e.popX(X2); // aOff
                e.popX(X1); // a
                e.movX(X0, X19);
                e.movX(X6, X21);
                e.strX(XZR, X21, 0);
                e.callHelperCheckTrap(offsetof(JitHelpers, memCmp));
                e.addXImm(X21, X21, 8);
                break;

            // ---- Packed i64 Pointer Ops ----
            case Op::PtrAdd:
                e.popX(X1);
                e.popX(X0);
                e.addW(X1, X0, X1);
                e.bfiLow32(X0, X1);
                e.pushX(X0);
                break;
            case Op::PtrAlloc:
                e.popX(X1); // size
                e.movX(X0, X19);
                e.movX(X2, X21);
                e.strX(XZR, X21, 0);
                e.callHelperCheckTrap(offsetof(JitHelpers, memAlloc));
                e.ldrW(X0, X21, 0);
                e.lslX32(X0, X0);
                e.strX(X0, X21, 0);
                e.addXImm(X21, X21, 8);
                break;
            case Op::PtrFree: {
                e.popX(X9); // p
                size_t ok = e.pos(); e.cbzWRel(X9, 0);
                e.emitTrapMsg("ptr.free: non-zero pointer offset");
                e.patchHere(ok);
                e.lsrX32(X1, X9);
                e.movX(X0, X19);
                e.callHelperCheckTrap(offsetof(JitHelpers, memFree));
                break;
            }
            case Op::PtrFrameAlloc:
                e.popX(X1); // size
                e.movX(X0, X19);
                e.movX(X2, X21);
                e.strX(XZR, X21, 0);
                e.callHelperCheckTrap(offsetof(JitHelpers, memFrameAlloc));
                e.ldrW(X0, X21, 0);
                e.lslX32(X0, X0);
                e.strX(X0, X21, 0);
                e.addXImm(X21, X21, 8);
                break;
            case Op::PtrFrameFree: {
                e.popX(X9); // p
                size_t ok = e.pos(); e.cbzWRel(X9, 0);
                e.emitTrapMsg("ptr.frame_free: non-zero pointer offset");
                e.patchHere(ok);
                e.lsrX32(X1, X9);
                e.movX(X0, X19);
                e.callHelperCheckTrap(offsetof(JitHelpers, memFrameFree));
                break;
            }
            case Op::PtrRealloc: {
                e.popX(X2); // newSize
                e.popX(X9); // p
                size_t ok = e.pos(); e.cbzWRel(X9, 0);
                e.emitTrapMsg("ptr.realloc: non-zero pointer offset");
                e.patchHere(ok);
                e.lsrX32(X1, X9);
                e.movX(X0, X19);
                e.movX(X3, X21);
                e.strX(XZR, X21, 0);
                e.callHelperCheckTrap(offsetof(JitHelpers, memRealloc));
                e.ldrW(X0, X21, 0);
                e.lslX32(X0, X0);
                e.strX(X0, X21, 0);
                e.addXImm(X21, X21, 8);
                break;
            }
            case Op::PtrLen:
                e.popX(X1);
                e.lsrX32(X1, X1);
                e.movX(X0, X19);
                e.movX(X2, X21);
                e.strX(XZR, X21, 0);
                e.callHelperCheckTrap(offsetof(JitHelpers, memLen));
                e.addXImm(X21, X21, 8);
                break;
            case Op::PtrData:
                e.ldrX(X9, X19, offsetof(JitContext, dataHandlesPtr));
                e.movImm32(X10, ins.b * 4);
                e.ldrWReg(X0, X9, X10);
                e.lslX32(X0, X0);
                e.pushX(X0);
                break;

            case Op::PtrReadU8:  e.popX(X1); e.popX(X0); e.addW(X1, X0, X1); e.lsrX32(X0, X0); e.emitInlineMemRead(1, false); e.pushX(X0); break;
            case Op::PtrReadI8:  e.popX(X1); e.popX(X0); e.addW(X1, X0, X1); e.lsrX32(X0, X0); e.emitInlineMemRead(1, true);  e.pushX(X0); break;
            case Op::PtrReadU16: e.popX(X1); e.popX(X0); e.addW(X1, X0, X1); e.lsrX32(X0, X0); e.emitInlineMemRead(2, false); e.pushX(X0); break;
            case Op::PtrReadI16: e.popX(X1); e.popX(X0); e.addW(X1, X0, X1); e.lsrX32(X0, X0); e.emitInlineMemRead(2, true);  e.pushX(X0); break;
            case Op::PtrReadI32: e.popX(X1); e.popX(X0); e.addW(X1, X0, X1); e.lsrX32(X0, X0); e.emitInlineMemRead(4, false); e.pushX(X0); break;
            case Op::PtrReadI64: e.popX(X1); e.popX(X0); e.addW(X1, X0, X1); e.lsrX32(X0, X0); e.emitInlineMemRead(8, false); e.pushX(X0); break;

            case Op::PtrWriteU8:  e.popX(X2); e.popX(X1); e.popX(X0); e.addW(X1, X0, X1); e.lsrX32(X0, X0); e.emitInlineMemWrite(1); break;
            case Op::PtrWriteU16: e.popX(X2); e.popX(X1); e.popX(X0); e.addW(X1, X0, X1); e.lsrX32(X0, X0); e.emitInlineMemWrite(2); break;
            case Op::PtrWriteI32: e.popX(X2); e.popX(X1); e.popX(X0); e.addW(X1, X0, X1); e.lsrX32(X0, X0); e.emitInlineMemWrite(4); break;
            case Op::PtrWriteI64: e.popX(X2); e.popX(X1); e.popX(X0); e.addW(X1, X0, X1); e.lsrX32(X0, X0); e.emitInlineMemWrite(8); break;

            case Op::PtrCopy:
                e.popX(X5); // len
                e.popX(X9); // src
                e.popX(X10); // dst
                e.movW(X4, X9);
                e.lsrX32(X3, X9);
                e.movW(X2, X10);
                e.lsrX32(X1, X10);
                e.movX(X0, X19);
                e.callHelperCheckTrap(offsetof(JitHelpers, memCopy));
                break;
            case Op::PtrFill:
                e.popX(X4); // len
                e.popX(X3); // val
                e.popX(X9); // dst
                e.movW(X2, X9);
                e.lsrX32(X1, X9);
                e.movX(X0, X19);
                e.callHelperCheckTrap(offsetof(JitHelpers, memFill));
                break;
            case Op::PtrCmp:
                e.popX(X5); // len
                e.popX(X9); // b
                e.popX(X10); // a
                e.movW(X4, X9);
                e.lsrX32(X3, X9);
                e.movW(X2, X10);
                e.lsrX32(X1, X10);
                e.movX(X0, X19);
                e.movX(X6, X21);
                e.strX(XZR, X21, 0);
                e.callHelperCheckTrap(offsetof(JitHelpers, memCmp));
                e.addXImm(X21, X21, 8);
                break;

            // ---- Peephole superinstructions ----
            case Op::LocalIncI32:
                e.loadLocal(X0, ins.a);
                e.movImm32(X1, ins.b);
                e.addW(X0, X0, X1);
                e.storeLocal(X0, ins.a);
                break;
            case Op::LocalMove:
                e.loadLocal(X0, ins.a);
                e.storeLocal(X0, ins.b);
                break;
            case Op::LocalSetConstI32:
                e.movImm32(X0, ins.b);
                e.storeLocal(X0, ins.a);
                break;
            case Op::LocalGetAddI32:
                e.loadLocal(X0, ins.a);
                e.loadLocal(X1, ins.b);
                e.addW(X0, X0, X1);
                e.pushX(X0);
                break;
            case Op::LocalGetConstAddI32:
                e.loadLocal(X0, ins.a);
                e.movImm32(X1, ins.b);
                e.addW(X0, X0, X1);
                e.pushX(X0);
                break;
            case Op::LocalGetLocalLtS:
                e.loadLocal(X0, ins.a);
                e.loadLocal(X1, ins.b);
                e.cmpW(X0, X1);
                e.csetW(X0, kCondLT);
                e.pushX(X0);
                break;
            case Op::LocalGetLocalGtS:
                e.loadLocal(X0, ins.a);
                e.loadLocal(X1, ins.b);
                e.cmpW(X0, X1);
                e.csetW(X0, kCondGT);
                e.pushX(X0);
                break;
            case Op::LocalGetConstLtS:
                e.loadLocal(X0, ins.a);
                e.movImm32(X1, ins.b);
                e.cmpW(X0, X1);
                e.csetW(X0, kCondLT);
                e.pushX(X0);
                break;
            case Op::LocalMemReadI32:
                e.loadLocal(X0, ins.a);
                e.loadLocal(X1, ins.b);
                e.emitInlineMemRead(4, false);
                e.pushX(X0);
                break;
            case Op::LocalMemReadI32Imm:
                e.loadLocal(X0, ins.a);
                e.movImm32(X1, ins.b);
                e.emitInlineMemRead(4, false);
                e.pushX(X0);
                break;
            case Op::LocalMemReadI64:
                e.loadLocal(X0, ins.a);
                e.loadLocal(X1, ins.b);
                e.emitInlineMemRead(8, false);
                e.pushX(X0);
                break;
            case Op::LocalMemReadI64Imm:
                e.loadLocal(X0, ins.a);
                e.movImm32(X1, ins.b);
                e.emitInlineMemRead(8, false);
                e.pushX(X0);
                break;
            case Op::LocalMemReadU8:
                e.loadLocal(X0, ins.a);
                e.loadLocal(X1, ins.b);
                e.emitInlineMemRead(1, false);
                e.pushX(X0);
                break;
            case Op::LocalMemReadPtr:
                e.loadLocal(X0, ins.a);
                e.loadLocal(X1, ins.b);
                e.emitInlineMemRead(8, false);
                e.movImm32(X9, 32);
                e.lsrX(X1, X0, X9);
                e.movW(X0, X0);
                e.pushX(X1);
                e.pushX(X0);
                break;
            case Op::LocalMemReadPtrImm:
                e.loadLocal(X0, ins.a);
                e.movImm32(X1, ins.b);
                e.emitInlineMemRead(8, false);
                e.movImm32(X9, 32);
                e.lsrX(X1, X0, X9);
                e.movW(X0, X0);
                e.pushX(X1);
                e.pushX(X0);
                break;
            case Op::LocalMemReadI32ToLocal:
                e.loadLocal(X0, ins.a >> 8);
                e.loadLocal(X1, ins.a & 0xFFu);
                e.emitInlineMemRead(4, false);
                e.storeLocal(X0, ins.b);
                break;
            case Op::LocalMemReadI32ImmToLocal:
                e.loadLocal(X0, ins.a >> 8);
                e.movImm32(X1, ins.b);
                e.emitInlineMemRead(4, false);
                e.storeLocal(X0, ins.a & 0xFFu);
                break;
            case Op::LocalMemReadI64ImmToLocal:
                e.loadLocal(X0, ins.a >> 8);
                e.movImm32(X1, ins.b);
                e.emitInlineMemRead(8, false);
                e.storeLocal(X0, ins.a & 0xFFu);
                break;
            case Op::LocalMemReadU8ToLocal:
                e.loadLocal(X0, ins.a >> 8);
                e.loadLocal(X1, ins.a & 0xFFu);
                e.emitInlineMemRead(1, false);
                e.storeLocal(X0, ins.b);
                break;
            case Op::LocalMemWriteI32:
                e.loadLocal(X0, ins.a);
                e.loadLocal(X1, ins.b >> 16);
                e.loadLocal(X2, ins.b & 0xFFFFu);
                e.emitInlineMemWrite(4);
                break;
            case Op::LocalMemWriteI32Imm:
                e.loadLocal(X0, ins.a >> 8);
                e.movImm32(X1, ins.b);
                e.loadLocal(X2, ins.a & 0xFFu);
                e.emitInlineMemWrite(4);
                break;
            case Op::LocalMemWriteI64Imm:
                e.loadLocal(X0, ins.a >> 8);
                e.movImm32(X1, ins.b);
                e.loadLocal(X2, ins.a & 0xFFu);
                e.emitInlineMemWrite(8);
                break;
            case Op::LocalMemWriteU8Imm:
                e.loadLocal(X0, ins.a >> 8);
                e.movImm32(X1, ins.b);
                e.loadLocal(X2, ins.a & 0xFFu);
                e.emitInlineMemWrite(1);
                break;
            case Op::LocalPtrReadI32:
                e.loadLocal(X0, ins.a);
                e.loadLocal(X1, ins.b);
                e.addW(X1, X0, X1);
                e.lsrX32(X0, X0);
                e.emitInlineMemRead(4, false);
                e.pushX(X0);
                break;
            case Op::LocalPtrReadI32Imm:
                e.loadLocal(X0, ins.a);
                e.movImm32(X1, ins.b);
                e.addW(X1, X0, X1);
                e.lsrX32(X0, X0);
                e.emitInlineMemRead(4, false);
                e.pushX(X0);
                break;
            case Op::LocalPtrReadI64:
                e.loadLocal(X0, ins.a);
                e.loadLocal(X1, ins.b);
                e.addW(X1, X0, X1);
                e.lsrX32(X0, X0);
                e.emitInlineMemRead(8, false);
                e.pushX(X0);
                break;
            case Op::LocalPtrReadI64Imm:
                e.loadLocal(X0, ins.a);
                e.movImm32(X1, ins.b);
                e.addW(X1, X0, X1);
                e.lsrX32(X0, X0);
                e.emitInlineMemRead(8, false);
                e.pushX(X0);
                break;
            case Op::LocalPtrReadU8:
                e.loadLocal(X0, ins.a);
                e.loadLocal(X1, ins.b);
                e.addW(X1, X0, X1);
                e.lsrX32(X0, X0);
                e.emitInlineMemRead(1, false);
                e.pushX(X0);
                break;
            case Op::LocalPtrReadU8Imm:
                e.loadLocal(X0, ins.a);
                e.movImm32(X1, ins.b);
                e.addW(X1, X0, X1);
                e.lsrX32(X0, X0);
                e.emitInlineMemRead(1, false);
                e.pushX(X0);
                break;
            case Op::LocalPtrReadI32ToLocal:
                e.loadLocal(X0, ins.a >> 8);
                e.loadLocal(X1, ins.a & 0xFFu);
                e.addW(X1, X0, X1);
                e.lsrX32(X0, X0);
                e.emitInlineMemRead(4, false);
                e.storeLocal(X0, ins.b);
                break;
            case Op::LocalPtrReadI32ImmToLocal:
                e.loadLocal(X0, ins.a >> 8);
                e.movImm32(X1, ins.b);
                e.addW(X1, X0, X1);
                e.lsrX32(X0, X0);
                e.emitInlineMemRead(4, false);
                e.storeLocal(X0, ins.a & 0xFFu);
                break;
            case Op::LocalPtrReadI64ImmToLocal:
                e.loadLocal(X0, ins.a >> 8);
                e.movImm32(X1, ins.b);
                e.addW(X1, X0, X1);
                e.lsrX32(X0, X0);
                e.emitInlineMemRead(8, false);
                e.storeLocal(X0, ins.a & 0xFFu);
                break;
            case Op::LocalPtrReadU8ToLocal:
                e.loadLocal(X0, ins.a >> 8);
                e.loadLocal(X1, ins.a & 0xFFu);
                e.addW(X1, X0, X1);
                e.lsrX32(X0, X0);
                e.emitInlineMemRead(1, false);
                e.storeLocal(X0, ins.b);
                break;
            case Op::LocalPtrWriteI32Imm:
                e.loadLocal(X0, ins.a >> 8);
                e.movImm32(X1, ins.b);
                e.addW(X1, X0, X1);
                e.lsrX32(X0, X0);
                e.loadLocal(X2, ins.a & 0xFFu);
                e.emitInlineMemWrite(4);
                break;
            case Op::LocalPtrWriteI64Imm:
                e.loadLocal(X0, ins.a >> 8);
                e.movImm32(X1, ins.b);
                e.addW(X1, X0, X1);
                e.lsrX32(X0, X0);
                e.loadLocal(X2, ins.a & 0xFFu);
                e.emitInlineMemWrite(8);
                break;
            case Op::LocalPtrWriteU8Imm:
                e.loadLocal(X0, ins.a >> 8);
                e.movImm32(X1, ins.b);
                e.addW(X1, X0, X1);
                e.lsrX32(X0, X0);
                e.loadLocal(X2, ins.a & 0xFFu);
                e.emitInlineMemWrite(1);
                break;
            case Op::LocalPtrAddImm:
                e.loadLocal(X0, ins.a);
                e.movImm32(X1, ins.b);
                e.addW(X1, X0, X1);
                e.bfiLow32(X0, X1);
                e.pushX(X0);
                break;
            case Op::JumpIfLocalGeSmallC: {
                int32_t imm = static_cast<int32_t>(static_cast<int8_t>(ins.a & 0xFFu));
                e.loadLocal(X0, ins.a >> 8);
                e.movImm32(X1, static_cast<uint32_t>(imm));
                e.cmpW(X0, X1);
                e.bCondLabel(kCondGE, ins.b);
                break;
            }
            case Op::JumpIfLocalGeLocalS:
                e.loadLocal(X0, ins.a >> 8);
                e.loadLocal(X1, ins.a & 0xFFu);
                e.cmpW(X0, X1);
                e.bCondLabel(kCondGE, ins.b);
                break;
            case Op::JumpIfLocalGeLocalU:
                e.loadLocal(X0, ins.a >> 8);
                e.loadLocal(X1, ins.a & 0xFFu);
                e.cmpW(X0, X1);
                e.bCondLabel(kCondHS, ins.b);
                break;
            case Op::I32AddC:
                e.popX(X0);
                e.movImm32(X1, ins.b);
                e.addW(X0, X0, X1);
                e.pushX(X0);
                break;
            case Op::I32SubC:
                e.popX(X0);
                e.movImm32(X1, ins.b);
                e.subW(X0, X0, X1);
                e.pushX(X0);
                break;
            case Op::I32MulC:
                e.popX(X0);
                e.movImm32(X1, ins.b);
                e.mulW(X0, X0, X1);
                e.pushX(X0);
                break;
            case Op::I32ShrUC:
                e.popX(X0);
                e.movImm32(X1, ins.b);
                e.lsrW(X0, X0, X1);
                e.pushX(X0);
                break;

            default:
                // Rare FP op (e.g. trunc_sat/min/max/nearest/ceil/floor) -> interpreter fallback
                return false;
        }
    }

    pcToInsn[fn.code.size()] = e.pos();

    // Normal epilogue: copy `resultCount` slots from [sp - resultCount*8] -> [locals]
    size_t epiloguePos = e.pos();
    if (fn.resultCount > 0) {
        uint32_t resBytes = fn.resultCount * 8;
        if (resBytes < 4096) {
            e.subXImm(X9, X21, resBytes);
        } else {
            e.movImm32(X10, resBytes);
            e.subX(X9, X21, X10);
        }
        for (uint32_t i = 0; i < fn.resultCount; ++i) {
            e.ldrX(X10, X9, i * 8);
            e.storeLocal(X10, i);
        }
    }
    e.movImm32(X0, 0); // return 0 (OK)
    e.ldpX(X21, X22, SP, 32);
    e.ldpX(X19, X20, SP, 16);
    e.ldpXPost(X29, X30, SP, 48);
    e.ret();

    // Trap exit: return 1
    size_t trapExitPos = e.pos();
    e.movImm32(X0, 1);
    e.ldpX(X21, X22, SP, 32);
    e.ldpX(X19, X20, SP, 16);
    e.ldpXPost(X29, X30, SP, 48);
    e.ret();

    // Resolve all branch fixups
    for (const auto& fx : e.fixups) {
        size_t target = 0;
        if (fx.targetPc == kLabelEpilogue) {
            target = epiloguePos;
        } else if (fx.targetPc == kLabelTrapExit) {
            target = trapExitPos;
        } else {
            target = pcToInsn[fx.targetPc];
        }
        int32_t delta = static_cast<int32_t>(target) - static_cast<int32_t>(fx.instIdx);
        switch (fx.kind) {
            case Fixup::Kind::B26:
                e.code[fx.instIdx] = 0x14000000u | (static_cast<uint32_t>(delta) & 0x03FFFFFFu);
                break;
            case Fixup::Kind::BCond19:
                if (delta < -(1 << 18) || delta >= (1 << 18)) return false;
                e.code[fx.instIdx] = 0x54000000u |
                    ((static_cast<uint32_t>(delta) & 0x7FFFFu) << 5) | (fx.condOrReg & 0xFu);
                break;
            case Fixup::Kind::CBZ32:
                if (delta < -(1 << 18) || delta >= (1 << 18)) return false;
                e.code[fx.instIdx] = 0x34000000u |
                    ((static_cast<uint32_t>(delta) & 0x7FFFFu) << 5) | (fx.condOrReg & 0x1Fu);
                break;
            case Fixup::Kind::CBNZ32:
                if (delta < -(1 << 18) || delta >= (1 << 18)) return false;
                e.code[fx.instIdx] = 0x35000000u |
                    ((static_cast<uint32_t>(delta) & 0x7FFFFu) << 5) | (fx.condOrReg & 0x1Fu);
                break;
            case Fixup::Kind::CBZ64:
                if (delta < -(1 << 18) || delta >= (1 << 18)) return false;
                e.code[fx.instIdx] = 0xB4000000u |
                    ((static_cast<uint32_t>(delta) & 0x7FFFFu) << 5) | (fx.condOrReg & 0x1Fu);
                break;
            case Fixup::Kind::CBNZ64:
                if (delta < -(1 << 18) || delta >= (1 << 18)) return false;
                e.code[fx.instIdx] = 0xB5000000u |
                    ((static_cast<uint32_t>(delta) & 0x7FFFFu) << 5) | (fx.condOrReg & 0x1Fu);
                break;
        }
    }

    return true;
}

} // namespace

JitModuleCode compileModuleJit(const CompiledModule& mod) {
    JitModuleCode out;
    out.funcs.resize(mod.funcs.size(), nullptr);
    if (mod.funcs.empty()) return out;

    // Compile all functions into a single contiguous executable mmap chunk per module
    std::vector<uint32_t> combined;
    std::vector<size_t> funcOffsets(mod.funcs.size(), SIZE_MAX);

    for (size_t i = 0; i < mod.funcs.size(); ++i) {
        A64Emitter emitter;
        if (compileFuncA64(mod, mod.funcs[i], emitter)) {
            funcOffsets[i] = combined.size();
            combined.insert(combined.end(), emitter.code.begin(), emitter.code.end());
            ++out.compiledCount;
        }
    }

    if (combined.empty()) return out;

    const size_t rawBytes = combined.size() * sizeof(uint32_t);
    const size_t pageSize = static_cast<size_t>(::sysconf(_SC_PAGESIZE));
    const size_t mapSize  = (rawBytes + pageSize - 1) & ~(pageSize - 1);

    void* mem = ::mmap(nullptr, mapSize, PROT_READ | PROT_WRITE,
                       MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    if (mem == MAP_FAILED) {
        out.compiledCount = 0;
        return out;
    }

    std::memcpy(mem, combined.data(), rawBytes);
    if (::mprotect(mem, mapSize, PROT_READ | PROT_EXEC) != 0) {
        ::munmap(mem, mapSize);
        out.compiledCount = 0;
        return out;
    }

    char* begin = static_cast<char*>(mem);
    __builtin___clear_cache(begin, begin + rawBytes);

    JitCodeChunk chunk;
    chunk.mem  = mem;
    chunk.size = mapSize;
    out.chunks.push_back(std::move(chunk));

    uint32_t* base = static_cast<uint32_t*>(mem);
    for (size_t i = 0; i < mod.funcs.size(); ++i) {
        if (funcOffsets[i] != SIZE_MAX) {
            out.funcs[i] = reinterpret_cast<JitFuncPtr>(base + funcOffsets[i]);
        }
    }
    return out;
}

#else

bool isJitSupported() noexcept { return false; }

JitModuleCode compileModuleJit(const CompiledModule& mod) {
    JitModuleCode out;
    out.funcs.resize(mod.funcs.size(), nullptr);
    return out;
}

#endif

} // namespace optrich
