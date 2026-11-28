(module
  (func $fn__RNvCs5TgNTMDzp6S_3bfs7run_bfs (export "_RNvCs5TgNTMDzp6S_3bfs7run_bfs") (param $v_dist_0 handle) (param $v_dist_1 i32) (param $v_g_0 handle) (param $v_g_1 i32) (param $v_src i64)
    (local $v_n i64)
    (local $v__33.0.i.i.i i64)
    (local $v_2_0 handle)
    (local $v_2_1 i32)
    (local $v_4 i64)
    (local $v__4.sroa.4.0.ph.i.i i64)
    (local $v__4.sroa.4.0.i.i i64)
    (local $v__4.sroa.10.0.i.i i64)
    (local $v_5_0 handle)
    (local $v_5_1 i32)
    (local $v_scevgep.i.i_1 i32)
    (local $v_ptr.sroa.0.0.lcssa20.i.i_0 handle)
    (local $v_ptr.sroa.0.0.lcssa20.i.i_1 i32)
    (local $v__33.0.i i64)
    (local $v_9_0 handle)
    (local $v_9_1 i32)
    (local $v_11 i64)
    (local $v__41.sroa.4.0.ph i64)
    (local $v__41.sroa.4.0 i64)
    (local $v__41.sroa.10.0 i64)
    (local $v_12_0 handle)
    (local $v_12_1 i32)
    (local $v__33.1 i64)
    (local $v__34.0_0 handle)
    (local $v__34.0_1 i32)
    (local $v__37.1 i64)
    (local $v__37.0_0 handle)
    (local $v__37.0_1 i32)
    (local $v__10 i64)
    (local $v__14.i1365_0 handle)
    (local $v__14.i1365_1 i32)
    (local $v__6158_0 handle)
    (local $v__6158_1 i32)
    (local $v_self1.i.i.i.i.i.pre i64)
    (local $v_self3.i.i.i.i.i_0 handle)
    (local $v_self3.i.i.i.i.i_1 i32)
    (local $v__1071 i64)
    (local $v__14.i1364_0 handle)
    (local $v__14.i1364_1 i32)
    (local $v__61_0 handle)
    (local $v__61_1 i32)
    (local $v_qh.sroa.0.041 i64)
    (local $v_u i64)
    (local $v_19 i64)
    (local $v_du i32)
    (local $v__17 i32)
    (local $v_start4 i64)
    (local $v__22 i64)
    (local $v__21 i32)
    (local $v_end i64)
    (local $v__79_1 i32)
    (local $v__75_1 i32)
    (local $v_22 i32)
    (local $v__1069 i64)
    (local $v__14.i1363_0 handle)
    (local $v__14.i1363_1 i32)
    (local $v_len.i10 i64)
    (local $v__6156_0 handle)
    (local $v__6156_1 i32)
    (local $v_iter.sroa.0.037_0 handle)
    (local $v_iter.sroa.0.037_1 i32)
    (local $v__92_0 handle)
    (local $v__92_1 i32)
    (local $v_v_u32 i32)
    (local $v_v i64)
    (local $v__30_1 i32)
    (local $v__29 i32)
    (local $v_self1.i11 i64)
    (local $v__14.i13.pre_0 handle)
    (local $v__14.i13.pre_1 i32)
    (local $v__14.i13_0 handle)
    (local $v__14.i13_1 i32)
    (local $v_24 i64)
    (local $v__1068 i64)
    (local $v__14.i1366_0 handle)
    (local $v__14.i1366_1 i32)
    (local $v_len.i1061 i64)
    (local $v__6159_0 handle)
    (local $v__6159_1 i32)
    (local $__frame handle)
    (local $__bb i32)
    (local $__t0 i64)
    (local $__t1 i32)
    (local $__t2 i32)
    (local $__t3 i64)
    (local $__t4 i32)
    (local.set $__frame (mem.alloc (i32.const 24)))
    (loop $__dispatch
      (block $__bb_37
      (block $__bb_36
      (block $__bb_35
      (block $__bb_34
      (block $__bb_33
      (block $__bb_32
      (block $__bb_31
      (block $__bb_30
      (block $__bb_29
      (block $__bb_28
      (block $__bb_27
      (block $__bb_26
      (block $__bb_25
      (block $__bb_24
      (block $__bb_23
      (block $__bb_22
      (block $__bb_21
      (block $__bb_20
      (block $__bb_19
      (block $__bb_18
      (block $__bb_17
      (block $__bb_16
      (block $__bb_15
      (block $__bb_14
      (block $__bb_13
      (block $__bb_12
      (block $__bb_11
      (block $__bb_10
      (block $__bb_9
      (block $__bb_8
      (block $__bb_7
      (block $__bb_6
      (block $__bb_5
      (block $__bb_4
      (block $__bb_3
      (block $__bb_2
      (block $__bb_1
      (block $__bb_0
        (br_table $__bb_0 $__bb_1 $__bb_2 $__bb_3 $__bb_4 $__bb_5 $__bb_6 $__bb_7 $__bb_8 $__bb_9 $__bb_10 $__bb_11 $__bb_12 $__bb_13 $__bb_14 $__bb_15 $__bb_16 $__bb_17 $__bb_18 $__bb_19 $__bb_20 $__bb_21 $__bb_22 $__bb_23 $__bb_24 $__bb_25 $__bb_26 $__bb_27 $__bb_28 $__bb_29 $__bb_30 $__bb_31 $__bb_32 $__bb_33 $__bb_34 $__bb_35 $__bb_36 $__bb_37 $__bb_0 (local.get $__bb))
      )
      ;; start
      (local.set $v_n (mem.read_i64 (local.get $v_g_0) (i32.add (local.get $v_g_1) (i32.const 32))))
      (local.set $v__33.0.i.i.i (i64.shl (local.get $v_n) (i64.const 2)))
      (if (i32.and (i32.or (i64.gt_u (local.get $v_n) (i64.const 4611686018427387903)) (i64.gt_u (local.get $v__33.0.i.i.i) (i64.const 9223372036854775804))) (i32.const 1))
        (then
          (local.set $v__4.sroa.4.0.ph.i.i (i64.const 0))
          (local.set $__bb (i32.const 4))
          (br $__dispatch))
        (else
          (local.set $__bb (i32.const 1))
          (br $__dispatch)))
      )
      ;; bb18.i.i.i
      (if (i64.eqz (local.get $v__33.0.i.i.i))
        (then
          (local.set $v__4.sroa.4.0.i.i (i64.const 0))
          (local.set $v__4.sroa.10.0.i.i (i64.const 4))
          (local.set $__bb (i32.const 5))
          (br $__dispatch))
        (else
          (local.set $__bb (i32.const 2))
          (br $__dispatch)))
      )
      ;; bb3.i.i.i
      (local.set $v_2_0 (mem.alloc (i32.wrap_i64 (local.get $v__33.0.i.i.i))))
      (local.set $v_2_1 (i32.const 0))
      (if (i32.and (mem.eq (local.get $v_2_0) (handle.null)) (i32.eq (local.get $v_2_1) (i32.const 0)))
        (then
          (local.set $v__4.sroa.4.0.ph.i.i (i64.const 4))
          (local.set $__bb (i32.const 4))
          (br $__dispatch))
        (else
          (local.set $__bb (i32.const 3))
          (br $__dispatch)))
      )
      ;; bb10.i.i.i
      (local.set $v_4 (i64.or (i64.shl (i64.extend_i32_u (handle.to_i32 (local.get $v_2_0))) (i64.const 32)) (i64.extend_i32_u (local.get $v_2_1))))
      (local.set $v__4.sroa.4.0.i.i (local.get $v_n))
      (local.set $v__4.sroa.10.0.i.i (local.get $v_4))
      (local.set $__bb (i32.const 5))
      (br $__dispatch)
      )
      ;; bb3.i.i
      (unreachable)
      (unreachable)
      )
      ;; _RNvMs_NtCseXacos5ZgoL_5alloc3vecINtB4_3VeclE7reserveCs5TgNTMDzp6S_3bfs.exit.i.i
      (local.set $__t0 (local.get $v__4.sroa.10.0.i.i))
      (local.set $v_5_0 (handle.from_i32 (i32.wrap_i64 (i64.shr_u (local.get $__t0) (i64.const 32)))))
      (local.set $v_5_1 (i32.wrap_i64 (local.get $__t0)))
      (if (i64.gt_u (local.get $v_n) (i64.const 1))
        (then
          (local.set $__bb (i32.const 6))
          (br $__dispatch))
        (else
          (local.set $__bb (i32.const 7))
          (br $__dispatch)))
      )
      ;; bb14.thread.i.i
      (local.set $__t1 (i32.wrap_i64 (i64.add (local.get $v__33.0.i.i.i) (i64.const -4))))
      (if (local.get $__t1) (then (mem.fill (local.get $v_5_0) (local.get $v_5_1) (i32.const -1) (local.get $__t1))))
      (local.set $v_scevgep.i.i_1 (i32.add (i32.add (local.get $v_5_1) (i32.wrap_i64 (local.get $v__33.0.i.i.i))) (i32.const -4)))
      (local.set $v_ptr.sroa.0.0.lcssa20.i.i_0 (local.get $v_5_0))
      (local.set $v_ptr.sroa.0.0.lcssa20.i.i_1 (local.get $v_scevgep.i.i_1))
      (local.set $__bb (i32.const 8))
      (br $__dispatch)
      )
      ;; bb14.i.i
      (if (i64.eqz (local.get $v_n))
        (then
          (local.set $__bb (i32.const 9))
          (br $__dispatch))
        (else
          (local.set $v_ptr.sroa.0.0.lcssa20.i.i_0 (local.get $v_5_0))
          (local.set $v_ptr.sroa.0.0.lcssa20.i.i_1 (local.get $v_5_1))
          (local.set $__bb (i32.const 8))
          (br $__dispatch)))
      )
      ;; bb4.i.i
      (mem.write_i32 (local.get $v_ptr.sroa.0.0.lcssa20.i.i_0) (local.get $v_ptr.sroa.0.0.lcssa20.i.i_1) (i32.const -1))
      (local.set $__bb (i32.const 9))
      (br $__dispatch)
      )
      ;; _RINvXs_NtNtCseXacos5ZgoL_5alloc3vec14spec_from_elemlNtB5_12SpecFromElem9from_elemNtNtB9_5alloc6GlobalECs5TgNTMDzp6S_3bfs.exit
      (mem.write_i64 (local.get $v_dist_0) (local.get $v_dist_1) (local.get $v__4.sroa.4.0.i.i))
      (local.set $__t2 (i32.add (local.get $v_dist_1) (i32.const 8)))
      (mem.write_i32 (local.get $v_dist_0) (local.get $__t2) (local.get $v_5_1))
      (mem.write_handle (local.get $v_dist_0) (i32.add (local.get $__t2) (i32.const 4)) (local.get $v_5_0))
      (mem.write_i64 (local.get $v_dist_0) (i32.add (local.get $v_dist_1) (i32.const 16)) (local.get $v_n))
      (local.set $v__33.0.i (i64.shl (local.get $v_n) (i64.const 3)))
      (if (i32.and (i32.or (i64.gt_u (local.get $v_n) (i64.const 2305843009213693951)) (i64.gt_u (local.get $v__33.0.i) (i64.const 9223372036854775800))) (i32.const 1))
        (then
          (local.set $v__41.sroa.4.0.ph (i64.const 0))
          (local.set $__bb (i32.const 13))
          (br $__dispatch))
        (else
          (local.set $__bb (i32.const 10))
          (br $__dispatch)))
      )
      ;; bb18.i
      (if (i64.eqz (local.get $v__33.0.i))
        (then
          (local.set $v__41.sroa.4.0 (i64.const 0))
          (local.set $v__41.sroa.10.0 (i64.const 8))
          (local.set $__bb (i32.const 14))
          (br $__dispatch))
        (else
          (local.set $__bb (i32.const 11))
          (br $__dispatch)))
      )
      ;; bb3.i
      (local.set $v_9_0 (mem.alloc (i32.wrap_i64 (local.get $v__33.0.i))))
      (local.set $v_9_1 (i32.const 0))
      (if (i32.and (mem.eq (local.get $v_9_0) (handle.null)) (i32.eq (local.get $v_9_1) (i32.const 0)))
        (then
          (local.set $v__41.sroa.4.0.ph (i64.const 8))
          (local.set $__bb (i32.const 13))
          (br $__dispatch))
        (else
          (local.set $__bb (i32.const 12))
          (br $__dispatch)))
      )
      ;; bb10.i
      (local.set $v_11 (i64.or (i64.shl (i64.extend_i32_u (handle.to_i32 (local.get $v_9_0))) (i64.const 32)) (i64.extend_i32_u (local.get $v_9_1))))
      (local.set $v__41.sroa.4.0 (local.get $v_n))
      (local.set $v__41.sroa.10.0 (local.get $v_11))
      (local.set $__bb (i32.const 14))
      (br $__dispatch)
      )
      ;; bb14
      (unreachable)
      (unreachable)
      )
      ;; bb15
      (local.set $__t3 (local.get $v__41.sroa.10.0))
      (local.set $v_12_0 (handle.from_i32 (i32.wrap_i64 (i64.shr_u (local.get $__t3) (i64.const 32)))))
      (local.set $v_12_1 (i32.wrap_i64 (local.get $__t3)))
      (mem.write_i64 (local.get $__frame) (i32.const 0) (local.get $v__41.sroa.4.0))
      (mem.write_i32 (local.get $__frame) (i32.const 8) (local.get $v_12_1))
      (mem.write_handle (local.get $__frame) (i32.const 12) (local.get $v_12_0))
      (if (i64.lt_u (local.get $v_src) (local.get $v_n))
        (then
          (local.set $__bb (i32.const 15))
          (br $__dispatch))
        (else
          (local.set $__bb (i32.const 16))
          (br $__dispatch)))
      )
      ;; bb18.lr.ph
      (mem.write_i32 (local.get $v_5_0) (i32.add (local.get $v_5_1) (i32.mul (i32.wrap_i64 (local.get $v_src)) (i32.const 4))) (i32.const 0))
      (mem.write_i64 (local.get $v_12_0) (local.get $v_12_1) (local.get $v_src))
      (mem.write_i64 (local.get $__frame) (i32.const 16) (i64.const 1))
      (local.set $v__33.1 (mem.read_i64 (local.get $v_g_0) (i32.add (local.get $v_g_1) (i32.const 8))))
      (local.set $v__34.0_0 (mem.read_handle (local.get $v_g_0) (i32.add (local.get $v_g_1) (i32.const 4))))
      (local.set $v__34.0_1 (mem.read_i32 (local.get $v_g_0) (local.get $v_g_1)))
      (local.set $v__37.1 (mem.read_i64 (local.get $v_g_0) (i32.add (local.get $v_g_1) (i32.const 24))))
      (local.set $__t4 (i32.add (local.get $v_g_1) (i32.const 16)))
      (local.set $v__37.0_0 (mem.read_handle (local.get $v_g_0) (i32.add (local.get $__t4) (i32.const 4))))
      (local.set $v__37.0_1 (mem.read_i32 (local.get $v_g_0) (local.get $__t4)))
      (local.set $v__1071 (i64.const 1))
      (local.set $v__14.i1364_0 (local.get $v_12_0))
      (local.set $v__14.i1364_1 (local.get $v_12_1))
      (local.set $v__61_0 (local.get $v_12_0))
      (local.set $v__61_1 (local.get $v_12_1))
      (local.set $v_qh.sroa.0.041 (i64.const 0))
      (local.set $__bb (i32.const 21))
      (br $__dispatch)
      )
      ;; panic
      (unreachable)
      (unreachable)
      )
      ;; bb1.loopexit
      (if (i64.lt_u (local.get $v_19) (local.get $v__10))
        (then
          (local.set $v__1071 (local.get $v__10))
          (local.set $v__14.i1364_0 (local.get $v__14.i1365_0))
          (local.set $v__14.i1364_1 (local.get $v__14.i1365_1))
          (local.set $v__61_0 (local.get $v__6158_0))
          (local.set $v__61_1 (local.get $v__6158_1))
          (local.set $v_qh.sroa.0.041 (local.get $v_19))
          (local.set $__bb (i32.const 21))
          (br $__dispatch))
        (else
          (local.set $__bb (i32.const 18))
          (br $__dispatch)))
      )
      ;; bb10
      (local.set $v_self1.i.i.i.i.i.pre (mem.read_i64 (local.get $__frame) (i32.const 0)))
      (if (i64.eqz (local.get $v_self1.i.i.i.i.i.pre))
        (then
          (local.set $__bb (i32.const 20))
          (br $__dispatch))
        (else
          (local.set $__bb (i32.const 19))
          (br $__dispatch)))
      )
      ;; bb2.i.i.i.i
      (local.set $v_self3.i.i.i.i.i_0 (mem.read_handle (local.get $__frame) (i32.const 12)))
      (local.set $v_self3.i.i.i.i.i_1 (mem.read_i32 (local.get $__frame) (i32.const 8)))
      (if (i32.eqz (mem.is_null (local.get $v_self3.i.i.i.i.i_0))) (then (mem.free (local.get $v_self3.i.i.i.i.i_0))))
      (local.set $__bb (i32.const 20))
      (br $__dispatch)
      )
      ;; _RINvNtCscp9wYLKclqE_4core3ptr9drop_glueINtNtCseXacos5ZgoL_5alloc3vec3VecjEECs5TgNTMDzp6S_3bfs.exit
      (mem.free (local.get $__frame))
      (return)
      )
      ;; bb18
      (local.set $v_u (mem.read_i64 (local.get $v__61_0) (i32.add (local.get $v__61_1) (i32.mul (i32.wrap_i64 (local.get $v_qh.sroa.0.041)) (i32.const 8)))))
      (local.set $v_19 (i64.add (local.get $v_qh.sroa.0.041) (i64.const 1)))
      (if (i64.lt_u (local.get $v_u) (local.get $v_n))
        (then
          (local.set $__bb (i32.const 22))
          (br $__dispatch))
        (else
          (local.set $__bb (i32.const 23))
          (br $__dispatch)))
      )
      ;; bb19
      (local.set $v_du (mem.read_i32 (local.get $v_5_0) (i32.add (local.get $v_5_1) (i32.mul (i32.wrap_i64 (local.get $v_u)) (i32.const 4)))))
      (if (i64.lt_u (local.get $v_u) (local.get $v__33.1))
        (then
          (local.set $__bb (i32.const 24))
          (br $__dispatch))
        (else
          (local.set $__bb (i32.const 25))
          (br $__dispatch)))
      )
      ;; panic2
      (unreachable)
      (unreachable)
      )
      ;; bb3
      (local.set $v__17 (mem.read_i32 (local.get $v__34.0_0) (i32.add (local.get $v__34.0_1) (i32.mul (i32.wrap_i64 (local.get $v_u)) (i32.const 4)))))
      (local.set $v_start4 (i64.extend_i32_u (local.get $v__17)))
      (local.set $v__22 (i64.add (local.get $v_u) (i64.const 1)))
      (if (i64.lt_u (local.get $v__22) (local.get $v__33.1))
        (then
          (local.set $__bb (i32.const 26))
          (br $__dispatch))
        (else
          (local.set $__bb (i32.const 27))
          (br $__dispatch)))
      )
      ;; panic3
      (unreachable)
      (unreachable)
      )
      ;; bb4
      (local.set $v__21 (mem.read_i32 (local.get $v__34.0_0) (i32.add (local.get $v__34.0_1) (i32.mul (i32.wrap_i64 (local.get $v__22)) (i32.const 4)))))
      (local.set $v_end (i64.extend_i32_u (local.get $v__21)))
      (if (i32.and (i32.or (i32.lt_u (local.get $v__21) (local.get $v__17)) (i64.lt_u (local.get $v__37.1) (local.get $v_end))) (i32.const 1))
        (then
          (local.set $__bb (i32.const 30))
          (br $__dispatch))
        (else
          (local.set $__bb (i32.const 28))
          (br $__dispatch)))
      )
      ;; panic5
      (unreachable)
      (unreachable)
      )
      ;; bb20
      (local.set $v__79_1 (i32.add (local.get $v__37.0_1) (i32.mul (i32.wrap_i64 (local.get $v_end)) (i32.const 4))))
      (if (i32.eq (local.get $v__17) (local.get $v__21))
        (then
          (local.set $v__10 (local.get $v__1071))
          (local.set $v__14.i1365_0 (local.get $v__14.i1364_0))
          (local.set $v__14.i1365_1 (local.get $v__14.i1364_1))
          (local.set $v__6158_0 (local.get $v__61_0))
          (local.set $v__6158_1 (local.get $v__61_1))
          (local.set $__bb (i32.const 17))
          (br $__dispatch))
        (else
          (local.set $__bb (i32.const 29))
          (br $__dispatch)))
      )
      ;; bb26.lr.ph
      (local.set $v__75_1 (i32.add (local.get $v__37.0_1) (i32.mul (i32.wrap_i64 (local.get $v_start4)) (i32.const 4))))
      (local.set $v_22 (i32.add (local.get $v_du) (i32.const 1)))
      (local.set $v__1069 (local.get $v__1071))
      (local.set $v__14.i1363_0 (local.get $v__14.i1364_0))
      (local.set $v__14.i1363_1 (local.get $v__14.i1364_1))
      (local.set $v_len.i10 (local.get $v__1071))
      (local.set $v__6156_0 (local.get $v__61_0))
      (local.set $v__6156_1 (local.get $v__61_1))
      (local.set $v_iter.sroa.0.037_0 (local.get $v__37.0_0))
      (local.set $v_iter.sroa.0.037_1 (local.get $v__75_1))
      (local.set $__bb (i32.const 31))
      (br $__dispatch)
      )
      ;; bb22
      (unreachable)
      (unreachable)
      )
      ;; bb26
      (local.set $v__92_0 (local.get $v_iter.sroa.0.037_0))
      (local.set $v__92_1 (i32.add (local.get $v_iter.sroa.0.037_1) (i32.const 4)))
      (local.set $v_v_u32 (mem.read_i32 (local.get $v_iter.sroa.0.037_0) (local.get $v_iter.sroa.0.037_1)))
      (local.set $v_v (i64.extend_i32_u (local.get $v_v_u32)))
      (if (i64.gt_u (local.get $v_n) (local.get $v_v))
        (then
          (local.set $__bb (i32.const 32))
          (br $__dispatch))
        (else
          (local.set $__bb (i32.const 33))
          (br $__dispatch)))
      )
      ;; bb27
      (local.set $v__30_1 (i32.add (local.get $v_5_1) (i32.mul (i32.wrap_i64 (local.get $v_v)) (i32.const 4))))
      (local.set $v__29 (mem.read_i32 (local.get $v_5_0) (local.get $v__30_1)))
      (if (i32.eq (local.get $v__29) (i32.const -1))
        (then
          (local.set $__bb (i32.const 34))
          (br $__dispatch))
        (else
          (local.set $v__1068 (local.get $v__1069))
          (local.set $v__14.i1366_0 (local.get $v__14.i1363_0))
          (local.set $v__14.i1366_1 (local.get $v__14.i1363_1))
          (local.set $v_len.i1061 (local.get $v_len.i10))
          (local.set $v__6159_0 (local.get $v__6156_0))
          (local.set $v__6159_1 (local.get $v__6156_1))
          (local.set $__bb (i32.const 37))
          (br $__dispatch)))
      )
      ;; panic6
      (unreachable)
      (unreachable)
      )
      ;; bb28
      (mem.write_i32 (local.get $v_5_0) (local.get $v__30_1) (local.get $v_22))
      (local.set $v_self1.i11 (mem.read_i64 (local.get $__frame) (i32.const 0)))
      (if (i64.eq (local.get $v_len.i10) (local.get $v_self1.i11))
        (then
          (local.set $__bb (i32.const 35))
          (br $__dispatch))
        (else
          (local.set $v__14.i13_0 (local.get $v__14.i1363_0))
          (local.set $v__14.i13_1 (local.get $v__14.i1363_1))
          (local.set $__bb (i32.const 36))
          (br $__dispatch)))
      )
      ;; bb1.i15
      (call $fn__RNvMs7_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVecjE8grow_oneCs5TgNTMDzp6S_3bfs (local.get $__frame) (i32.const 0))
      (local.set $v__14.i13.pre_0 (mem.read_handle (local.get $__frame) (i32.const 12)))
      (local.set $v__14.i13.pre_1 (mem.read_i32 (local.get $__frame) (i32.const 8)))
      (local.set $v__14.i13_0 (local.get $v__14.i13.pre_0))
      (local.set $v__14.i13_1 (local.get $v__14.i13.pre_1))
      (local.set $__bb (i32.const 36))
      (br $__dispatch)
      )
      ;; _RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VecjE8push_mutCs5TgNTMDzp6S_3bfs.exit16
      (mem.write_i64 (local.get $v__14.i13_0) (i32.add (local.get $v__14.i13_1) (i32.mul (i32.wrap_i64 (local.get $v_len.i10)) (i32.const 8))) (local.get $v_v))
      (local.set $v_24 (i64.add (local.get $v_len.i10) (i64.const 1)))
      (mem.write_i64 (local.get $__frame) (i32.const 16) (local.get $v_24))
      (local.set $v__1068 (local.get $v_24))
      (local.set $v__14.i1366_0 (local.get $v__14.i13_0))
      (local.set $v__14.i1366_1 (local.get $v__14.i13_1))
      (local.set $v_len.i1061 (local.get $v_24))
      (local.set $v__6159_0 (local.get $v__14.i13_0))
      (local.set $v__6159_1 (local.get $v__14.i13_1))
      (local.set $__bb (i32.const 37))
      (br $__dispatch)
      )
      ;; bb9
      (if (i32.and (mem.eq (local.get $v__92_0) (local.get $v__37.0_0)) (i32.eq (local.get $v__92_1) (local.get $v__79_1)))
        (then
          (local.set $v__10 (local.get $v__1068))
          (local.set $v__14.i1365_0 (local.get $v__14.i1366_0))
          (local.set $v__14.i1365_1 (local.get $v__14.i1366_1))
          (local.set $v__6158_0 (local.get $v__6159_0))
          (local.set $v__6158_1 (local.get $v__6159_1))
          (local.set $__bb (i32.const 17))
          (br $__dispatch))
        (else
          (local.set $v__1069 (local.get $v__1068))
          (local.set $v__14.i1363_0 (local.get $v__14.i1366_0))
          (local.set $v__14.i1363_1 (local.get $v__14.i1366_1))
          (local.set $v_len.i10 (local.get $v_len.i1061))
          (local.set $v__6156_0 (local.get $v__6159_0))
          (local.set $v__6156_1 (local.get $v__6159_1))
          (local.set $v_iter.sroa.0.037_0 (local.get $v__92_0))
          (local.set $v_iter.sroa.0.037_1 (local.get $v__92_1))
          (local.set $__bb (i32.const 31))
          (br $__dispatch)))
    )
    (unreachable)
  )
  (func $fn__RNvMs7_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVecjE8grow_oneCs5TgNTMDzp6S_3bfs (export "_RNvMs7_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVecjE8grow_oneCs5TgNTMDzp6S_3bfs") (param $v_self_0 handle) (param $v_self_1 i32)
    (local $v_self1 i64)
    (local $v_0 i64)
    (local $v__37.i i64)
    (local $v_e.0.i i64)
    (local $v_e.1.i i64)
    (local $v_v.0.i_0 handle)
    (local $v_v.0.i_1 i32)
    (local $__frame handle)
    (local $__t0 i64)
    (local $__t1 i64)
    (local $__t2 i32)
    (local.set $__frame (mem.alloc (i32.const 24)))
    (block $__blk_2
      ;; start
      (local.set $v_self1 (mem.read_i64 (local.get $v_self_0) (local.get $v_self_1)))
      (local.set $__t0 (i64.shl (local.get $v_self1) (i64.const 1)))
      (local.set $__t1 (i64.const 4))
      (local.set $v_0 (select (local.get $__t0) (local.get $__t1) (i64.gt_u (local.get $__t0) (local.get $__t1))))
      (call $fn__RNvMs8_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner11finish_growCs5TgNTMDzp6S_3bfs (local.get $__frame) (i32.const 0) (local.get $v_self_0) (local.get $v_self_1) (local.get $v_0) (i64.const 8) (i64.const 8))
      (local.set $v__37.i (mem.read_i64 (local.get $__frame) (i32.const 0)))
      (br_if $__blk_2 (i32.and (i32.wrap_i64 (local.get $v__37.i)) (i32.const 1)))
      ;; bb3
      (local.set $v_v.0.i_0 (mem.read_handle (local.get $__frame) (i32.const 12)))
      (local.set $v_v.0.i_1 (mem.read_i32 (local.get $__frame) (i32.const 8)))
      (local.set $__t2 (i32.add (local.get $v_self_1) (i32.const 8)))
      (mem.write_i32 (local.get $v_self_0) (local.get $__t2) (local.get $v_v.0.i_1))
      (mem.write_handle (local.get $v_self_0) (i32.add (local.get $__t2) (i32.const 4)) (local.get $v_v.0.i_0))
      (mem.write_i64 (local.get $v_self_0) (local.get $v_self_1) (local.get $v_0))
      (mem.free (local.get $__frame))
      (return)
    )
    ;; bb18.i
    (local.set $v_e.0.i (mem.read_i64 (local.get $__frame) (i32.const 8)))
    (local.set $v_e.1.i (mem.read_i64 (local.get $__frame) (i32.const 16)))
    (unreachable)
    (unreachable)
  )
  (func $fn__RNvMs8_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner11finish_growCs5TgNTMDzp6S_3bfs (param $v__0_0 handle) (param $v__0_1 i32) (param $v_self_0 handle) (param $v_self_1 i32) (param $v_cap i64) (param $v_elem_layout.0 i64) (param $v_elem_layout.1 i64)
    (local $v_0_0 i64)
    (local $v_0_1 i32)
    (local $v_self1.i i64)
    (local $v_alloc_size.i i64)
    (local $v_self3.i_0 handle)
    (local $v_self3.i_1 i32)
    (local $v_raw_ptr.i.i_0 handle)
    (local $v_raw_ptr.i.i_1 i32)
    (local $v_self3.i.i_0 handle)
    (local $v_self3.i.i_1 i32)
    (local $v_4_0 handle)
    (local $v_4_1 i32)
    (local $v_raw_ptr.i.i.pn_0 handle)
    (local $v_raw_ptr.i.i.pn_1 i32)
    (local $v_raw_ptr.i.i.pn21_0 handle)
    (local $v_raw_ptr.i.i.pn21_1 i32)
    (local $v_.sink23 i64)
    (local $v__32.0.sink i64)
    (local $v_.sink i64)
    (local $__t0 i64)
    (local $__t1 i64)
    (local $__t2 i32)
    (local $__t3 i64)
    (local $__t4 i32)
    (block $__blk_9
      ;; start
      (local.set $__t0 (local.get $v_elem_layout.1))
      (local.set $__t1 (local.get $v_cap))
      (local.set $v_0_0 (i64.mul (local.get $__t0) (local.get $__t1)))
      (if (i64.eqz (local.get $__t0))
        (then (local.set $v_0_1 (i32.const 0)))
        (else (local.set $v_0_1 (i64.ne (i64.div_u (local.get $v_0_0) (local.get $__t0)) (local.get $__t1)))))
      (if (select (i32.const 1) (i64.gt_u (local.get $v_0_0) (i64.sub (i64.const -9223372036854775808) (local.get $v_elem_layout.0))) (local.get $v_0_1)) (then
        (local.set $v_.sink23 (i64.const 8))
        (local.set $v__32.0.sink (i64.const 0))
        (local.set $v_.sink (i64.const 1))
        (br $__blk_9)
      ))
      (block $__blk_8
        (block $__blk_7
          (block $__blk_5
            (block $__blk_3
              ;; bb12
              (local.set $v_self1.i (mem.read_i64 (local.get $v_self_0) (local.get $v_self_1)))
              (br_if $__blk_3 (i64.eqz (local.get $v_self1.i)))
              ;; bb3
              (local.set $v_alloc_size.i (i64.mul (local.get $v_self1.i) (local.get $v_elem_layout.1)))
              (local.set $__t2 (i32.add (local.get $v_self_1) (i32.const 8)))
              (local.set $v_self3.i_0 (mem.read_handle (local.get $v_self_0) (i32.add (local.get $__t2) (i32.const 4))))
              (local.set $v_self3.i_1 (mem.read_i32 (local.get $v_self_0) (local.get $__t2)))
              (if (mem.is_null (local.get $v_self3.i_0))
                (then (local.set $v_raw_ptr.i.i_0 (mem.alloc (i32.wrap_i64 (local.get $v_0_0)))))
                (else (local.set $v_raw_ptr.i.i_0 (mem.realloc (local.get $v_self3.i_0) (i32.wrap_i64 (local.get $v_0_0))))))
              (local.set $v_raw_ptr.i.i_1 (i32.const 0))
              (local.set $v_raw_ptr.i.i.pn_0 (local.get $v_raw_ptr.i.i_0))
              (local.set $v_raw_ptr.i.i.pn_1 (local.get $v_raw_ptr.i.i_1))
              (br $__blk_5)
            )
            ;; bb5
            (br_if $__blk_7 (i64.eqz (local.get $v_0_0)))
            ;; bb1.i.i11
            (local.set $v_4_0 (mem.alloc (i32.wrap_i64 (local.get $v_0_0))))
            (local.set $v_4_1 (i32.const 0))
            (local.set $v_raw_ptr.i.i.pn_0 (local.get $v_4_0))
            (local.set $v_raw_ptr.i.i.pn_1 (local.get $v_4_1))
          )
          ;; bb7
          (if (i32.eqz (i32.and (mem.eq (local.get $v_raw_ptr.i.i.pn_0) (handle.null)) (i32.eq (local.get $v_raw_ptr.i.i.pn_1) (i32.const 0)))) (then
            (local.set $v_raw_ptr.i.i.pn21_0 (local.get $v_raw_ptr.i.i.pn_0))
            (local.set $v_raw_ptr.i.i.pn21_1 (local.get $v_raw_ptr.i.i.pn_1))
            (br $__blk_8)
          ))
          ;; bb18
          (mem.write_i64 (local.get $v__0_0) (i32.add (local.get $v__0_1) (i32.const 8)) (local.get $v_elem_layout.0))
          (local.set $v_.sink23 (i64.const 16))
          (local.set $v__32.0.sink (local.get $v_0_0))
          (local.set $v_.sink (i64.const 1))
          (br $__blk_9)
        )
        ;; bb7.thread
        (local.set $__t3 (local.get $v_elem_layout.0))
        (local.set $v_self3.i.i_0 (handle.from_i32 (i32.wrap_i64 (i64.shr_u (local.get $__t3) (i64.const 32)))))
        (local.set $v_self3.i.i_1 (i32.wrap_i64 (local.get $__t3)))
        (local.set $v_raw_ptr.i.i.pn21_0 (local.get $v_self3.i.i_0))
        (local.set $v_raw_ptr.i.i.pn21_1 (local.get $v_self3.i.i_1))
      )
      ;; bb19
      (local.set $__t4 (i32.add (local.get $v__0_1) (i32.const 8)))
      (mem.write_i32 (local.get $v__0_0) (local.get $__t4) (local.get $v_raw_ptr.i.i.pn21_1))
      (mem.write_handle (local.get $v__0_0) (i32.add (local.get $__t4) (i32.const 4)) (local.get $v_raw_ptr.i.i.pn21_0))
      (local.set $v_.sink23 (i64.const 16))
      (local.set $v__32.0.sink (local.get $v_0_0))
      (local.set $v_.sink (i64.const 0))
    )
    ;; bb8
    (mem.write_i64 (local.get $v__0_0) (i32.add (local.get $v__0_1) (i32.wrap_i64 (local.get $v_.sink23))) (local.get $v__32.0.sink))
    (mem.write_i64 (local.get $v__0_0) (local.get $v__0_1) (local.get $v_.sink))
    (return)
  )
)
