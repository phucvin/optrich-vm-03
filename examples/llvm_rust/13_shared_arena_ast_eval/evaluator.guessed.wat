;; Hand-lowered Optrich WAT from real rustc LLVM IR: 13_shared_arena_ast_eval/evaluator.ll
(module
  (func $eval_ast (export "eval_ast") (param $n_h handle) (param $n_off i32) (result i32)
    (local $kind i32)
    (local $lv i32) (local $rv i32)
    (local.set $kind (mem.read_i32 (local.get $n_h) (local.get $n_off)))
    (if (i32.eqz (local.get $kind))
      (then (return (mem.read_i32 (local.get $n_h) (i32.add (local.get $n_off) (i32.const 4))))))
    (local.set $lv
      (call $eval_ast
        (mem.read_handle (local.get $n_h) (i32.add (local.get $n_off) (i32.const 12)))
        (mem.read_i32    (local.get $n_h) (i32.add (local.get $n_off) (i32.const 8)))))
    (local.set $rv
      (call $eval_ast
        (mem.read_handle (local.get $n_h) (i32.add (local.get $n_off) (i32.const 20)))
        (mem.read_i32    (local.get $n_h) (i32.add (local.get $n_off) (i32.const 16)))))
    (if (result i32) (i32.eq (local.get $kind) (i32.const 1))
      (then (i32.add (local.get $lv) (local.get $rv)))
      (else (i32.mul (local.get $lv) (local.get $rv))))
  )
)
