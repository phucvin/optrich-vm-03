(module
  (import "env" "print_str" (func $print_str (param handle i32 i32)))
  (import "collector" "configure" (func $configure (param handle funcref)))
  (import "splitter" "memory" (global $split_mem (mut handle)))
  (import "splitter" "split_csv" (func $split_csv (result i32)))

  ;; Native funcref sink receiving zero-copy (handle, off, len) slices directly from Rust's $mem
  (func $print_and_count (param $h handle) (param $off i32) (param $len i32) (result i32)
    (call $print_str (local.get $h) (local.get $off) (local.get $len))
    (local.get $len)
  )

  (func (export "main") (result i32)
    ;; Dynamically wire Rust's $mem handle + our native funcref sink into collector
    (call $configure (global.get $split_mem) (ref.func $print_and_count))
    ;; Stream all CSV tokens from Rust -> collector -> $print_and_count (zero copy!)
    (call $split_csv)
  )
)
