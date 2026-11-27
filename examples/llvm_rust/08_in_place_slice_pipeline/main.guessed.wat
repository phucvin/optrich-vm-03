;; Hand-lowered Optrich WAT from real idiomatic rustc LLVM IR: 08_in_place_slice_pipeline/main.ll
(module
  (import "transform" "_RNvCsa8GSJe5yY59_9transform19normalize_and_scale"
    (func $normalize_and_scale (param handle i32 i64 i32 i32)))
  (import "checksum"  "_RNvCskswR8SsoY6l_8checksum10hash_slice"
    (func $hash_slice (param handle i32 i64) (result i32)))
  (import "host" "trace_handle" (func $trace_handle (param handle i32 i32 handle i32)))
  (import "host" "trace_i32"    (func $trace_i32    (param handle i32 i32 i32)))

  (data $lbl_prod   "producer_buf")
  (data $lbl_sum    "sum")
  (data $lbl_digest "digest")

  (func (export "main") (result i32)
    (local $buf_h handle)
    (local $digest i32)
    (local $sum i32)
    ;; vec![1, 2, 3, 4] -> __rust_alloc(16) -> mem.alloc(16)
    (local.set $buf_h (mem.alloc (i32.const 16)))
    (mem.write_i32 (local.get $buf_h) (i32.const 0)  (i32.const 1))
    (mem.write_i32 (local.get $buf_h) (i32.const 4)  (i32.const 2))
    (mem.write_i32 (local.get $buf_h) (i32.const 8)  (i32.const 3))
    (mem.write_i32 (local.get $buf_h) (i32.const 12) (i32.const 4))

    (call $trace_handle (mem.data $lbl_prod) (i32.const 0) (i32.const 12) (local.get $buf_h) (i32.const 0))
    (call $normalize_and_scale (local.get $buf_h) (i32.const 0) (i64.const 4) (i32.const 10) (i32.const 2))
    (local.set $digest (call $hash_slice (local.get $buf_h) (i32.const 0) (i64.const 4)))
    (local.set $sum
      (i32.add
        (i32.add (mem.read_i32 (local.get $buf_h) (i32.const 0))
                 (mem.read_i32 (local.get $buf_h) (i32.const 4)))
        (i32.add (mem.read_i32 (local.get $buf_h) (i32.const 8))
                 (mem.read_i32 (local.get $buf_h) (i32.const 12)))))

    (call $trace_i32 (mem.data $lbl_sum)    (i32.const 0) (i32.const 3) (local.get $sum))
    (call $trace_i32 (mem.data $lbl_digest) (i32.const 0) (i32.const 6) (local.get $digest))
    ;; Drop Vec -> __rust_dealloc -> mem.free
    (mem.free (local.get $buf_h))
    (local.get $sum)
  )
)
