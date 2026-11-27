;; Hand-lowered Optrich WAT from real rustc LLVM IR: 12_cross_module_dyn_trait_plugins/plugin_add.ll
(module
  (data $ADD_INSTANCE "\07\00\00\00") ;; AddPlugin { delta: 7 }
  (data $vtable_add   "\00\00\00\00\00\00\00\00\04\00\00\00\00\00\00\00\04\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00")

  (func $__optrich_init
    (mem.write_i32    (mem.data $vtable_add) (i32.const 24) (funcref.to_i32 (ref.func $AddPlugin_apply)))
    (mem.write_handle (mem.data $vtable_add) (i32.const 28) (handle.null))
  )
  (start $__optrich_init)

  (func $AddPlugin_apply (param $self_h handle) (param $self_off i32) (param $x i32) (result i32)
    (i32.add (mem.read_i32 (local.get $self_h) (local.get $self_off)) (local.get $x))
  )

  (func (export "get_add_plugin")
    (param $od_h handle) (param $od_off i32)
    (param $ov_h handle) (param $ov_off i32)
    (mem.write_i32    (local.get $od_h) (local.get $od_off)                        (i32.const 0))
    (mem.write_handle (local.get $od_h) (i32.add (local.get $od_off) (i32.const 4)) (mem.data $ADD_INSTANCE))
    (mem.write_i32    (local.get $ov_h) (local.get $ov_off)                        (i32.const 0))
    (mem.write_handle (local.get $ov_h) (i32.add (local.get $ov_off) (i32.const 4)) (mem.data $vtable_add))
  )
)
