;; Example 09 — Cross-Module Function Pointers & call_ref (main.wat)
;;
;; Run:
;;   ./build/optrich \
;;     --link math_ops=examples/09_cross_module_callbacks/math_ops.wat \
;;     --link runner=examples/09_cross_module_callbacks/runner.wat \
;;     examples/09_cross_module_callbacks/main.wat main
(module
  (import "math_ops" "make_ops"  (func $make_ops  (result handle)))
  (import "runner"   "exec_both" (func $exec_both (param handle i32 i32) (result i32)))

  ;; add_scaled(3, 4) = 70, mul_add(3, 4) = 22 => 92
  (func (export "main") (result i32)
    (local $ops handle)
    (local $res i32)
    (local.set $ops (call $make_ops))
    (local.set $res (call $exec_both (local.get $ops) (i32.const 3) (i32.const 4)))
    (mem.free (local.get $ops))
    (local.get $res))
)
