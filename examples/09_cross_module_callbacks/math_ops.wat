;; Example 09 — Cross-Module Function Pointers & call_ref (math_ops.wat)
;; Packs two funcref callbacks referencing module-local global $scale into a flat block.
(module
  (type $binop (func (param i32 i32) (result i32)))
  (global $scale (mut i32) (i32.const 10))

  ;; (a + b) * $scale
  (func $add_scaled (type $binop) (param $a i32) (param $b i32) (result i32)
    (i32.mul (i32.add (local.get $a) (local.get $b)) (global.get $scale)))

  ;; (a * b) + $scale
  (func $mul_add (type $binop) (param $a i32) (param $b i32) (result i32)
    (i32.add (i32.mul (local.get $a) (local.get $b)) (global.get $scale)))

  ;; struct Ops { funcref op0; funcref op1; } (8 bytes)
  (func (export "make_ops") (result handle)
    (local $h handle)
    (local.set $h (mem.alloc (i32.const 8)))
    (mem.write_func (local.get $h) (i32.const 0) (ref.func $add_scaled))
    (mem.write_func (local.get $h) (i32.const 4) (ref.func $mul_add))
    (local.get $h))
)
