(module
  (import "env" "print_i32" (func $print_i32 (param i32)))
  (import "rust_ops" "set_ctx" (func $set_ctx (param i32 i32) (result i32)))
  (import "rust_ops" "get_linear_fn_idx" (func $get_linear (result i32)))
  (import "rust_ops" "get_square_fn_idx" (func $get_square (result i32)))
  (import "runner" "resolve_rust_fn" (func $resolve (param i32) (result funcref)))
  (import "runner" "apply_twice" (func $apply_twice (param funcref i32 i32) (result i32)))

  (func (export "main") (result i32)
    (local $ctx i32)
    (local $r1 i32)
    (local $r2 i32)

    ;; Configure Rust closure state: { a = 3, b = 5 } inside rust_ops's $mem
    (local.set $ctx (call $set_ctx (i32.const 3) (i32.const 5)))

    ;; linear_transform applied twice to 4: 3*(3*4 + 5) + 5 = 56
    (local.set $r1
      (call $apply_twice (call $resolve (call $get_linear)) (local.get $ctx) (i32.const 4)))
    (call $print_i32 (local.get $r1))

    ;; square_plus_bias applied twice to 2: (2*2 + 5)^2 + 5 = 86
    (local.set $r2
      (call $apply_twice (call $resolve (call $get_square)) (local.get $ctx) (i32.const 2)))
    (call $print_i32 (local.get $r2))

    (i32.add (local.get $r1) (local.get $r2))
  )
)
