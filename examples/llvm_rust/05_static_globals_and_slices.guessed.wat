;; Hand-lowered Optrich WAT from real rustc LLVM IR: 05_static_globals_and_slices.ll
;; Exercises: static (data ...) globals, mutable static COUNTER, ptrtoint GEP slice [2 x i64], inttoptr
(module
  (import "host" "trace_i32" (func $trace_i32 (param handle i32 i32 i32)))
  (import "host" "trace_str" (func $trace_str (param handle i32 i32 handle i32 i32)))

  (data $str_gamma   "gamma")
  (data $COUNTER     "\64\00\00\00") ;; i32 100
  (data $WEIGHTS     "\03\00\00\00\05\00\00\00\07\00\00\00\0B\00\00\00")
  (data $lbl_sub_sum "sub_sum")
  (data $lbl_name2   "name2")
  (data $lbl_counter "counter")

  ;; Lowered from define i32 @slice_sum([2 x i64] %0) -> flattened to (param i64 i64)
  (func $slice_sum (export "slice_sum") (param $ptr_i64 i64) (param $len i64) (result i32)
    (local $h handle)
    (local $off i32)
    (local $i i64)
    (local $acc i32)
    ;; inttoptr i64 -> (handle, i32)
    (local.set $h   (handle.from_i32 (i32.wrap_i64 (i64.shr_u (local.get $ptr_i64) (i64.const 32)))))
    (local.set $off (i32.wrap_i64 (local.get $ptr_i64)))
    (block $bb4
      (br_if $bb4 (i64.eqz (local.get $len)))
      (loop $bb3
        (local.set $acc
          (i32.add (local.get $acc)
            (mem.read_i32 (local.get $h)
              (i32.add (local.get $off) (i32.shl (i32.wrap_i64 (local.get $i)) (i32.const 2))))))
        (local.set $i (i64.add (local.get $i) (i64.const 1)))
        (br_if $bb4 (i64.eq (local.get $i) (local.get $len)))
        (br $bb3)
      )
    )
    (local.get $acc)
  )

  (func (export "main") (result i32)
    (local $ptr_i64 i64)
    (local $sum i32)
    (local $cnt i32)

    ;; ptrtoint(getelementptr(i32, @WEIGHTS, 1)) -> (handle(@WEIGHTS) << 32) | 4
    (local.set $ptr_i64
      (i64.or
        (i64.shl (i64.extend_i32_u (handle.to_i32 (mem.data $WEIGHTS))) (i64.const 32))
        (i64.const 4)))

    (local.set $sum (call $slice_sum (local.get $ptr_i64) (i64.const 3)))

    ;; COUNTER += sum
    (local.set $cnt (i32.add (mem.read_i32 (mem.data $COUNTER) (i32.const 0)) (local.get $sum)))
    (mem.write_i32 (mem.data $COUNTER) (i32.const 0) (local.get $cnt))

    (call $trace_i32 (mem.data $lbl_sub_sum) (i32.const 0) (i32.const 7) (local.get $sum))
    (call $trace_str (mem.data $lbl_name2)   (i32.const 0) (i32.const 5)
                     (mem.data $str_gamma)   (i32.const 0) (i32.const 5))
    (call $trace_i32 (mem.data $lbl_counter) (i32.const 0) (i32.const 7) (local.get $cnt))

    (local.get $cnt)
  )
)
