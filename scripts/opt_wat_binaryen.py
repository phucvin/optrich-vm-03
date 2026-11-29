#!/usr/bin/env python3
"""
Binaryen optimization bridge for Optrich VM 03 WAT files.

Pipeline:
  1. Lower Optrich WAT -> standard Wasm (+GC / multivalue / reference-types) WAT:
       - handle         -> eqref
       - handle.null    -> (ref.null eq)
       - mem.is_null    -> ref.is_null
       - mem.eq         -> ref.eq
       - (mem.data $g)  -> (global.get $__data_g) on an immutable imported global
       - mem.* / handle.* / funcref.* / call_ref -> typed shim imports in "__optrich*"
       - (ref.func $f)  -> recorded in (elem declare func ...)
  2. Optimize with stock `wasm-opt` (default: -O3).
  3. Lift optimized WAT back -> Optrich WAT (including desugaring Binaryen's
     internal `tuple` locals / `tuple.make` / `tuple.extract` pseudo-ops).

Usage:
  opt_wat_binaryen.py <input.wat|-> <output.wat|-> [--opt-level -O3]
  opt_wat_binaryen.py --in-place <file.wat>... [--opt-level -O3]
"""
import argparse
import os
import shutil
import subprocess
import sys
import tempfile
from dataclasses import dataclass, field
from typing import Dict, List, Optional, Set, Tuple, Union

# ---- S-Expression Parser & Printer ----

class StrLit:
    def __init__(self, raw: str):
        # raw includes surrounding quotes, preserving exact escapes
        self.raw = raw

    def __repr__(self) -> str:
        return self.raw


Atom = Union[str, StrLit]
Node = Union[Atom, List['Node']]


def parse_sexprs(text: str) -> List[Node]:
    tokens: List[Union[str, StrLit]] = []
    i = 0
    n = len(text)
    while i < n:
        c = text[i]
        if c in ' \t\r\n':
            i += 1
        elif c == ';' and i + 1 < n and text[i + 1] == ';':
            j = text.find('\n', i)
            i = n if j == -1 else j + 1
        elif c == '(' and i + 1 < n and text[i + 1] == ';':
            depth = 1
            i += 2
            while i < n and depth > 0:
                if text[i] == '(' and i + 1 < n and text[i + 1] == ';':
                    depth += 1
                    i += 2
                elif text[i] == ';' and i + 1 < n and text[i + 1] == ')':
                    depth -= 1
                    i += 2
                else:
                    i += 1
        elif c in '()':
            tokens.append(c)
            i += 1
        elif c == '"':
            j = i + 1
            while j < n:
                if text[j] == '\\':
                    j += 2
                elif text[j] == '"':
                    j += 1
                    break
                else:
                    j += 1
            tokens.append(StrLit(text[i:j]))
            i = j
        else:
            j = i
            while j < n and text[j] not in ' \t\r\n()";':
                j += 1
            tokens.append(text[i:j])
            i = j

    stack: List[List[Node]] = [[]]
    for tok in tokens:
        if tok == '(':
            lst: List[Node] = []
            stack[-1].append(lst)
            stack.append(lst)
        elif tok == ')':
            stack.pop()
        else:
            stack[-1].append(tok)
    if len(stack) != 1:
        raise ValueError("Unbalanced parentheses in WAT")
    return stack[0]


