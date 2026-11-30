;; Example 09 — Cross-Module Function Pointers & call_ref (runner.wat)
;; Completely decoupled from math_ops: invokes callbacks stored in a shared flat struct.
(module
  (type $binop (func (param i32 i32) (result i32)))

  (func (export "exec_both") (param $ops i64) (param $a i32) (param $b i32) (result i32)
    (i32.add
      (call_ref (type $binop) (local.get $a) (local.get $b)
                (funcref.from_i32 (ptr.read_i32 (local.get $ops) (i32.const 0))))
      (call_ref (type $binop) (local.get $a) (local.get $b)
                (funcref.from_i32 (ptr.read_i32 (local.get $ops) (i32.const 4))))))
)
