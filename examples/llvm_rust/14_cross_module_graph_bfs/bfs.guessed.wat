;; Hand-lowered Optrich WAT from real idiomatic rustc LLVM IR: 14_cross_module_graph_bfs/bfs.ll
;; bfs::run_bfs(sret([24 x i8]) %dist: Vec<i32>, g: &GraphView, src: usize)
(module
  (func (export "_RNvCs5TgNTMDzp6S_3bfs7run_bfs")
    (param $sret_h handle) (param $sret_off i32)
    (param $g_h handle)    (param $g_off i32)
    (param $src i64)
    (local $n i32) (local $n64 i64)
    (local $dist_h handle) (local $q_h handle)
    (local $offs_off i32)  (local $offs_h handle)
    (local $edgs_off i32)  (local $edgs_h handle)
    (local $i i32) (local $qh i32) (local $qt i32)
    (local $u i32) (local $du i32) (local $start i32) (local $end i32) (local $e i32) (local $v i32)

    (local.set $n64      (mem.read_i64    (local.get $g_h) (local.get $g_off)))
    (local.set $n        (i32.wrap_i64 (local.get $n64)))
    (local.set $offs_off (mem.read_i32    (local.get $g_h) (i32.add (local.get $g_off) (i32.const 8))))
    (local.set $offs_h   (mem.read_handle (local.get $g_h) (i32.add (local.get $g_off) (i32.const 12))))
    (local.set $edgs_off (mem.read_i32    (local.get $g_h) (i32.add (local.get $g_off) (i32.const 24))))
    (local.set $edgs_h   (mem.read_handle (local.get $g_h) (i32.add (local.get $g_off) (i32.const 28))))

    (local.set $dist_h (mem.alloc (i32.shl (local.get $n) (i32.const 2))))
    (local.set $q_h    (mem.alloc (i32.shl (local.get $n) (i32.const 2))))
    (block $init_done
      (loop $init_lp
        (br_if $init_done (i32.ge_u (local.get $i) (local.get $n)))
        (mem.write_i32 (local.get $dist_h) (i32.shl (local.get $i) (i32.const 2)) (i32.const -1))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $init_lp)
      )
    )
    (mem.write_i32 (local.get $dist_h) (i32.shl (i32.wrap_i64 (local.get $src)) (i32.const 2)) (i32.const 0))
    (mem.write_i32 (local.get $q_h)    (i32.const 0) (i32.wrap_i64 (local.get $src)))
    (local.set $qh (i32.const 0))
    (local.set $qt (i32.const 1))

    (block $bfs_done
      (loop $bfs_lp
        (br_if $bfs_done (i32.ge_u (local.get $qh) (local.get $qt)))
        (local.set $u  (mem.read_i32 (local.get $q_h) (i32.shl (local.get $qh) (i32.const 2))))
        (local.set $qh (i32.add (local.get $qh) (i32.const 1)))
        (local.set $du (mem.read_i32 (local.get $dist_h) (i32.shl (local.get $u) (i32.const 2))))
        (local.set $start (mem.read_i32 (local.get $offs_h) (i32.add (local.get $offs_off) (i32.shl (local.get $u) (i32.const 2)))))
        (local.set $end   (mem.read_i32 (local.get $offs_h) (i32.add (local.get $offs_off) (i32.shl (i32.add (local.get $u) (i32.const 1)) (i32.const 2)))))
        (local.set $e (local.get $start))
        (block $edge_done
          (loop $edge_lp
            (br_if $edge_done (i32.ge_u (local.get $e) (local.get $end)))
            (local.set $v (mem.read_i32 (local.get $edgs_h) (i32.add (local.get $edgs_off) (i32.shl (local.get $e) (i32.const 2)))))
            (if (i32.eq (mem.read_i32 (local.get $dist_h) (i32.shl (local.get $v) (i32.const 2))) (i32.const -1))
              (then
                (mem.write_i32 (local.get $dist_h) (i32.shl (local.get $v) (i32.const 2)) (i32.add (local.get $du) (i32.const 1)))
                (mem.write_i32 (local.get $q_h)    (i32.shl (local.get $qt) (i32.const 2)) (local.get $v))
                (local.set $qt (i32.add (local.get $qt) (i32.const 1)))))
            (local.set $e (i32.add (local.get $e) (i32.const 1)))
            (br $edge_lp)
          )
        )
        (br $bfs_lp)
      )
    )
    (mem.free (local.get $q_h))
    ;; Return owned Vec<i32> via sret: cap@+0, ptr(off@+8, h@+12), len@+16
    (mem.write_i64    (local.get $sret_h) (local.get $sret_off)                         (local.get $n64))
    (mem.write_i32    (local.get $sret_h) (i32.add (local.get $sret_off) (i32.const 8))  (i32.const 0))
    (mem.write_handle (local.get $sret_h) (i32.add (local.get $sret_off) (i32.const 12)) (local.get $dist_h))
    (mem.write_i64    (local.get $sret_h) (i32.add (local.get $sret_off) (i32.const 16)) (local.get $n64))
  )
)