def format_sexpr(node: Node, indent: int = 0) -> str:
    if isinstance(node, StrLit):
        return node.raw
    if isinstance(node, str):
        return node
    if not node:
        return "()"
    head = node[0] if isinstance(node[0], str) else ""
    if head == "module":
        lines = ["(module"]
        for child in node[1:]:
            lines.append("  " + format_sexpr(child, 2))
        lines.append(")")
        return "\n".join(lines)
    if head == "func":
        header_parts = ["(func"]
        body_start = 1
        while body_start < len(node):
            c = node[body_start]
            if isinstance(c, str) and c.startswith("$"):
                header_parts.append(c)
                body_start += 1
            elif isinstance(c, list) and c and c[0] in ("export", "import", "type", "param", "result"):
                header_parts.append(format_sexpr(c, indent))
                body_start += 1
            else:
                break
        if body_start == len(node):
            return " ".join(header_parts) + ")"
        lines = [" ".join(header_parts)]
        pad = " " * (indent + 2)
        for child in node[body_start:]:
            lines.append(pad + format_sexpr(child, indent + 2))
        lines.append(" " * indent + ")")
        return "\n".join(lines)
    if head in ("block", "loop"):
        header_parts = [f"({head}"]
        idx = 1
        if idx < len(node) and isinstance(node[idx], str) and node[idx].startswith("$"):
            header_parts.append(node[idx])
            idx += 1
        while idx < len(node) and isinstance(node[idx], list) and node[idx] and node[idx][0] in ("type", "param", "result"):
            header_parts.append(format_sexpr(node[idx], indent))
            idx += 1
        lines = [" ".join(header_parts)]
        pad = " " * (indent + 2)
        for child in node[idx:]:
            lines.append(pad + format_sexpr(child, indent + 2))
        lines.append(" " * indent + ")")
        return "\n".join(lines)
    if head == "if":
        header_parts = ["(if"]
        idx = 1
        while idx < len(node) and isinstance(node[idx], list) and node[idx] and node[idx][0] in ("type", "param", "result"):
            header_parts.append(format_sexpr(node[idx], indent))
            idx += 1
        while idx < len(node) and not (isinstance(node[idx], list) and node[idx] and node[idx][0] in ("then", "else")):
            header_parts.append(format_sexpr(node[idx], indent))
            idx += 1
        lines = [" ".join(header_parts)]
        pad = " " * (indent + 2)
        for child in node[idx:]:
            lines.append(pad + format_sexpr(child, indent + 2))
        lines.append(" " * indent + ")")
        return "\n".join(lines)
    if head in ("then", "else"):
        lines = [f"({head}"]
        pad = " " * (indent + 2)
        for child in node[1:]:
            lines.append(pad + format_sexpr(child, indent + 2))
        lines.append(" " * indent + ")")
        return "\n".join(lines)

    return "(" + " ".join(format_sexpr(c, indent) for c in node) + ")"


# ---- Optrich Shim Definitions ----

OPTRICH_OP_SIGS: Dict[str, Tuple[List[str], List[str]]] = {
    "mem.alloc":        (["i32"], ["eqref"]),
    "mem.free":         (["eqref"], []),
    "mem.frame_alloc":  (["i32"], ["eqref"]),
    "mem.frame_free":   (["eqref"], []),
    "mem.realloc":      (["eqref", "i32"], ["eqref"]),
    "mem.len":          (["eqref"], ["i32"]),
    "mem.copy":         (["eqref", "i32", "eqref", "i32", "i32"], []),
    "mem.fill":         (["eqref", "i32", "i32", "i32"], []),
    "mem.cmp":          (["eqref", "i32", "eqref", "i32", "i32"], ["i32"]),
    "mem.read_u8":      (["eqref", "i32"], ["i32"]),
    "mem.read_i8":      (["eqref", "i32"], ["i32"]),
    "mem.read_u16":     (["eqref", "i32"], ["i32"]),
    "mem.read_i16":     (["eqref", "i32"], ["i32"]),
    "mem.read_i32":     (["eqref", "i32"], ["i32"]),
    "mem.read_i64":     (["eqref", "i32"], ["i64"]),
    "mem.read_f32":     (["eqref", "i32"], ["f32"]),
    "mem.read_f64":     (["eqref", "i32"], ["f64"]),
    "mem.read_handle":  (["eqref", "i32"], ["eqref"]),
    "mem.read_func":    (["eqref", "i32"], ["funcref"]),
    "mem.read_ptr":     (["eqref", "i32"], ["eqref", "i32"]),
    "mem.write_u8":     (["eqref", "i32", "i32"], []),
    "mem.write_u16":    (["eqref", "i32", "i32"], []),
    "mem.write_i32":    (["eqref", "i32", "i32"], []),
    "mem.write_i64":    (["eqref", "i32", "i64"], []),
    "mem.write_f32":    (["eqref", "i32", "f32"], []),
    "mem.write_f64":    (["eqref", "i32", "f64"], []),
    "mem.write_handle": (["eqref", "i32", "eqref"], []),
    "mem.write_func":   (["eqref", "i32", "funcref"], []),
    "mem.write_ptr":    (["eqref", "i32", "eqref", "i32"], []),
    "handle.to_i32":    (["eqref"], ["i32"]),
    "handle.from_i32":  (["i32"], ["eqref"]),
    "funcref.to_i32":   (["funcref"], ["i32"]),
    "funcref.from_i32": (["i32"], ["funcref"]),
}


def shim_func_name(op: str) -> str:
    return "$__op_" + op.replace(".", "_")


def lower_type(t: str) -> str:
    return "eqref" if t == "handle" else t


def lift_type(t: str) -> str:
    return "handle" if t == "eqref" else t


@dataclass
class LowerContext:
    data_nodes: List[Node] = field(default_factory=list)
    data_names: List[str] = field(default_factory=list)
    type_sigs: Dict[str, Tuple[List[str], List[str]]] = field(default_factory=dict)
    type_nodes: List[Node] = field(default_factory=list)
    used_shims: Set[str] = field(default_factory=set)
    used_call_ref_sigs: Set[str] = field(default_factory=set)
    used_ref_funcs: Set[str] = field(default_factory=set)
    func_results: Dict[str, List[str]] = field(default_factory=dict)
    global_types: Dict[str, str] = field(default_factory=dict)


