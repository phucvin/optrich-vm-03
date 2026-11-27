;; Hand-lowered Optrich WAT from real rustc LLVM IR: 11_cross_module_callbacks_and_closures/main.ll
(module
  (import "sorter" "insertion_sort_by"
    (func $insertion_sort_by (param handle i32 i64 handle i32 handle i32)))
  (import "host" "trace_i32" (func $trace_i32 (param handle i32 i32 i32)))

  (data $lbl_first "first_val")
  (data $lbl_last  "last_key")
  (data $lbl_cmps  "comparisons")

  ;; Cross-module callback invoked via call_ref by `sorter`
  (func $weighted_cmp (export "weighted_cmp")
    (param $ctx_h handle) (param $ctx_off i32)
    (param $a_h handle)   (param $a_off i32)
    (param $b_h handle)   (param $b_off i32) (result i32)
    (local $w i32) (local $sa i32) (local $sb i32)
    ;; ctx.comparisons += 1
    (mem.write_i32 (local.get $ctx_h) (i32.add (local.get $ctx_off) (i32.const 4))
      (i32.add (mem.read_i32 (local.get $ctx_h) (i32.add (local.get $ctx_off) (i32.const 4))) (i32.const 1)))
    (local.set $w (mem.read_i32 (local.get $ctx_h) (local.get $ctx_off)))
    (local.set $sa (i32.add (i32.mul (mem.read_i32 (local.get $a_h) (local.get $a_off)) (local.get $w))
                            (mem.read_i32 (local.get $a_h) (i32.add (local.get $a_off) (i32.const 4)))))
    (local.set $sb (i32.add (i32.mul (mem.read_i32 (local.get $b_h) (local.get $b_off)) (local.get $w))
                            (mem.read_i32 (local.get $b_h) (i32.add (local.get $b_off) (i32.const 4)))))
    (i32.sub (local.get $sa) (local.get $sb))
  )

  ;; Frame: recs [Record; 4] = 32 bytes @+0, ctx SortCtx = 8 bytes @+32 (total 40 bytes)
  (func (export "main") (result i32)
    (local $frame handle)
    (local $fv i32) (local $lk i32) (local $cmps i32) (local $ret i32)
    (local.set $frame (mem.alloc (i32.const 40)))
    ;; recs = [(3,1), (1,9), (2,5), (1,2)]
    (mem.write_i32 (local.get $frame) (i32.const 0)  (i32.const 3)) (mem.write_i32 (local.get $frame) (i32.const 4)  (i32.const 1))
    (mem.write_i32 (local.get $frame) (i32.const 8)  (i32.const 1)) (mem.write_i32 (local.get $frame) (i32.const 12) (i32.const 9))
    (mem.write_i32 (local.get $frame) (i32.const 16) (i32.const 2)) (mem.write_i32 (local.get $frame) (i32.const 20) (i32.const 5))
    (mem.write_i32 (local.get $frame) (i32.const 24) (i32.const 1)) (mem.write_i32 (local.get $frame) (i32.const 28) (i32.const 2))
    ;; ctx = { weight: 10, comparisons: 0 }
    (mem.write_i32 (local.get $frame) (i32.const 32) (i32.const 10))
    (mem.write_i32 (local.get $frame) (i32.const 36) (i32.const 0))

    (call $insertion_sort_by
      (local.get $frame) (i32.const 0) (i64.const 4)
      (handle.null) (funcref.to_i32 (ref.func $weighted_cmp))
      (local.get $frame) (i32.const 32))

    (local.set $fv   (mem.read_i32 (local.get $frame) (i32.const 4)))
    (local.set $lk   (mem.read_i32 (local.get $frame) (i32.const 24)))
    (local.set $cmps (mem.read_i32 (local.get $frame) (i32.const 36)))
    (call $trace_i32 (mem.data $lbl_first) (i32.const 0) (i32.const 9)  (local.get $fv))
    (call $trace_i32 (mem.data $lbl_last)  (i32.const 0) (i32.const 8)  (local.get $lk))
    (call $trace_i32 (mem.data $lbl_cmps)  (i32.const 0) (i32.const 11) (local.get $cmps))

    (local.set $ret (i32.add (i32.add (i32.mul (local.get $fv) (i32.const 100))
                                      (i32.mul (local.get $lk) (i32.const 10)))
                             (local.get $cmps)))
    (mem.free (local.get $frame))
    (local.get $ret)
  )
)
