(module
  (func $fn_fma_i32 (export "fma_i32") (param $v_0 i32) (param $v_1 i32) (param $v_2 i32) (result i32)
    (return (i32.add (i32.mul (local.get $v_1) (local.get $v_0)) (local.get $v_2)))
  )
)
