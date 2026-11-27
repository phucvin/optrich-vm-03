;; Hand-lowered Optrich WAT from real idiomatic rustc LLVM IR: 12_cross_module_dyn_trait_plugins/main.ll
(module
  (type $sig_filter (func (param handle i32 i32) (result i32)))

  (import "plugin_add" "_RNvCs2ez39npgnrm_10plugin_add14get_add_plugin"
    (func $get_add_plugin (result handle i32 handle i32)))
  (import "plugin_mul" "_RNvCsfewchwmSosr_10plugin_mul14get_mul_plugin"
    (func $get_mul_plugin (result handle i32 handle i32)))
  (import "host" "trace_i32" (func $trace_i32 (param handle i32 i32 i32)))

  (data $lbl_b0  "b0")
  (data $lbl_b3  "b3")
  (data $lbl_sum "sum")

  (func (export "main") (result i32)
    (local $frame handle) ;; buf[4] = 16 bytes
    (local $d0_h handle) (local $d0_off i32) (local $v0_h handle) (local $v0_off i32)
    (local $d1_h handle) (local $d1_off i32) (local $v1_h handle) (local $v1_off i32)
    (local $i i32) (local $v i32) (local $sum i32)
    (local $b0 i32) (local $b3 i32)

    (local.set $frame (mem.alloc (i32.const 16)))
    (mem.write_i32 (local.get $frame) (i32.const 0)  (i32.const 1))
    (mem.write_i32 (local.get $frame) (i32.const 4)  (i32.const 2))
    (mem.write_i32 (local.get $frame) (i32.const 8)  (i32.const 3))
    (mem.write_i32 (local.get $frame) (i32.const 12) (i32.const 4))

    (call $get_add_plugin)
    (local.set $v0_off) (local.set $v0_h) (local.set $d0_off) (local.set $d0_h)
    (call $get_mul_plugin)
    (local.set $v1_off) (local.set $v1_h) (local.set $d1_off) (local.set $d1_h)

    (block $done
      (loop $lp
        (br_if $done (i32.ge_u (local.get $i) (i32.const 4)))
        (local.set $v (mem.read_i32 (local.get $frame) (i32.shl (local.get $i) (i32.const 2))))
        (local.set $v
          (call_ref (type $sig_filter)
            (local.get $d0_h) (local.get $d0_off) (local.get $v)
            (funcref.from_i32 (mem.read_i32 (local.get $v0_h) (i32.add (local.get $v0_off) (i32.const 24))))))
        (local.set $v
          (call_ref (type $sig_filter)
            (local.get $d1_h) (local.get $d1_off) (local.get $v)
            (funcref.from_i32 (mem.read_i32 (local.get $v1_h) (i32.add (local.get $v1_off) (i32.const 24))))))
        (mem.write_i32 (local.get $frame) (i32.shl (local.get $i) (i32.const 2)) (local.get $v))
        (local.set $sum (i32.add (local.get $sum) (local.get $v)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $lp)
      )
    )

    (local.set $b0 (mem.read_i32 (local.get $frame) (i32.const 0)))
    (local.set $b3 (mem.read_i32 (local.get $frame) (i32.const 12)))
    (call $trace_i32 (mem.data $lbl_b0)  (i32.const 0) (i32.const 2) (local.get $b0))
    (call $trace_i32 (mem.data $lbl_b3)  (i32.const 0) (i32.const 2) (local.get $b3))
    (call $trace_i32 (mem.data $lbl_sum) (i32.const 0) (i32.const 3) (local.get $sum))

    (mem.free (local.get $frame))
    (local.get $sum)
  )
)