def parse_sig_from_list(items: List[Node], start_idx: int) -> Tuple[List[str], List[str]]:
    params: List[str] = []
    results: List[str] = []
    idx = start_idx
    while idx < len(items):
        it = items[idx]
        if isinstance(it, list) and it:
            if it[0] == "param":
                if len(it) >= 3 and isinstance(it[1], str) and it[1].startswith("$"):
                    params.append(lower_type(str(it[2])))
                else:
                    for t in it[1:]:
                        params.append(lower_type(str(t)))
                idx += 1
                continue
            elif it[0] == "result":
                for t in it[1:]:
                    results.append(lower_type(str(t)))
                idx += 1
                continue
            elif it[0] in ("type", "export", "import"):
                idx += 1
                continue
        break
    return params, results


def infer_expr_type(node: Node, local_types: Dict[str, str], ctx: LowerContext) -> Optional[str]:
    if not isinstance(node, list) or not node:
        return None
    op = node[0]
    if not isinstance(op, str):
        return None
    if op in ("local.get", "local.tee"):
        return local_types.get(str(node[1]))
    if op == "global.get":
        return ctx.global_types.get(str(node[1]))
    if op in ("handle.null", "mem.data", "mem.alloc", "mem.frame_alloc", "mem.realloc", "mem.read_handle", "handle.from_i32"):
        return "eqref"
    if op in ("ref.func", "mem.read_func", "funcref.from_i32"):
        return "funcref"
    if op == "select":
        t = infer_expr_type(node[1], local_types, ctx)
        return t if t else infer_expr_type(node[2], local_types, ctx)
    if op == "call":
        res = ctx.func_results.get(str(node[1]), [])
        return res[0] if len(res) == 1 else None
    if op.startswith("i32.") or op in ("mem.is_null", "mem.eq", "mem.len", "mem.cmp",
                                      "mem.read_u8", "mem.read_i8", "mem.read_u16", "mem.read_i16",
                                      "mem.read_i32", "handle.to_i32", "funcref.to_i32"):
        return "i32"
    if op.startswith("i64.") or op == "mem.read_i64":
        return "i64"
    if op.startswith("f32.") or op == "mem.read_f32":
        return "f32"
    if op.startswith("f64.") or op == "mem.read_f64":
        return "f64"
    return None


def lower_expr(node: Node, local_types: Dict[str, str], ctx: LowerContext) -> Node:
    if not isinstance(node, list) or not node:
        return node
    op = node[0]
    if not isinstance(op, str):
        return [lower_expr(c, local_types, ctx) for c in node]

    if op == "handle.null":
        return ["ref.null", "eq"]
    if op == "mem.is_null":
        return ["ref.is_null", lower_expr(node[1], local_types, ctx)]
    if op == "mem.eq":
        return ["ref.eq", lower_expr(node[1], local_types, ctx), lower_expr(node[2], local_types, ctx)]
    if op == "mem.data":
        gname = str(node[1])
        return ["global.get", f"$__data_{gname.lstrip('$')}"]
    if op == "ref.func":
        fname = str(node[1])
        ctx.used_ref_funcs.add(fname)
        return ["ref.func", fname]
    if op == "call_ref":
        type_ref = node[1]
        if not (isinstance(type_ref, list) and type_ref[0] == "type"):
            raise ValueError(f"Unexpected call_ref form: {node}")
        sig_name = str(type_ref[1])
        ctx.used_call_ref_sigs.add(sig_name)
        args = [lower_expr(c, local_types, ctx) for c in node[2:]]
        return ["call", f"$__op_call_ref_{sig_name.lstrip('$')}"] + args
    if op in OPTRICH_OP_SIGS:
        ctx.used_shims.add(op)
        args = [lower_expr(c, local_types, ctx) for c in node[1:]]
        return ["call", shim_func_name(op)] + args
    if op == "select":
        has_result = len(node) > 1 and isinstance(node[1], list) and node[1] and node[1][0] == "result"
        if not has_result and len(node) == 4:
            t = infer_expr_type(node[1], local_types, ctx) or infer_expr_type(node[2], local_types, ctx)
            a = lower_expr(node[1], local_types, ctx)
            b = lower_expr(node[2], local_types, ctx)
            c = lower_expr(node[3], local_types, ctx)
            if t in ("eqref", "funcref"):
                return ["select", ["result", t], a, b, c]
            return ["select", a, b, c]
        return [lower_expr(c, local_types, ctx) for c in node]
    if op in ("param", "result", "local"):
        out = [op]
        for c in node[1:]:
            out.append(lower_type(c) if isinstance(c, str) else c)
        return out
    return [lower_expr(c, local_types, ctx) for c in node]


