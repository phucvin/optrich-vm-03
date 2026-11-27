;; Hand-lowered Optrich WAT from real rustc LLVM IR: 10_shared_ring_buffer/main.ll
(module
  (import "writer" "write_msg" (func $write_msg (param handle i32 handle i32 i32) (result i32)))
  (import "reader" "read_msg"  (func $read_msg  (param handle i32 handle i32 i32) (result i32)))
  (import "host"   "trace_i32" (func $trace_i32 (param handle i32 i32 i32)))
  (import "host"   "trace_str" (func $trace_str (param handle i32 i32 handle i32 i32)))

  (data $s_hello    "hello")
  (data $s_world    "world!")
  (data $lbl_msg1   "msg1")
  (data $lbl_msg2   "msg2")
  (data $lbl_tot    "total_written")
  (data $lbl_rem    "remaining")

  ;; Frame: rb (24 bytes @+0), out ([8 x u8] @+24) -> 32 bytes
  (func (export "main") (result i32)
    (local $frame handle)
    (local $storage handle)
    (local $w1 i32) (local $r1 i32)
    (local $w2 i32) (local $r2 i32)
    (local $ret i32)

    (local.set $frame (mem.alloc (i32.const 32)))
    (local.set $storage (mem.alloc (i32.const 8)))
    (mem.write_i32    (local.get $frame) (i32.const 0)  (i32.const 0))
    (mem.write_handle (local.get $frame) (i32.const 4)  (local.get $storage))
    (mem.write_i32    (local.get $frame) (i32.const 8)  (i32.const 8))
    (mem.write_i32    (local.get $frame) (i32.const 12) (i32.const 0))
    (mem.write_i32    (local.get $frame) (i32.const 16) (i32.const 0))
    (mem.write_i32    (local.get $frame) (i32.const 20) (i32.const 0))

    (local.set $w1 (call $write_msg (local.get $frame) (i32.const 0) (mem.data $s_hello) (i32.const 0) (i32.const 5)))
    (local.set $r1 (call $read_msg  (local.get $frame) (i32.const 0) (local.get $frame) (i32.const 24) (i32.const 3)))
    (call $trace_str (mem.data $lbl_msg1) (i32.const 0) (i32.const 4) (local.get $frame) (i32.const 24) (local.get $r1))

    (local.set $w2 (call $write_msg (local.get $frame) (i32.const 0) (mem.data $s_world) (i32.const 0) (i32.const 6)))
    (local.set $r2 (call $read_msg  (local.get $frame) (i32.const 0) (local.get $frame) (i32.const 24) (i32.const 8)))
    (call $trace_str (mem.data $lbl_msg2) (i32.const 0) (i32.const 4) (local.get $frame) (i32.const 24) (local.get $r2))
    (call $trace_i32 (mem.data $lbl_tot)  (i32.const 0) (i32.const 13) (i32.add (local.get $w1) (local.get $w2)))
    (call $trace_i32 (mem.data $lbl_rem)  (i32.const 0) (i32.const 9)  (mem.read_i32 (local.get $frame) (i32.const 20)))

    (local.set $ret (i32.add (local.get $r1) (local.get $r2)))
    (mem.free (local.get $storage))
    (mem.free (local.get $frame))
    (local.get $ret)
  )
)
