;; Example 10 — C-ABI Dynamic Vector of Pointer-Bearing Structs (main.wat)
;;
;; Run:
;;   ./build/optrich \
;;     --link vec=examples/10_c_abi_vec_realloc/vec.wat \
;;     examples/10_c_abi_vec_realloc/main.wat main
(module
  (import "host" "print_str" (func $print_str (param ptr i32)))
  (import "vec" "vec_new"     (func $vec_new     (result ptr)))
  (import "vec" "vec_push"    (func $vec_push    (param ptr i32 ptr i32)))
  (import "vec" "vec_get_ptr" (func $vec_get_ptr (param ptr i32) (result ptr)))
  (import "vec" "vec_len"     (func $vec_len     (param ptr) (result i32)))
  (import "vec" "vec_free"    (func $vec_free    (param ptr)))

  (data $t1 "one")
  (data $t2 "two")
  (data $t3 "three")
  (data $t4 "four")
  (data $t5 "five")

  (func (export "main") (result i32)
    (local $v ptr)
    (local $p ptr)
    (local $i i32)
    (local $n i32)
    (local $sum i32)

    (local.set $v (call $vec_new))
    ;; Push 5 entries (triggers ptr.realloc 2 -> 4 -> 8 in vec.wat)
    (call $vec_push (local.get $v) (i32.const 10) (ptr.data $t1) (ptr.len (ptr.data $t1)))
    (call $vec_push (local.get $v) (i32.const 20) (ptr.data $t2) (ptr.len (ptr.data $t2)))
    (call $vec_push (local.get $v) (i32.const 30) (ptr.data $t3) (ptr.len (ptr.data $t3)))
    (call $vec_push (local.get $v) (i32.const 40) (ptr.data $t4) (ptr.len (ptr.data $t4)))
    (call $vec_push (local.get $v) (i32.const 50) (ptr.data $t5) (ptr.len (ptr.data $t5)))

    ;; Fetch packed i64 pointer to entry #3 ("four") and print its tag
    (local.set $p (call $vec_get_ptr (local.get $v) (i32.const 3)))
    (call $print_str
      (ptr.read_ptr (local.get $p) (i32.const 4))
      (ptr.read_i32 (local.get $p) (i32.const 12)))

    ;; Sum all entry IDs via vec_get_ptr: 10+20+30+40+50 = 150
    (local.set $n (call $vec_len (local.get $v)))
    (loop $lp
      (if (i32.lt_s (local.get $i) (local.get $n))
        (then
          (local.set $p (call $vec_get_ptr (local.get $v) (local.get $i)))
          (local.set $sum (i32.add (local.get $sum) (ptr.read_i32 (local.get $p) (i32.const 0))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $lp))))

    (call $vec_free (local.get $v))
    (local.get $sum))
)
