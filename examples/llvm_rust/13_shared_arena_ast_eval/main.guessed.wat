;; Hand-lowered Optrich WAT from real rustc LLVM IR: 13_shared_arena_ast_eval/main.ll
(module
  (import "arena"     "arena_new"        (func $arena_new        (param i32) (result handle i32)))
  (import "arena"     "arena_free"       (func $arena_free       (param handle i32)))
  (import "builder"   "build_sample_ast" (func $build_sample_ast (param handle i32) (result handle i32)))
  (import "evaluator" "eval_ast"         (func $eval_ast         (param handle i32) (result i32)))
  (import "host"      "trace_i32"        (func $trace_i32        (param handle i32 i32 i32)))
  (import "host"      "trace_mem_stats"  (func $trace_mem_stats  (param handle i32 i32)))

  (data $lbl_before     "before")
  (data $lbl_eval       "eval")
  (data $lbl_after_free "after_free")

  (func (export "main") (result i32)
    (local $a_h handle) (local $a_off i32)
    (local $r_h handle) (local $r_off i32)
    (local $res i32)

    (call $trace_mem_stats (mem.data $lbl_before) (i32.const 0) (i32.const 6))
    (call $arena_new (i32.const 256)) (local.set $a_off) (local.set $a_h)
    (call $build_sample_ast (local.get $a_h) (local.get $a_off)) (local.set $r_off) (local.set $r_h)
    (local.set $res (call $eval_ast (local.get $r_h) (local.get $r_off)))
    (call $trace_i32 (mem.data $lbl_eval) (i32.const 0) (i32.const 4) (local.get $res))
    (call $arena_free (local.get $a_h) (local.get $a_off))
    (call $trace_mem_stats (mem.data $lbl_after_free) (i32.const 0) (i32.const 10))
    (local.get $res)
  )
)
