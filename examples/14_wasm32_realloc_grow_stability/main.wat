(module
  (import "inspector" "verify_grow_stability" (func $verify (result i32)))
  (func (export "main") (result i32)
    (call $verify)
  )
)
