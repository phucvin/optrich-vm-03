;; Hand-lowered Optrich WAT from real rustc LLVM IR: 11_cross_module_callbacks_and_closures/sorter.ll
;; Record (8 bytes): key@+0, val@+4
;; CmpFn opaque ptr: (handle.null, funcref_id)
(module
  (type $sig_cmp (func (param handle i32 handle i32 handle i32) (result i32)))

  (func (export "insertion_sort_by")
    (param $arr_h handle) (param $arr_off i32) (param $len i64)
    (param $cmp_h handle) (param $cmp_off i32)
    (param $ctx_h handle) (param $ctx_off i32)
    (local $frame handle) ;; 8 bytes for key_rec stack slot
    (local $i i64) (local $j i64)
    (local $off_i i32) (local $off_j i32) (local $off_jm1 i32)
    (local.set $frame (mem.alloc (i32.const 8)))
    (local.set $i (i64.const 1))
    (block $outer_done
      (loop $outer
        (br_if $outer_done (i64.ge_u (local.get $i) (local.get $len)))
        (local.set $off_i (i32.add (local.get $arr_off) (i32.shl (i32.wrap_i64 (local.get $i)) (i32.const 3))))
        (mem.copy (local.get $frame) (i32.const 0) (local.get $arr_h) (local.get $off_i) (i32.const 8))
        (local.set $j (local.get $i))
        (block $inner_done
          (loop $inner
            (br_if $inner_done (i64.eqz (local.get $j)))
            (local.set $off_jm1 (i32.add (local.get $arr_off) (i32.shl (i32.wrap_i64 (i64.sub (local.get $j) (i64.const 1))) (i32.const 3))))
            (br_if $inner_done
              (i32.le_s
                (call_ref (type $sig_cmp)
                  (local.get $ctx_h) (local.get $ctx_off)
                  (local.get $arr_h) (local.get $off_jm1)
                  (local.get $frame) (i32.const 0)
                  (funcref.from_i32 (local.get $cmp_off)))
                (i32.const 0)))
            (local.set $off_j (i32.add (local.get $arr_off) (i32.shl (i32.wrap_i64 (local.get $j)) (i32.const 3))))
            (mem.copy (local.get $arr_h) (local.get $off_j) (local.get $arr_h) (local.get $off_jm1) (i32.const 8))
            (local.set $j (i64.sub (local.get $j) (i64.const 1)))
            (br $inner)
          )
        )
        (local.set $off_j (i32.add (local.get $arr_off) (i32.shl (i32.wrap_i64 (local.get $j)) (i32.const 3))))
        (mem.copy (local.get $arr_h) (local.get $off_j) (local.get $frame) (i32.const 0) (i32.const 8))
        (local.set $i (i64.add (local.get $i) (i64.const 1)))
        (br $outer)
      )
    )
    (mem.free (local.get $frame))
  )
)
