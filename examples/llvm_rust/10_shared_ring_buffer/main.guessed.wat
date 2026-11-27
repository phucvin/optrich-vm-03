;; Hand-lowered Optrich WAT from real idiomatic rustc LLVM IR: 10_shared_ring_buffer/main.ll
(module
  (import "ringbuf" "_RNvMCshn2MbhcT9sj_7ringbufNtB2_7RingBuf3new" (func $RingBuf_new (param handle i32 i64)))
  (import "ringbuf" "_RNvMCshn2MbhcT9sj_7ringbufNtB2_7RingBuf3len" (func $RingBuf_len (param handle i32) (result i64)))
  (import "writer"  "_RNvCs82QjSNuYtNj_6writer9write_msg"          (func $write_msg   (param handle i32 handle i32 i64) (result i64)))
  (import "reader"  "_RNvCsjPo28Ef4q2L_6reader8read_msg"           (func $read_msg    (param handle i32 handle i32 i64) (result i64)))
  (import "host"    "trace_i32" (func $trace_i32 (param handle i32 i32 i32)))
  (import "host"    "trace_str" (func $trace_str (param handle i32 i32 handle i32 i32)))

  (data $s_hello  "hello")
  (data $s_world  "world!")
  (data $lbl_msg1 "msg1")
  (data $lbl_msg2 "msg2")
  (data $lbl_tot  "total_written")
  (data $lbl_rem  "remaining")

  ;; Frame: rb RingBuf (48 bytes @+0), out [u8; 8] (@+48) -> 56 bytes
  (func (export "main") (result i32)
    (local $frame handle)
    (local $w1 i64) (local $r1 i64)
    (local $w2 i64) (local $r2 i64)
    (local $rem i64) (local $ret i32)

    (local.set $frame (mem.alloc (i32.const 56)))
    (call $RingBuf_new (local.get $frame) (i32.const 0) (i64.const 8))

    (local.set $w1 (call $write_msg (local.get $frame) (i32.const 0) (mem.data $s_hello) (i32.const 0) (i64.const 5)))
    (local.set $r1 (call $read_msg  (local.get $frame) (i32.const 0) (local.get $frame) (i32.const 48) (i64.const 3)))
    (call $trace_str (mem.data $lbl_msg1) (i32.const 0) (i32.const 4) (local.get $frame) (i32.const 48) (i32.wrap_i64 (local.get $r1)))

    (local.set $w2 (call $write_msg (local.get $frame) (i32.const 0) (mem.data $s_world) (i32.const 0) (i64.const 6)))
    (local.set $r2 (call $read_msg  (local.get $frame) (i32.const 0) (local.get $frame) (i32.const 48) (i64.const 8)))
    (call $trace_str (mem.data $lbl_msg2) (i32.const 0) (i32.const 4) (local.get $frame) (i32.const 48) (i32.wrap_i64 (local.get $r2)))
    (call $trace_i32 (mem.data $lbl_tot)  (i32.const 0) (i32.const 13) (i32.wrap_i64 (i64.add (local.get $w1) (local.get $w2))))
    (local.set $rem (call $RingBuf_len (local.get $frame) (i32.const 0)))
    (call $trace_i32 (mem.data $lbl_rem)  (i32.const 0) (i32.const 9)  (i32.wrap_i64 (local.get $rem)))

    ;; Inlined Drop for RingBuf::data Vec<u8>
    (if (i64.ne (mem.read_i64 (local.get $frame) (i32.const 0)) (i64.const 0))
      (then (mem.free (mem.read_handle (local.get $frame) (i32.const 12)))))

    (local.set $ret (i32.wrap_i64 (i64.add (local.get $r1) (local.get $r2))))
    (mem.free (local.get $frame))
    (local.get $ret)
  )
)
