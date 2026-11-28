(module
  (import "host" "trace_handle" (func $__host_trace_handle (param handle i32 i32 handle i32)))
  (data $g_alloc_b138ffaee967cd0757c65f41f2b206d9 "checksum_buf")
  (func $fn__RNvCskswR8SsoY6l_8checksum10hash_slice (export "_RNvCskswR8SsoY6l_8checksum10hash_slice") (param $v_buf.0_0 handle) (param $v_buf.0_1 i32) (param $v_buf.1 i64) (result i32)
    (local $v__19_1 i32)
    (local $v_h.sroa.0.04 i32)
    (local $v_iter.sroa.0.03_0 handle)
    (local $v_iter.sroa.0.03_1 i32)
    (local $v__32_0 handle)
    (local $v__32_1 i32)
    (local $v_x i32)
    (local $v_0 i32)
    (local $v_h.sroa.0.0.lcssa i32)
    (block $__blk_2
      ;; start
      (call $__host_trace_handle (mem.data $g_alloc_b138ffaee967cd0757c65f41f2b206d9) (i32.const 0) (i32.const 12) (local.get $v_buf.0_0) (local.get $v_buf.0_1))
      (local.set $v__19_1 (i32.add (local.get $v_buf.0_1) (i32.wrap_i64 (i64.shl (local.get $v_buf.1) (i64.const 2)))))
      (if (i64.eqz (local.get $v_buf.1))
        (then
          (local.set $v_h.sroa.0.0.lcssa (i32.const 17))
          (br $__blk_2)
        )
        (else
          (local.set $v_h.sroa.0.04 (i32.const 17))
          (local.set $v_iter.sroa.0.03_0 (local.get $v_buf.0_0))
          (local.set $v_iter.sroa.0.03_1 (local.get $v_buf.0_1))
        ))
      (loop $__loop_1
        ;; bb4
        (local.set $v__32_0 (local.get $v_iter.sroa.0.03_0))
        (local.set $v__32_1 (i32.add (local.get $v_iter.sroa.0.03_1) (i32.const 4)))
        (local.set $v_x (mem.read_i32 (local.get $v_iter.sroa.0.03_0) (local.get $v_iter.sroa.0.03_1)))
        (local.set $v_0 (i32.add (local.get $v_x) (i32.mul (local.get $v_h.sroa.0.04) (i32.const 31))))
        (if (i32.and (mem.eq (local.get $v__32_0) (local.get $v_buf.0_0)) (i32.eq (local.get $v__32_1) (local.get $v__19_1)))
          (then
            (local.set $v_h.sroa.0.0.lcssa (local.get $v_0))
          )
          (else
            (local.set $v_h.sroa.0.04 (local.get $v_0))
            (local.set $v_iter.sroa.0.03_0 (local.get $v__32_0))
            (local.set $v_iter.sroa.0.03_1 (local.get $v__32_1))
            (br $__loop_1)
          ))
      )
    )
    ;; bb3
    (return (local.get $v_h.sroa.0.0.lcssa))
  )
)
