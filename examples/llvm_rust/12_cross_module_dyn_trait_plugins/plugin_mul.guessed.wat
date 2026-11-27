;; Hand-lowered Optrich WAT from real idiomatic rustc LLVM IR: 12_cross_module_dyn_trait_plugins/plugin_mul.ll
(module
  (data $MUL_INSTANCE "\03\00\00\00")
  (data $vtable_mul   "\00\00\00\00\00\00\00\00\04\00\00\00\00\00\00\00\04\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00")

  (func $__optrich_init
    (mem.write_i32    (mem.data $vtable_mul) (i32.const 24) (funcref.to_i32 (ref.func $MulPlugin_apply)))
    (mem.write_handle (mem.data $vtable_mul) (i32.const 28) (handle.null))
  )
  (start $__optrich_init)

  (func $MulPlugin_apply (param $self_h handle) (param $self_off i32) (param $x i32) (result i32)
    (i32.mul (mem.read_i32 (local.get $self_h) (local.get $self_off)) (local.get $x))
  )

  ;; plugin_mul::get_mul_plugin() -> &'static dyn Filter
  (func (export "_RNvCsfewchwmSosr_10plugin_mul14get_mul_plugin") (result handle i32 handle i32)
    (mem.data $MUL_INSTANCE) (i32.const 0)
    (mem.data $vtable_mul)   (i32.const 0)
  )
)
