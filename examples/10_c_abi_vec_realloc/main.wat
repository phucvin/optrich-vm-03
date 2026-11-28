;; Example 10 — C-ABI Dynamic Vector of Pointer-Bearing Structs (main.wat)
;;
;; Run:
;;   ./build/optrich \
;;     --link vec=examples/10_c_abi_vec_realloc/vec.wat \
;;     examples/10_c_abi_vec_realloc/main.wat main
(module
  (import "host" "print_str" (func $print_str (param handle i32 i32)))
  (import "vec" "vec_new"     (func $vec_new     (result handle)))
  (import "vec" "vec_push"    (func $vec_push    (param handle i32 handle i32)))
  (import "vec" "vec_get_ptr" (func $vec_get_ptr (param handle i32) (result handle i32)))
  (import "vec" "vec_len"     (func $vec_len     (param handle) (result i32)))
  (import "vec" "vec_free"    (func $vec_free    (param handle)))

  (data $t1 "one")
  (data $t2 "two")
  (data $t3 "three")
  (data $t4 "four")
  (data $t5 "five")

  (func (export "main") (result i32)
    (local $v handle)
    (local $p_h handle)
    (local $p_off i32)
    (local $i i32)
    (local $n i32)
    (local $sum i32)

    (local.set $v (call $vec_new))
    ;; Push 5 entries (triggers mem.realloc 2 -> 4 -> 8 in vec.wat)
    (call $vec_push (local.get $v) (i32.const 10) (mem.data $t1) (mem.len (mem.data $t1)))
    (call $vec_push (local.get $v) (i32.const 20) (mem.data $t2) (mem.len (mem.data $t2)))
    (call $vec_push (local.get $v) (i32.const 30) (mem.data $t3) (mem.len (mem.data $t3)))
    (call $vec_push (local.get $v) (i32.const 40) (mem.data $t4) (mem.len (mem.data $t4)))
    (call $vec_push (local.get $v) (i32.const 50) (mem.data $t5) (mem.len (mem.data $t5)))

    ;; Fetch C pointer (handle, off) to entry #3 ("four") and print its tag
    (call $vec_get_ptr (local.get $v) (i32.const 3))
    (local.set $p_off) (local.set $p_h)
    (call $print_str
      (mem.read_handle (local.get $p_h) (i32.add (local.get $p_off) (i32.const 4)))
      (i32.const 0)
      (mem.read_i32    (local.get $p_h) (i32.add (local.get $p_off) (i32.const 8))))

    ;; Sum all entry IDs via vec_get_ptr: 10+20+30+40+50 = 150
    (local.set $n (call $vec_len (local.get $v)))
    (loop $lp
      (if (i32.lt_s (local.get $i) (local.get $n))
        (then
          (call $vec_get_ptr (local.get $v) (local.get $i))
          (local.set $p_off) (local.set $p_h)
          (local.set $sum (i32.add (local.get $sum) (mem.read_i32 (local.get $p_h) (local.get $p_off))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $lp))))

    (call $vec_free (local.get $v))
    (local.get $sum))
)