def lower_module(mod: List[Node]) -> Tuple[List[Node], LowerContext]:
    if not mod or mod[0] != "module":
        raise ValueError("Expected top-level (module ...)")
    ctx = LowerContext()

    # Pass 1: collect types, data, globals, func signatures
    for item in mod[1:]:
        if not isinstance(item, list) or not item:
            continue
        head = item[0]
        if head == "type":
            tname = str(item[1])
            func_part = item[2]
            if not (isinstance(func_part, list) and func_part[0] == "func"):
                raise ValueError(f"Unsupported type decl: {item}")
            p, r = parse_sig_from_list(func_part, 1)
            ctx.type_sigs[tname] = (p, r)
            ctx.type_nodes.append(item)
        elif head == "data":
            dname = str(item[1])
            ctx.data_names.append(dname)
            ctx.data_nodes.append(item)
        elif head == "global":
            gname = str(item[1])
            idx = 2
            while idx < len(item) and isinstance(item[idx], list) and item[idx] and item[idx][0] == "export":
                idx += 1
            ty = item[idx]
            if isinstance(ty, list) and ty[0] == "mut":
                ctx.global_types[gname] = lower_type(str(ty[1]))
            else:
                ctx.global_types[gname] = lower_type(str(ty))
        elif head == "import":
            desc = item[3]
            if isinstance(desc, list) and desc[0] == "func":
                fname = str(desc[1]) if len(desc) > 1 and isinstance(desc[1], str) and desc[1].startswith("$") else ""
                _, r = parse_sig_from_list(desc, 2 if fname else 1)
                if fname:
                    ctx.func_results[fname] = r
        elif head == "func":
            fname = str(item[1]) if len(item) > 1 and isinstance(item[1], str) and item[1].startswith("$") else ""
            _, r = parse_sig_from_list(item, 2 if fname else 1)
            if fname:
                ctx.func_results[fname] = r

    # Pass 2: lower all non-data items
    lowered_types: List[Node] = []
    lowered_imports: List[Node] = []
    lowered_rest: List[Node] = []
    for item in mod[1:]:
        if not isinstance(item, list) or not item:
            continue
        head = item[0]
        if head == "data":
            continue
        elif head == "type":
            lowered_types.append(lower_expr(item, {}, ctx))
        elif head == "import":
            lowered_imports.append(lower_expr(item, {}, ctx))
        elif head == "global":
            out = ["global"]
            idx = 1
            if idx < len(item) and isinstance(item[idx], str) and item[idx].startswith("$"):
                out.append(item[idx])
                idx += 1
            while idx < len(item) and isinstance(item[idx], list) and item[idx] and item[idx][0] == "export":
                out.append(item[idx])
                idx += 1
            ty = item[idx]
            idx += 1
            if isinstance(ty, list) and ty[0] == "mut":
                out.append(["mut", lower_type(str(ty[1]))])
            else:
                out.append(lower_type(str(ty)))
            for init_e in item[idx:]:
                out.append(lower_expr(init_e, {}, ctx))
            lowered_rest.append(out)
        elif head == "func":
            # Check for inline import sugar: (func $f (import "mod" "field") ...)
            is_inline_import = any(isinstance(c, list) and c and c[0] == "import" for c in item[1:4])
            if is_inline_import:
                lowered_imports.append(lower_expr(item, {}, ctx))
                continue
            local_types: Dict[str, str] = {}
            out = ["func"]
            idx = 1
            if idx < len(item) and isinstance(item[idx], str) and item[idx].startswith("$"):
                out.append(item[idx])
                idx += 1
            while idx < len(item):
                c = item[idx]
                if isinstance(c, list) and c and c[0] in ("export", "import", "type", "param", "result", "local"):
                    if c[0] in ("param", "local") and len(c) == 3 and isinstance(c[1], str) and c[1].startswith("$"):
                        local_types[c[1]] = lower_type(str(c[2]))
                    out.append(lower_expr(c, local_types, ctx))
                    idx += 1
                else:
                    break
            for body_e in item[idx:]:
                out.append(lower_expr(body_e, local_types, ctx))
            lowered_rest.append(out)
        else:
            lowered_rest.append(lower_expr(item, {}, ctx))

    # Build shim imports (imports must precede defined items in Wasm)
    shim_imports: List[Node] = []
    for dname in ctx.data_names:
        gname = f"$__data_{dname.lstrip('$')}"
        shim_imports.append(["import", StrLit('"__optrich_data"'), StrLit(f'"{dname}"'), ["global", gname, "eqref"]])
    for op in sorted(ctx.used_shims):
        params, results = OPTRICH_OP_SIGS[op]
        fdesc: List[Node] = ["func", shim_func_name(op)]
        if params:
            fdesc.append(["param"] + params)
        if results:
            fdesc.append(["result"] + results)
        shim_imports.append(["import", StrLit('"__optrich"'), StrLit(f'"{op}"'), fdesc])
    for sig_name in sorted(ctx.used_call_ref_sigs):
        params, results = ctx.type_sigs[sig_name]
        fdesc = ["func", f"$__op_call_ref_{sig_name.lstrip('$')}"]
        fdesc.append(["param"] + params + ["funcref"])
        if results:
            fdesc.append(["result"] + results)
        shim_imports.append(["import", StrLit('"__optrich_call_ref"'), StrLit(f'"{sig_name}"'), fdesc])

    elem_decls: List[Node] = []
    if ctx.used_ref_funcs:
        elem_decls.append(["elem", "declare", "func"] + sorted(ctx.used_ref_funcs))

    out_mod: List[Node] = ["module"] + lowered_types + lowered_imports + shim_imports + elem_decls + lowered_rest
    return out_mod, ctx


