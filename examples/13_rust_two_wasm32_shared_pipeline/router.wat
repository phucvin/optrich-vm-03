;; Zero-copy handle-to-handle router between two independent Rust wasm32 modules
(module
  (import "encoder" "memory" (global $enc_mem (mut handle)))
  (import "stats"   "memory" (global $st_mem  (mut handle)))
  (import "encoder" "generate" (func $generate (param i32) (result i32)))
  (import "stats"   "inbox_ptr" (func $inbox_ptr (result i32)))
  (import "stats"   "sum" (func $sum (param i32) (result i32)))
  (import "stats"   "avg_trunc_sat" (func $avg (param i32) (result i32)))

  (func (export "run_pipeline") (param $count i32) (result i32 i32)
    (local $src i32)
    (local $dst i32)
    (local.set $src (call $generate (local.get $count)))
    (local.set $dst (call $inbox_ptr))

    ;; Direct handle-to-handle mem.copy between Rust modules (zero host bounce buffer!)
    (mem.copy
      (global.get $st_mem)  (local.get $dst)
      (global.get $enc_mem) (local.get $src)
      (i32.shl (local.get $count) (i32.const 2)))

    (call $sum (local.get $count))
    (call $avg (local.get $count))
  )
)
