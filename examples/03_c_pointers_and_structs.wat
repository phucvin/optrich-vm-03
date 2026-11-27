;; Example 03 — C-Style (handle, i32) Pointers, Structs & Linked List (Phase 2)
;; Showcases: Multi-value (handle, i32) pointer returns, flat C struct layout
;;            { int32_t val; Node* next; } (12 bytes), linked-list traversal,
;;            struct memcpy, and manual free.
;;
;; Run: ./build/optrich examples/03_c_pointers_and_structs.wat main
(module
  ;; struct Node { int32_t val; Node* next; }
  ;;   offset 0: val      (i32, 4B)
  ;;   offset 4: next_h   (handle, 4B)
  ;;   offset 8: next_off (i32, 4B)
  ;;   sizeof(Node) == 12

  (func $node_new (param $val i32) (param $next_h handle) (param $next_off i32) (result handle i32)
    (local $h handle)
    (local.set $h (mem.alloc (i32.const 12)))
    (mem.write_i32    (local.get $h) (i32.const 0) (local.get $val))
    (mem.write_handle (local.get $h) (i32.const 4) (local.get $next_h))
    (mem.write_i32    (local.get $h) (i32.const 8) (local.get $next_off))
    (local.get $h)
    (i32.const 0))

  (func $list_sum (param $h handle) (param $off i32) (result i32)
    (local $sum i32)
    (local $next_h handle)
    (local $next_off i32)
    (loop $walk
      (if (i32.eqz (mem.is_null (local.get $h)))
        (then
          (local.set $sum
            (i32.add (local.get $sum) (mem.read_i32 (local.get $h) (local.get $off))))
          (local.set $next_h
            (mem.read_handle (local.get $h) (i32.add (local.get $off) (i32.const 4))))
          (local.set $next_off
            (mem.read_i32 (local.get $h) (i32.add (local.get $off) (i32.const 8))))
          (local.set $h (local.get $next_h))
          (local.set $off (local.get $next_off))
          (br $walk))))
    (local.get $sum))

  (func $list_free (param $h handle) (param $off i32)
    (local $next_h handle)
    (local $next_off i32)
    (loop $walk
      (if (i32.eqz (mem.is_null (local.get $h)))
        (then
          (local.set $next_h
            (mem.read_handle (local.get $h) (i32.add (local.get $off) (i32.const 4))))
          (local.set $next_off
            (mem.read_i32 (local.get $h) (i32.add (local.get $off) (i32.const 8))))
          (mem.free (local.get $h))
          (local.set $h (local.get $next_h))
          (local.set $off (local.get $next_off))
          (br $walk)))))

  ;; Build list [10 -> 20 -> 30 -> 40], sum = 100, free all nodes.
  (func (export "main") (result i32)
    (local $h handle)
    (local $off i32)
    (local $sum i32)

    (call $node_new (i32.const 40) (handle.null) (i32.const 0))
    (local.set $off) (local.set $h)

    (call $node_new (i32.const 30) (local.get $h) (local.get $off))
    (local.set $off) (local.set $h)

    (call $node_new (i32.const 20) (local.get $h) (local.get $off))
    (local.set $off) (local.set $h)

    (call $node_new (i32.const 10) (local.get $h) (local.get $off))
    (local.set $off) (local.set $h)

    (local.set $sum (call $list_sum (local.get $h) (local.get $off)))
    (call $list_free (local.get $h) (local.get $off))
    (local.get $sum))
)