# ---- Lifter: Standard Wasm WAT (from wasm-opt) -> Optrich WAT ----

@dataclass
class LiftFuncCtx:
    tuple_locals: Dict[str, List[str]] = field(default_factory=dict)
    func_results: Dict[str, List[str]] = field(default_factory=dict)
    tmp_counter: int = 0
    extra_locals: List[Tuple[str, str]] = field(default_factory=list)

    def alloc_tuple_tmp(self, types: List[str]) -> List[str]:
        names = []
        idx = self.tmp_counter
        self.tmp_counter += 1
        for k, t in enumerate(types):
            n = f"$__ltmp_{idx}_{k}"
            self.extra_locals.append((n, t))
            names.append(n)
        return names

    def slot_names(self, tname: str) -> List[str]:
        n = len(self.tuple_locals[tname])
        return [f"{tname}__t{k}" for k in range(n)]


def lift_expr_list(nodes: List[Node], data_global_map: Dict[str, str], call_ref_map: Dict[str, str],
                   shim_map: Dict[str, str], fctx: LiftFuncCtx) -> List[Node]:
    out: List[Node] = []
    for n in nodes:
        lifted = lift_expr(n, data_global_map, call_ref_map, shim_map, fctx)
        if isinstance(lifted, list) and lifted and lifted[0] == "__SPLICE__":
            out.extend(lifted[1:])
        else:
            out.append(lifted)
    return out


