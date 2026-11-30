;; Example 10 — C-ABI Dynamic Vector of Pointer-Bearing Structs (vec.wat)
;; Models a C dynamic array of 16-byte structs:
;;   struct Entry { int32_t id; i64 tag_ptr; int32_t tag_len; };
;; Uses ptr.realloc to grow the flat backing buffer in place while preserving
;; all embedded pointers, and returns packed i64 pointers.
(module
  ;; Header layout (16 bytes):
  ;;   0: data (i64 packed ptr)
  ;;   8: len  (i32)
  ;;  12: cap  (i32)

  (func (export "vec_new") (result i64)
    (local $v i64)
    (local.set $v (ptr.alloc (i32.const 16)))
    (ptr.write_i64 (local.get $v) (i32.const 0) (ptr.alloc (i32.const 32))) ;; cap = 2 * 16B
    (ptr.write_i32 (local.get $v) (i32.const 8) (i32.const 0))
    (ptr.write_i32 (local.get $v) (i32.const 12) (i32.const 2))
    (local.get $v))

  (func (export "vec_push") (param $v i64) (param $id i32) (param $tag_ptr i64) (param $tag_len i32)
    (local $data i64)
    (local $len i32)
    (local $cap i32)
    (local $off i32)

    (local.set $data (ptr.read_i64 (local.get $v) (i32.const 0)))
    (local.set $len  (ptr.read_i32 (local.get $v) (i32.const 8)))
    (local.set $cap  (ptr.read_i32 (local.get $v) (i32.const 12)))

    (if (i32.eq (local.get $len) (local.get $cap))
      (then
        (local.set $cap (i32.mul (local.get $cap) (i32.const 2)))
        (local.set $data (ptr.realloc (local.get $data) (i32.mul (local.get $cap) (i32.const 16))))
        (ptr.write_i64 (local.get $v) (i32.const 0) (local.get $data))
        (ptr.write_i32 (local.get $v) (i32.const 12) (local.get $cap))))

    (local.set $off (i32.mul (local.get $len) (i32.const 16)))
    (ptr.write_i32 (local.get $data) (local.get $off) (local.get $id))
    (ptr.write_i64 (local.get $data) (i32.add (local.get $off) (i32.const 4)) (local.get $tag_ptr))
    (ptr.write_i32 (local.get $data) (i32.add (local.get $off) (i32.const 12)) (local.get $tag_len))
    (ptr.write_i32 (local.get $v)    (i32.const 8) (i32.add (local.get $len) (i32.const 1))))

  ;; Returns packed i64 pointer directly into the vector's backing block
  (func (export "vec_get_ptr") (param $v i64) (param $idx i32) (result i64)
    (ptr.add (ptr.read_i64 (local.get $v) (i32.const 0))
             (i32.mul (local.get $idx) (i32.const 16))))

  (func (export "vec_len") (param $v i64) (result i32)
    (ptr.read_i32 (local.get $v) (i32.const 8)))

  (func (export "vec_free") (param $v i64)
    (ptr.free (ptr.read_i64 (local.get $v) (i32.const 0)))
    (ptr.free (local.get $v)))
)
