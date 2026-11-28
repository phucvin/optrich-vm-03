(module
  (import "ringbuf" "_RNvMCshn2MbhcT9sj_7ringbufNtB2_7RingBuf8pop_byte" (func $fn__RNvMCshn2MbhcT9sj_7ringbufNtB2_7RingBuf8pop_byte (param handle i32) (result i32 i32)))
  (func $fn__RNvCsjPo28Ef4q2L_6reader8read_msg (export "_RNvCsjPo28Ef4q2L_6reader8read_msg") (param $v_rb_0 handle) (param $v_rb_1 i32) (param $v_dst.0_0 handle) (param $v_dst.0_1 i32) (param $v_dst.1 i64) (result i64)
    (local $v__35.not i32)
    (local $v_read.sroa.0.06 i64)
    (local $v_0_0 i32)
    (local $v_0_1 i32)
    (local $v_1 i32)
    (local $v_read.sroa.0.0.lcssa i64)
    (local $v_2 i32)
    (local $v_3_0 handle)
    (local $v_3_1 i32)
    (local $v_4 i64)
    (local $v_exitcond.not i32)
    (local $__bb i32)
    (local $__t0 handle)
    (local $__t1 i32)
    (loop $__dispatch
      (block $__bb_3
      (block $__bb_2
      (block $__bb_1
      (block $__bb_0
        (br_table $__bb_0 $__bb_1 $__bb_2 $__bb_3 $__bb_0 (local.get $__bb))
      )
      ;; start
      (local.set $v__35.not (i64.eq (local.get $v_dst.1) (i64.const 0)))
      (if (local.get $v__35.not)
        (then
          (local.set $v_read.sroa.0.0.lcssa (i64.const 0))
          (local.set $__bb (i32.const 2))
          (br $__dispatch))
        (else
          (local.set $v_read.sroa.0.06 (i64.const 0))
          (local.set $__bb (i32.const 1))
          (br $__dispatch)))
      )
      ;; bb2
      (call $fn__RNvMCshn2MbhcT9sj_7ringbufNtB2_7RingBuf8pop_byte (local.get $v_rb_0) (local.get $v_rb_1))
      (local.set $v_0_1)
      (local.set $v_0_0)
      (local.set $v_1 (local.get $v_0_0))
      (if (local.get $v_1)
        (then
          (local.set $__bb (i32.const 3))
          (br $__dispatch))
        (else
          (local.set $v_read.sroa.0.0.lcssa (local.get $v_read.sroa.0.06))
          (local.set $__bb (i32.const 2))
          (br $__dispatch)))
      )
      ;; bb9
      (return (local.get $v_read.sroa.0.0.lcssa))
      )
      ;; bb7
      (local.set $v_2 (local.get $v_0_1))
      (local.set $v_3_0 (local.get $v_dst.0_0))
      (local.set $v_3_1 (i32.add (local.get $v_dst.0_1) (i32.wrap_i64 (local.get $v_read.sroa.0.06))))
      (local.set $__t0 (local.get $v_3_0))
      (local.set $__t1 (local.get $v_3_1))
      (mem.write_u8 (local.get $__t0) (local.get $__t1) (local.get $v_2))
      (local.set $v_4 (i64.add (local.get $v_read.sroa.0.06) (i64.const 1)))
      (local.set $v_exitcond.not (i64.eq (local.get $v_4) (local.get $v_dst.1)))
      (if (local.get $v_exitcond.not)
        (then
          (local.set $v_read.sroa.0.0.lcssa (local.get $v_dst.1))
          (local.set $__bb (i32.const 2))
          (br $__dispatch))
        (else
          (local.set $v_read.sroa.0.06 (local.get $v_4))
          (local.set $__bb (i32.const 1))
          (br $__dispatch)))
    )
    (unreachable)
  )
)
