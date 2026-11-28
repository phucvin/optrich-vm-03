(module
  (func $fn__RNvCs8qDPsQELHCp_6parser8parse_kv (export "_RNvCs8qDPsQELHCp_6parser8parse_kv") (param $v_input.0_0 handle) (param $v_input.0_1 i32) (param $v_input.1 i64) (param $v_out.0_0 handle) (param $v_out.0_1 i32) (param $v_out.1 i64) (result i64)
    (local $v_count.sroa.0.039 i64)
    (local $v_pos.sroa.0.038 i64)
    (local $v_umax i64)
    (local $v_count.sroa.0.0.lcssa i64)
    (local $v_pos.sroa.0.1.lcssa i64)
    (local $v_pos.sroa.0.127 i64)
    (local $v__13 i32)
    (local $v_2 i32)
    (local $v_3 i64)
    (local $v__38 i64)
    (local $v__40_1 i32)
    (local $v_spec.select i64)
    (local $v_pos.sroa.0.3.lcssa i64)
    (local $v__21.lcssa i64)
    (local $v_pos.sroa.0.330 i64)
    (local $v__23 i32)
    (local $v_7 i64)
    (local $v_spec.select20 i64)
    (local $v_8_1 i32)
    (local $v_9 i64)
    (local $__t0 i64)
    (local $__t1 i64)
    (local $__t2 i32)
    (block $__blk_13
      ;; start
      (if (i32.and (i32.and (i64.ne (local.get $v_input.1) (i64.const 0)) (i64.ne (local.get $v_out.1) (i64.const 0))) (i32.const 1))
        (then
          (local.set $v_count.sroa.0.039 (i64.const 0))
          (local.set $v_pos.sroa.0.038 (i64.const 0))
        )
        (else
          (local.set $v_count.sroa.0.0.lcssa (i64.const 0))
          (br $__blk_13)
        ))
      (block $__blk_12
        (block $__blk_11
          (loop $__loop_1
            ;; bb4.preheader
            (local.set $__t0 (local.get $v_input.1))
            (local.set $__t1 (i64.add (local.get $v_pos.sroa.0.038) (i64.const 1)))
            (local.set $v_umax (select (local.get $__t0) (local.get $__t1) (i64.gt_u (local.get $__t0) (local.get $__t1))))
            (local.set $v_pos.sroa.0.127 (local.get $v_pos.sroa.0.038))
            (block $__blk_4
              (loop $__loop_2
                ;; bb6
                (local.set $v__13 (mem.read_u8 (local.get $v_input.0_0) (i32.add (local.get $v_input.0_1) (i32.wrap_i64 (local.get $v_pos.sroa.0.127)))))
                (local.set $v_2 (i32.eq (i32.and (local.get $v__13) (i32.const 255)) (i32.const 61)))
                (if (local.get $v_2) (then
                  (local.set $v_pos.sroa.0.1.lcssa (local.get $v_pos.sroa.0.127))
                  (br $__blk_4)
                ))
                ;; bb7
                (local.set $v_3 (i64.add (local.get $v_pos.sroa.0.127) (i64.const 1)))
                (if (i64.eq (local.get $v_3) (local.get $v_umax))
                  (then
                    (local.set $v_pos.sroa.0.1.lcssa (local.get $v_umax))
                  )
                  (else
                    (local.set $v_pos.sroa.0.127 (local.get $v_3))
                    (br $__loop_2)
                  ))
              )
            )
            ;; bb10
            (br_if $__blk_12 (i64.gt_u (local.get $v_pos.sroa.0.038) (local.get $v_pos.sroa.0.1.lcssa)))
            ;; bb31
            (local.set $v__38 (i64.sub (local.get $v_pos.sroa.0.1.lcssa) (local.get $v_pos.sroa.0.038)))
            (br_if $__blk_12 (i64.lt_u (local.get $v_input.1) (local.get $v_pos.sroa.0.1.lcssa)))
            (block $__blk_9
              ;; bb28
              (local.set $v__40_1 (i32.add (local.get $v_input.0_1) (i32.wrap_i64 (local.get $v_pos.sroa.0.038))))
              (local.set $v_spec.select (i64.add (local.get $v_pos.sroa.0.1.lcssa) (i64.extend_i32_u (i32.and (local.get $v_2) (i32.const 1)))))
              (if (i64.gt_u (local.get $v_input.1) (local.get $v_spec.select))
                (then
                  (local.set $v_pos.sroa.0.330 (local.get $v_spec.select))
                )
                (else
                  (local.set $v_pos.sroa.0.3.lcssa (local.get $v_spec.select))
                  (local.set $v__21.lcssa (i64.const 0))
                  (br $__blk_9)
                ))
              (loop $__loop_7
                ;; bb16
                (local.set $v__23 (mem.read_u8 (local.get $v_input.0_0) (i32.add (local.get $v_input.0_1) (i32.wrap_i64 (local.get $v_pos.sroa.0.330)))))
                (if (i32.eq (i32.and (local.get $v__23) (i32.const 255)) (i32.const 59)) (then
                  (local.set $v_pos.sroa.0.3.lcssa (local.get $v_pos.sroa.0.330))
                  (local.set $v__21.lcssa (i64.const 1))
                  (br $__blk_9)
                ))
                ;; bb17
                (local.set $v_7 (i64.add (local.get $v_pos.sroa.0.330) (i64.const 1)))
                (if (i64.gt_u (local.get $v_input.1) (local.get $v_7))
                  (then
                    (local.set $v_pos.sroa.0.330 (local.get $v_7))
                    (br $__loop_7)
                  )
                  (else
                    (local.set $v_pos.sroa.0.3.lcssa (local.get $v_input.1))
                    (local.set $v__21.lcssa (i64.const 0))
                  ))
              )
            )
            ;; bb20
            (br_if $__blk_11 (i32.and (i32.or (i64.gt_u (local.get $v_spec.select) (local.get $v_pos.sroa.0.3.lcssa)) (i64.lt_u (local.get $v_input.1) (local.get $v_pos.sroa.0.3.lcssa))) (i32.const 1)))
            ;; bb32
            (local.set $v_spec.select20 (i64.add (local.get $v__21.lcssa) (local.get $v_pos.sroa.0.3.lcssa)))
            (local.set $v_8_1 (i32.add (local.get $v_out.0_1) (i32.mul (i32.wrap_i64 (local.get $v_count.sroa.0.039)) (i32.const 32))))
            (mem.write_i32 (local.get $v_out.0_0) (local.get $v_8_1) (local.get $v__40_1))
            (mem.write_handle (local.get $v_out.0_0) (i32.add (local.get $v_8_1) (i32.const 4)) (local.get $v_input.0_0))
            (mem.write_i64 (local.get $v_out.0_0) (i32.add (local.get $v_8_1) (i32.const 8)) (local.get $v__38))
            (local.set $__t2 (i32.add (local.get $v_8_1) (i32.const 16)))
            (mem.write_i32 (local.get $v_out.0_0) (local.get $__t2) (i32.add (local.get $v_input.0_1) (i32.wrap_i64 (local.get $v_spec.select))))
            (mem.write_handle (local.get $v_out.0_0) (i32.add (local.get $__t2) (i32.const 4)) (local.get $v_input.0_0))
            (mem.write_i64 (local.get $v_out.0_0) (i32.add (local.get $v_8_1) (i32.const 24)) (i64.sub (local.get $v_pos.sroa.0.3.lcssa) (local.get $v_spec.select)))
            (local.set $v_9 (i64.add (local.get $v_count.sroa.0.039) (i64.const 1)))
            (if (select (i64.lt_u (local.get $v_9) (local.get $v_out.1)) (i32.const 0) (i64.lt_u (local.get $v_spec.select20) (local.get $v_input.1)))
              (then
                (local.set $v_count.sroa.0.039 (local.get $v_9))
                (local.set $v_pos.sroa.0.038 (local.get $v_spec.select20))
                (br $__loop_1)
              )
              (else
                (local.set $v_count.sroa.0.0.lcssa (local.get $v_9))
                (br $__blk_13)
              ))
          )
        )
        ;; bb33
        (unreachable)
        (unreachable)
      )
      ;; bb29
      (unreachable)
      (unreachable)
    )
    ;; bb27
    (return (local.get $v_count.sroa.0.0.lcssa))
  )
)
