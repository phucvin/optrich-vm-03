(module
  (import "ringbuf" "push~Kn1" (func $fn_push_Kn1 (param ptr i32) (result i32)))
  (export "writ~xVT" (func $fn_writ_xVT))
  (func $fn_writ_xVT (param $0 ptr) (param $1 ptr) (param $2 i64) (result i64)
    (local $3 i64)
    (local $4 ptr)
    (block $__blk_3
      (if (i64.eqz (local.get $2))
        (then
          (local.set $2 (i64.const 0))
          (br $__blk_3)
        )
        (else
          (drop (i64.const 0))
        )
      )
      (local.set $4 (ptr.add (local.get $1) (i32.wrap_i64 (local.get $2))))
      (loop $__loop_1
        (if (i32.eqz (call $fn_push_Kn1 (local.get $0) (ptr.read_u8 (local.get $1) (i32.const 0))))
          (then
            (local.set $2 (local.get $3))
            (br $__blk_3)
          )
        )
        (if (i32.eqz (ptr.eq (local.tee $1 (ptr.add (local.get $1) (i32.const 1))) (local.get $4)))
          (then
            (local.set $3 (i64.add (local.get $3) (i64.const 1)))
            (br $__loop_1)
          )
        )
      )
    )
    (local.get $2)
  )
)
