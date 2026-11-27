(module
  (import "env" "print_i32" (func $print_i32 (param i32)))
  (import "router" "run_pipeline" (func $run_pipeline (param i32) (result i32 i32)))

  (func (export "main") (result i32)
    (local $sum i32)
    (local $avg i32)
    ;; 10 items: 5, 15, 25, ..., 95 -> sum = 500, avg = 50
    (call $run_pipeline (i32.const 10))
    (local.set $avg)
    (local.set $sum)
    (call $print_i32 (local.get $sum))
    (call $print_i32 (local.get $avg))
    (i32.add (local.get $sum) (local.get $avg))
  )
)
