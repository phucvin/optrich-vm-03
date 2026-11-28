(module
  (import "ringbuf" "_RNvMCshn2MbhcT9sj_7ringbufNtB2_7RingBuf8pop_byte" (func $fn__RNvMCshn2MbhcT9sj_7ringbufNtB2_7RingBuf8pop_byte (param handle i32) (result i32 i32)))
  (func $fn__RNvCsjPo28Ef4q2L_6reader8read_msg (export "_RNvCsjPo28Ef4q2L_6reader8read_msg") (param $v_rb_0 handle) (param $v_rb_1 i32) (param $v_dst.0_0 handle) (param $v_dst.0_1 i32) (param $v_dst.1 i64) (result i64)
    (local $v_read.sroa.0.06 i64)
    (local $v_0_0 i32)
    (local $v_0_1 i32)
    (local $v_read.sroa.0.0.lcssa i64)
    (local $v_4 i64)
    (block $__blk_3
      ;; start
      (if (i64.eqz (local.get $v_dst.1))
        (then
          (local.set $v_read.sroa.0.0.lcssa (i64.const 0))
          (br $__blk_3)
        )
        (else
          (local.set $v_read.sroa.0.06 (i64.const 0))
        ))
      (loop $__loop_1
        ;; bb2
        (call $fn__RNvMCshn2MbhcT9sj_7ringbufNtB2_7RingBuf8pop_byte (local.get $v_rb_0) (local.get $v_rb_1))
        (local.set $v_0_1)
        (local.set $v_0_0)
        (if (i32.eqz (local.get $v_0_0)) (then
          (local.set $v_read.sroa.0.0.lcssa (local.get $v_read.sroa.0.06))
          (br $__blk_3)
        ))
        ;; bb7
        (mem.write_u8 (local.get $v_dst.0_0) (i32.add (local.get $v_dst.0_1) (i32.wrap_i64 (local.get $v_read.sroa.0.06))) (local.get $v_0_1))
        (local.set $v_4 (i64.add (local.get $v_read.sroa.0.06) (i64.const 1)))
        (if (i64.eq (local.get $v_4) (local.get $v_dst.1))
          (then
            (local.set $v_read.sroa.0.0.lcssa (local.get $v_dst.1))
          )
          (else
            (local.set $v_read.sroa.0.06 (local.get $v_4))
            (br $__loop_1)
          ))
      )
    )
    ;; bb9
    (return (local.get $v_read.sroa.0.0.lcssa))
  )
)
