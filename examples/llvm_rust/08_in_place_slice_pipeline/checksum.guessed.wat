;; Hand-lowered Optrich WAT from real idiomatic rustc LLVM IR: 08_in_place_slice_pipeline/checksum.ll
(module
  (import "host" "trace_handle" (func $trace_handle (param handle i32 i32 handle i32)))
  (data $lbl_buf "checksum_buf")

  ;; checksum::hash_slice(buf: &[i32]) -> i32
  (func (export "_RNvCskswR8SsoY6l_8checksum10hash_slice")
    (param $buf_h handle) (param $buf_off i32) (param $len i64) (result i32)
    (local $h i32)
    (local $i i64)
    (call $trace_handle (mem.data $lbl_buf) (i32.const 0) (i32.const 12) (local.get $buf_h) (local.get $buf_off))
    (local.set $h (i32.const 17))
    (block $done
      (loop $lp
        (br_if $done (i64.ge_u (local.get $i) (local.get $len)))
        (local.set $h
          (i32.add
            (i32.mul (local.get $h) (i32.const 31))
            (mem.read_i32 (local.get $buf_h)
              (i32.add (local.get $buf_off) (i32.shl (i32.wrap_i64 (local.get $i)) (i32.const 2))))))
        (local.set $i (i64.add (local.get $i) (i64.const 1)))
        (br $lp)
      )
    )
    (local.get $h)
  )
)
