(module
  (func $fn_eval_1CT (export "eval~1CT") (param $v_node_0 handle) (param $v_node_1 i32) (result i32)
    (local $v_accumulator.tr i32)
    (local $v_node.tr_0 handle)
    (local $v_node.tr_1 i32)
    (local $v_0 i32)
    (local $v_2 i32)
    (local $v_l_0 handle)
    (local $v_l_1 i32)
    (local $v_r_0 handle)
    (local $v_r_1 i32)
    (local $v__5 i32)
    (local $v_5 i32)
    (local $v_.pn i32)
    (local $v_l1_0 handle)
    (local $v_l1_1 i32)
    (local $v_r2_0 handle)
    (local $v_r2_1 i32)
    (local $v__9 i32)
    (local $v__10 i32)
    (local $v_8 i32)
    ;; start
    (local.set $v_accumulator.tr (i32.const 0))
    (local.set $v_node.tr_0 (local.get $v_node_0))
    (local.set $v_node.tr_1 (local.get $v_node_1))
    (block $__blk_6
      (block $__blk_5
        (block $__blk_4
          (block $__blk_3
            (loop $__loop_1
              (block $__blk_2
                ;; tailrecurse
                (local.set $v_0 (mem.read_i32 (local.get $v_node.tr_0) (local.get $v_node.tr_1)))
                (br_table $__blk_4 $__blk_2 $__blk_3 $__blk_6 (local.get $v_0))
              )
              ;; bb3
              (mem.read_ptr (local.get $v_node.tr_0) (i32.add (local.get $v_node.tr_1) (i32.const 8)))
              (local.set $v_l_1)
              (local.set $v_l_0)
              (mem.read_ptr (local.get $v_node.tr_0) (i32.add (local.get $v_node.tr_1) (i32.const 16)))
              (local.set $v_r_1)
              (local.set $v_r_0)
              (local.set $v__5 (call $fn_eval_1CT (local.get $v_l_0) (local.get $v_l_1)))
              (local.set $v_5 (i32.add (local.get $v__5) (local.get $v_accumulator.tr)))
              (local.set $v_accumulator.tr (local.get $v_5))
              (local.set $v_node.tr_0 (local.get $v_r_0))
              (local.set $v_node.tr_1 (local.get $v_r_1))
              (br $__loop_1)
            )
          )
          ;; bb2
          (mem.read_ptr (local.get $v_node.tr_0) (i32.add (local.get $v_node.tr_1) (i32.const 8)))
          (local.set $v_l1_1)
          (local.set $v_l1_0)
          (mem.read_ptr (local.get $v_node.tr_0) (i32.add (local.get $v_node.tr_1) (i32.const 16)))
          (local.set $v_r2_1)
          (local.set $v_r2_0)
          (local.set $v__9 (call $fn_eval_1CT (local.get $v_l1_0) (local.get $v_l1_1)))
          (local.set $v__10 (call $fn_eval_1CT (local.get $v_r2_0) (local.get $v_r2_1)))
          (local.set $v_8 (i32.mul (local.get $v__10) (local.get $v__9)))
          (local.set $v_.pn (local.get $v_8))
          (br $__blk_5)
        )
        ;; bb4
        (local.set $v_2 (mem.read_i32 (local.get $v_node.tr_0) (i32.add (local.get $v_node.tr_1) (i32.const 4))))
        (local.set $v_.pn (local.get $v_2))
      )
      ;; common.ret
      (return (i32.add (local.get $v_.pn) (local.get $v_accumulator.tr)))
    )
    ;; default.unreachable13
    (unreachable)
  )
)
