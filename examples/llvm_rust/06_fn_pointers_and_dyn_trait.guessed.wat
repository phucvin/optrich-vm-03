;; Hand-lowered Optrich WAT from real rustc LLVM IR: 06_fn_pointers_and_dyn_trait.ll
;; Exercises: Option<fn(i32)->i32> via (handle.null, funcref_id), relocated @vtable.0/@vtable.1,
;;            (start $__optrich_init) vtable patching, and &dyn Op dynamic dispatch via call_ref
(module
  (type $sig_fn1     (func (param i32) (result i32)))
  (type $sig_op_meth (func (param handle i32 i32) (result i32)))

  (import "host" "trace_i32" (func $trace_i32 (param handle i32 i32 i32)))

  ;; 32-byte Rust vtables: [drop_in_place @ +0, size=4 @ +8, align=4 @ +16, apply @ +24]
  (data $vtable_0 "\00\00\00\00\00\00\00\00\04\00\00\00\00\00\00\00\04\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00")
  (data $vtable_1 "\00\00\00\00\00\00\00\00\04\00\00\00\00\00\00\00\04\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00")
  (data $lbl_fn_some "fn_some")
  (data $lbl_fn_none "fn_none")
  (data $lbl_dyn_add "dyn_add")
  (data $lbl_dyn_mul "dyn_mul")

  ;; Static relocation initializer: patch function pointers into vtables at offset +24
  ;; Function pointer ptr encoding: [off = funcref.to_i32(ref.func) @ +0, handle = handle.null @ +4]
  (func $__optrich_init
    (mem.write_i32    (mem.data $vtable_0) (i32.const 24) (funcref.to_i32 (ref.func $Adder_apply)))
    (mem.write_handle (mem.data $vtable_0) (i32.const 28) (handle.null))
    (mem.write_i32    (mem.data $vtable_1) (i32.const 24) (funcref.to_i32 (ref.func $Multiplier_apply)))
    (mem.write_handle (mem.data $vtable_1) (i32.const 28) (handle.null))
  )
  (start $__optrich_init)

  (func $double (param $x i32) (result i32)
    (i32.shl (local.get $x) (i32.const 1))
  )

  ;; define internal fastcc i32 @apply_opt_fn(ptr %0)
  (func $apply_opt_fn (param $fn_h handle) (param $fn_off i32) (result i32)
    (if (result i32) (i32.and (mem.is_null (local.get $fn_h)) (i32.eqz (local.get $fn_off)))
      (then (i32.const 15))
      (else (call_ref (type $sig_fn1) (i32.const 15) (funcref.from_i32 (local.get $fn_off)))))
  )

  ;; <Adder as Op>::apply(ptr %self, i32 %x) -> i32
  (func $Adder_apply (param $self_h handle) (param $self_off i32) (param $x i32) (result i32)
    (i32.add (mem.read_i32 (local.get $self_h) (local.get $self_off)) (local.get $x))
  )

  ;; <Multiplier as Op>::apply(ptr %self, i32 %x) -> i32
  (func $Multiplier_apply (param $self_h handle) (param $self_off i32) (param $x i32) (result i32)
    (i32.mul (mem.read_i32 (local.get $self_h) (local.get $self_off)) (local.get $x))
  )

  ;; define internal fastcc i32 @run_dyn(ptr %op.0, ptr %op.1, i32 %x)
  (func $run_dyn
    (param $data_h handle) (param $data_off i32)
    (param $vt_h handle)   (param $vt_off i32)
    (param $x i32) (result i32)
    (local $fn_off i32)
    ;; Load function pointer from vtable + 24 (low 32 bits = funcref_id)
    (local.set $fn_off (mem.read_i32 (local.get $vt_h) (i32.add (local.get $vt_off) (i32.const 24))))
    (call_ref (type $sig_op_meth)
      (local.get $data_h) (local.get $data_off) (local.get $x)
      (funcref.from_i32 (local.get $fn_off)))
  )

  ;; Frame layout: %add [4 x i8] @ +0, %mul [4 x i8] @ +4 (total 8 bytes)
  (func (export "main") (result i32)
    (local $frame handle)
    (local $f1 i32)
    (local $f2 i32)
    (local $d1 i32)
    (local $d2 i32)
    (local $ret i32)

    (local.set $frame (mem.alloc (i32.const 8)))

    (local.set $f1 (call $apply_opt_fn (handle.null) (funcref.to_i32 (ref.func $double))))
    (local.set $f2 (call $apply_opt_fn (handle.null) (i32.const 0)))

    (mem.write_i32 (local.get $frame) (i32.const 0) (i32.const 10))
    (mem.write_i32 (local.get $frame) (i32.const 4) (i32.const 4))

    (local.set $d1 (call $run_dyn (local.get $frame) (i32.const 0) (mem.data $vtable_0) (i32.const 0) (local.get $f1)))
    (local.set $d2 (call $run_dyn (local.get $frame) (i32.const 4) (mem.data $vtable_1) (i32.const 0) (local.get $d1)))

    (call $trace_i32 (mem.data $lbl_fn_some) (i32.const 0) (i32.const 7) (local.get $f1))
    (call $trace_i32 (mem.data $lbl_fn_none) (i32.const 0) (i32.const 7) (local.get $f2))
    (call $trace_i32 (mem.data $lbl_dyn_add) (i32.const 0) (i32.const 7) (local.get $d1))
    (call $trace_i32 (mem.data $lbl_dyn_mul) (i32.const 0) (i32.const 7) (local.get $d2))

    (local.set $ret (i32.add (local.get $d2) (local.get $f2)))
    (mem.free (local.get $frame))
    (local.get $ret)
  )
)
