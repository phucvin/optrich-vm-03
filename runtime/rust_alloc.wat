;; Shared Rust Runtime Module (`rust_alloc`)
;;
;; Canonical SegMem-native implementations of non-generic `alloc::raw_vec::RawVecInner`
;; growth helpers. Loaded once per Runtime instance and imported by compiled Rust
;; modules via first-class `ptr` capability handles (zero marshaling).
;;
;; RawVecInner layout (64-bit / wasm64):
;;   offset 0: cap: i64 (usize)
;;   offset 8: ptr: ptr (Unique<u8>)
(module
  ;; raw_vec_finish_grow(self: ptr, new_cap: i64, elem_size: i64) -> ptr
  ;;
  ;; Allocates (if old_cap == 0) or reallocates (if old_cap != 0) a buffer for
  ;; `new_cap * elem_size` bytes, returning the new `ptr` handle. Traps on invalid
  ;; arguments, byte-size overflow (> i32::MAX), or OOM (null allocation).
  (func $raw_vec_finish_grow (export "raw_vec_finish_grow")
    (param $self ptr) (param $new_cap i64) (param $elem_size i64)
    (result ptr)
    (local $new_bytes i32)
    (local $old_cap i64)
    (local $new_ptr ptr)

    ;; Reject non-positive elem_size or new_cap (ZST overflow or invalid capacity)
    (if (i32.or (i64.le_s (local.get $elem_size) (i64.const 0))
                (i64.le_s (local.get $new_cap) (i64.const 0)))
      (then (unreachable)))

    ;; Overflow check: new_cap * elem_size must fit in signed 32-bit byte count (<= 0x7fffffff)
    (if (i64.gt_u (local.get $new_cap)
                  (i64.div_u (i64.const 2147483647) (local.get $elem_size)))
      (then (unreachable)))

    (local.set $new_bytes
      (i32.wrap_i64 (i64.mul (local.get $new_cap) (local.get $elem_size))))
    (local.set $old_cap (ptr.read_i64 (local.get $self) (i32.const 0)))

    (if (i64.eqz (local.get $old_cap))
      (then
        (local.set $new_ptr (ptr.alloc (local.get $new_bytes))))
      (else
        (local.set $new_ptr
          (ptr.realloc (ptr.read_ptr (local.get $self) (i32.const 8))
                       (local.get $new_bytes)))))

    (if (ptr.is_null (local.get $new_ptr))
      (then (unreachable)))

    (local.get $new_ptr)
  )

  ;; raw_vec_grow_amortized(self: ptr, len: i64, additional: i64, elem_size: i64)
  ;;
  ;; Grows RawVecInner capacity to at least max(old_cap * 2, len + additional, min_non_zero_cap),
  ;; reallocates the backing buffer, and updates self.cap (offset 0) and self.ptr (offset 8).
  (func $raw_vec_grow_amortized (export "raw_vec_grow_amortized")
    (param $self ptr) (param $len i64) (param $additional i64) (param $elem_size i64)
    (local $old_cap i64)
    (local $required_cap i64)
    (local $doubled i64)
    (local $min_cap i64)
    (local $new_cap i64)
    (local $new_ptr ptr)

    ;; Reject non-positive elem_size or negative len/additional
    (if (i32.or (i64.le_s (local.get $elem_size) (i64.const 0))
                (i32.or (i64.lt_s (local.get $len) (i64.const 0))
                        (i64.lt_s (local.get $additional) (i64.const 0))))
      (then (unreachable)))

    ;; required_cap = len + additional (trap on overflow)
    (local.set $required_cap (i64.add (local.get $len) (local.get $additional)))
    (if (i32.or (i64.lt_u (local.get $required_cap) (local.get $len))
                (i64.lt_s (local.get $required_cap) (i64.const 0)))
      (then (unreachable)))

    (local.set $old_cap (ptr.read_i64 (local.get $self) (i32.const 0)))
    (if (i64.lt_s (local.get $old_cap) (i64.const 0))
      (then (unreachable)))

    ;; doubled = old_cap * 2 (trap if doubling overflows signed i64)
    (if (i64.gt_u (local.get $old_cap) (i64.const 4611686018427387903))
      (then (unreachable)))
    (local.set $doubled (i64.shl (local.get $old_cap) (i64.const 1)))

    ;; cap = max(doubled, required_cap)
    (local.set $new_cap
      (select (local.get $doubled)
              (local.get $required_cap)
              (i64.gt_u (local.get $doubled) (local.get $required_cap))))

    ;; min_cap matches Rust RawVec::MIN_NON_ZERO_CAP:
    ;;   8 if elem_size == 1, 4 if elem_size <= 1024, else 1
    (local.set $min_cap
      (select (i64.const 8)
              (select (i64.const 4)
                      (i64.const 1)
                      (i64.le_u (local.get $elem_size) (i64.const 1024)))
              (i64.eq (local.get $elem_size) (i64.const 1))))

    ;; new_cap = max(new_cap, min_cap)
    (local.set $new_cap
      (select (local.get $new_cap)
              (local.get $min_cap)
              (i64.gt_u (local.get $new_cap) (local.get $min_cap))))

    (local.set $new_ptr
      (call $raw_vec_finish_grow (local.get $self) (local.get $new_cap) (local.get $elem_size)))

    (ptr.write_i64 (local.get $self) (i32.const 0) (local.get $new_cap))
    (ptr.write_ptr (local.get $self) (i32.const 8) (local.get $new_ptr))
  )

  ;; raw_vec_grow_one(self: ptr, elem_size: i64)
  ;;
  ;; Fast entry point for Vec::push cold path: grows capacity for one additional element.
  (func $raw_vec_grow_one (export "raw_vec_grow_one")
    (param $self ptr) (param $elem_size i64)
    (call $raw_vec_grow_amortized
      (local.get $self)
      (ptr.read_i64 (local.get $self) (i32.const 0))
      (i64.const 1)
      (local.get $elem_size))
  )
)
