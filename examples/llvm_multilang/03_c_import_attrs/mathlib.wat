(module
  (export "fma_i32" (func $fn_fma_i32))
  (func $fn_fma_i32 (param $0 i32) (param $1 i32) (param $2 i32) (result i32)
    (i32.add (local.get $2) (i32.mul (local.get $0) (local.get $1)))
  )
)
