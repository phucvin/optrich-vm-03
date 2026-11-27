;; Hand-lowered Optrich WAT from real rustc LLVM IR: 10_shared_ring_buffer/writer.ll
(module
  (import "ringbuf" "ring_push_byte" (func $ring_push_byte (param handle i32 i32) (result i32)))

  (func (export "write_msg")
    (param $rb_h handle) (param $rb_off i32)
    (param $msg_h handle) (param $msg_off i32) (param $len i32) (result i32)
    (local $w i32)
    (block $done
      (loop $lp
        (br_if $done (i32.ge_u (local.get $w) (local.get $len)))
        (br_if $done
          (i32.eqz (call $ring_push_byte (local.get $rb_h) (local.get $rb_off)
            (mem.read_u8 (local.get $msg_h) (i32.add (local.get $msg_off) (local.get $w))))))
        (local.set $w (i32.add (local.get $w) (i32.const 1)))
        (br $lp)
      )
    )
    (local.get $w)
  )
)
