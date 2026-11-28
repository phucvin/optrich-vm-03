(module
  (import "ringbuf" "_RNvMCshn2MbhcT9sj_7ringbufNtB2_7RingBuf9push_byte" (func $fn__RNvMCshn2MbhcT9sj_7ringbufNtB2_7RingBuf9push_byte (param handle i32 i32) (result i32)))
  (func $fn__RNvCs82QjSNuYtNj_6writer9write_msg (export "_RNvCs82QjSNuYtNj_6writer9write_msg") (param $v_rb_0 handle) (param $v_rb_1 i32) (param $v_msg.0_0 handle) (param $v_msg.0_1 i32) (param $v_msg.1 i64) (result i64)
    (local $v__12_1 i32)
    (local $v_written.sroa.0.04 i64)
    (local $v_iter.sroa.0.03_0 handle)
    (local $v_iter.sroa.0.03_1 i32)
    (local $v_b i32)
    (local $v__6 i32)
    (local $v__25_0 handle)
    (local $v__25_1 i32)
    (local $v_0 i64)
    (local $v_written.sroa.0.0.lcssa i64)
    (block $__blk_3
      ;; start
      (local.set $v__12_1 (i32.add (local.get $v_msg.0_1) (i32.wrap_i64 (local.get $v_msg.1))))
      (if (i64.eqz (local.get $v_msg.1))
        (then
          (local.set $v_written.sroa.0.0.lcssa (i64.const 0))
          (br $__blk_3)
        )
        (else
          (local.set $v_written.sroa.0.04 (i64.const 0))
          (local.set $v_iter.sroa.0.03_0 (local.get $v_msg.0_0))
          (local.set $v_iter.sroa.0.03_1 (local.get $v_msg.0_1))
        ))
      (loop $__loop_1
        ;; bb7
        (local.set $v_b (mem.read_u8 (local.get $v_iter.sroa.0.03_0) (local.get $v_iter.sroa.0.03_1)))
        (local.set $v__6 (call $fn__RNvMCshn2MbhcT9sj_7ringbufNtB2_7RingBuf9push_byte (local.get $v_rb_0) (local.get $v_rb_1) (local.get $v_b)))
        (if (i32.eqz (local.get $v__6)) (then
          (local.set $v_written.sroa.0.0.lcssa (local.get $v_written.sroa.0.04))
          (br $__blk_3)
        ))
        ;; bb3
        (local.set $v__25_0 (local.get $v_iter.sroa.0.03_0))
        (local.set $v__25_1 (i32.add (local.get $v_iter.sroa.0.03_1) (i32.const 1)))
        (local.set $v_0 (i64.add (local.get $v_written.sroa.0.04) (i64.const 1)))
        (if (i32.and (mem.eq (local.get $v__25_0) (local.get $v_msg.0_0)) (i32.eq (local.get $v__25_1) (local.get $v__12_1)))
          (then
            (local.set $v_written.sroa.0.0.lcssa (local.get $v_msg.1))
          )
          (else
            (local.set $v_written.sroa.0.04 (local.get $v_0))
            (local.set $v_iter.sroa.0.03_0 (local.get $v__25_0))
            (local.set $v_iter.sroa.0.03_1 (local.get $v__25_1))
            (br $__loop_1)
          ))
      )
    )
    ;; bb5
    (return (local.get $v_written.sroa.0.0.lcssa))
  )
)
