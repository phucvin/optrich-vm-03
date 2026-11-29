#include "optrich/compiler.hpp"

#include <algorithm>
#include <charconv>
#include <cmath>
#include <cstdlib>
#include <cstring>
#include <limits>
#include <string>
#include <unordered_map>
#include <vector>

namespace optrich {

namespace {

bool isIdent(const SExpr& e) {
    return e.isAtom() && !e.text.empty() && e.text[0] == '$';
}

uint32_t parseIndexOrName(const std::string& tok,
                          const std::unordered_map<std::string, uint32_t>& names,
                          size_t limit,
                          const char* kind,
                          uint32_t line) {
    if (!tok.empty() && tok[0] == '$') {
        auto it = names.find(tok);
        if (it == names.end()) {
            throw CompileError(std::string("unknown ") + kind + " '" + tok +
                               "' at line " + std::to_string(line));
        }
        return it->second;
    }
    uint32_t idx = 0;
    auto [ptr, ec] = std::from_chars(tok.data(), tok.data() + tok.size(), idx);
    if (ec != std::errc() || ptr != tok.data() + tok.size() || idx >= limit) {
        throw CompileError(std::string("invalid ") + kind + " index '" + tok +
                           "' at line " + std::to_string(line));
    }
    return idx;
}

std::string stripUnderscores(const std::string& s) {
    std::string out;
    out.reserve(s.size());
    for (char c : s) {
        if (c != '_') out.push_back(c);
    }
    return out;
}

int32_t parseI32Literal(const std::string& raw, uint32_t line) {
    std::string s = stripUnderscores(raw);
    if (s.empty()) throw CompileError("empty i32 literal at line " + std::to_string(line));
    char* end = nullptr;
    errno = 0;
    if (s[0] == '-') {
        long long v = std::strtoll(s.c_str(), &end, 0);
        if (errno != 0 || end != s.c_str() + s.size() ||
            v < std::numeric_limits<int32_t>::min() || v > std::numeric_limits<int32_t>::max()) {
            throw CompileError("invalid i32 literal '" + raw + "' at line " + std::to_string(line));
        }
        return static_cast<int32_t>(v);
    }
    unsigned long long v = std::strtoull(s.c_str(), &end, 0);
    if (errno != 0 || end != s.c_str() + s.size() || v > std::numeric_limits<uint32_t>::max()) {
        throw CompileError("invalid i32 literal '" + raw + "' at line " + std::to_string(line));
    }
    return static_cast<int32_t>(static_cast<uint32_t>(v));
}

int64_t parseI64Literal(const std::string& raw, uint32_t line) {
    std::string s = stripUnderscores(raw);
    if (s.empty()) throw CompileError("empty i64 literal at line " + std::to_string(line));
    char* end = nullptr;
    errno = 0;
    if (s[0] == '-') {
        long long v = std::strtoll(s.c_str(), &end, 0);
        if (errno != 0 || end != s.c_str() + s.size()) {
            throw CompileError("invalid i64 literal '" + raw + "' at line " + std::to_string(line));
        }
        return static_cast<int64_t>(v);
    }
    unsigned long long v = std::strtoull(s.c_str(), &end, 0);
    if (errno != 0 || end != s.c_str() + s.size()) {
        throw CompileError("invalid i64 literal '" + raw + "' at line " + std::to_string(line));
    }
    return static_cast<int64_t>(static_cast<uint64_t>(v));
}

float parseF32Literal(const std::string& raw, uint32_t line) {
    std::string s = stripUnderscores(raw);
    if (s == "inf" || s == "+inf") return std::numeric_limits<float>::infinity();
    if (s == "-inf") return -std::numeric_limits<float>::infinity();
    if (s == "nan" || s == "+nan") return std::numeric_limits<float>::quiet_NaN();
    if (s == "-nan") return -std::numeric_limits<float>::quiet_NaN();
    char* end = nullptr;
    float v = std::strtof(s.c_str(), &end);
    if (end != s.c_str() + s.size()) {
        throw CompileError("invalid f32 literal '" + raw + "' at line " + std::to_string(line));
    }
    return v;
}

double parseF64Literal(const std::string& raw, uint32_t line) {
    std::string s = stripUnderscores(raw);
    if (s == "inf" || s == "+inf") return std::numeric_limits<double>::infinity();
    if (s == "-inf") return -std::numeric_limits<double>::infinity();
    if (s == "nan" || s == "+nan") return std::numeric_limits<double>::quiet_NaN();
    if (s == "-nan") return -std::numeric_limits<double>::quiet_NaN();
    char* end = nullptr;
    double v = std::strtod(s.c_str(), &end);
    if (end != s.c_str() + s.size()) {
        throw CompileError("invalid f64 literal '" + raw + "' at line " + std::to_string(line));
    }
    return v;
}

// ============================================================================
// Function Compiler & Static Type Validator
// ============================================================================
class FuncCompiler {
public:
    FuncCompiler(const WatModule& mod, const WatFunc& wf)
        : mod_(mod), wf_(wf) {
        out_.name        = wf.name;
        out_.sig         = wf.sig;
        out_.typeIdx     = wf.typeIdx;
        out_.paramCount  = static_cast<uint32_t>(wf.sig.params.size());
        out_.localCount  = static_cast<uint32_t>(wf.sig.params.size() + wf.locals.size());
        out_.resultCount = static_cast<uint32_t>(wf.sig.results.size());

        // Build local types & name map
        localTypes_.reserve(out_.localCount);
        for (uint32_t i = 0; i < wf.sig.params.size(); ++i) {
            localTypes_.push_back(wf.sig.params[i]);
            if (i < wf.paramNames.size() && !wf.paramNames[i].empty()) {
                if (!localNames_.emplace(wf.paramNames[i], i).second) {
                    throw CompileError("duplicate parameter name '" + wf.paramNames[i] + "'");
                }
            }
        }
        for (uint32_t i = 0; i < wf.locals.size(); ++i) {
            uint32_t idx = out_.paramCount + i;
            localTypes_.push_back(wf.locals[i].type);
            if (!wf.locals[i].name.empty()) {
                if (!localNames_.emplace(wf.locals[i].name, idx).second) {
                    throw CompileError("duplicate local name '" + wf.locals[i].name + "'");
                }
            }
        }
    }

    CompiledFunc compile(bool enablePeephole) {
        // Push outer function control frame
        ControlFrame root;
        root.kind = ControlKind::Function;
        root.results = wf_.sig.results;
        root.stackHeight = 0;
        ctrl_.push_back(root);

        compileSequence(wf_.body, 0, wf_.body.size());

        // Validate final function stack matches result signature
        validateFrameEnd(ctrl_.back(), 0);
        // Patch any branches targeting the function end
        uint32_t endPc = static_cast<uint32_t>(out_.code.size());
        for (uint32_t bIdx : ctrl_.back().endBranches) {
            out_.branches[bIdx].targetPc = endPc;
        }
        for (uint32_t jPc : ctrl_.back().endJumps) {
            out_.code[jPc].b = endPc;
        }
        emit(Op::Return);
        ctrl_.pop_back();

        if (enablePeephole) {
            optimizeCompiledFunc(out_);
        }
        return std::move(out_);
    }

private:
    enum class ControlKind : uint8_t { Function, Block, Loop, If };

    struct ControlFrame {
        ControlKind kind = ControlKind::Block;
        std::string label;
        std::vector<ValType> results;
        size_t stackHeight = 0;
        bool unreachable = false;

        uint32_t loopStartPc = 0;
        // For If: PC of JumpIfZero to else/end, and PC of Jump at end of then
        uint32_t ifJumpIfZeroPc = 0;
        uint32_t ifThenEndJumpPc = 0;
        bool hasElse = false;

        // Pending patches targeting end of this block
        std::vector<uint32_t> endBranches; // indices into out_.branches
        std::vector<uint32_t> endJumps;    // PCs of Jump / JumpIfNonZero
    };

    // Static type stack entry (std::nullopt = polymorphic unknown after unreachable)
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

    void pushUnknown() {
        valStack_.push_back(std::nullopt);
    }

    StackSlot popAny(uint32_t line) {
        ControlFrame& cf = ctrl_.back();
        if (valStack_.size() == cf.stackHeight) {
            if (cf.unreachable) {
                return std::nullopt;
            }
            throw CompileError("type error: stack underflow in function '" + wf_.name +
                               "' at line " + std::to_string(line));
        }
        StackSlot top = valStack_.back();
        valStack_.pop_back();
        return top;
    }

    ValType popConcrete(uint32_t line) {
        StackSlot s = popAny(line);
        if (!s.has_value()) {
            return ValType::I32; // polymorphic placeholder in unreachable code
        }
        return *s;
    }

    void popExpect(ValType expected, uint32_t line) {
        StackSlot actual = popAny(line);
        if (actual.has_value() && *actual != expected) {
            throw CompileError(std::string("type error: expected ") + valTypeName(expected) +
                               " but got " + valTypeName(*actual) +
                               " in function '" + wf_.name + "' at line " + std::to_string(line));
        }
    }

    void markUnreachable() {
        ControlFrame& cf = ctrl_.back();
        valStack_.resize(cf.stackHeight);
        cf.unreachable = true;
    }

    void validateTypesOnTop(const std::vector<ValType>& expected, uint32_t line) {
        for (size_t i = expected.size(); i-- > 0;) {
            popExpect(expected[i], line);
        }
    }

    void validateFrameEnd(ControlFrame& cf, uint32_t line) {
        validateTypesOnTop(cf.results, line);
        if (valStack_.size() != cf.stackHeight) {
            if (!cf.unreachable) {
                throw CompileError("type error: extra values on stack at end of block/function '" +
                                   wf_.name + "' at line " + std::to_string(line));
            }
            valStack_.resize(cf.stackHeight);
        }
    }

