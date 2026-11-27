;; Hand-lowered Optrich WAT from real idiomatic rustc LLVM IR: 13_shared_arena_ast_eval/main.ll
(module
  (import "arena"     "_RNvMCscIkwAuONPWh_5arenaNtB2_5Arena3new"        (func $Arena_new        (param handle i32 i64)))
  (import "builder"   "_RNvCshD0skVYyP7m_7builder16build_sample_ast"    (func $build_sample_ast (param handle i32) (result handle i32)))
  (import "evaluator" "_RNvCsiFzamGe84c4_9evaluator8eval_ast"           (func $eval_ast         (param handle i32) (result i32)))
  (import "host"      "trace_i32"       (func $trace_i32       (param handle i32 i32 i32)))
  (import "host"      "trace_mem_stats" (func $trace_mem_stats (param handle i32 i32)))

  (data $lbl_before     "before")
  (data $lbl_eval       "eval")
  (data $lbl_after_free "after_free")

  ;; Frame: a Arena (32 bytes)
  (func (export "main") (result i32)
    (local $frame handle)
    (local $r_h handle) (local $r_off i32)
    (local $res i32)
    (local.set $frame (mem.alloc (i32.const 32)))
    (call $trace_mem_stats (mem.data $lbl_before) (i32.const 0) (i32.const 6))

    (call $Arena_new (local.get $frame) (i32.const 0) (i64.const 256))
    (call $build_sample_ast (local.get $frame) (i32.const 0))
    (local.set $r_off) (local.set $r_h)
    (local.set $res (call $eval_ast (local.get $r_h) (local.get $r_off)))
    (call $trace_i32 (mem.data $lbl_eval) (i32.const 0) (i32.const 4) (local.get $res))

    ;; Inlined Rust Drop glue for Arena::buf Vec<u8>
    (if (i64.ne (mem.read_i64 (local.get $frame) (i32.const 0)) (i64.const 0))
      (then (mem.free (mem.read_handle (local.get $frame) (i32.const 12)))))
    (call $trace_mem_stats (mem.data $lbl_after_free) (i32.const 0) (i32.const 10))

    (mem.free (local.get $frame))
    (local.get $res)
  )
)