def lift_expr(node: Node, data_global_map: Dict[str, str], call_ref_map: Dict[str, str],
              shim_map: Dict[str, str], fctx: LiftFuncCtx) -> Node:
    if not isinstance(node, list) or not node:
        return node
    op = node[0]
    if not isinstance(op, str):
        return lift_expr_list(node, data_global_map, call_ref_map, shim_map, fctx)

    if op == "ref.null" and len(node) == 2 and node[1] in ("eq", "none", "any"):
        return ["handle.null"]
    if op == "ref.is_null":
        return ["mem.is_null", lift_expr(node[1], data_global_map, call_ref_map, shim_map, fctx)]
    if op == "ref.eq":
        return ["mem.eq",
                lift_expr(node[1], data_global_map, call_ref_map, shim_map, fctx),
                lift_expr(node[2], data_global_map, call_ref_map, shim_map, fctx)]
    if op == "global.get":
        gname = str(node[1])
        if gname in data_global_map:
            return ["mem.data", data_global_map[gname]]
        return node
    if op == "call":
        target = str(node[1])
        args = lift_expr_list(node[2:], data_global_map, call_ref_map, shim_map, fctx)
        if target in shim_map:
            return [shim_map[target]] + args
        if target in call_ref_map:
            return ["call_ref", ["type", call_ref_map[target]]] + args
        return ["call", target] + args
    if op == "select":
        out: List[Node] = ["select"]
        for c in node[1:]:
            if isinstance(c, list) and c and c[0] == "result":
                continue
            out.append(lift_expr(c, data_global_map, call_ref_map, shim_map, fctx))
        return out

    # ---- Binaryen tuple pseudo-op desugaring ----
    if op == "tuple.drop":
        arity = int(str(node[1]))
        val = lift_expr(node[2], data_global_map, call_ref_map, shim_map, fctx)
        body: List[Node] = []
        if isinstance(val, list) and val and val[0] == "__SPLICE__":
            body.extend(val[1:])
        else:
            body.append(val)
        body.extend([["drop"]] * arity)
        return ["__SPLICE__"] + body

    if op == "tuple.make":
        elems = lift_expr_list(node[2:], data_global_map, call_ref_map, shim_map, fctx)
        return ["__SPLICE__"] + elems

    if op == "tuple.extract":
        arity = int(str(node[1]))
        k = int(str(node[2]))
        inner = node[3]
        if isinstance(inner, list) and inner:
            iop = inner[0]
            if iop == "local.get" and str(inner[1]) in fctx.tuple_locals:
                slots = fctx.slot_names(str(inner[1]))
                return ["local.get", slots[k]]
            if iop == "local.tee" and str(inner[1]) in fctx.tuple_locals:
                tname = str(inner[1])
                slots = fctx.slot_names(tname)
                types = fctx.tuple_locals[tname]
                val = lift_expr(inner[2], data_global_map, call_ref_map, shim_map, fctx)
                body: List[Node] = []
                if isinstance(val, list) and val and val[0] == "__SPLICE__":
                    body.extend(val[1:])
                else:
                    body.append(val)
                for s in reversed(slots):
                    body.append(["local.set", s])
                body.append(["local.get", slots[k]])
                return ["block", ["result", types[k]]] + body
            if iop == "tuple.make":
                elems = lift_expr_list(inner[2:], data_global_map, call_ref_map, shim_map, fctx)
                return elems[k]
        val = lift_expr(inner, data_global_map, call_ref_map, shim_map, fctx)
        types = ["i32"] * arity
        if isinstance(val, list) and val:
            if val[0] == "mem.read_ptr":
                types = ["handle", "i32"]
            elif val[0] == "call" and str(val[1]) in fctx.func_results:
                types = fctx.func_results[str(val[1])]
            elif val[0] in ("block", "if", "loop"):
                for sub in val[1:]:
                    if isinstance(sub, list) and sub and sub[0] == "result":
                        types = [lift_type(str(t)) for t in sub[1:]]
                        break
        slots = fctx.alloc_tuple_tmp(types)
        body = []
        if isinstance(val, list) and val and val[0] == "__SPLICE__":
            body.extend(val[1:])
        else:
            body.append(val)
        for s in reversed(slots):
            body.append(["local.set", s])
        body.append(["local.get", slots[k]])
        return ["block", ["result", types[k]]] + body

    if op == "local.set" and len(node) >= 2 and str(node[1]) in fctx.tuple_locals:
        slots = fctx.slot_names(str(node[1]))
        body = []
        if len(node) == 3:
            val = lift_expr(node[2], data_global_map, call_ref_map, shim_map, fctx)
            if isinstance(val, list) and val and val[0] == "__SPLICE__":
                body.extend(val[1:])
            else:
                body.append(val)
        for s in reversed(slots):
            body.append(["local.set", s])
        return ["__SPLICE__"] + body

    if op == "local.tee" and len(node) == 3 and str(node[1]) in fctx.tuple_locals:
        slots = fctx.slot_names(str(node[1]))
        val = lift_expr(node[2], data_global_map, call_ref_map, shim_map, fctx)
        body = []
        if isinstance(val, list) and val and val[0] == "__SPLICE__":
            body.extend(val[1:])
        else:
            body.append(val)
        for s in reversed(slots):
            body.append(["local.set", s])
        for s in slots:
            body.append(["local.get", s])
        return ["__SPLICE__"] + body

    if op == "local.get" and len(node) == 2 and str(node[1]) in fctx.tuple_locals:
        slots = fctx.slot_names(str(node[1]))
        return ["__SPLICE__"] + [["local.get", s] for s in slots]

    if op == "drop" and len(node) == 2:
        inner = node[1]
        if isinstance(inner, list) and inner:
            if inner[0] == "local.get" and str(inner[1]) in fctx.tuple_locals:
                return ["nop"]
            if inner[0] == "tuple.make":
                elems = lift_expr_list(inner[2:], data_global_map, call_ref_map, shim_map, fctx)
                return ["__SPLICE__"] + [["drop", e] for e in elems]
            val = lift_expr(inner, data_global_map, call_ref_map, shim_map, fctx)
            if isinstance(val, list) and val:
                if val[0] == "mem.read_ptr":
                    return ["__SPLICE__", val, ["drop"], ["drop"]]
                if val[0] == "call" and str(val[1]) in fctx.func_results and len(fctx.func_results[str(val[1])]) > 1:
                    nres = len(fctx.func_results[str(val[1])])
                    return ["__SPLICE__", val] + [["drop"] for _ in range(nres)]
            return ["drop", val]

    if op in ("param", "result", "local"):
        out = [op]
        for c in node[1:]:
            out.append(lift_type(c) if isinstance(c, str) else c)
        return out

    if op in ("block", "loop"):
        out = [op]
        idx = 1
        if idx < len(node) and isinstance(node[idx], str) and node[idx].startswith("$"):
            out.append(node[idx])
            idx += 1
        while idx < len(node) and isinstance(node[idx], list) and node[idx] and node[idx][0] in ("type", "param", "result"):
            out.append(lift_expr(node[idx], data_global_map, call_ref_map, shim_map, fctx))
            idx += 1
        out.extend(lift_expr_list(node[idx:], data_global_map, call_ref_map, shim_map, fctx))
        return out

    if op in ("then", "else"):
        return [op] + lift_expr_list(node[1:], data_global_map, call_ref_map, shim_map, fctx)

    if op == "if":
        out = ["if"]
        idx = 1
        while idx < len(node) and isinstance(node[idx], list) and node[idx] and node[idx][0] in ("type", "param", "result"):
            out.append(lift_expr(node[idx], data_global_map, call_ref_map, shim_map, fctx))
            idx += 1
        out.extend(lift_expr_list(node[idx:], data_global_map, call_ref_map, shim_map, fctx))
        return out

    return [op] + lift_expr_list(node[1:], data_global_map, call_ref_map, shim_map, fctx)


