;; Hand-lowered Optrich WAT from real idiomatic rustc LLVM IR: 11_cross_module_callbacks_and_closures/main.ll
;; Capturing Rust closure `&mut |a, b| { comparisons += 1; ... }` passed as &mut dyn FnMut across modules
(module
  (import "sorter" "_RNvCs2RUVRxRrBA0_6sorter18insertion_sort_dyn"
    (func $insertion_sort_dyn (param handle i32 i64 handle i32 handle i32)))
  (import "host" "trace_i32" (func $trace_i32 (param handle i32 i32 i32)))

  ;; 40-byte FnMut vtable: drop@+0, size=16@+8, align=8@+16, call_once@+24, call_mut@+32
  (data $vtable_closure "\00\00\00\00\00\00\00\00\10\00\00\00\00\00\00\00\08\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00")
  (data $lbl_first "first_val")
  (data $lbl_last  "last_key")
  (data $lbl_cmps  "comparisons")

  (func $__optrich_init
    (mem.write_i32    (mem.data $vtable_closure) (i32.const 24) (funcref.to_i32 (ref.func $closure_call_mut)))
    (mem.write_handle (mem.data $vtable_closure) (i32.const 28) (handle.null))
    (mem.write_i32    (mem.data $vtable_closure) (i32.const 32) (funcref.to_i32 (ref.func $closure_call_mut)))
    (mem.write_handle (mem.data $vtable_closure) (i32.const 36) (handle.null))
  )
  (start $__optrich_init)

  ;; Closure env (16 bytes): ptr to comparisons @+0, ptr to weight @+8
  (func $closure_call_mut
    (param $env_h handle) (param $env_off i32)
    (param $a_h handle)   (param $a_off i32)
    (param $b_h handle)   (param $b_off i32) (result i32)
    (local $cmp_h handle) (local $cmp_off i32)
    (local $w_h handle)   (local $w_off i32)
    (local $w i32) (local $sa i32) (local $sb i32)
    (local.set $cmp_off (mem.read_i32    (local.get $env_h) (local.get $env_off)))
    (local.set $cmp_h   (mem.read_handle (local.get $env_h) (i32.add (local.get $env_off) (i32.const 4))))
    (local.set $w_off   (mem.read_i32    (local.get $env_h) (i32.add (local.get $env_off) (i32.const 8))))
    (local.set $w_h     (mem.read_handle (local.get $env_h) (i32.add (local.get $env_off) (i32.const 12))))
    ;; comparisons += 1
    (mem.write_i32 (local.get $cmp_h) (local.get $cmp_off)
      (i32.add (mem.read_i32 (local.get $cmp_h) (local.get $cmp_off)) (i32.const 1)))
    (local.set $w (mem.read_i32 (local.get $w_h) (local.get $w_off)))
    (local.set $sa (i32.add (i32.mul (mem.read_i32 (local.get $a_h) (local.get $a_off)) (local.get $w))
                            (mem.read_i32 (local.get $a_h) (i32.add (local.get $a_off) (i32.const 4)))))
    (local.set $sb (i32.add (i32.mul (mem.read_i32 (local.get $b_h) (local.get $b_off)) (local.get $w))
                            (mem.read_i32 (local.get $b_h) (i32.add (local.get $b_off) (i32.const 4)))))
    (i32.sub (local.get $sa) (local.get $sb))
  )

  ;; Frame: recs[4] (32B @+0), comparisons (4B @+32), weight (4B @+36), closure_env (16B @+40) -> 56 bytes
  (func (export "main") (result i32)
    (local $frame handle)
    (local $fv i32) (local $lk i32) (local $cmps i32) (local $ret i32)
    (local.set $frame (mem.alloc (i32.const 56)))
    (mem.write_i32 (local.get $frame) (i32.const 0)  (i32.const 3)) (mem.write_i32 (local.get $frame) (i32.const 4)  (i32.const 1))
    (mem.write_i32 (local.get $frame) (i32.const 8)  (i32.const 1)) (mem.write_i32 (local.get $frame) (i32.const 12) (i32.const 9))
    (mem.write_i32 (local.get $frame) (i32.const 16) (i32.const 2)) (mem.write_i32 (local.get $frame) (i32.const 20) (i32.const 5))
    (mem.write_i32 (local.get $frame) (i32.const 24) (i32.const 1)) (mem.write_i32 (local.get $frame) (i32.const 28) (i32.const 2))
    (mem.write_i32 (local.get $frame) (i32.const 32) (i32.const 0))  ;; comparisons = 0
    (mem.write_i32 (local.get $frame) (i32.const 36) (i32.const 10)) ;; weight = 10
    ;; closure_env = { &mut comparisons, &weight }
    (mem.write_i32    (local.get $frame) (i32.const 40) (i32.const 32))
    (mem.write_handle (local.get $frame) (i32.const 44) (local.get $frame))
    (mem.write_i32    (local.get $frame) (i32.const 48) (i32.const 36))
    (mem.write_handle (local.get $frame) (i32.const 52) (local.get $frame))

    (call $insertion_sort_dyn
      (local.get $frame) (i32.const 0) (i64.const 4)
      (local.get $frame) (i32.const 40)
      (mem.data $vtable_closure) (i32.const 0))

    (local.set $fv   (mem.read_i32 (local.get $frame) (i32.const 4)))
    (local.set $lk   (mem.read_i32 (local.get $frame) (i32.const 24)))
    (local.set $cmps (mem.read_i32 (local.get $frame) (i32.const 32)))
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
