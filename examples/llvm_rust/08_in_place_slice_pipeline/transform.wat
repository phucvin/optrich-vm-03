(module
  (import "host" "trace_handle" (func $__host_trace_handle (param handle i32 i32 handle i32)))
  (data $g_alloc_e3467bc9714282b0f1ab0275283b19bf "transform_buf")
  (func $fn__RNvCsa8GSJe5yY59_9transform19normalize_and_scale (export "_RNvCsa8GSJe5yY59_9transform19normalize_and_scale") (param $v_buf.0_0 handle) (param $v_buf.0_1 i32) (param $v_buf.1 i64) (param $v_bias i32) (param $v_scale i32)
    (local $v__20_1 i32)
    (local $v_iter.sroa.0.02_0 handle)
    (local $v_iter.sroa.0.02_1 i32)
    (local $v__33_0 handle)
    (local $v__33_1 i32)
    (local $v__9 i32)
    (block $__blk_2
      ;; start
      (call $__host_trace_handle (mem.data $g_alloc_e3467bc9714282b0f1ab0275283b19bf) (i32.const 0) (i32.const 13) (local.get $v_buf.0_0) (local.get $v_buf.0_1))
      (local.set $v__20_1 (i32.add (local.get $v_buf.0_1) (i32.wrap_i64 (i64.shl (local.get $v_buf.1) (i64.const 2)))))
      (if (i64.eqz (local.get $v_buf.1))
        (then
          (br $__blk_2)
        )
        (else
          (local.set $v_iter.sroa.0.02_0 (local.get $v_buf.0_0))
          (local.set $v_iter.sroa.0.02_1 (local.get $v_buf.0_1))
        ))
      (loop $__loop_1
        ;; bb4
        (local.set $v__33_0 (local.get $v_iter.sroa.0.02_0))
        (local.set $v__33_1 (i32.add (local.get $v_iter.sroa.0.02_1) (i32.const 4)))
        (local.set $v__9 (mem.read_i32 (local.get $v_iter.sroa.0.02_0) (local.get $v_iter.sroa.0.02_1)))
        (mem.write_i32 (local.get $v_iter.sroa.0.02_0) (local.get $v_iter.sroa.0.02_1) (i32.mul (i32.add (local.get $v__9) (local.get $v_bias)) (local.get $v_scale)))
        (if (i32.eqz (i32.and (mem.eq (local.get $v__33_0) (local.get $v_buf.0_0)) (i32.eq (local.get $v__33_1) (local.get $v__20_1)))) (then
          (local.set $v_iter.sroa.0.02_0 (local.get $v__33_0))
          (local.set $v_iter.sroa.0.02_1 (local.get $v__33_1))
          (br $__loop_1)
        ))
      )
    )
    ;; bb3
    (return)
  )
)
