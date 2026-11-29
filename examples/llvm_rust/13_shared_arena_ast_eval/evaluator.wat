(module
  (export "eval~iQY" (func $fn_eval_iQY))
  (func $fn_eval_iQY (param $0 i64) (result i32)
    (local $1 i32)
    (local $2 i64)
    (local $3 i32)
    (block $__blk_6
      (local.set $3 (block $__blk_5 (result i32)
        (block $__blk_4
          (loop $__loop_1
            (block $__blk_3
              (block $__blk_2
                (br_table $__blk_4 $__blk_2 $__blk_3 $__blk_6 (ptr.read_i32 (local.get $0) (i32.const 0)))
              )
              (local.set $2 (ptr.read_i64 (local.get $0) (i32.const 8)))
              (local.set $0 (ptr.read_i64 (local.get $0) (i32.const 16)))
              (local.set $1 (i32.add (call $fn_eval_iQY (local.get $2)) (local.get $1)))
              (br $__loop_1)
            )
          )
          (local.set $2 (ptr.read_i64 (local.get $0) (i32.const 8)))
          (local.set $0 (ptr.read_i64 (local.get $0) (i32.const 16)))
          (br $__blk_5 (i32.mul (call $fn_eval_iQY (local.get $2)) (call $fn_eval_iQY (local.get $0))))
        )
        (ptr.read_i32 (local.get $0) (i32.const 4))
      ))
      (return (i32.add (local.get $1) (local.get $3)))
    )
    (unreachable)
  )
)