    // Resolve branch depth (0 = innermost control frame)
    size_t resolveLabelDepth(const SExpr& tok) {
        if (!tok.isAtom()) {
            throw CompileError("expected branch label at line " + std::to_string(tok.line));
        }
        if (isIdent(tok)) {
            for (size_t depth = 0; depth < ctrl_.size(); ++depth) {
                const ControlFrame& cf = ctrl_[ctrl_.size() - 1 - depth];
                if (cf.label == tok.text) {
                    return depth;
                }
            }
            throw CompileError("unknown branch label '" + tok.text + "' at line " + std::to_string(tok.line));
        }
        uint32_t depth = 0;
        auto [ptr, ec] = std::from_chars(tok.text.data(), tok.text.data() + tok.text.size(), depth);
        if (ec != std::errc() || ptr != tok.text.data() + tok.text.size() || depth >= ctrl_.size()) {
            throw CompileError("invalid branch depth '" + tok.text + "' at line " + std::to_string(tok.line));
        }
        return depth;
    }

    // Label types for a control frame: loops take 0 label args, blocks/ifs/functions take their results.
    const std::vector<ValType>& labelTypes(const ControlFrame& cf) const {
        static const std::vector<ValType> kEmpty;
        return (cf.kind == ControlKind::Loop) ? kEmpty : cf.results;
    }

    // Create a BranchInfo targeting `depth`, recording patch if forward branch.
    uint32_t makeBranchInfo(size_t depth, uint32_t& outDropCount, uint32_t& outArity, bool& outIsForward) {
        ControlFrame& target = ctrl_[ctrl_.size() - 1 - depth];
        const auto& ltypes = labelTypes(target);
        outArity = static_cast<uint32_t>(ltypes.size());
        // After popping ltypes, current stack size is valStack_.size(), target base is target.stackHeight.
        // Note: if current frame is unreachable, dropCount is 0 (code is dead anyway).
        outDropCount = ctrl_.back().unreachable
                           ? 0u
                           : static_cast<uint32_t>(valStack_.size() - target.stackHeight);

        uint32_t bIdx = static_cast<uint32_t>(out_.branches.size());
        BranchInfo bi;
        bi.dropCount = outDropCount;
        bi.arity     = outArity;
        if (target.kind == ControlKind::Loop) {
            bi.targetPc = target.loopStartPc;
            outIsForward = false;
        } else {
            bi.targetPc = 0; // patched at block end
            target.endBranches.push_back(bIdx);
            outIsForward = true;
        }
        out_.branches.push_back(bi);
        return bIdx;
    }

    void emitBranchTo(size_t depth, bool conditional, uint32_t line) {
        if (conditional) {
            popExpect(ValType::I32, line);
        }
        ControlFrame& target = ctrl_[ctrl_.size() - 1 - depth];
        const auto& ltypes = labelTypes(target);
        validateTypesOnTop(ltypes, line);

        uint32_t dropCount = 0;
        uint32_t arity = 0;
        bool isForward = false;

        if (!conditional && depth == ctrl_.size() - 1) {
            // Unconditional branch to function root == Return
            emit(Op::Return);
            markUnreachable();
            return;
        }

        // Fast path when no stack unwinding is needed (dropCount == 0)
        uint32_t dropCheck = ctrl_.back().unreachable
                                 ? 0u
                                 : static_cast<uint32_t>(valStack_.size() - target.stackHeight);
        if (dropCheck == 0) {
            uint32_t pc = static_cast<uint32_t>(out_.code.size());
            Op op = conditional ? Op::JumpIfNonZero : Op::Jump;
            if (target.kind == ControlKind::Loop) {
                emit(op, 0, target.loopStartPc);
            } else {
                emit(op, 0, 0);
                target.endJumps.push_back(pc);
            }
        } else {
            uint32_t bIdx = makeBranchInfo(depth, dropCount, arity, isForward);
            emit(conditional ? Op::BrIf : Op::Br, 0, bIdx);
        }

        if (conditional) {
            // On fallthrough, the label values remain on the stack
            for (ValType t : ltypes) pushType(t);
        } else {
            markUnreachable();
        }
    }

    // Parse optional $label and (result ...) on block / loop / if
    void parseBlockHeader(const std::vector<SExpr>& items, size_t& idx,
                          std::string& outLabel, std::vector<ValType>& outResults) {
        if (idx < items.size() && isIdent(items[idx])) {
            outLabel = items[idx++].text;
        }
        while (idx < items.size() && items[idx].isListWithHead("result")) {
            const auto& r = items[idx].list;
            for (size_t j = 1; j < r.size(); ++j) {
                if (!r[j].isAtom()) {
                    throw CompileError("expected value type in (result ...) at line " + std::to_string(r[j].line));
                }
                outResults.push_back(parseValType(r[j].text, r[j].line));
            }
            ++idx;
        }
    }

    // Compile a sequence of flat or folded expressions
    void compileSequence(const std::vector<SExpr>& seq, size_t start, size_t end) {
        size_t i = start;
        while (i < end) {
            const SExpr& item = seq[i];
            if (item.isList()) {
                compileFolded(item);
                ++i;
            } else if (item.isAtom()) {
                i = compileFlatInstr(seq, i, end);
            } else {
                throw CompileError("unexpected string literal in instruction stream at line " +
                                   std::to_string(item.line));
            }
        }
    }

    // Compile a folded S-expression: (op imm... arg1 arg2 ...)
    void compileFolded(const SExpr& expr) {
        if (expr.list.empty() || !expr.list[0].isAtom()) {
            throw CompileError("malformed folded instruction at line " + std::to_string(expr.line));
        }
        const std::string& op = expr.list[0].text;
        uint32_t line = expr.line;

        if (op == "block" || op == "loop") {
            size_t idx = 1;
            ControlFrame cf;
            cf.kind = (op == "block") ? ControlKind::Block : ControlKind::Loop;
            parseBlockHeader(expr.list, idx, cf.label, cf.results);
            cf.stackHeight = valStack_.size();
            cf.loopStartPc = static_cast<uint32_t>(out_.code.size());
            ctrl_.push_back(cf);

            compileSequence(expr.list, idx, expr.list.size());
            finishControlFrame(line);
            return;
        }

        if (op == "if") {
            size_t idx = 1;
            ControlFrame cf;
            cf.kind = ControlKind::If;
            parseBlockHeader(expr.list, idx, cf.label, cf.results);

            // Folded condition expressions appear before (then ...)
            while (idx < expr.list.size() && !expr.list[idx].isListWithHead("then")) {
                compileFolded(expr.list[idx++]);
            }
            popExpect(ValType::I32, line);

            cf.stackHeight = valStack_.size();
            cf.ifJumpIfZeroPc = static_cast<uint32_t>(out_.code.size());
            emit(Op::JumpIfZero, 0, 0);
            ctrl_.push_back(cf);

            if (idx >= expr.list.size() || !expr.list[idx].isListWithHead("then")) {
                throw CompileError("folded (if ...) requires (then ...) at line " + std::to_string(line));
            }
            const auto& thenList = expr.list[idx++].list;
            compileSequence(thenList, 1, thenList.size());

            if (idx < expr.list.size() && expr.list[idx].isListWithHead("else")) {
                beginElse(line);
                const auto& elseList = expr.list[idx++].list;
                compileSequence(elseList, 1, elseList.size());
            }
            if (idx != expr.list.size()) {
                throw CompileError("unexpected trailing form in folded (if ...) at line " + std::to_string(line));
            }
            finishControlFrame(line);
            return;
        }

        // For regular folded instructions: extract immediates first, then compile operand children, then emit op!
        size_t immEnd = 1;
        std::vector<SExpr> imms;

        if (op == "i32.const" || op == "i64.const" || op == "f32.const" || op == "f64.const" ||
            op == "local.get" || op == "local.set" || op == "local.tee" ||
            op == "global.get" || op == "global.set" ||
            op == "call" || op == "ref.func" || op == "mem.data" || op == "ptr.data" ||
            op == "br" || op == "br_if" || op == "ref.null") {
            if (expr.list.size() < 2 || !expr.list[1].isAtom()) {
                throw CompileError("missing immediate for '" + op + "' at line " + std::to_string(line));
            }
            imms.push_back(expr.list[1]);
            immEnd = 2;
        } else if (op == "call_ref") {
            if (expr.list.size() < 2) {
                throw CompileError("missing type for 'call_ref' at line " + std::to_string(line));
            }
            if (expr.list[1].isListWithHead("type") && expr.list[1].list.size() == 2) {
                imms.push_back(expr.list[1].list[1]);
                immEnd = 2;
            } else if (expr.list[1].isAtom()) {
                imms.push_back(expr.list[1]);
                immEnd = 2;
            } else {
                throw CompileError("invalid type immediate for 'call_ref' at line " + std::to_string(line));
            }
        } else if (op == "br_table") {
            while (immEnd < expr.list.size() && expr.list[immEnd].isAtom()) {
                imms.push_back(expr.list[immEnd++]);
            }
        }

        // Compile folded operand sub-expressions
        for (size_t j = immEnd; j < expr.list.size(); ++j) {
            if (expr.list[j].isList()) {
                compileFolded(expr.list[j]);
            } else {
                throw CompileError("unexpected atom '" + expr.list[j].text + "' inside folded (" +
                                   op + " ...) at line " + std::to_string(expr.list[j].line));
            }
        }

        emitSimpleOp(op, imms, line);
    }

