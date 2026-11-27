;; Example 10 — C-ABI Dynamic Vector of Pointer-Bearing Structs (vec.wat)
;; Models a C dynamic array of 12-byte structs:
;;   struct Entry { int32_t id; handle tag_h; int32_t tag_len; };
;; Uses mem.realloc to grow the flat backing buffer in place while preserving
;; all embedded handles, and returns (handle, i32 offset) C pointers.
(module
  ;; Header layout (12 bytes):
  ;;   0: data_h (handle)
  ;;   4: len    (i32)
  ;;   8: cap    (i32)

  (func (export "vec_new") (result handle)
    (local $v handle)
    (local.set $v (mem.alloc (i32.const 12)))
    (mem.write_handle (local.get $v) (i32.const 0) (mem.alloc (i32.const 24))) ;; cap = 2 * 12B
    (mem.write_i32    (local.get $v) (i32.const 4) (i32.const 0))
    (mem.write_i32    (local.get $v) (i32.const 8) (i32.const 2))
    (local.get $v))

  (func (export "vec_push") (param $v handle) (param $id i32) (param $tag_h handle) (param $tag_len i32)
    (local $data handle)
    (local $len i32)
    (local $cap i32)
    (local $off i32)

    (local.set $data (mem.read_handle (local.get $v) (i32.const 0)))
    (local.set $len  (mem.read_i32    (local.get $v) (i32.const 4)))
    (local.set $cap  (mem.read_i32    (local.get $v) (i32.const 8)))

    (if (i32.eq (local.get $len) (local.get $cap))
      (then
        (local.set $cap (i32.mul (local.get $cap) (i32.const 2)))
        (local.set $data (mem.realloc (local.get $data) (i32.mul (local.get $cap) (i32.const 12))))
        (mem.write_handle (local.get $v) (i32.const 0) (local.get $data))
        (mem.write_i32    (local.get $v) (i32.const 8) (local.get $cap))))

    (local.set $off (i32.mul (local.get $len) (i32.const 12)))
    (mem.write_i32    (local.get $data) (local.get $off) (local.get $id))
    (mem.write_handle (local.get $data) (i32.add (local.get $off) (i32.const 4)) (local.get $tag_h))
    (mem.write_i32    (local.get $data) (i32.add (local.get $off) (i32.const 8)) (local.get $tag_len))
    (mem.write_i32    (local.get $v)    (i32.const 4) (i32.add (local.get $len) (i32.const 1))))

  ;; Returns C pointer (handle, i32 offset) directly into the vector's backing block
  (func (export "vec_get_ptr") (param $v handle) (param $idx i32) (result handle i32)
    (mem.read_handle (local.get $v) (i32.const 0))
    (i32.mul (local.get $idx) (i32.const 12)))

  (func (export "vec_len") (param $v handle) (result i32)
    (mem.read_i32 (local.get $v) (i32.const 4)))

  (func (export "vec_free") (param $v handle)
    (mem.free (mem.read_handle (local.get $v) (i32.const 0)))
    (mem.free (local.get $v)))
)