def lift_module(opt_mod: List[Node], ctx: LowerContext) -> List[Node]:
    if not opt_mod or opt_mod[0] != "module":
        raise ValueError("Expected top-level (module ...) from wasm-opt")

    data_global_map: Dict[str, str] = {}
    shim_map: Dict[str, str] = {}
    call_ref_map: Dict[str, str] = {}
    opt_func_results: Dict[str, List[str]] = {}

    for item in opt_mod[1:]:
        if not isinstance(item, list) or not item:
            continue
        if item[0] == "func":
            fname = str(item[1]) if len(item) > 1 and isinstance(item[1], str) and item[1].startswith("$") else ""
            if fname:
                _, r = parse_sig_from_list(item, 2)
                opt_func_results[fname] = [lift_type(t) for t in r]
        elif item[0] == "import" and isinstance(item[3], list) and item[3] and item[3][0] == "func":
            desc = item[3]
            fname = str(desc[1]) if len(desc) > 1 and isinstance(desc[1], str) and desc[1].startswith("$") else ""
            if fname:
                _, r = parse_sig_from_list(desc, 2)
                opt_func_results[fname] = [lift_type(t) for t in r]

    kept_items: List[Node] = []
    empty_fctx = LiftFuncCtx(func_results=opt_func_results)
    for item in opt_mod[1:]:
        if not isinstance(item, list) or not item:
            continue
        head = item[0]
        if head in ("elem", "type"):
            continue
        if head == "import":
            mod_name = item[1].raw.strip('"') if isinstance(item[1], StrLit) else str(item[1])
            field_name = item[2].raw.strip('"') if isinstance(item[2], StrLit) else str(item[2])
            desc = item[3]
            if mod_name == "__optrich_data":
                data_global_map[str(desc[1])] = field_name
                continue
            if mod_name == "__optrich":
                shim_map[str(desc[1])] = field_name
                continue
            if mod_name == "__optrich_call_ref":
                call_ref_map[str(desc[1])] = field_name
                continue
            kept_items.append(lift_expr(item, data_global_map, call_ref_map, shim_map, empty_fctx))
            continue
        if head == "func":
            fctx = LiftFuncCtx(func_results=opt_func_results)
            header: List[Node] = ["func"]
            locals_decls: List[Node] = []
            idx = 1
            if idx < len(item) and isinstance(item[idx], str) and item[idx].startswith("$"):
                header.append(item[idx])
                idx += 1
            while idx < len(item):
                c = item[idx]
                if isinstance(c, list) and c and c[0] in ("export", "import", "type", "param", "result"):
                    if c[0] != "type":
                        header.append(lift_expr(c, data_global_map, call_ref_map, shim_map, fctx))
                    idx += 1
                elif isinstance(c, list) and c and c[0] == "local":
                    if len(c) == 3 and isinstance(c[1], str) and isinstance(c[2], list) and c[2] and c[2][0] == "tuple":
                        tname = c[1]
                        types = [lift_type(str(t)) for t in c[2][1:]]
                        fctx.tuple_locals[tname] = types
                        for k, t in enumerate(types):
                            locals_decls.append(["local", f"{tname}__t{k}", t])
                    else:
                        locals_decls.append(lift_expr(c, data_global_map, call_ref_map, shim_map, fctx))
                    idx += 1
                else:
                    break
            body_nodes = lift_expr_list(item[idx:], data_global_map, call_ref_map, shim_map, fctx)
            for ename, ety in fctx.extra_locals:
                locals_decls.append(["local", ename, ety])
            kept_items.append(header + locals_decls + body_nodes)
            continue
        if head == "global":
            out = ["global"]
            idx = 1
            if idx < len(item) and isinstance(item[idx], str) and item[idx].startswith("$"):
                out.append(item[idx])
                idx += 1
            while idx < len(item) and isinstance(item[idx], list) and item[idx] and item[idx][0] == "export":
                out.append(item[idx])
                idx += 1
            ty = item[idx]
            idx += 1
            if isinstance(ty, list) and ty[0] == "mut":
                out.append(["mut", lift_type(str(ty[1]))])
            else:
                out.append(lift_type(str(ty)))
            for init_e in item[idx:]:
                out.append(lift_expr(init_e, data_global_map, call_ref_map, shim_map, empty_fctx))
            kept_items.append(out)
            continue
        kept_items.append(lift_expr(item, data_global_map, call_ref_map, shim_map, empty_fctx))

    cleaned_items: List[Node] = []
    for it in kept_items:
        if isinstance(it, list) and it[0] == "import" and isinstance(it[3], list) and it[3][0] == "func":
            fdesc = [c for c in it[3] if not (isinstance(c, list) and c and c[0] == "type")]
            cleaned_items.append(["import", it[1], it[2], fdesc])
        else:
            cleaned_items.append(it)

    return ["module"] + ctx.type_nodes + ctx.data_nodes + cleaned_items


