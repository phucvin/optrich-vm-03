;; Hand-lowered Optrich WAT from real idiomatic rustc LLVM IR: 14_cross_module_graph_bfs/main.ll
(module
  (import "graph" "_RNvCsSB4ogwiMxM_5graph12sample_graph" (func $sample_graph (param handle i32)))
  (import "bfs"   "_RNvCs5TgNTMDzp6S_3bfs7run_bfs"       (func $run_bfs      (param handle i32 handle i32 i64)))
  (import "host"  "trace_i32"       (func $trace_i32       (param handle i32 i32 i32)))
  (import "host"  "trace_mem_stats" (func $trace_mem_stats (param handle i32 i32)))

  (data $lbl_before     "before")
  (data $lbl_d0         "dist_0")
  (data $lbl_d3         "dist_3")
  (data $lbl_d4         "dist_4")
  (data $lbl_after_free "after_free")

  ;; Frame: gv GraphView (40B @+0), dist Vec<i32> (24B @+40) -> 64 bytes
  (func (export "main") (result i32)
    (local $frame handle)
    (local $dist_h handle) (local $dist_off i32)
    (local $d0 i32) (local $d3 i32) (local $d4 i32) (local $ret i32)
    (local.set $frame (mem.alloc (i32.const 64)))
    (call $trace_mem_stats (mem.data $lbl_before) (i32.const 0) (i32.const 6))

    (call $sample_graph (local.get $frame) (i32.const 0))
    (call $run_bfs (local.get $frame) (i32.const 40) (local.get $frame) (i32.const 0) (i64.const 0))

    (local.set $dist_off (mem.read_i32    (local.get $frame) (i32.const 48)))
    (local.set $dist_h   (mem.read_handle (local.get $frame) (i32.const 52)))
    (local.set $d0 (mem.read_i32 (local.get $dist_h) (local.get $dist_off)))
    (local.set $d3 (mem.read_i32 (local.get $dist_h) (i32.add (local.get $dist_off) (i32.const 12))))
    (local.set $d4 (mem.read_i32 (local.get $dist_h) (i32.add (local.get $dist_off) (i32.const 16))))
    (call $trace_i32 (mem.data $lbl_d0) (i32.const 0) (i32.const 6) (local.get $d0))
    (call $trace_i32 (mem.data $lbl_d3) (i32.const 0) (i32.const 6) (local.get $d3))
    (call $trace_i32 (mem.data $lbl_d4) (i32.const 0) (i32.const 6) (local.get $d4))

    ;; Inlined Rust Drop glue for Vec<i32> allocated by `bfs`: frees $dist_h via __rust_dealloc
    (if (i64.ne (mem.read_i64 (local.get $frame) (i32.const 40)) (i64.const 0))
      (then (mem.free (local.get $dist_h))))
    (call $trace_mem_stats (mem.data $lbl_after_free) (i32.const 0) (i32.const 10))

    (local.set $ret (i32.add (i32.add (local.get $d0) (local.get $d3)) (local.get $d4)))
    (mem.free (local.get $frame))
    (local.get $ret)
  )
)
