(module
  (import "host" "trace_i32" (func $__host_trace_i32 (param handle i32 i32 i32)))
  (import "host" "trace_mem_stats" (func $__host_trace_mem_stats (param handle i32 i32)))
  (import "graph" "_RNvCsSB4ogwiMxM_5graph12sample_graph" (func $fn__RNvCsSB4ogwiMxM_5graph12sample_graph (param handle i32)))
  (import "bfs" "_RNvCs5TgNTMDzp6S_3bfs7run_bfs" (func $fn__RNvCs5TgNTMDzp6S_3bfs7run_bfs (param handle i32 handle i32 i64)))
  (data $g_alloc_e49a8dce3195009b64f9549143de050b "before")
  (data $g_alloc_73b34e28f213f5543525aef6a15ecdee "dist_0")
  (data $g_alloc_f3ab07307ced6dbf79d2b9916da9f84e "dist_3")
  (data $g_alloc_c76f16b34ea37ac53b9c80cde0856390 "dist_4")
  (data $g_alloc_89e2f04d8a8ff53d9abdd48cf42b18d0 "after_free")
  (func $fn_main (export "main") (result i32)
    (local $v__24_0 handle)
    (local $v__24_1 i32)
    (local $v__23 i64)
    (local $v_d0 i32)
    (local $v_d3 i32)
    (local $v_d4 i32)
    (local $v_self1.i.i.i.i.i i64)
    (local $__frame handle)
    (local $__t0 i32)
    (local.set $__frame (mem.frame_alloc (i32.const 64)))
    (block $__blk_8
      ;; start
      (call $__host_trace_mem_stats (mem.data $g_alloc_e49a8dce3195009b64f9549143de050b) (i32.const 0) (i32.const 6))
      (call $fn__RNvCsSB4ogwiMxM_5graph12sample_graph (local.get $__frame) (i32.const 24))
      (call $fn__RNvCs5TgNTMDzp6S_3bfs7run_bfs (local.get $__frame) (i32.const 0) (local.get $__frame) (i32.const 24) (i64.const 0))
      (local.set $v__24_0 (mem.read_handle (local.get $__frame) (i32.const 12)))
      (local.set $v__24_1 (mem.read_i32 (local.get $__frame) (i32.const 8)))
      (local.set $v__23 (mem.read_i64 (local.get $__frame) (i32.const 16)))
      (br_if $__blk_8 (i64.eqz (local.get $v__23)))
      (block $__blk_7
        ;; bb5
        (local.set $v_d0 (mem.read_i32 (local.get $v__24_0) (local.get $v__24_1)))
        (br_if $__blk_7 (i32.eqz (i64.gt_u (local.get $v__23) (i64.const 3))))
        (block $__blk_6
          ;; bb6
          (br_if $__blk_6 (i64.eq (local.get $v__23) (i64.const 4)))
          (block $__blk_5
            ;; bb7
            (local.set $v_d3 (mem.read_i32 (local.get $v__24_0) (i32.add (local.get $v__24_1) (i32.const 12))))
            (local.set $v_d4 (mem.read_i32 (local.get $v__24_0) (i32.add (local.get $v__24_1) (i32.const 16))))
            (call $__host_trace_i32 (mem.data $g_alloc_73b34e28f213f5543525aef6a15ecdee) (i32.const 0) (i32.const 6) (local.get $v_d0))
            (call $__host_trace_i32 (mem.data $g_alloc_f3ab07307ced6dbf79d2b9916da9f84e) (i32.const 0) (i32.const 6) (local.get $v_d3))
            (call $__host_trace_i32 (mem.data $g_alloc_c76f16b34ea37ac53b9c80cde0856390) (i32.const 0) (i32.const 6) (local.get $v_d4))
            (local.set $v_self1.i.i.i.i.i (mem.read_i64 (local.get $__frame) (i32.const 0)))
            (br_if $__blk_5 (i64.eqz (local.get $v_self1.i.i.i.i.i)))
            ;; bb2.i.i.i.i
            (if (i32.eqz (mem.is_null (local.get $v__24_0))) (then (mem.free (local.get $v__24_0))))
          )
          ;; _RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VeclEECsl8Gf1O6snxx_4main.exit
          (call $__host_trace_mem_stats (mem.data $g_alloc_89e2f04d8a8ff53d9abdd48cf42b18d0) (i32.const 0) (i32.const 10))
          (local.set $__t0 (i32.add (i32.add (local.get $v_d3) (local.get $v_d0)) (local.get $v_d4)))
          (mem.frame_free (local.get $__frame))
          (return (local.get $__t0))
        )
        ;; panic2
        (unreachable)
        (unreachable)
      )
      ;; panic1
      (unreachable)
      (unreachable)
    )
    ;; panic
    (unreachable)
    (unreachable)
  )
)
