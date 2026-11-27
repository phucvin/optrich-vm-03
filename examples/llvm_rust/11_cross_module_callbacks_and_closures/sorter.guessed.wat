;; Hand-lowered Optrich WAT from real idiomatic rustc LLVM IR: 11_cross_module_callbacks_and_closures/sorter.ll
;; sorter::insertion_sort_dyn(arr: &mut [Record], cmp: &mut dyn FnMut(&Record, &Record) -> i32)
;; FnMut vtable layout (40 bytes): drop@+0, size@+8, align@+16, call_once@+24, call_mut@+32
(module
  (type $sig_fnmut (func (param handle i32 handle i32 handle i32) (result i32)))

  (func (export "_RNvCs2RUVRxRrBA0_6sorter18insertion_sort_dyn")
    (param $arr_h handle) (param $arr_off i32) (param $len i64)
    (param $cmp_data_h handle) (param $cmp_data_off i32)
    (param $cmp_vt_h handle)   (param $cmp_vt_off i32)
    (local $frame handle) ;; 8 bytes for key_rec
    (local $i i64) (local $j i64)
    (local $off_i i32) (local $off_j i32) (local $off_jm1 i32)
    (local $call_mut_id i32)

    (local.set $frame (mem.alloc (i32.const 8)))
    (local.set $call_mut_id (mem.read_i32 (local.get $cmp_vt_h) (i32.add (local.get $cmp_vt_off) (i32.const 32))))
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
                (call_ref (type $sig_fnmut)
                  (local.get $cmp_data_h) (local.get $cmp_data_off)
                  (local.get $arr_h) (local.get $off_jm1)
                  (local.get $frame) (i32.const 0)
                  (funcref.from_i32 (local.get $call_mut_id)))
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
