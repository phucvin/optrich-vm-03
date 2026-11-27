;; Native Optrich (handle, i32) consumer operating directly on Rust's $mem handle (zero copy)
(module
  (import "env" "print_str" (func $print_str (param handle i32 i32)))
  (import "rust_producer" "memory" (global $rust_mem (mut handle)))

  ;; Uppercases ASCII lowercase bytes directly inside Rust's linear memory block
  (func (export "uppercase_in_place") (param $off i32) (param $len i32) (result i32)
    (local $i i32)
    (local $changed i32)
    (local $pos i32)
    (local $c i32)
    (block $done
      (loop $loop
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (local.set $pos (i32.add (local.get $off) (local.get $i)))
        (local.set $c (mem.read_u8 (global.get $rust_mem) (local.get $pos)))
        (if (i32.and (i32.ge_u (local.get $c) (i32.const 97))
                     (i32.le_u (local.get $c) (i32.const 122)))
          (then
            (mem.write_u8 (global.get $rust_mem) (local.get $pos) (i32.sub (local.get $c) (i32.const 32)))
            (local.set $changed (i32.add (local.get $changed) (i32.const 1)))
          )
        )
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $loop)
      )
    )
    (call $print_str (global.get $rust_mem) (local.get $off) (local.get $len))
    (local.get $changed)
  )
)
