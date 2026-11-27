;; Hand-lowered Optrich WAT from real idiomatic rustc LLVM IR: 13_shared_arena_ast_eval/builder.ll
;; Expr (24 bytes): tag@+0, val@+4 (for Lit), lhs ptr [off@+8, h@+12], rhs ptr [off@+16, h@+20]
(module
  (import "arena" "_RNvMCscIkwAuONPWh_5arenaNtB2_5Arena9alloc_raw"
    (func $alloc_raw (param handle i32 i64) (result handle i32)))

  (func $make_node
    (param $a_h handle) (param $a_off i32)
    (param $tag i32) (param $val i32)
    (param $lhs_h handle) (param $lhs_off i32)
    (param $rhs_h handle) (param $rhs_off i32) (result handle i32)
    (local $p_h handle) (local $p_off i32)
    (call $alloc_raw (local.get $a_h) (local.get $a_off) (i64.const 24))
    (local.set $p_off) (local.set $p_h)
    (mem.write_i32    (local.get $p_h) (local.get $p_off)                         (local.get $tag))
    (mem.write_i32    (local.get $p_h) (i32.add (local.get $p_off) (i32.const 4))  (local.get $val))
    (mem.write_i32    (local.get $p_h) (i32.add (local.get $p_off) (i32.const 8))  (local.get $lhs_off))
    (mem.write_handle (local.get $p_h) (i32.add (local.get $p_off) (i32.const 12)) (local.get $lhs_h))
    (mem.write_i32    (local.get $p_h) (i32.add (local.get $p_off) (i32.const 16)) (local.get $rhs_off))
    (mem.write_handle (local.get $p_h) (i32.add (local.get $p_off) (i32.const 20)) (local.get $rhs_h))
    (local.get $p_h) (local.get $p_off)
  )

  ;; builder::build_sample_ast(a: &mut Arena) -> *const Expr
  (func (export "_RNvCshD0skVYyP7m_7builder16build_sample_ast") (param $a_h handle) (param $a_off i32) (result handle i32)
    (local $n3_h handle)  (local $n3_off i32)
    (local $n4_h handle)  (local $n4_off i32)
    (local $n10_h handle) (local $n10_off i32)
    (local $n2_h handle)  (local $n2_off i32)
    (local $l_h handle)   (local $l_off i32)
    (local $r_h handle)   (local $r_off i32)

    (call $make_node (local.get $a_h) (local.get $a_off) (i32.const 0) (i32.const 3)  (handle.null) (i32.const 0) (handle.null) (i32.const 0)) (local.set $n3_off)  (local.set $n3_h)
    (call $make_node (local.get $a_h) (local.get $a_off) (i32.const 0) (i32.const 4)  (handle.null) (i32.const 0) (handle.null) (i32.const 0)) (local.set $n4_off)  (local.set $n4_h)
    (call $make_node (local.get $a_h) (local.get $a_off) (i32.const 0) (i32.const 10) (handle.null) (i32.const 0) (handle.null) (i32.const 0)) (local.set $n10_off) (local.set $n10_h)
    (call $make_node (local.get $a_h) (local.get $a_off) (i32.const 0) (i32.const 2)  (handle.null) (i32.const 0) (handle.null) (i32.const 0)) (local.set $n2_off)  (local.set $n2_h)
    (call $make_node (local.get $a_h) (local.get $a_off) (i32.const 1) (i32.const 0)  (local.get $n3_h)  (local.get $n3_off)  (local.get $n4_h) (local.get $n4_off)) (local.set $l_off) (local.set $l_h)
    (call $make_node (local.get $a_h) (local.get $a_off) (i32.const 1) (i32.const 0)  (local.get $n10_h) (local.get $n10_off) (local.get $n2_h) (local.get $n2_off)) (local.set $r_off) (local.set $r_h)
    (call $make_node (local.get $a_h) (local.get $a_off) (i32.const 2) (i32.const 0)  (local.get $l_h)   (local.get $l_off)   (local.get $r_h)  (local.get $r_off))
  )
)
