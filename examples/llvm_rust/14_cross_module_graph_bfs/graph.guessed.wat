;; Hand-lowered Optrich WAT from real rustc LLVM IR: 14_cross_module_graph_bfs/graph.ll
;; GraphView (24 bytes): num_nodes@+0, offsets ptr [off@+8, h@+12], edges ptr [off@+16, h@+20]
(module
  (data $OFFSETS "\00\00\00\00\02\00\00\00\03\00\00\00\05\00\00\00\06\00\00\00\06\00\00\00")
  (data $EDGES   "\01\00\00\00\02\00\00\00\03\00\00\00\03\00\00\00\04\00\00\00\04\00\00\00")

  (func (export "get_sample_graph") (param $out_h handle) (param $out_off i32)
    (mem.write_i32    (local.get $out_h) (local.get $out_off)                         (i32.const 5))
    (mem.write_i32    (local.get $out_h) (i32.add (local.get $out_off) (i32.const 8)) (i32.const 0))
    (mem.write_handle (local.get $out_h) (i32.add (local.get $out_off) (i32.const 12)) (mem.data $OFFSETS))
    (mem.write_i32    (local.get $out_h) (i32.add (local.get $out_off) (i32.const 16)) (i32.const 0))
    (mem.write_handle (local.get $out_h) (i32.add (local.get $out_off) (i32.const 20)) (mem.data $EDGES))
  )
)
