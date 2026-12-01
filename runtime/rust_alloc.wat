;; Shared Rust Runtime Module (`rust_alloc`)
;;
;; Canonical SegMem-native implementations of non-generic `alloc::raw_vec::RawVecInner`
;; growth helpers. Loaded once per Runtime instance and imported by compiled Rust
;; modules via first-class `ptr` capability handles (zero marshaling).
;;
;; RawVecInner layout (32-bit / wasm32):
;;   offset 0: cap: i32 (usize)
;;   offset 4: ptr: ptr (Unique<u8>)
(module
  (func $raw_vec_finish_grow (export "raw_vec_finish_grow")
    (param $self ptr) (param $new_cap i32) (param $elem_size i32)
    (result ptr)
    (local $new_bytes i32)
    (local $old_cap i32)
    (local $new_ptr ptr)

    (if (i32.or (i32.le_s (local.get $elem_size) (i32.const 0))
                (i32.le_s (local.get $new_cap) (i32.const 0)))
      (then (unreachable)))

    (if (i32.gt_u (local.get $new_cap)
                  (i32.div_u (i32.const 2147483647) (local.get $elem_size)))
      (then (unreachable)))

    (local.set $new_bytes (i32.mul (local.get $new_cap) (local.get $elem_size)))
    (local.set $old_cap (ptr.read_i32 (local.get $self) (i32.const 0)))

    (if (i32.eqz (local.get $old_cap))
      (then
        (local.set $new_ptr (ptr.alloc (local.get $new_bytes))))
      (else
        (local.set $new_ptr
          (ptr.realloc (ptr.read_ptr (local.get $self) (i32.const 4))
                       (local.get $new_bytes)))))

    (if (ptr.is_null (local.get $new_ptr))
      (then (unreachable)))

    (local.get $new_ptr)
  )

  (func $raw_vec_grow_amortized (export "raw_vec_grow_amortized")
    (param $self ptr) (param $len i32) (param $additional i32) (param $elem_size i32)
    (local $old_cap i32)
    (local $required_cap i32)
    (local $doubled i32)
    (local $min_cap i32)
    (local $new_cap i32)
    (local $new_ptr ptr)

    (if (i32.or (i32.le_s (local.get $elem_size) (i32.const 0))
                (i32.or (i32.lt_s (local.get $len) (i32.const 0))
                        (i32.lt_s (local.get $additional) (i32.const 0))))
      (then (unreachable)))

    (local.set $required_cap (i32.add (local.get $len) (local.get $additional)))
    (if (i32.or (i32.lt_u (local.get $required_cap) (local.get $len))
                (i32.lt_s (local.get $required_cap) (i32.const 0)))
      (then (unreachable)))

    (local.set $old_cap (ptr.read_i32 (local.get $self) (i32.const 0)))
    (if (i32.lt_s (local.get $old_cap) (i32.const 0))
      (then (unreachable)))

    (if (i32.gt_u (local.get $old_cap) (i32.const 1073741823))
      (then (unreachable)))
    (local.set $doubled (i32.shl (local.get $old_cap) (i32.const 1)))

    (local.set $new_cap
      (select (local.get $doubled)
              (local.get $required_cap)
              (i32.gt_u (local.get $doubled) (local.get $required_cap))))

    (local.set $min_cap
      (select (i32.const 8)
              (select (i32.const 4)
                      (i32.const 1)
                      (i32.le_u (local.get $elem_size) (i32.const 1024)))
              (i32.eq (local.get $elem_size) (i32.const 1))))

    (local.set $new_cap
      (select (local.get $new_cap)
              (local.get $min_cap)
              (i32.gt_u (local.get $new_cap) (local.get $min_cap))))

    (local.set $new_ptr
      (call $raw_vec_finish_grow (local.get $self) (local.get $new_cap) (local.get $elem_size)))

    (ptr.write_i32 (local.get $self) (i32.const 0) (local.get $new_cap))
    (ptr.write_ptr (local.get $self) (i32.const 4) (local.get $new_ptr))
  )

  (func $raw_vec_grow_one (export "raw_vec_grow_one")
    (param $self ptr) (param $elem_size i32)
    (call $raw_vec_grow_amortized
      (local.get $self)
      (ptr.read_i32 (local.get $self) (i32.const 0))
      (i32.const 1)
      (local.get $elem_size))
  )
)