def optimize_wat_text(src: str, passes: List[str], wasm_opt_bin: str = "wasm-opt") -> str:
    if shutil.which(wasm_opt_bin) is None:
        raise RuntimeError(f"'{wasm_opt_bin}' not found in PATH (install binaryen)")

    sexprs = parse_sexprs(src)
    if len(sexprs) != 1 or not isinstance(sexprs[0], list) or sexprs[0][0] != "module":
        raise ValueError("Input WAT must contain a single (module ...)")

    lowered_mod, ctx = lower_module(sexprs[0])
    lowered_wat = format_sexpr(lowered_mod) + "\n"

    with tempfile.TemporaryDirectory() as td:
        in_wat = os.path.join(td, "lowered.wat")
        out_wat = os.path.join(td, "opt.wat")
        with open(in_wat, "w") as f:
            f.write(lowered_wat)

        cmd = [
            wasm_opt_bin,
            "--enable-gc",
            "--enable-multivalue",
            "--enable-reference-types",
            "--enable-nontrapping-float-to-int",
            "--enable-sign-ext",
            "-S",
            in_wat,
            "-o", out_wat,
        ] + passes
        res = subprocess.run(cmd, capture_output=True, text=True)
        if res.returncode != 0:
            raise RuntimeError(f"wasm-opt failed:\n{res.stderr}")

        opt_src = open(out_wat, "r").read()
        opt_sexprs = parse_sexprs(opt_src)
        lifted_mod = lift_module(opt_sexprs[0], ctx)
        return format_sexpr(lifted_mod) + "\n"


def main() -> int:
    ap = argparse.ArgumentParser(description="Optimize Optrich WAT via Binaryen wasm-opt")
    ap.add_argument("files", nargs="+", help="<input.wat|-> <output.wat|->, or <file.wat>... with --in-place")
    ap.add_argument("--in-place", "-i", action="store_true", help="Optimize file(s) in place")
    ap.add_argument("--opt-level", default="-O3", help="wasm-opt optimization flag (default: -O3)")
    ap.add_argument("--wasm-opt", default="wasm-opt", help="Path to wasm-opt binary")
    ap.add_argument("--passes", nargs="*", default=None, help="Explicit wasm-opt pass list (overrides --opt-level)")
    args = ap.parse_args()

    passes = args.passes if args.passes else [args.opt_level]

    if args.in_place:
        for path in args.files:
            src = open(path, "r").read()
            out = optimize_wat_text(src, passes, args.wasm_opt)
            with open(path, "w") as f:
                f.write(out)
        return 0

    if len(args.files) != 2:
        ap.error("Expected <input.wat|-> <output.wat|-> (or pass --in-place)")

    inp, outp = args.files
    src = sys.stdin.read() if inp == "-" else open(inp, "r").read()
    out = optimize_wat_text(src, passes, args.wasm_opt)
    if outp == "-":
        sys.stdout.write(out)
    else:
        with open(outp, "w") as f:
            f.write(out)
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except Exception as e:
        print(f"opt_wat_binaryen: {e}", file=sys.stderr)
        sys.exit(1)
