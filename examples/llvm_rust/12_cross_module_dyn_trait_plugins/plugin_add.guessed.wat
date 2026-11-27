;; Hand-lowered Optrich WAT from real idiomatic rustc LLVM IR: 12_cross_module_dyn_trait_plugins/plugin_add.ll
;; Returns &'static dyn Filter directly as multi-value { ptr, ptr } -> (handle, i32, handle, i32)
(module
  (data $ADD_INSTANCE "\07\00\00\00")
  (data $vtable_add   "\00\00\00\00\00\00\00\00\04\00\00\00\00\00\00\00\04\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00")

  (func $__optrich_init
    (mem.write_i32    (mem.data $vtable_add) (i32.const 24) (funcref.to_i32 (ref.func $AddPlugin_apply)))
    (mem.write_handle (mem.data $vtable_add) (i32.const 28) (handle.null))
  )
  (start $__optrich_init)

  (func $AddPlugin_apply (param $self_h handle) (param $self_off i32) (param $x i32) (result i32)
    (i32.add (mem.read_i32 (local.get $self_h) (local.get $self_off)) (local.get $x))
  )

  ;; plugin_add::get_add_plugin() -> &'static dyn Filter
  (func (export "_RNvCs2ez39npgnrm_10plugin_add14get_add_plugin") (result handle i32 handle i32)
    (mem.data $ADD_INSTANCE) (i32.const 0)
    (mem.data $vtable_add)   (i32.const 0)
  )
)
