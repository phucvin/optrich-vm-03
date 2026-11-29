(module
  (import "ringbuf" "push~fEB" (func $fn_push_fEB (param handle i32 i32) (result i32)))
  (export "writ~veY" (func $fn_writ_veY))
  (func $fn_writ_veY (param $0 handle) (param $1 i32) (param $2 handle) (param $3 i32) (param $4 i64) (result i64)
    (local $5 i64)
    (local $6 handle)
    (local $7 i32)
    (block $__blk_3
      (local.set $6 (if (result handle) (i64.eqz (local.get $4))
        (then
          (local.set $4 (i64.const 0))
          (br $__blk_3)
        )
        (else
          (local.get $2)
        )
      ))
      (local.set $7 (i32.add (local.get $3) (i32.wrap_i64 (local.get $4))))
      (loop $__loop_1
        (if (i32.eqz (call $fn_push_fEB (local.get $0) (local.get $1) (mem.read_u8 (local.get $6) (local.get $3))))
          (then
            (local.set $4 (local.get $5))
            (br $__blk_3)
          )
        )
        (if (i32.eqz (i32.and (i32.eq (local.tee $3 (i32.add (local.get $3) (i32.const 1))) (local.get $7)) (mem.eq (local.get $6) (local.get $2))))
          (then
            (local.set $5 (i64.add (local.get $5) (i64.const 1)))
            (br $__loop_1)
          )
        )
      )
    )
    (local.get $4)
  )
)