    // Compile one flat instruction starting at seq[i], returning next index.
    size_t compileFlatInstr(const std::vector<SExpr>& seq, size_t i, size_t end) {
        const std::string& op = seq[i].text;
        uint32_t line = seq[i].line;

        if (op == "block" || op == "loop") {
            size_t idx = i + 1;
            ControlFrame cf;
            cf.kind = (op == "block") ? ControlKind::Block : ControlKind::Loop;
            parseBlockHeader(seq, idx, cf.label, cf.results);
            cf.stackHeight = valStack_.size();
            cf.loopStartPc = static_cast<uint32_t>(out_.code.size());
            ctrl_.push_back(cf);
            return idx;
        }

        if (op == "if") {
            size_t idx = i + 1;
            ControlFrame cf;
            cf.kind = ControlKind::If;
            parseBlockHeader(seq, idx, cf.label, cf.results);
            popExpect(ValType::I32, line);
            cf.stackHeight = valStack_.size();
            cf.ifJumpIfZeroPc = static_cast<uint32_t>(out_.code.size());
            emit(Op::JumpIfZero, 0, 0);
            ctrl_.push_back(cf);
            return idx;
        }

        if (op == "else") {
            beginElse(line);
            return i + 1;
        }

        if (op == "end") {
            if (ctrl_.size() <= 1) {
                throw CompileError("unexpected 'end' without matching block/loop/if at line " +
                                   std::to_string(line));
            }
            finishControlFrame(line);
            return i + 1;
        }

        std::vector<SExpr> imms;
        size_t next = i + 1;

        if (op == "i32.const" || op == "i64.const" || op == "f32.const" || op == "f64.const" ||
            op == "local.get" || op == "local.set" || op == "local.tee" ||
            op == "global.get" || op == "global.set" ||
            op == "call" || op == "ref.func" || op == "mem.data" || op == "ptr.data" ||
            op == "br" || op == "br_if" || op == "ref.null") {
            if (next >= end || !seq[next].isAtom()) {
                throw CompileError("missing immediate for '" + op + "' at line " + std::to_string(line));
            }
            imms.push_back(seq[next++]);
        } else if (op == "call_ref") {
            if (next >= end) {
                throw CompileError("missing type for 'call_ref' at line " + std::to_string(line));
            }
            if (seq[next].isListWithHead("type") && seq[next].list.size() == 2) {
                imms.push_back(seq[next++].list[1]);
            } else if (seq[next].isAtom()) {
                imms.push_back(seq[next++]);
            } else {
                throw CompileError("invalid type for 'call_ref' at line " + std::to_string(line));
            }
        } else if (op == "br_table") {
            while (next < end && seq[next].isAtom()) {
                // Stop if next token is clearly another opcode (not a label/index)
                const std::string& t = seq[next].text;
                bool looksLikeLabel = (!t.empty() && (t[0] == '$' || (t[0] >= '0' && t[0] <= '9')));
                if (!looksLikeLabel) break;
                imms.push_back(seq[next++]);
            }
        }

        emitSimpleOp(op, imms, line);
        return next;
    }

    void beginElse(uint32_t line) {
        if (ctrl_.size() <= 1 || ctrl_.back().kind != ControlKind::If || ctrl_.back().hasElse) {
            throw CompileError("unexpected 'else' at line " + std::to_string(line));
        }
        ControlFrame& cf = ctrl_.back();
        validateFrameEnd(cf, line);

        cf.ifThenEndJumpPc = static_cast<uint32_t>(out_.code.size());
        emit(Op::Jump, 0, 0);
        // Patch JumpIfZero from `if` to land right here (start of else)
        out_.code[cf.ifJumpIfZeroPc].b = static_cast<uint32_t>(out_.code.size());

        cf.hasElse = true;
        cf.unreachable = false;
        valStack_.resize(cf.stackHeight);
    }

    void finishControlFrame(uint32_t line) {
        ControlFrame cf = ctrl_.back();
        validateFrameEnd(cf, line);

        uint32_t endPc = static_cast<uint32_t>(out_.code.size());
        if (cf.kind == ControlKind::If) {
            if (cf.hasElse) {
                out_.code[cf.ifThenEndJumpPc].b = endPc;
            } else {
                // Single-armed `if` without `else` must have empty result type
                if (!cf.results.empty()) {
                    throw CompileError("type error: 'if' with result type requires an 'else' branch at line " +
                                       std::to_string(line));
                }
                out_.code[cf.ifJumpIfZeroPc].b = endPc;
            }
        }
        for (uint32_t bIdx : cf.endBranches) {
            out_.branches[bIdx].targetPc = endPc;
        }
        for (uint32_t jPc : cf.endJumps) {
            out_.code[jPc].b = endPc;
        }

        ctrl_.pop_back();
        // Push the block's result types onto the enclosing stack
        for (ValType t : cf.results) {
            pushType(t);
        }
    }

