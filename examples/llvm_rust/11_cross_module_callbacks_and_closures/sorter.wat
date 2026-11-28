(module
  (type $__sig_0 (func (param handle i32 handle i32 handle i32) (result i32)))
  (func $fn__RNvCsgHf6ioVXYCN_6sorter18insertion_sort_dyn (export "_RNvCsgHf6ioVXYCN_6sorter18insertion_sort_dyn") (param $v_arr.0_0 handle) (param $v_arr.0_1 i32) (param $v_arr.1 i64) (param $v_cmp.0_0 handle) (param $v_cmp.0_1 i32) (param $v_cmp.1_0 handle) (param $v_cmp.1_1 i32)
    (local $v_2_0 handle)
    (local $v_2_1 i32)
    (local $v_i.sroa.0.020 i64)
    (local $v_3_1 i32)
    (local $v_4 i32)
    (local $v_6 i32)
    (local $v_j.sroa.0.018 i64)
    (local $v__17 i64)
    (local $v__16_1 i32)
    (local $v__14 i32)
    (local $v_j.sroa.0.0.lcssa i64)
    (local $v_7_1 i32)
    (local $v_9 i64)
    (local $v__21.1 i32)
    (local $v__21.0 i32)
    (local $v_11_1 i32)
    (local $__frame handle)
    (local $__t0 i32)
    (local.set $__frame (mem.frame_alloc (i32.const 8)))
    (block $__blk_8
      (block $__blk_7
        ;; start
        (br_if $__blk_7 (i32.eqz (i64.gt_u (local.get $v_arr.1) (i64.const 1))))
        ;; bb2.lr.ph
        (local.set $__t0 (i32.add (local.get $v_cmp.1_1) (i32.const 32)))
        (local.set $v_2_0 (mem.read_handle (local.get $v_cmp.1_0) (i32.add (local.get $__t0) (i32.const 4))))
        (local.set $v_2_1 (mem.read_i32 (local.get $v_cmp.1_0) (local.get $__t0)))
        (local.set $v_i.sroa.0.020 (i64.const 1))
        (loop $__loop_2
          ;; bb2
          (local.set $v_3_1 (i32.add (local.get $v_arr.0_1) (i32.mul (i32.wrap_i64 (local.get $v_i.sroa.0.020)) (i32.const 8))))
          (local.set $v_4 (mem.read_i32 (local.get $v_arr.0_0) (local.get $v_3_1)))
          (local.set $v_6 (mem.read_i32 (local.get $v_arr.0_0) (i32.add (local.get $v_3_1) (i32.const 4))))
          (mem.write_i32 (local.get $__frame) (i32.const 0) (local.get $v_4))
          (mem.write_i32 (local.get $__frame) (i32.const 4) (local.get $v_6))
          (local.set $v_j.sroa.0.018 (local.get $v_i.sroa.0.020))
          (block $__blk_5
            (loop $__loop_3
              ;; bb5
              (local.set $v__17 (i64.add (local.get $v_j.sroa.0.018) (i64.const -1)))
              (local.set $v__16_1 (i32.add (local.get $v_arr.0_1) (i32.mul (i32.wrap_i64 (local.get $v__17)) (i32.const 8))))
              (local.set $v__14 (call_ref (type $__sig_0) (local.get $v_cmp.0_0) (local.get $v_cmp.0_1) (local.get $v_arr.0_0) (local.get $v__16_1) (local.get $__frame) (i32.const 0) (funcref.from_i32 (local.get $v_2_1))))
              (if (i32.eqz (i32.gt_s (local.get $v__14) (i32.const 0))) (then
                (local.set $v_j.sroa.0.0.lcssa (local.get $v_j.sroa.0.018))
                (br $__blk_5)
              ))
              ;; bb9
              (local.set $v__21.1 (mem.read_i32 (local.get $v_arr.0_0) (i32.add (local.get $v__16_1) (i32.const 4))))
              (local.set $v__21.0 (mem.read_i32 (local.get $v_arr.0_0) (local.get $v__16_1)))
              (local.set $v_11_1 (i32.add (local.get $v_arr.0_1) (i32.mul (i32.wrap_i64 (local.get $v_j.sroa.0.018)) (i32.const 8))))
              (mem.write_i32 (local.get $v_arr.0_0) (local.get $v_11_1) (local.get $v__21.0))
              (mem.write_i32 (local.get $v_arr.0_0) (i32.add (local.get $v_11_1) (i32.const 4)) (local.get $v__21.1))
              (if (i64.eqz (local.get $v__17))
                (then
                  (local.set $v_j.sroa.0.0.lcssa (i64.const 0))
                )
                (else
                  (local.set $v_j.sroa.0.018 (local.get $v__17))
                  (br $__loop_3)
                ))
            )
          )
          ;; bb13
          (br_if $__blk_8 (i32.eqz (i64.gt_u (local.get $v_arr.1) (local.get $v_j.sroa.0.0.lcssa))))
          ;; bb14
          (local.set $v_7_1 (i32.add (local.get $v_arr.0_1) (i32.mul (i32.wrap_i64 (local.get $v_j.sroa.0.0.lcssa)) (i32.const 8))))
          (mem.write_i32 (local.get $v_arr.0_0) (local.get $v_7_1) (local.get $v_4))
          (mem.write_i32 (local.get $v_arr.0_0) (i32.add (local.get $v_7_1) (i32.const 4)) (local.get $v_6))
          (local.set $v_9 (i64.add (local.get $v_i.sroa.0.020) (i64.const 1)))
          (if (i32.eqz (i64.eq (local.get $v_9) (local.get $v_arr.1))) (then
            (local.set $v_i.sroa.0.020 (local.get $v_9))
            (br $__loop_2)
          ))
        )
      )
      ;; bb15
      (mem.frame_free (local.get $__frame))
      (return)
    )
    ;; panic2
    (unreachable)
    (unreachable)
  )
)
