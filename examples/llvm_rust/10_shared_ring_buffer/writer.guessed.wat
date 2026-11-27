;; Hand-lowered Optrich WAT from real idiomatic rustc LLVM IR: 10_shared_ring_buffer/writer.ll
(module
  (import "ringbuf" "_RNvMCshn2MbhcT9sj_7ringbufNtB2_7RingBuf9push_byte"
    (func $push_byte (param handle i32 i32) (result i32)))

  ;; writer::write_msg(rb: &mut RingBuf, msg: &[u8]) -> usize
  (func (export "_RNvCs82QjSNuYtNj_6writer9write_msg")
    (param $rb_h handle) (param $rb_off i32)
    (param $msg_h handle) (param $msg_off i32) (param $len i64) (result i64)
    (local $w i64)
    (block $done
      (loop $lp
        (br_if $done (i64.ge_u (local.get $w) (local.get $len)))
        (br_if $done
          (i32.eqz (call $push_byte (local.get $rb_h) (local.get $rb_off)
            (mem.read_u8 (local.get $msg_h) (i32.add (local.get $msg_off) (i32.wrap_i64 (local.get $w)))))))
        (local.set $w (i64.add (local.get $w) (i64.const 1)))
        (br $lp)
      )
    )
    (local.get $w)
  )
)