    void emitSimpleOp(const std::string& op, const std::vector<SExpr>& imms, uint32_t line) {
        // ---- Control ----
        if (op == "nop") {
            emit(Op::Nop);
            return;
        }
        if (op == "unreachable") {
            emit(Op::Unreachable);
            markUnreachable();
            return;
        }
        if (op == "return") {
            validateTypesOnTop(wf_.sig.results, line);
            emit(Op::Return);
            markUnreachable();
            return;
        }
        if (op == "br") {
            emitBranchTo(resolveLabelDepth(imms[0]), false, line);
            return;
        }
        if (op == "br_if") {
            emitBranchTo(resolveLabelDepth(imms[0]), true, line);
            return;
        }
        if (op == "br_table") {
            if (imms.empty()) {
                throw CompileError("br_table requires at least a default label at line " + std::to_string(line));
            }
            popExpect(ValType::I32, line);
            size_t defDepth = resolveLabelDepth(imms.back());
            const auto& defTypes = labelTypes(ctrl_[ctrl_.size() - 1 - defDepth]);
            validateTypesOnTop(defTypes, line);

            BrTableInfo table;
            uint32_t drop = 0, arity = 0;
            bool isFwd = false;
            for (size_t k = 0; k + 1 < imms.size(); ++k) {
                size_t d = resolveLabelDepth(imms[k]);
                const auto& tTypes = labelTypes(ctrl_[ctrl_.size() - 1 - d]);
                if (tTypes != defTypes) {
                    throw CompileError("br_table target label types must match at line " + std::to_string(line));
                }
                table.branchIndices.push_back(makeBranchInfo(d, drop, arity, isFwd));
            }
            table.defaultBranchIdx = makeBranchInfo(defDepth, drop, arity, isFwd);
            uint32_t tableIdx = static_cast<uint32_t>(out_.brTables.size());
            out_.brTables.push_back(std::move(table));
            emit(Op::BrTable, 0, tableIdx);
            markUnreachable();
            return;
        }
        if (op == "call") {
            uint32_t fIdx = parseIndexOrName(imms[0].text, mod_.funcNames, mod_.totalFuncCount(), "function", line);
            const FuncType& sig = mod_.funcSig(fIdx);
            validateTypesOnTop(sig.params, line);
            if (fIdx < mod_.imports.size()) {
                emit(Op::CallImport, 0, fIdx);
            } else {
                emit(Op::CallLocal, 0, fIdx - static_cast<uint32_t>(mod_.imports.size()));
            }
            for (ValType r : sig.results) pushType(r);
            return;
        }
        if (op == "call_ref") {
            uint32_t tIdx = parseIndexOrName(imms[0].text, mod_.typeNames, mod_.types.size(), "type", line);
            const FuncType& sig = mod_.types[tIdx].sig;
            popExpect(ValType::FuncRef, line);
            validateTypesOnTop(sig.params, line);
            emit(Op::CallRef, 0, tIdx);
            for (ValType r : sig.results) pushType(r);
            return;
        }

        // ---- Parametric ----
        if (op == "drop") {
            popAny(line);
            emit(Op::Drop);
            return;
        }
        if (op == "select") {
            popExpect(ValType::I32, line);
            StackSlot t2 = popAny(line);
            StackSlot t1 = popAny(line);
            if (t1.has_value() && t2.has_value() && *t1 != *t2) {
                throw CompileError(std::string("type error: select operands mismatch (") +
                                   valTypeName(*t1) + " vs " + valTypeName(*t2) + ") at line " +
                                   std::to_string(line));
            }
            emit(Op::Select);
            if (t1.has_value()) pushType(*t1);
            else if (t2.has_value()) pushType(*t2);
            else pushUnknown();
            return;
        }

        // ---- Constants & References ----
        if (op == "i32.const") {
            int32_t v = parseI32Literal(imms[0].text, line);
            uint32_t bits = 0;
            std::memcpy(&bits, &v, 4);
            emit(Op::I32Const, 0, bits);
            pushType(ValType::I32);
            return;
        }
        if (op == "i64.const") {
            int64_t v = parseI64Literal(imms[0].text, line);
            uint64_t bits = 0;
            std::memcpy(&bits, &v, 8);
            emit(Op::I64Const, 0, addConst64(bits));
            pushType(ValType::I64);
            return;
        }
        if (op == "f32.const") {
            float v = parseF32Literal(imms[0].text, line);
            uint32_t bits = 0;
            std::memcpy(&bits, &v, 4);
            emit(Op::F32Const, 0, bits);
            pushType(ValType::F32);
            return;
        }
        if (op == "f64.const") {
            double v = parseF64Literal(imms[0].text, line);
            uint64_t bits = 0;
            std::memcpy(&bits, &v, 8);
            emit(Op::F64Const, 0, addConst64(bits));
            pushType(ValType::F64);
            return;
        }
        if (op == "handle.null") {
            emit(Op::HandleNull);
            pushType(ValType::Handle);
            return;
        }
        if (op == "ref.null") {
            if (imms[0].text != "func") {
                throw CompileError("expected 'func' after ref.null at line " + std::to_string(line));
            }
            emit(Op::RefNullFunc);
            pushType(ValType::FuncRef);
            return;
        }
        if (op == "ref.func") {
            uint32_t fIdx = parseIndexOrName(imms[0].text, mod_.funcNames, mod_.totalFuncCount(), "function", line);
            emit(Op::RefFunc, 0, fIdx);
            pushType(ValType::FuncRef);
            return;
        }
        if (op == "ref.is_null") {
            popExpect(ValType::FuncRef, line);
            emit(Op::RefIsNull);
            pushType(ValType::I32);
            return;
        }

        // ---- Locals & Globals ----
        if (op == "local.get") {
            uint32_t idx = parseIndexOrName(imms[0].text, localNames_, localTypes_.size(), "local", line);
            emit(Op::LocalGet, 0, idx);
            pushType(localTypes_[idx]);
            return;
        }
        if (op == "local.set") {
            uint32_t idx = parseIndexOrName(imms[0].text, localNames_, localTypes_.size(), "local", line);
            popExpect(localTypes_[idx], line);
            emit(Op::LocalSet, 0, idx);
            return;
        }
        if (op == "local.tee") {
            uint32_t idx = parseIndexOrName(imms[0].text, localNames_, localTypes_.size(), "local", line);
            popExpect(localTypes_[idx], line);
            emit(Op::LocalTee, 0, idx);
            pushType(localTypes_[idx]);
            return;
        }
        if (op == "global.get") {
            uint32_t idx = parseIndexOrName(imms[0].text, mod_.globalNames, mod_.globals.size(), "global", line);
            emit(Op::GlobalGet, 0, idx);
            pushType(mod_.globals[idx].type);
            return;
        }
        if (op == "global.set") {
            uint32_t idx = parseIndexOrName(imms[0].text, mod_.globalNames, mod_.globals.size(), "global", line);
            if (!mod_.globals[idx].isMutable) {
                throw CompileError("type error: cannot mutate immutable global '" + imms[0].text +
                                   "' at line " + std::to_string(line));
            }
            popExpect(mod_.globals[idx].type, line);
            emit(Op::GlobalSet, 0, idx);
            return;
        }

        // ---- Optrich Memory Ops ----
        if (op == "mem.data") {
            uint32_t dIdx = parseIndexOrName(imms[0].text, mod_.dataNames, mod_.dataSegments.size(), "data segment", line);
            emit(Op::MemData, 0, dIdx);
            pushType(ValType::Handle);
            return;
        }
        if (op == "mem.alloc") {
            popExpect(ValType::I32, line);
            emit(Op::MemAlloc);
            pushType(ValType::Handle);
            return;
        }
        if (op == "mem.free") {
            popExpect(ValType::Handle, line);
            emit(Op::MemFree);
            return;
        }
        if (op == "mem.frame_alloc") {
            popExpect(ValType::I32, line);
            emit(Op::MemFrameAlloc);
            pushType(ValType::Handle);
            return;
        }
        if (op == "mem.frame_free") {
            popExpect(ValType::Handle, line);
            emit(Op::MemFrameFree);
            return;
        }
        if (op == "mem.realloc") {
            popExpect(ValType::I32, line);
            popExpect(ValType::Handle, line);
            emit(Op::MemRealloc);
            pushType(ValType::Handle);
            return;
        }
        if (op == "mem.len") {
            popExpect(ValType::Handle, line);
            emit(Op::MemLen);
            pushType(ValType::I32);
            return;
        }
        if (op == "mem.is_null") {
            popExpect(ValType::Handle, line);
            emit(Op::MemIsNull);
            pushType(ValType::I32);
            return;
        }
        if (op == "mem.eq") {
            popExpect(ValType::Handle, line);
            popExpect(ValType::Handle, line);
            emit(Op::MemEq);
            pushType(ValType::I32);
            return;
        }
        if (op == "mem.copy") {
            popExpect(ValType::I32, line);
            popExpect(ValType::I32, line);
            popExpect(ValType::Handle, line);
            popExpect(ValType::I32, line);
            popExpect(ValType::Handle, line);
            emit(Op::MemCopy);
            return;
        }
        if (op == "mem.fill") {
            popExpect(ValType::I32, line);
            popExpect(ValType::I32, line);
            popExpect(ValType::I32, line);
            popExpect(ValType::Handle, line);
            emit(Op::MemFill);
            return;
        }
        if (op == "mem.cmp") {
            popExpect(ValType::I32, line);
            popExpect(ValType::I32, line);
            popExpect(ValType::Handle, line);
            popExpect(ValType::I32, line);
            popExpect(ValType::Handle, line);
            emit(Op::MemCmp);
            pushType(ValType::I32);
            return;
        }

        // Typed mem loads/stores
        auto memRead = [&](Op mop, ValType res) {
            popExpect(ValType::I32, line);
            popExpect(ValType::Handle, line);
            emit(mop);
            pushType(res);
        };
        auto memWrite = [&](Op mop, ValType valT) {
            popExpect(valT, line);
            popExpect(ValType::I32, line);
            popExpect(ValType::Handle, line);
            emit(mop);
        };

        if (op == "mem.read_u8")     { memRead(Op::MemReadU8, ValType::I32); return; }
        if (op == "mem.read_i8")     { memRead(Op::MemReadI8, ValType::I32); return; }
        if (op == "mem.read_u16")    { memRead(Op::MemReadU16, ValType::I32); return; }
        if (op == "mem.read_i16")    { memRead(Op::MemReadI16, ValType::I32); return; }
        if (op == "mem.read_i32")    { memRead(Op::MemReadI32, ValType::I32); return; }
        if (op == "mem.read_i64")    { memRead(Op::MemReadI64, ValType::I64); return; }
        if (op == "mem.read_f32")    { memRead(Op::MemReadI32, ValType::F32); return; }
        if (op == "mem.read_f64")    { memRead(Op::MemReadI64, ValType::F64); return; }
        if (op == "mem.read_handle") { memRead(Op::MemReadI32, ValType::Handle); return; }
        if (op == "mem.read_func")   { memRead(Op::MemReadI32, ValType::FuncRef); return; }
        if (op == "mem.read_ptr") {
            popExpect(ValType::I32, line);
            popExpect(ValType::Handle, line);
            emit(Op::MemReadPtr);
            pushType(ValType::Handle);
            pushType(ValType::I32);
            return;
        }

        if (op == "mem.write_u8")     { memWrite(Op::MemWriteU8, ValType::I32); return; }
        if (op == "mem.write_u16")    { memWrite(Op::MemWriteU16, ValType::I32); return; }
        if (op == "mem.write_i32")    { memWrite(Op::MemWriteI32, ValType::I32); return; }
        if (op == "mem.write_i64")    { memWrite(Op::MemWriteI64, ValType::I64); return; }
        if (op == "mem.write_f32")    { memWrite(Op::MemWriteI32, ValType::F32); return; }
        if (op == "mem.write_f64")    { memWrite(Op::MemWriteI64, ValType::F64); return; }
        if (op == "mem.write_handle") { memWrite(Op::MemWriteI32, ValType::Handle); return; }
        if (op == "mem.write_func")   { memWrite(Op::MemWriteI32, ValType::FuncRef); return; }
        if (op == "mem.write_ptr") {
            popExpect(ValType::I32, line);
            popExpect(ValType::Handle, line);
            popExpect(ValType::I32, line);
            popExpect(ValType::Handle, line);
            emit(Op::MemWritePtr);
            return;
        }

        // ---- Packed i64 Pointer Ops ----
        if (op == "ptr.add") {
            popExpect(ValType::I32, line);
            popExpect(ValType::I64, line);
            emit(Op::PtrAdd);
            pushType(ValType::I64);
            return;
        }
        if (op == "ptr.data") {
            uint32_t dIdx = parseIndexOrName(imms[0].text, mod_.dataNames, mod_.dataSegments.size(), "data segment", line);
            emit(Op::PtrData, 0, dIdx);
            pushType(ValType::I64);
            return;
        }
        if (op == "ptr.alloc") {
            popExpect(ValType::I32, line);
            emit(Op::PtrAlloc);
            pushType(ValType::I64);
            return;
        }
        if (op == "ptr.free") {
            popExpect(ValType::I64, line);
            emit(Op::PtrFree);
            return;
        }
        if (op == "ptr.frame_alloc") {
            popExpect(ValType::I32, line);
            emit(Op::PtrFrameAlloc);
            pushType(ValType::I64);
            return;
        }
        if (op == "ptr.frame_free") {
            popExpect(ValType::I64, line);
            emit(Op::PtrFrameFree);
            return;
        }
        if (op == "ptr.realloc") {
            popExpect(ValType::I32, line);
            popExpect(ValType::I64, line);
            emit(Op::PtrRealloc);
            pushType(ValType::I64);
            return;
        }
        if (op == "ptr.len") {
            popExpect(ValType::I64, line);
            emit(Op::PtrLen);
            pushType(ValType::I32);
            return;
        }
        if (op == "ptr.copy") {
            popExpect(ValType::I32, line);
            popExpect(ValType::I64, line);
            popExpect(ValType::I64, line);
            emit(Op::PtrCopy);
            return;
        }
        if (op == "ptr.fill") {
            popExpect(ValType::I32, line);
            popExpect(ValType::I32, line);
            popExpect(ValType::I64, line);
            emit(Op::PtrFill);
            return;
        }
        if (op == "ptr.cmp") {
            popExpect(ValType::I32, line);
            popExpect(ValType::I64, line);
            popExpect(ValType::I64, line);
            emit(Op::PtrCmp);
            pushType(ValType::I32);
            return;
        }

        auto ptrRead = [&](Op pop, ValType res) {
            popExpect(ValType::I32, line);
            popExpect(ValType::I64, line);
            emit(pop);
            pushType(res);
        };
        auto ptrWrite = [&](Op pop, ValType valT) {
            popExpect(valT, line);
            popExpect(ValType::I32, line);
            popExpect(ValType::I64, line);
            emit(pop);
        };

        if (op == "ptr.read_u8")  { ptrRead(Op::PtrReadU8,  ValType::I32); return; }
        if (op == "ptr.read_i8")  { ptrRead(Op::PtrReadI8,  ValType::I32); return; }
        if (op == "ptr.read_u16") { ptrRead(Op::PtrReadU16, ValType::I32); return; }
        if (op == "ptr.read_i16") { ptrRead(Op::PtrReadI16, ValType::I32); return; }
        if (op == "ptr.read_i32") { ptrRead(Op::PtrReadI32, ValType::I32); return; }
        if (op == "ptr.read_i64") { ptrRead(Op::PtrReadI64, ValType::I64); return; }
        if (op == "ptr.read_f32") { ptrRead(Op::PtrReadI32, ValType::F32); return; }
        if (op == "ptr.read_f64") { ptrRead(Op::PtrReadI64, ValType::F64); return; }

        if (op == "ptr.write_u8")  { ptrWrite(Op::PtrWriteU8,  ValType::I32); return; }
        if (op == "ptr.write_u16") { ptrWrite(Op::PtrWriteU16, ValType::I32); return; }
        if (op == "ptr.write_i32") { ptrWrite(Op::PtrWriteI32, ValType::I32); return; }
        if (op == "ptr.write_i64") { ptrWrite(Op::PtrWriteI64, ValType::I64); return; }
        if (op == "ptr.write_f32") { ptrWrite(Op::PtrWriteI32, ValType::F32); return; }
        if (op == "ptr.write_f64") { ptrWrite(Op::PtrWriteI64, ValType::F64); return; }

        // ---- Numeric Ops Table ----
        struct OpSpec {
            Op opcode;
            uint8_t arity; // 1 or 2
            ValType inT;
            ValType outT;
        };
        static const std::unordered_map<std::string, OpSpec> kNumericOps = {
            // i32
            {"i32.eqz",    {Op::I32Eqz, 1, ValType::I32, ValType::I32}},
            {"i32.eq",     {Op::I32Eq,  2, ValType::I32, ValType::I32}},
            {"i32.ne",     {Op::I32Ne,  2, ValType::I32, ValType::I32}},
            {"i32.lt_s",   {Op::I32LtS, 2, ValType::I32, ValType::I32}},
            {"i32.lt_u",   {Op::I32LtU, 2, ValType::I32, ValType::I32}},
            {"i32.gt_s",   {Op::I32GtS, 2, ValType::I32, ValType::I32}},
            {"i32.gt_u",   {Op::I32GtU, 2, ValType::I32, ValType::I32}},
            {"i32.le_s",   {Op::I32LeS, 2, ValType::I32, ValType::I32}},
            {"i32.le_u",   {Op::I32LeU, 2, ValType::I32, ValType::I32}},
            {"i32.ge_s",   {Op::I32GeS, 2, ValType::I32, ValType::I32}},
            {"i32.ge_u",   {Op::I32GeU, 2, ValType::I32, ValType::I32}},
            {"i32.clz",    {Op::I32Clz, 1, ValType::I32, ValType::I32}},
            {"i32.ctz",    {Op::I32Ctz, 1, ValType::I32, ValType::I32}},
            {"i32.popcnt", {Op::I32Popcnt, 1, ValType::I32, ValType::I32}},
            {"i32.add",    {Op::I32Add, 2, ValType::I32, ValType::I32}},
            {"i32.sub",    {Op::I32Sub, 2, ValType::I32, ValType::I32}},
            {"i32.mul",    {Op::I32Mul, 2, ValType::I32, ValType::I32}},
            {"i32.div_s",  {Op::I32DivS, 2, ValType::I32, ValType::I32}},
            {"i32.div_u",  {Op::I32DivU, 2, ValType::I32, ValType::I32}},
            {"i32.rem_s",  {Op::I32RemS, 2, ValType::I32, ValType::I32}},
            {"i32.rem_u",  {Op::I32RemU, 2, ValType::I32, ValType::I32}},
            {"i32.and",    {Op::I32And, 2, ValType::I32, ValType::I32}},
            {"i32.or",     {Op::I32Or,  2, ValType::I32, ValType::I32}},
            {"i32.xor",    {Op::I32Xor, 2, ValType::I32, ValType::I32}},
            {"i32.shl",    {Op::I32Shl, 2, ValType::I32, ValType::I32}},
            {"i32.shr_s",  {Op::I32ShrS, 2, ValType::I32, ValType::I32}},
            {"i32.shr_u",  {Op::I32ShrU, 2, ValType::I32, ValType::I32}},
            {"i32.rotl",   {Op::I32Rotl, 2, ValType::I32, ValType::I32}},
            {"i32.rotr",   {Op::I32Rotr, 2, ValType::I32, ValType::I32}},

            // i64
            {"i64.eqz",    {Op::I64Eqz, 1, ValType::I64, ValType::I32}},
            {"i64.eq",     {Op::I64Eq,  2, ValType::I64, ValType::I32}},
            {"i64.ne",     {Op::I64Ne,  2, ValType::I64, ValType::I32}},
            {"i64.lt_s",   {Op::I64LtS, 2, ValType::I64, ValType::I32}},
            {"i64.lt_u",   {Op::I64LtU, 2, ValType::I64, ValType::I32}},
            {"i64.gt_s",   {Op::I64GtS, 2, ValType::I64, ValType::I32}},
            {"i64.gt_u",   {Op::I64GtU, 2, ValType::I64, ValType::I32}},
            {"i64.le_s",   {Op::I64LeS, 2, ValType::I64, ValType::I32}},
            {"i64.le_u",   {Op::I64LeU, 2, ValType::I64, ValType::I32}},
            {"i64.ge_s",   {Op::I64GeS, 2, ValType::I64, ValType::I32}},
            {"i64.ge_u",   {Op::I64GeU, 2, ValType::I64, ValType::I32}},
            {"i64.clz",    {Op::I64Clz, 1, ValType::I64, ValType::I64}},
            {"i64.ctz",    {Op::I64Ctz, 1, ValType::I64, ValType::I64}},
            {"i64.popcnt", {Op::I64Popcnt, 1, ValType::I64, ValType::I64}},
            {"i64.add",    {Op::I64Add, 2, ValType::I64, ValType::I64}},
            {"i64.sub",    {Op::I64Sub, 2, ValType::I64, ValType::I64}},
            {"i64.mul",    {Op::I64Mul, 2, ValType::I64, ValType::I64}},
            {"i64.div_s",  {Op::I64DivS, 2, ValType::I64, ValType::I64}},
            {"i64.div_u",  {Op::I64DivU, 2, ValType::I64, ValType::I64}},
            {"i64.rem_s",  {Op::I64RemS, 2, ValType::I64, ValType::I64}},
            {"i64.rem_u",  {Op::I64RemU, 2, ValType::I64, ValType::I64}},
            {"i64.and",    {Op::I64And, 2, ValType::I64, ValType::I64}},
            {"i64.or",     {Op::I64Or,  2, ValType::I64, ValType::I64}},
            {"i64.xor",    {Op::I64Xor, 2, ValType::I64, ValType::I64}},
            {"i64.shl",    {Op::I64Shl, 2, ValType::I64, ValType::I64}},
            {"i64.shr_s",  {Op::I64ShrS, 2, ValType::I64, ValType::I64}},
            {"i64.shr_u",  {Op::I64ShrU, 2, ValType::I64, ValType::I64}},
            {"i64.rotl",   {Op::I64Rotl, 2, ValType::I64, ValType::I64}},
            {"i64.rotr",   {Op::I64Rotr, 2, ValType::I64, ValType::I64}},

            // f32
            {"f32.eq",       {Op::F32Eq, 2, ValType::F32, ValType::I32}},
            {"f32.ne",       {Op::F32Ne, 2, ValType::F32, ValType::I32}},
            {"f32.lt",       {Op::F32Lt, 2, ValType::F32, ValType::I32}},
            {"f32.gt",       {Op::F32Gt, 2, ValType::F32, ValType::I32}},
            {"f32.le",       {Op::F32Le, 2, ValType::F32, ValType::I32}},
            {"f32.ge",       {Op::F32Ge, 2, ValType::F32, ValType::I32}},
            {"f32.abs",      {Op::F32Abs, 1, ValType::F32, ValType::F32}},
            {"f32.neg",      {Op::F32Neg, 1, ValType::F32, ValType::F32}},
            {"f32.ceil",     {Op::F32Ceil, 1, ValType::F32, ValType::F32}},
            {"f32.floor",    {Op::F32Floor, 1, ValType::F32, ValType::F32}},
            {"f32.trunc",    {Op::F32Trunc, 1, ValType::F32, ValType::F32}},
            {"f32.nearest",  {Op::F32Nearest, 1, ValType::F32, ValType::F32}},
            {"f32.sqrt",     {Op::F32Sqrt, 1, ValType::F32, ValType::F32}},
            {"f32.add",      {Op::F32Add, 2, ValType::F32, ValType::F32}},
            {"f32.sub",      {Op::F32Sub, 2, ValType::F32, ValType::F32}},
            {"f32.mul",      {Op::F32Mul, 2, ValType::F32, ValType::F32}},
            {"f32.div",      {Op::F32Div, 2, ValType::F32, ValType::F32}},
            {"f32.min",      {Op::F32Min, 2, ValType::F32, ValType::F32}},
            {"f32.max",      {Op::F32Max, 2, ValType::F32, ValType::F32}},
            {"f32.copysign", {Op::F32Copysign, 2, ValType::F32, ValType::F32}},

            // f64
            {"f64.eq",       {Op::F64Eq, 2, ValType::F64, ValType::I32}},
            {"f64.ne",       {Op::F64Ne, 2, ValType::F64, ValType::I32}},
            {"f64.lt",       {Op::F64Lt, 2, ValType::F64, ValType::I32}},
            {"f64.gt",       {Op::F64Gt, 2, ValType::F64, ValType::I32}},
            {"f64.le",       {Op::F64Le, 2, ValType::F64, ValType::I32}},
            {"f64.ge",       {Op::F64Ge, 2, ValType::F64, ValType::I32}},
            {"f64.abs",      {Op::F64Abs, 1, ValType::F64, ValType::F64}},
            {"f64.neg",      {Op::F64Neg, 1, ValType::F64, ValType::F64}},
            {"f64.ceil",     {Op::F64Ceil, 1, ValType::F64, ValType::F64}},
            {"f64.floor",    {Op::F64Floor, 1, ValType::F64, ValType::F64}},
            {"f64.trunc",    {Op::F64Trunc, 1, ValType::F64, ValType::F64}},
            {"f64.nearest",  {Op::F64Nearest, 1, ValType::F64, ValType::F64}},
            {"f64.sqrt",     {Op::F64Sqrt, 1, ValType::F64, ValType::F64}},
            {"f64.add",      {Op::F64Add, 2, ValType::F64, ValType::F64}},
            {"f64.sub",      {Op::F64Sub, 2, ValType::F64, ValType::F64}},
            {"f64.mul",      {Op::F64Mul, 2, ValType::F64, ValType::F64}},
            {"f64.div",      {Op::F64Div, 2, ValType::F64, ValType::F64}},
            {"f64.min",      {Op::F64Min, 2, ValType::F64, ValType::F64}},
            {"f64.max",      {Op::F64Max, 2, ValType::F64, ValType::F64}},
            {"f64.copysign", {Op::F64Copysign, 2, ValType::F64, ValType::F64}},

            // Conversions
            {"i32.wrap_i64",        {Op::I32WrapI64, 1, ValType::I64, ValType::I32}},
            {"i64.extend_i32_s",    {Op::I64ExtendI32S, 1, ValType::I32, ValType::I64}},
            {"i64.extend_i32_u",    {Op::I64ExtendI32U, 1, ValType::I32, ValType::I64}},
            {"i32.extend8_s",       {Op::I32Extend8S, 1, ValType::I32, ValType::I32}},
            {"i32.extend16_s",      {Op::I32Extend16S, 1, ValType::I32, ValType::I32}},
            {"i64.extend8_s",       {Op::I64Extend8S, 1, ValType::I64, ValType::I64}},
            {"i64.extend16_s",      {Op::I64Extend16S, 1, ValType::I64, ValType::I64}},
            {"i64.extend32_s",      {Op::I64Extend32S, 1, ValType::I64, ValType::I64}},
            {"i32.trunc_f32_s",     {Op::I32TruncF32S, 1, ValType::F32, ValType::I32}},
            {"i32.trunc_f32_u",     {Op::I32TruncF32U, 1, ValType::F32, ValType::I32}},
            {"i32.trunc_f64_s",     {Op::I32TruncF64S, 1, ValType::F64, ValType::I32}},
            {"i32.trunc_f64_u",     {Op::I32TruncF64U, 1, ValType::F64, ValType::I32}},
            {"i64.trunc_f32_s",     {Op::I64TruncF32S, 1, ValType::F32, ValType::I64}},
            {"i64.trunc_f32_u",     {Op::I64TruncF32U, 1, ValType::F32, ValType::I64}},
            {"i64.trunc_f64_s",     {Op::I64TruncF64S, 1, ValType::F64, ValType::I64}},
            {"i64.trunc_f64_u",     {Op::I64TruncF64U, 1, ValType::F64, ValType::I64}},
            {"i32.trunc_sat_f32_s", {Op::I32TruncSatF32S, 1, ValType::F32, ValType::I32}},
            {"i32.trunc_sat_f32_u", {Op::I32TruncSatF32U, 1, ValType::F32, ValType::I32}},
            {"i32.trunc_sat_f64_s", {Op::I32TruncSatF64S, 1, ValType::F64, ValType::I32}},
            {"i32.trunc_sat_f64_u", {Op::I32TruncSatF64U, 1, ValType::F64, ValType::I32}},
            {"i64.trunc_sat_f32_s", {Op::I64TruncSatF32S, 1, ValType::F32, ValType::I64}},
            {"i64.trunc_sat_f32_u", {Op::I64TruncSatF32U, 1, ValType::F32, ValType::I64}},
            {"i64.trunc_sat_f64_s", {Op::I64TruncSatF64S, 1, ValType::F64, ValType::I64}},
            {"i64.trunc_sat_f64_u", {Op::I64TruncSatF64U, 1, ValType::F64, ValType::I64}},
            {"f32.convert_i32_s",   {Op::F32ConvertI32S, 1, ValType::I32, ValType::F32}},
            {"f32.convert_i32_u",   {Op::F32ConvertI32U, 1, ValType::I32, ValType::F32}},
            {"f32.convert_i64_s",   {Op::F32ConvertI64S, 1, ValType::I64, ValType::F32}},
            {"f32.convert_i64_u",   {Op::F32ConvertI64U, 1, ValType::I64, ValType::F32}},
            {"f32.demote_f64",      {Op::F32DemoteF64, 1, ValType::F64, ValType::F32}},
            {"f64.convert_i32_s",   {Op::F64ConvertI32S, 1, ValType::I32, ValType::F64}},
            {"f64.convert_i32_u",   {Op::F64ConvertI32U, 1, ValType::I32, ValType::F64}},
            {"f64.convert_i64_s",   {Op::F64ConvertI64S, 1, ValType::I64, ValType::F64}},
            {"f64.convert_i64_u",   {Op::F64ConvertI64U, 1, ValType::I64, ValType::F64}},
            {"f64.promote_f32",     {Op::F64PromoteF32, 1, ValType::F32, ValType::F64}},
            {"i32.reinterpret_f32", {Op::I32ReinterpretF32, 1, ValType::F32, ValType::I32}},
            {"i64.reinterpret_f64", {Op::I64ReinterpretF64, 1, ValType::F64, ValType::I64}},
            {"f32.reinterpret_i32", {Op::F32ReinterpretI32, 1, ValType::I32, ValType::F32}},
            {"f64.reinterpret_i64", {Op::F64ReinterpretI64, 1, ValType::I64, ValType::F64}},
            {"handle.to_i32",       {Op::HandleToI32, 1, ValType::Handle, ValType::I32}},
            {"handle.from_i32",     {Op::HandleFromI32, 1, ValType::I32, ValType::Handle}},
            {"funcref.to_i32",      {Op::FuncRefToI32, 1, ValType::FuncRef, ValType::I32}},
            {"funcref.from_i32",    {Op::FuncRefFromI32, 1, ValType::I32, ValType::FuncRef}},
        };

        auto it = kNumericOps.find(op);
        if (it != kNumericOps.end()) {
            const OpSpec& sp = it->second;
            if (sp.arity == 2) popExpect(sp.inT, line);
            popExpect(sp.inT, line);
            emit(sp.opcode);
            pushType(sp.outT);
            return;
        }

        throw CompileError("unknown instruction '" + op + "' at line " + std::to_string(line));
    }

