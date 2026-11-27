;; Hand-lowered Optrich WAT from real idiomatic rustc LLVM IR: 10_shared_ring_buffer/reader.ll
(module
  (import "ringbuf" "_RNvMCshn2MbhcT9sj_7ringbufNtB2_7RingBuf8pop_byte"
    (func $pop_byte (param handle i32) (result i32 i32)))

  ;; reader::read_msg(rb: &mut RingBuf, dst: &mut [u8]) -> usize
  (func (export "_RNvCsjPo28Ef4q2L_6reader8read_msg")
    (param $rb_h handle) (param $rb_off i32)
    (param $dst_h handle) (param $dst_off i32) (param $max_len i64) (result i64)
    (local $r i64) (local $is_some i32) (local $b i32)
    (block $done
      (loop $lp
        (br_if $done (i64.ge_u (local.get $r) (local.get $max_len)))
        (call $pop_byte (local.get $rb_h) (local.get $rb_off))
        (local.set $b)
        (local.set $is_some)
        (br_if $done (i32.eqz (local.get $is_some)))
        (mem.write_u8 (local.get $dst_h) (i32.add (local.get $dst_off) (i32.wrap_i64 (local.get $r))) (local.get $b))
        (local.set $r (i64.add (local.get $r) (i64.const 1)))
        (br $lp)
      )
    )
    (local.get $r)
  )
)
