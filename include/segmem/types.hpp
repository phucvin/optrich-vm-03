#pragma once

#include <cstdint>
#include <stdexcept>
#include <string>
#include <string_view>
#include <vector>

namespace segmem {

// 32-bit guest pointer / handle value (`ptr`, binary type 0x6E).
// Meaning depends on the active MemoryMode:
//   - Packed32:  (segment_id: u12 << 20) | (offset: u20)
//   - SoftVAddr: 32-bit guest virtual address mapped via 2-level page table + TLB
//   - MmapTlsf:  32-bit byte offset inside the 8 GiB mmap reservation
using PtrVal   = uint32_t;
using HandleId = uint32_t;
using FuncRef  = uint32_t;

constexpr PtrVal   kNullPtr     = 0;
constexpr HandleId kNullHandle  = 0;
constexpr FuncRef  kNullFuncRef = 0;

enum class MemoryMode : uint8_t {
    Packed32 = 0, // Option 1: 12-bit segment_id (4,095 live) | 20-bit offset (~1 MiB max)
    SoftVAddr,    // Option 2a: 32-bit software virtual address space (page table + software TLB)
    MmapTlsf,     // Option 2b: 4 GiB (+ guard) mmap arena + out-of-band O(1) TLSF allocator
};

inline const char* memoryModeName(MemoryMode m) noexcept {
    switch (m) {
        case MemoryMode::Packed32:  return "packed";
        case MemoryMode::SoftVAddr: return "vaddr";
        case MemoryMode::MmapTlsf:  return "mmap";
    }
    return "unknown";
}

inline MemoryMode parseMemoryMode(std::string_view s) {
    if (s == "packed" || s == "packed32") return MemoryMode::Packed32;
    if (s == "vaddr"  || s == "softvaddr") return MemoryMode::SoftVAddr;
    if (s == "mmap"   || s == "mmap-tlsf" || s == "tlsf") return MemoryMode::MmapTlsf;
    throw std::invalid_argument("unknown memory mode '" + std::string(s) +
                                "' (expected packed, vaddr, or mmap)");
}

enum class ValType : uint8_t {
    I32 = 0,
    I64,
    F32,
    F64,
    Ptr,
    FuncRef,
};

inline const char* valTypeName(ValType t) {
    switch (t) {
        case ValType::I32:     return "i32";
        case ValType::I64:     return "i64";
        case ValType::F32:     return "f32";
        case ValType::F64:     return "f64";
        case ValType::Ptr:     return "ptr";
        case ValType::FuncRef: return "funcref";
    }
    return "unknown";
}

// 8-byte untagged operand stack / local / global slot.
// All operand types are statically verified at compile time.
// 32-bit values (i32, f32, ptr, funcref) live in the low 32 bits with high 32 bits zeroed.
union Slot {
    int32_t  i32;
    uint32_t u32;
    int64_t  i64;
    uint64_t u64;
    float    f32;
    double   f64;
    FuncRef  funcref;

    constexpr Slot() : u64(0) {}
    static constexpr Slot fromI32(int32_t v)      { Slot s; s.i32 = v; return s; }
    static constexpr Slot fromU32(uint32_t v)     { Slot s; s.u32 = v; return s; }
    static constexpr Slot fromI64(int64_t v)      { Slot s; s.i64 = v; return s; }
    static constexpr Slot fromU64(uint64_t v)     { Slot s; s.u64 = v; return s; }
    static constexpr Slot fromF32(float v)        { Slot s; s.f32 = v; return s; }
    static constexpr Slot fromF64(double v)       { Slot s; s.f64 = v; return s; }
    static constexpr Slot fromPtr(PtrVal p)       { Slot s; s.u32 = p; return s; }
    static constexpr Slot fromFuncRef(FuncRef f)  { Slot s; s.funcref = f; return s; }
};

static_assert(sizeof(Slot) == 8, "VM Slot must be exactly 8 bytes");

// Tagged value used only at the host API boundary.
struct TypedValue {
    ValType type = ValType::I32;
    Slot    val{};

    static TypedValue i32(int32_t v)      { return {ValType::I32, Slot::fromI32(v)}; }
    static TypedValue i64(int64_t v)      { return {ValType::I64, Slot::fromI64(v)}; }
    static TypedValue f32(float v)        { return {ValType::F32, Slot::fromF32(v)}; }
    static TypedValue f64(double v)       { return {ValType::F64, Slot::fromF64(v)}; }
    static TypedValue ptr(PtrVal raw)     { return {ValType::Ptr, Slot::fromPtr(raw)}; }
    static TypedValue funcref(FuncRef f)  { return {ValType::FuncRef, Slot::fromFuncRef(f)}; }
};

struct FuncType {
    std::vector<ValType> params;
    std::vector<ValType> results;

    bool operator==(const FuncType& o) const {
        return params == o.params && results == o.results;
    }
    bool operator!=(const FuncType& o) const { return !(*this == o); }
};

// Runtime trap (out-of-bounds, use-after-free, double-free, div-by-zero, etc.)
class TrapError : public std::runtime_error {
public:
    explicit TrapError(const std::string& msg) : std::runtime_error(msg) {}
};

// Compile / parse / validation error
class CompileError : public std::runtime_error {
public:
    explicit CompileError(const std::string& msg) : std::runtime_error(msg) {}
};

} // namespace segmem