    const WatModule& mod_;
    const WatFunc& wf_;
    CompiledFunc out_;

    std::vector<ValType> localTypes_;
    std::unordered_map<std::string, uint32_t> localNames_;
    std::vector<StackSlot> valStack_;
    std::vector<ControlFrame> ctrl_;
};

CompiledGlobal compileGlobal(const WatModule& mod, const WatGlobal& wg) {
    CompiledGlobal cg;
    cg.name      = wg.name;
    cg.type      = wg.type;
    cg.isMutable = wg.isMutable;

    // Support both folded `(i32.const 5)` and flat `i32.const 5`
    std::string op;
    std::string imm;
    uint32_t line = wg.initExpr[0].line;
    if (wg.initExpr.size() == 1 && wg.initExpr[0].isList() && !wg.initExpr[0].list.empty() &&
        wg.initExpr[0].list[0].isAtom()) {
        op = wg.initExpr[0].list[0].text;
        if (wg.initExpr[0].list.size() >= 2 && wg.initExpr[0].list[1].isAtom()) {
            imm = wg.initExpr[0].list[1].text;
        }
    } else if (wg.initExpr[0].isAtom()) {
        op = wg.initExpr[0].text;
        if (wg.initExpr.size() >= 2 && wg.initExpr[1].isAtom()) {
            imm = wg.initExpr[1].text;
        }
    } else {
        throw CompileError("invalid global initializer at line " + std::to_string(line));
    }

    auto checkType = [&](ValType got) {
        if (got != wg.type) {
            throw CompileError(std::string("global initializer type mismatch: expected ") +
                               valTypeName(wg.type) + ", got " + valTypeName(got));
        }
    };

    if (op == "i32.const") {
        checkType(ValType::I32);
        cg.initKind = CompiledGlobal::InitKind::ConstSlot;
        cg.initSlot = Slot::fromI32(parseI32Literal(imm, line));
    } else if (op == "i64.const") {
        checkType(ValType::I64);
        cg.initKind = CompiledGlobal::InitKind::ConstSlot;
        cg.initSlot = Slot::fromI64(parseI64Literal(imm, line));
    } else if (op == "f32.const") {
        checkType(ValType::F32);
        cg.initKind = CompiledGlobal::InitKind::ConstSlot;
        cg.initSlot = Slot::fromF32(parseF32Literal(imm, line));
    } else if (op == "f64.const") {
        checkType(ValType::F64);
        cg.initKind = CompiledGlobal::InitKind::ConstSlot;
        cg.initSlot = Slot::fromF64(parseF64Literal(imm, line));
    } else if (op == "handle.null") {
        checkType(ValType::Handle);
        cg.initKind = CompiledGlobal::InitKind::ConstSlot;
        cg.initSlot = Slot::fromHandle(kNullHandle);
    } else if (op == "ref.null") {
        checkType(ValType::FuncRef);
        cg.initKind = CompiledGlobal::InitKind::ConstSlot;
        cg.initSlot = Slot::fromFuncRef(kNullFuncRef);
    } else if (op == "ref.func") {
        checkType(ValType::FuncRef);
        cg.initKind  = CompiledGlobal::InitKind::RefFunc;
        cg.initIndex = parseIndexOrName(imm, mod.funcNames, mod.totalFuncCount(), "function", line);
    } else if (op == "mem.data") {
        checkType(ValType::Handle);
        cg.initKind  = CompiledGlobal::InitKind::MemData;
        cg.initIndex = parseIndexOrName(imm, mod.dataNames, mod.dataSegments.size(), "data segment", line);
    } else if (op == "ptr.data") {
        checkType(ValType::I64);
        cg.initKind  = CompiledGlobal::InitKind::PtrData;
        cg.initIndex = parseIndexOrName(imm, mod.dataNames, mod.dataSegments.size(), "data segment", line);
    } else {
        throw CompileError("unsupported global initializer '" + op + "' at line " + std::to_string(line));
    }

    return cg;
}

} // namespace

CompiledModule compileModule(const WatModule& wat, CompileOptions opts) {
    CompiledModule cm;

    cm.types.reserve(wat.types.size());
    for (const auto& td : wat.types) {
        cm.types.push_back(td.sig);
    }

    cm.imports.reserve(wat.imports.size());
    for (const auto& imp : wat.imports) {
        cm.imports.push_back(CompiledImport{imp.module, imp.field, imp.name, imp.sig, imp.typeIdx});
    }

    cm.dataSegments.reserve(wat.dataSegments.size());
    for (const auto& d : wat.dataSegments) {
        cm.dataSegments.push_back(CompiledData{d.name, d.bytes});
    }

    cm.globals.reserve(wat.globals.size());
    for (const auto& g : wat.globals) {
        cm.globals.push_back(compileGlobal(wat, g));
    }

    cm.funcs.reserve(wat.funcs.size());
    for (const auto& fn : wat.funcs) {
        FuncCompiler fc(wat, fn);
        cm.funcs.push_back(fc.compile(opts.enablePeephole));
    }

    for (const auto& ex : wat.exports) {
        if (ex.kind == WatExport::Kind::Func) {
            uint32_t fIdx = parseIndexOrName(ex.target, wat.funcNames, wat.totalFuncCount(), "function", 0);
            if (!cm.exportedFuncs.emplace(ex.name, fIdx).second) {
                throw CompileError("duplicate exported function name '" + ex.name + "'");
            }
        } else {
            uint32_t gIdx = parseIndexOrName(ex.target, wat.globalNames, wat.globals.size(), "global", 0);
            if (!cm.exportedGlobals.emplace(ex.name, gIdx).second) {
                throw CompileError("duplicate exported global name '" + ex.name + "'");
            }
        }
    }

    if (wat.startFunc.has_value()) {
        uint32_t sIdx = parseIndexOrName(*wat.startFunc, wat.funcNames, wat.totalFuncCount(), "start function", 0);
        const FuncType& sig = cm.funcSig(sIdx);
        if (!sig.params.empty() || !sig.results.empty()) {
            throw CompileError("start function must have empty signature () -> ()");
        }
        cm.startFunc = sIdx;
    }

    return cm;
}

CompiledModule compileWat(std::string_view src, CompileOptions opts) {
    WatModule wat = parseWatModule(src);
    return compileModule(wat, opts);
}

void optimizeCompiledFunc(CompiledFunc& out_) {
    const size_t n = out_.code.size();
    if (n < 2) return;

    // 0. Lower zero-drop Br / BrIf directly to Jump / JumpIfNonZero (avoids branches[] indirection)
    for (Instr& ins : out_.code) {
        if (ins.op == Op::Br && out_.branches[ins.b].dropCount == 0) {
            ins = Instr{Op::Jump, 0, out_.branches[ins.b].targetPc};
        } else if (ins.op == Op::BrIf && out_.branches[ins.b].dropCount == 0) {
            ins = Instr{Op::JumpIfNonZero, 0, out_.branches[ins.b].targetPc};
        }
    }

    // 1. Mark all branch target PCs so we never fuse across a basic block boundary.
    std::vector<uint8_t> isTarget(n + 1, 0);
    for (const Instr& ins : out_.code) {
        if (ins.op == Op::Jump || ins.op == Op::JumpIfZero || ins.op == Op::JumpIfNonZero) {
            if (ins.b <= n) isTarget[ins.b] = 1;
        }
    }
    for (const BranchInfo& bi : out_.branches) {
        if (bi.targetPc <= n) isTarget[bi.targetPc] = 1;
    }

    auto noInnerTarget = [&](size_t start, size_t len) -> bool {
        for (size_t k = 1; k < len; ++k) {
            if (isTarget[start + k]) return false;
        }
        return true;
    };

    // 2. Fuse patterns and build oldPc -> newPc remap table.
    std::vector<Instr> fused;
    fused.reserve(n);
    std::vector<uint32_t> remap(n + 1, 0);

    size_t i = 0;
    while (i < n) {
        uint32_t newPc = static_cast<uint32_t>(fused.size());
        remap[i] = newPc;

        // Pattern 1 (4 ops): LocalGet(a) + I32Const(k) + I32Add + LocalSet(a) -> LocalIncI32(a, k)
        if (i + 4 <= n && noInnerTarget(i, 4) &&
            out_.code[i].op == Op::LocalGet &&
            out_.code[i + 1].op == Op::I32Const &&
            out_.code[i + 2].op == Op::I32Add &&
            out_.code[i + 3].op == Op::LocalSet &&
            out_.code[i].b == out_.code[i + 3].b &&
            out_.code[i].b <= UINT16_MAX) {
            fused.push_back(Instr{Op::LocalIncI32, static_cast<uint16_t>(out_.code[i].b), out_.code[i + 1].b});
            remap[i + 1] = remap[i + 2] = remap[i + 3] = newPc;
            i += 4;
            continue;
        }

        // Pattern 1b (4 ops): LocalGet(h) + LocalGet(off) + LocalGet(val) + MemWriteI32 -> LocalMemWriteI32
        if (i + 4 <= n && noInnerTarget(i, 4) &&
            out_.code[i].op == Op::LocalGet &&
            out_.code[i + 1].op == Op::LocalGet &&
            out_.code[i + 2].op == Op::LocalGet &&
            out_.code[i + 3].op == Op::MemWriteI32 &&
            out_.code[i].b <= UINT16_MAX &&
            out_.code[i + 1].b <= UINT16_MAX &&
            out_.code[i + 2].b <= UINT16_MAX) {
            uint32_t packed = (out_.code[i + 1].b << 16) | out_.code[i + 2].b;
            fused.push_back(Instr{Op::LocalMemWriteI32, static_cast<uint16_t>(out_.code[i].b), packed});
            remap[i + 1] = remap[i + 2] = remap[i + 3] = newPc;
            i += 4;
            continue;
        }

        // Pattern 1c (4 ops): LocalGet(a) + I32Const(c in int8) + {I32LtS + JumpIfZero | I32GeS + JumpIfNonZero} -> JumpIfLocalGeSmallC
        if (i + 4 <= n && noInnerTarget(i, 4) &&
            out_.code[i].op == Op::LocalGet &&
            out_.code[i + 1].op == Op::I32Const &&
            out_.code[i].b <= 0xFFu &&
            ((out_.code[i + 2].op == Op::I32LtS && out_.code[i + 3].op == Op::JumpIfZero) ||
             (out_.code[i + 2].op == Op::I32GeS && out_.code[i + 3].op == Op::JumpIfNonZero))) {
            int32_t imm = 0;
            std::memcpy(&imm, &out_.code[i + 1].b, 4);
            if (imm >= -128 && imm <= 127) {
                uint16_t packed = static_cast<uint16_t>((out_.code[i].b << 8) | static_cast<uint8_t>(static_cast<int8_t>(imm)));
                fused.push_back(Instr{Op::JumpIfLocalGeSmallC, packed, out_.code[i + 3].b});
                remap[i + 1] = remap[i + 2] = remap[i + 3] = newPc;
                i += 4;
                continue;
            }
        }

        // Pattern 1d (4 ops): LocalGet(a) + LocalGet(b) + {I32GeS/U + JumpIfNonZero | I32LtS/U + JumpIfZero} -> JumpIfLocalGeLocalS/U
        if (i + 4 <= n && noInnerTarget(i, 4) &&
            out_.code[i].op == Op::LocalGet &&
            out_.code[i + 1].op == Op::LocalGet &&
            out_.code[i].b <= 0xFFu &&
            out_.code[i + 1].b <= 0xFFu) {
            Op op2 = out_.code[i + 2].op;
            Op op3 = out_.code[i + 3].op;
            Op fusedOp = Op::Count_;
            if ((op2 == Op::I32GeS && op3 == Op::JumpIfNonZero) ||
                (op2 == Op::I32LtS && op3 == Op::JumpIfZero)) {
                fusedOp = Op::JumpIfLocalGeLocalS;
            } else if ((op2 == Op::I32GeU && op3 == Op::JumpIfNonZero) ||
                       (op2 == Op::I32LtU && op3 == Op::JumpIfZero)) {
                fusedOp = Op::JumpIfLocalGeLocalU;
            }
            if (fusedOp != Op::Count_) {
                uint16_t packed = static_cast<uint16_t>((out_.code[i].b << 8) | out_.code[i + 1].b);
                fused.push_back(Instr{fusedOp, packed, out_.code[i + 3].b});
                remap[i + 1] = remap[i + 2] = remap[i + 3] = newPc;
                i += 4;
                continue;
            }
        }

        // Pattern 1e (4 ops): LocalGet(h) + I32Const(imm) + LocalGet(val) + MemWrite{I32,I64,U8}
        if (i + 4 <= n && noInnerTarget(i, 4) &&
            out_.code[i].op == Op::LocalGet &&
            out_.code[i + 1].op == Op::I32Const &&
            out_.code[i + 2].op == Op::LocalGet &&
            out_.code[i].b <= 0xFFu &&
            out_.code[i + 2].b <= 0xFFu) {
            Op op3 = out_.code[i + 3].op;
            Op fusedOp = Op::Count_;
            if (op3 == Op::MemWriteI32) fusedOp = Op::LocalMemWriteI32Imm;
            else if (op3 == Op::MemWriteI64) fusedOp = Op::LocalMemWriteI64Imm;
            else if (op3 == Op::MemWriteU8) fusedOp = Op::LocalMemWriteU8Imm;
            else if (op3 == Op::PtrWriteI32) fusedOp = Op::LocalPtrWriteI32Imm;
            else if (op3 == Op::PtrWriteI64) fusedOp = Op::LocalPtrWriteI64Imm;
            else if (op3 == Op::PtrWriteU8) fusedOp = Op::LocalPtrWriteU8Imm;
            if (fusedOp != Op::Count_) {
                uint16_t packed = static_cast<uint16_t>((out_.code[i].b << 8) | out_.code[i + 2].b);
                fused.push_back(Instr{fusedOp, packed, out_.code[i + 1].b});
                remap[i + 1] = remap[i + 2] = remap[i + 3] = newPc;
                i += 4;
                continue;
            }
        }

        // Pattern 1f (4 ops): LocalGet(h) + LocalGet(off) + MemRead{I32,U8} + LocalSet(dst)
        if (i + 4 <= n && noInnerTarget(i, 4) &&
            out_.code[i].op == Op::LocalGet &&
            out_.code[i + 1].op == Op::LocalGet &&
            out_.code[i + 3].op == Op::LocalSet &&
            out_.code[i].b <= 0xFFu &&
            out_.code[i + 1].b <= 0xFFu) {
            Op op2 = out_.code[i + 2].op;
            Op fusedOp = Op::Count_;
            if (op2 == Op::MemReadI32) fusedOp = Op::LocalMemReadI32ToLocal;
            else if (op2 == Op::MemReadU8) fusedOp = Op::LocalMemReadU8ToLocal;
            else if (op2 == Op::PtrReadI32) fusedOp = Op::LocalPtrReadI32ToLocal;
            else if (op2 == Op::PtrReadU8) fusedOp = Op::LocalPtrReadU8ToLocal;
            if (fusedOp != Op::Count_) {
                uint16_t packed = static_cast<uint16_t>((out_.code[i].b << 8) | out_.code[i + 1].b);
                fused.push_back(Instr{fusedOp, packed, out_.code[i + 3].b});
                remap[i + 1] = remap[i + 2] = remap[i + 3] = newPc;
                i += 4;
                continue;
            }
        }

        // Pattern 1g (4 ops): LocalGet(h) + I32Const(imm) + MemRead{I32,I64} + LocalSet(dst)
        if (i + 4 <= n && noInnerTarget(i, 4) &&
            out_.code[i].op == Op::LocalGet &&
            out_.code[i + 1].op == Op::I32Const &&
            out_.code[i + 3].op == Op::LocalSet &&
            out_.code[i].b <= 0xFFu &&
            out_.code[i + 3].b <= 0xFFu) {
            Op op2 = out_.code[i + 2].op;
            Op fusedOp = Op::Count_;
            if (op2 == Op::MemReadI32) fusedOp = Op::LocalMemReadI32ImmToLocal;
            else if (op2 == Op::MemReadI64) fusedOp = Op::LocalMemReadI64ImmToLocal;
            else if (op2 == Op::PtrReadI32) fusedOp = Op::LocalPtrReadI32ImmToLocal;
            else if (op2 == Op::PtrReadI64) fusedOp = Op::LocalPtrReadI64ImmToLocal;
            if (fusedOp != Op::Count_) {
                uint16_t packed = static_cast<uint16_t>((out_.code[i].b << 8) | out_.code[i + 3].b);
                fused.push_back(Instr{fusedOp, packed, out_.code[i + 1].b});
                remap[i + 1] = remap[i + 2] = remap[i + 3] = newPc;
                i += 4;
                continue;
            }
        }

        // Pattern 2 (3 ops): LocalGet(a) + LocalGet(b) + {I32Add | I32LtS | I32GtS | MemReadI32 | MemReadI64 | MemReadU8 | MemReadPtr}
        if (i + 3 <= n && noInnerTarget(i, 3) &&
            out_.code[i].op == Op::LocalGet &&
            out_.code[i + 1].op == Op::LocalGet &&
            out_.code[i].b <= UINT16_MAX) {
            Op op2 = out_.code[i + 2].op;
            Op fusedOp = Op::Count_;
            if (op2 == Op::I32Add) fusedOp = Op::LocalGetAddI32;
            else if (op2 == Op::I32LtS) fusedOp = Op::LocalGetLocalLtS;
            else if (op2 == Op::I32GtS) fusedOp = Op::LocalGetLocalGtS;
            else if (op2 == Op::MemReadI32) fusedOp = Op::LocalMemReadI32;
            else if (op2 == Op::MemReadI64) fusedOp = Op::LocalMemReadI64;
            else if (op2 == Op::MemReadU8) fusedOp = Op::LocalMemReadU8;
            else if (op2 == Op::MemReadPtr) fusedOp = Op::LocalMemReadPtr;
            else if (op2 == Op::PtrReadI32) fusedOp = Op::LocalPtrReadI32;
            else if (op2 == Op::PtrReadI64) fusedOp = Op::LocalPtrReadI64;
            else if (op2 == Op::PtrReadU8) fusedOp = Op::LocalPtrReadU8;
            if (fusedOp != Op::Count_) {
                fused.push_back(Instr{fusedOp, static_cast<uint16_t>(out_.code[i].b), out_.code[i + 1].b});
                remap[i + 1] = remap[i + 2] = newPc;
                i += 3;
                continue;
            }
        }

        // Pattern 3 (3 ops): LocalGet(a) + I32Const(k) + {I32Add | I32Sub | I32LtS | MemReadI32 | MemReadI64 | MemReadPtr}
        if (i + 3 <= n && noInnerTarget(i, 3) &&
            out_.code[i].op == Op::LocalGet &&
            out_.code[i + 1].op == Op::I32Const &&
            out_.code[i].b <= UINT16_MAX) {
            Op op2 = out_.code[i + 2].op;
            if (op2 == Op::I32Add || op2 == Op::I32Sub || op2 == Op::I32LtS ||
                op2 == Op::MemReadI32 || op2 == Op::MemReadI64 || op2 == Op::MemReadPtr ||
                op2 == Op::PtrReadI32 || op2 == Op::PtrReadI64 || op2 == Op::PtrReadU8 ||
                op2 == Op::PtrAdd) {
                Op fusedOp = Op::LocalGetConstAddI32;
                uint32_t imm = out_.code[i + 1].b;
                if (op2 == Op::I32Sub) {
                    fusedOp = Op::LocalGetConstAddI32;
                    imm = static_cast<uint32_t>(-static_cast<int32_t>(imm));
                } else if (op2 == Op::I32LtS) {
                    fusedOp = Op::LocalGetConstLtS;
                } else if (op2 == Op::MemReadI32) {
                    fusedOp = Op::LocalMemReadI32Imm;
                } else if (op2 == Op::MemReadI64) {
                    fusedOp = Op::LocalMemReadI64Imm;
                } else if (op2 == Op::MemReadPtr) {
                    fusedOp = Op::LocalMemReadPtrImm;
                } else if (op2 == Op::PtrReadI32) {
                    fusedOp = Op::LocalPtrReadI32Imm;
                } else if (op2 == Op::PtrReadI64) {
                    fusedOp = Op::LocalPtrReadI64Imm;
                } else if (op2 == Op::PtrReadU8) {
                    fusedOp = Op::LocalPtrReadU8Imm;
                } else if (op2 == Op::PtrAdd) {
                    fusedOp = Op::LocalPtrAddImm;
                }
                fused.push_back(Instr{fusedOp, static_cast<uint16_t>(out_.code[i].b), imm});
                remap[i + 1] = remap[i + 2] = newPc;
                i += 3;
                continue;
            }
        }

        // Pattern 4 (2 ops): LocalGet(src) + LocalSet(dst) -> LocalMove(src, dst)
        if (i + 2 <= n && noInnerTarget(i, 2) &&
            out_.code[i].op == Op::LocalGet &&
            out_.code[i + 1].op == Op::LocalSet &&
            out_.code[i].b <= UINT16_MAX) {
            fused.push_back(Instr{Op::LocalMove, static_cast<uint16_t>(out_.code[i].b), out_.code[i + 1].b});
            remap[i + 1] = newPc;
            i += 2;
            continue;
        }

        // Pattern 5 (2 ops): I32Const(k) + LocalSet(dst) -> LocalSetConstI32(dst, k)
        if (i + 2 <= n && noInnerTarget(i, 2) &&
            out_.code[i].op == Op::I32Const &&
            out_.code[i + 1].op == Op::LocalSet &&
            out_.code[i + 1].b <= UINT16_MAX) {
            fused.push_back(Instr{Op::LocalSetConstI32, static_cast<uint16_t>(out_.code[i + 1].b), out_.code[i].b});
            remap[i + 1] = newPc;
            i += 2;
            continue;
        }

        // Pattern 6 (2 ops): I32Eqz + JumpIfNonZero/JumpIfZero -> inverted jump
        if (i + 2 <= n && noInnerTarget(i, 2) &&
            out_.code[i].op == Op::I32Eqz &&
            (out_.code[i + 1].op == Op::JumpIfNonZero || out_.code[i + 1].op == Op::JumpIfZero)) {
            Op inv = (out_.code[i + 1].op == Op::JumpIfNonZero) ? Op::JumpIfZero : Op::JumpIfNonZero;
            fused.push_back(Instr{inv, 0, out_.code[i + 1].b});
            remap[i + 1] = newPc;
            i += 2;
            continue;
        }

        // Pattern 7 (2 ops): I32Const(c) + {I32Add | I32Sub | I32Mul | I32ShrU} -> I32*C
        if (i + 2 <= n && noInnerTarget(i, 2) &&
            out_.code[i].op == Op::I32Const) {
            Op op1 = out_.code[i + 1].op;
            Op fusedOp = Op::Count_;
            uint32_t imm = out_.code[i].b;
            if (op1 == Op::I32Add) fusedOp = Op::I32AddC;
            else if (op1 == Op::I32Sub) fusedOp = Op::I32SubC;
            else if (op1 == Op::I32Mul) fusedOp = Op::I32MulC;
            else if (op1 == Op::I32ShrU) { fusedOp = Op::I32ShrUC; imm &= 31u; }
            if (fusedOp != Op::Count_) {
                fused.push_back(Instr{fusedOp, 0, imm});
                remap[i + 1] = newPc;
                i += 2;
                continue;
            }
        }

        fused.push_back(out_.code[i]);
        ++i;
    }
    remap[n] = static_cast<uint32_t>(fused.size());

    // 3. Remap all branch target PCs.
    for (Instr& ins : fused) {
        if (ins.op == Op::Jump || ins.op == Op::JumpIfZero || ins.op == Op::JumpIfNonZero ||
            ins.op == Op::JumpIfLocalGeSmallC || ins.op == Op::JumpIfLocalGeLocalS ||
            ins.op == Op::JumpIfLocalGeLocalU) {
            ins.b = remap[ins.b];
        }
    }
    for (BranchInfo& bi : out_.branches) {
        bi.targetPc = remap[bi.targetPc];
    }

    out_.code = std::move(fused);
}

} // namespace optrich
