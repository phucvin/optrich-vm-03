;; Hand-lowered Optrich WAT from real rustc LLVM IR: 10_shared_ring_buffer/reader.ll
(module
  (import "ringbuf" "ring_pop_byte" (func $ring_pop_byte (param handle i32) (result i32)))

  (func (export "read_msg")
    (param $rb_h handle) (param $rb_off i32)
    (param $dst_h handle) (param $dst_off i32) (param $max_len i32) (result i32)
    (local $r i32) (local $b i32)
    (block $done
      (loop $lp
        (br_if $done (i32.ge_u (local.get $r) (local.get $max_len)))
        (local.set $b (call $ring_pop_byte (local.get $rb_h) (local.get $rb_off)))
        (br_if $done (i32.lt_s (local.get $b) (i32.const 0)))
        (mem.write_u8 (local.get $dst_h) (i32.add (local.get $dst_off) (local.get $r)) (local.get $b))
        (local.set $r (i32.add (local.get $r) (i32.const 1)))
        (br $lp)
      )
    )
    (local.get $r)
  )
)
