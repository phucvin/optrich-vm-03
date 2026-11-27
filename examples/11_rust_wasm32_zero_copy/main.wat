(module
  (import "env" "print_i32" (func $print_i32 (param i32)))
  (import "rust_producer" "get_buf_ptr" (func $get_buf_ptr (result i32)))
  (import "rust_producer" "get_buf_len" (func $get_buf_len (result i32)))
  (import "rust_producer" "checksum" (func $checksum (result i32)))
  (import "transformer" "uppercase_in_place" (func $uppercase (param i32 i32) (result i32)))

  (func (export "main") (result i32)
    (local $ptr i32)
    (local $len i32)
    (local $before i32)
    (local $changed i32)
    (local $after i32)

    (local.set $ptr (call $get_buf_ptr))
    (local.set $len (call $get_buf_len))
    (local.set $before (call $checksum))
    (call $print_i32 (local.get $before))

    ;; Native Optrich mutates Rust's linear memory in place (zero copy!)
    (local.set $changed (call $uppercase (local.get $ptr) (local.get $len)))
    (call $print_i32 (local.get $changed))

    ;; Rust recomputes checksum directly from its mutated buffer:
    ;; each uppercased ASCII char decreased by 32 -> after == before - changed * 32
    (local.set $after (call $checksum))
    (call $print_i32 (local.get $after))
    (i32.eq (local.get $after) (i32.sub (local.get $before) (i32.mul (local.get $changed) (i32.const 32))))
  )
)
