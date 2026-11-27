;; Hand-lowered Optrich WAT from real rustc LLVM IR: 03_heap_vec_and_box.ll
;; Exercises: Box<Node> linked list (next: ptr @ +0, val: i32 @ +8), drop_glue, Vec realloc growth
(module
  (import "host" "trace_i32"       (func $trace_i32       (param handle i32 i32 i32)))
  (import "host" "trace_mem_stats" (func $trace_mem_stats (param handle i32 i32)))

  (data $lbl_before   "before")
  (data $lbl_list_sum "list_sum")
  (data $lbl_vec_len  "vec_len")
  (data $lbl_vec_sum  "vec_sum")
  (data $lbl_after    "after")

  ;; OptrichAlloc intrinsics lowered directly to mem.alloc / mem.realloc / mem.free
  (func $optrich_alloc (param $size i64) (result handle i32)
    (mem.alloc (i32.wrap_i64 (local.get $size)))
    (i32.const 0)
  )

  (func $optrich_realloc (param $h handle) (param $off i32) (param $new_size i64) (result handle i32)
    (if (result handle i32) (mem.is_null (local.get $h))
      (then
        (mem.alloc (i32.wrap_i64 (local.get $new_size)))
        (i32.const 0))
      (else
        (mem.realloc (local.get $h) (i32.wrap_i64 (local.get $new_size)))
        (i32.const 0)))
  )

  (func $optrich_free (param $h handle) (param $off i32)
    (if (i32.eqz (mem.is_null (local.get $h)))
      (then (mem.free (local.get $h))))
  )

  ;; Lowered from core::ptr::drop_glue::<Node>(ptr %_1)
  ;; Node layout (from .ll): next (ptr = [off:u32 @ +0, h:handle @ +4]), val (i32 @ +8)
  (func $drop_node_children (param $n_h handle) (param $n_off i32)
    (local $next_off i32)
    (local $next_h handle)
    (local.set $next_off (mem.read_i32 (local.get $n_h) (local.get $n_off)))
    (local.set $next_h   (mem.read_handle (local.get $n_h) (i32.add (local.get $n_off) (i32.const 4))))
    (if (i32.eqz (i32.and (mem.is_null (local.get $next_h)) (i32.eqz (local.get $next_off))))
      (then
        (call $drop_node_children (local.get $next_h) (local.get $next_off))
        (call $optrich_free (local.get $next_h) (local.get $next_off))))
  )

  ;; Lowered from sum_list(ptr %cur) -> i32
  (func $sum_list (param $cur_h handle) (param $cur_off i32) (result i32)
    (local $total i32)
    (local $next_off i32)
    (local $next_h handle)
    (block $bb3
      (loop $bb2
        (br_if $bb3 (i32.and (mem.is_null (local.get $cur_h)) (i32.eqz (local.get $cur_off))))
        (local.set $total
          (i32.add (local.get $total)
            (mem.read_i32 (local.get $cur_h) (i32.add (local.get $cur_off) (i32.const 8)))))
        (local.set $next_off (mem.read_i32 (local.get $cur_h) (local.get $cur_off)))
        (local.set $next_h   (mem.read_handle (local.get $cur_h) (i32.add (local.get $cur_off) (i32.const 4))))
        (local.set $cur_h (local.get $next_h))
        (local.set $cur_off (local.get $next_off))
        (br $bb2)
      )
    )
    (local.get $total)
  )

  (func (export "main") (result i32)
    (local $head_h handle)
    (local $head_off i32)
    (local $node_h handle)
    (local $node_off i32)
    (local $i i32)
    (local $ls i32)
    ;; Vec<i32>: (buf_h, buf_off, len, cap)
    (local $vec_h handle)
    (local $vec_off i32)
    (local $vec_len i32)
    (local $vec_cap i32)
    (local $vs i32)

    (call $trace_mem_stats (mem.data $lbl_before) (i32.const 0) (i32.const 6))

    ;; Build 4-node Box<Node> linked list: 10, 20, 30, 40
    (local.set $head_h (handle.null))
    (local.set $head_off (i32.const 0))
    (local.set $i (i32.const 1))
    (block $list_done
      (loop $list_lp
        (br_if $list_done (i32.gt_s (local.get $i) (i32.const 4)))
        (call $optrich_alloc (i64.const 16))
        (local.set $node_off)
        (local.set $node_h)
        ;; store next ptr [off @ +0, handle @ +4] and val @ +8
        (mem.write_i32    (local.get $node_h) (local.get $node_off) (local.get $head_off))
        (mem.write_handle (local.get $node_h) (i32.add (local.get $node_off) (i32.const 4)) (local.get $head_h))
        (mem.write_i32    (local.get $node_h) (i32.add (local.get $node_off) (i32.const 8))
          (i32.mul (local.get $i) (i32.const 10)))
        (local.set $head_h (local.get $node_h))
        (local.set $head_off (local.get $node_off))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $list_lp)
      )
    )
    (local.set $ls (call $sum_list (local.get $head_h) (local.get $head_off)))

    ;; Vec::with_capacity(2), push 6 items -> triggers realloc (2 -> 4 -> 8)
    (local.set $vec_cap (i32.const 2))
    (call $optrich_alloc (i64.const 8))
    (local.set $vec_off)
    (local.set $vec_h)
    (local.set $i (i32.const 1))
    (block $vec_done
      (loop $vec_lp
        (br_if $vec_done (i32.gt_s (local.get $i) (i32.const 6)))
        (if (i32.eq (local.get $vec_len) (local.get $vec_cap))
          (then
            (local.set $vec_cap (i32.shl (local.get $vec_cap) (i32.const 1)))
            (call $optrich_realloc (local.get $vec_h) (local.get $vec_off)
              (i64.extend_i32_u (i32.shl (local.get $vec_cap) (i32.const 2))))
            (local.set $vec_off)
            (local.set $vec_h)))
        (mem.write_i32 (local.get $vec_h)
          (i32.add (local.get $vec_off) (i32.shl (local.get $vec_len) (i32.const 2)))
          (i32.mul (local.get $i) (i32.const 5)))
        (local.set $vec_len (i32.add (local.get $vec_len) (i32.const 1)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $vec_lp)
      )
    )

    ;; Sum vec elements
    (local.set $i (i32.const 0))
    (block $sum_done
      (loop $sum_lp
        (br_if $sum_done (i32.ge_u (local.get $i) (local.get $vec_len)))
        (local.set $vs
          (i32.add (local.get $vs)
            (mem.read_i32 (local.get $vec_h)
              (i32.add (local.get $vec_off) (i32.shl (local.get $i) (i32.const 2))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $sum_lp)
      )
    )

    (call $trace_i32 (mem.data $lbl_list_sum) (i32.const 0) (i32.const 8) (local.get $ls))
    (call $trace_i32 (mem.data $lbl_vec_len)  (i32.const 0) (i32.const 7) (local.get $vec_len))
    (call $trace_i32 (mem.data $lbl_vec_sum)  (i32.const 0) (i32.const 7) (local.get $vs))

    ;; Drop Vec and Box<Node> linked list
    (call $optrich_free (local.get $vec_h) (local.get $vec_off))
    (if (i32.eqz (mem.is_null (local.get $head_h)))
      (then
        (call $drop_node_children (local.get $head_h) (local.get $head_off))
        (call $optrich_free (local.get $head_h) (local.get $head_off))))

    (call $trace_mem_stats (mem.data $lbl_after) (i32.const 0) (i32.const 5))
    (i32.add (local.get $ls) (local.get $vs))
  )
)
