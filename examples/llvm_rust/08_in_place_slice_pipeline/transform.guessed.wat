;; Hand-lowered Optrich WAT from real idiomatic rustc LLVM IR: 08_in_place_slice_pipeline/transform.ll
(module
  (import "host" "trace_handle" (func $trace_handle (param handle i32 i32 handle i32)))
  (data $lbl_buf "transform_buf")

  ;; transform::normalize_and_scale(buf: &mut [i32], bias: i32, scale: i32)
  (func (export "_RNvCsa8GSJe5yY59_9transform19normalize_and_scale")
    (param $buf_h handle) (param $buf_off i32) (param $len i64) (param $bias i32) (param $scale i32)
    (local $i i64)
    (local $addr i32)
    (call $trace_handle (mem.data $lbl_buf) (i32.const 0) (i32.const 13) (local.get $buf_h) (local.get $buf_off))
    (block $done
      (loop $lp
        (br_if $done (i64.ge_u (local.get $i) (local.get $len)))
        (local.set $addr (i32.add (local.get $buf_off) (i32.shl (i32.wrap_i64 (local.get $i)) (i32.const 2))))
        (mem.write_i32 (local.get $buf_h) (local.get $addr)
          (i32.mul (i32.add (mem.read_i32 (local.get $buf_h) (local.get $addr)) (local.get $bias))
                   (local.get $scale)))
        (local.set $i (i64.add (local.get $i) (i64.const 1)))
        (br $lp)
      )
    )
  )
)
