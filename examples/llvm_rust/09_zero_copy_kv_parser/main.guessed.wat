;; Hand-lowered Optrich WAT from real idiomatic rustc LLVM IR: 09_zero_copy_kv_parser/main.ll
(module
  (import "parser" "_RNvCshDcDplxbnx4_6parser8parse_kv"
    (func $parse_kv (param handle i32 i64 handle i32 i64) (result i64)))
  (import "host" "trace_i32"    (func $trace_i32    (param handle i32 i32 i32)))
  (import "host" "trace_str"    (func $trace_str    (param handle i32 i32 handle i32 i32)))
  (import "host" "trace_handle" (func $trace_handle (param handle i32 i32 handle i32)))

  (data $raw       "host=localhost;port=8080;mode=fast")
  (data $lbl_in    "input_buf")
  (data $lbl_cnt   "count")
  (data $lbl_k0    "k0") (data $lbl_v0 "v0")
  (data $lbl_k1    "k1") (data $lbl_v1 "v1")
  (data $lbl_k2    "k2") (data $lbl_v2 "v2")
  (data $lbl_v2ptr "v2_ptr")

  (func (export "main") (result i32)
    (local $frame handle) ;; [KvEntry; 3] = 96 bytes
    (local $n i64)
    (local.set $frame (mem.alloc (i32.const 96)))
    (call $trace_handle (mem.data $lbl_in) (i32.const 0) (i32.const 9) (mem.data $raw) (i32.const 0))
    (local.set $n (call $parse_kv (mem.data $raw) (i32.const 0) (i64.const 34) (local.get $frame) (i32.const 0) (i64.const 3)))
    (call $trace_i32 (mem.data $lbl_cnt) (i32.const 0) (i32.const 5) (i32.wrap_i64 (local.get $n)))

    (call $trace_str (mem.data $lbl_k0) (i32.const 0) (i32.const 2)
      (mem.read_handle (local.get $frame) (i32.const 4))  (mem.read_i32 (local.get $frame) (i32.const 0))  (i32.wrap_i64 (mem.read_i64 (local.get $frame) (i32.const 8))))
    (call $trace_str (mem.data $lbl_v0) (i32.const 0) (i32.const 2)
      (mem.read_handle (local.get $frame) (i32.const 20)) (mem.read_i32 (local.get $frame) (i32.const 16)) (i32.wrap_i64 (mem.read_i64 (local.get $frame) (i32.const 24))))
    (call $trace_str (mem.data $lbl_k1) (i32.const 0) (i32.const 2)
      (mem.read_handle (local.get $frame) (i32.const 36)) (mem.read_i32 (local.get $frame) (i32.const 32)) (i32.wrap_i64 (mem.read_i64 (local.get $frame) (i32.const 40))))
    (call $trace_str (mem.data $lbl_v1) (i32.const 0) (i32.const 2)
      (mem.read_handle (local.get $frame) (i32.const 52)) (mem.read_i32 (local.get $frame) (i32.const 48)) (i32.wrap_i64 (mem.read_i64 (local.get $frame) (i32.const 56))))
    (call $trace_str (mem.data $lbl_k2) (i32.const 0) (i32.const 2)
      (mem.read_handle (local.get $frame) (i32.const 68)) (mem.read_i32 (local.get $frame) (i32.const 64)) (i32.wrap_i64 (mem.read_i64 (local.get $frame) (i32.const 72))))
    (call $trace_str (mem.data $lbl_v2) (i32.const 0) (i32.const 2)
      (mem.read_handle (local.get $frame) (i32.const 84)) (mem.read_i32 (local.get $frame) (i32.const 80)) (i32.wrap_i64 (mem.read_i64 (local.get $frame) (i32.const 88))))
    (call $trace_handle (mem.data $lbl_v2ptr) (i32.const 0) (i32.const 6)
      (mem.read_handle (local.get $frame) (i32.const 84)) (mem.read_i32 (local.get $frame) (i32.const 80)))

    (mem.free (local.get $frame))
    (i32.wrap_i64 (local.get $n))
  )
)
