;; Example 03 — C-Style Packed i64 Pointers, Structs & Linked List (Phase 2)
;; Showcases: Packed i64 ((handle << 32) | off) pointers, flat C struct layout
;;            { int32_t val; Node* next; } (12 bytes), linked-list traversal,
;;            and manual free.
;;
;; Run: ./build/optrich examples/03_c_pointers_and_structs.wat main
(module
  ;; struct Node { int32_t val; Node* next; }
  ;;   offset 0: val  (i32, 4B)
  ;;   offset 4: next (i64 packed ptr, 8B)
  ;;   sizeof(Node) == 12

  (func $node_new (param $val i32) (param $next i64) (result i64)
    (local $p i64)
    (local.set $p (ptr.alloc (i32.const 12)))
    (ptr.write_i32 (local.get $p) (i32.const 0) (local.get $val))
    (ptr.write_i64 (local.get $p) (i32.const 4) (local.get $next))
    (local.get $p))

  (func $list_sum (param $p i64) (result i32)
    (local $sum i32)
    (loop $walk
      (if (i64.ne (local.get $p) (i64.const 0))
        (then
          (local.set $sum
            (i32.add (local.get $sum) (ptr.read_i32 (local.get $p) (i32.const 0))))
          (local.set $p (ptr.read_i64 (local.get $p) (i32.const 4)))
          (br $walk))))
    (local.get $sum))

  (func $list_free (param $p i64)
    (local $next i64)
    (loop $walk
      (if (i64.ne (local.get $p) (i64.const 0))
        (then
          (local.set $next (ptr.read_i64 (local.get $p) (i32.const 4)))
          (ptr.free (local.get $p))
          (local.set $p (local.get $next))
          (br $walk)))))

  ;; Build list [10 -> 20 -> 30 -> 40], sum = 100, free all nodes.
  (func (export "main") (result i32)
    (local $p i64)
    (local $sum i32)

    (local.set $p (call $node_new (i32.const 40) (i64.const 0)))
    (local.set $p (call $node_new (i32.const 30) (local.get $p)))
    (local.set $p (call $node_new (i32.const 20) (local.get $p)))
    (local.set $p (call $node_new (i32.const 10) (local.get $p)))

    (local.set $sum (call $list_sum (local.get $p)))
    (call $list_free (local.get $p))
    (local.get $sum))
)
