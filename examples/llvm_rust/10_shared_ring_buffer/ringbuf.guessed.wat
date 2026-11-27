;; Hand-lowered Optrich WAT from real rustc LLVM IR: 10_shared_ring_buffer/ringbuf.ll
;; RingBuf (24 bytes): data ptr [off@+0, h@+4], cap@+8, head@+12, tail@+16, len@+20
(module
  (func (export "ring_push_byte") (param $rb_h handle) (param $rb_off i32) (param $b i32) (result i32)
    (local $cap i32) (local $tail i32) (local $len i32)
    (local.set $cap (mem.read_i32 (local.get $rb_h) (i32.add (local.get $rb_off) (i32.const 8))))
    (local.set $len (mem.read_i32 (local.get $rb_h) (i32.add (local.get $rb_off) (i32.const 20))))
    (if (i32.eq (local.get $len) (local.get $cap))
      (then (return (i32.const 0))))
    (local.set $tail (mem.read_i32 (local.get $rb_h) (i32.add (local.get $rb_off) (i32.const 16))))
    (mem.write_u8
      (mem.read_handle (local.get $rb_h) (i32.add (local.get $rb_off) (i32.const 4)))
      (i32.add (mem.read_i32 (local.get $rb_h) (local.get $rb_off)) (local.get $tail))
      (local.get $b))
    (mem.write_i32 (local.get $rb_h) (i32.add (local.get $rb_off) (i32.const 16))
      (i32.rem_u (i32.add (local.get $tail) (i32.const 1)) (local.get $cap)))
    (mem.write_i32 (local.get $rb_h) (i32.add (local.get $rb_off) (i32.const 20))
      (i32.add (local.get $len) (i32.const 1)))
    (i32.const 1)
  )

  (func (export "ring_pop_byte") (param $rb_h handle) (param $rb_off i32) (result i32)
    (local $cap i32) (local $head i32) (local $len i32) (local $b i32)
    (local.set $len (mem.read_i32 (local.get $rb_h) (i32.add (local.get $rb_off) (i32.const 20))))
    (if (i32.eqz (local.get $len))
      (then (return (i32.const -1))))
    (local.set $cap  (mem.read_i32 (local.get $rb_h) (i32.add (local.get $rb_off) (i32.const 8))))
    (local.set $head (mem.read_i32 (local.get $rb_h) (i32.add (local.get $rb_off) (i32.const 12))))
    (local.set $b
      (mem.read_u8
        (mem.read_handle (local.get $rb_h) (i32.add (local.get $rb_off) (i32.const 4)))
        (i32.add (mem.read_i32 (local.get $rb_h) (local.get $rb_off)) (local.get $head))))
    (mem.write_i32 (local.get $rb_h) (i32.add (local.get $rb_off) (i32.const 12))
      (i32.rem_u (i32.add (local.get $head) (i32.const 1)) (local.get $cap)))
    (mem.write_i32 (local.get $rb_h) (i32.add (local.get $rb_off) (i32.const 20))
      (i32.sub (local.get $len) (i32.const 1)))
    (local.get $b)
  )
)
