;; Hand-lowered Optrich WAT from real idiomatic rustc LLVM IR: 14_cross_module_graph_bfs/graph.ll
;; GraphView (40 bytes): num_nodes i64 @+0, offsets &[u32] (ptr@+8, len@+16), edges &[u32] (ptr@+24, len@+32)
(module
  (data $OFFSETS "\00\00\00\00\02\00\00\00\03\00\00\00\05\00\00\00\06\00\00\00\06\00\00\00")
  (data $EDGES   "\01\00\00\00\02\00\00\00\03\00\00\00\03\00\00\00\04\00\00\00\04\00\00\00")

  ;; graph::sample_graph(sret([40 x i8]))
  (func (export "_RNvCsSB4ogwiMxM_5graph12sample_graph") (param $sret_h handle) (param $sret_off i32)
    (mem.write_i64    (local.get $sret_h) (local.get $sret_off)                         (i64.const 5))
    (mem.write_i32    (local.get $sret_h) (i32.add (local.get $sret_off) (i32.const 8))  (i32.const 0))
    (mem.write_handle (local.get $sret_h) (i32.add (local.get $sret_off) (i32.const 12)) (mem.data $OFFSETS))
    (mem.write_i64    (local.get $sret_h) (i32.add (local.get $sret_off) (i32.const 16)) (i64.const 6))
    (mem.write_i32    (local.get $sret_h) (i32.add (local.get $sret_off) (i32.const 24)) (i32.const 0))
    (mem.write_handle (local.get $sret_h) (i32.add (local.get $sret_off) (i32.const 28)) (mem.data $EDGES))
    (mem.write_i64    (local.get $sret_h) (i32.add (local.get $sret_off) (i32.const 32)) (i64.const 6))
  )
)
