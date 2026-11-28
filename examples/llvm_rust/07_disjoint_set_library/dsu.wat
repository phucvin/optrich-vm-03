(module
  (func $fn__RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu10components (export "_RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu10components") (param $v_self_0 handle) (param $v_self_1 i32) (result i32)
    (local $v__0 i32)
    (local.set $v__0 (mem.read_i32 (local.get $v_self_0) (i32.add (local.get $v_self_1) (i32.const 48))))
    (return (local.get $v__0))
  )
  (func $fn__RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu11union_batch (export "_RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu11union_batch") (param $v_self_0 handle) (param $v_self_1 i32) (param $v_edges.0_0 handle) (param $v_edges.0_1 i32) (param $v_edges.1 i64) (result i64)
    (local $v__14_1 i32)
    (local $v_merged.sroa.0.04 i64)
    (local $v_iter.sroa.0.03_0 handle)
    (local $v_iter.sroa.0.03_1 i32)
    (local $v__27_0 handle)
    (local $v__27_1 i32)
    (local $v_u i64)
    (local $v_v i64)
    (local $v__7 i32)
    (local $v_spec.select i64)
    (local $v_merged.sroa.0.0.lcssa i64)
    (block $__blk_2
      ;; start
      (local.set $v__14_1 (i32.add (local.get $v_edges.0_1) (i32.wrap_i64 (i64.shl (local.get $v_edges.1) (i64.const 4)))))
      (if (i64.eqz (local.get $v_edges.1))
        (then
          (local.set $v_merged.sroa.0.0.lcssa (i64.const 0))
          (br $__blk_2)
        )
        (else
          (local.set $v_merged.sroa.0.04 (i64.const 0))
          (local.set $v_iter.sroa.0.03_0 (local.get $v_edges.0_0))
          (local.set $v_iter.sroa.0.03_1 (local.get $v_edges.0_1))
        ))
      (loop $__loop_1
        ;; bb6
        (local.set $v__27_0 (local.get $v_iter.sroa.0.03_0))
        (local.set $v__27_1 (i32.add (local.get $v_iter.sroa.0.03_1) (i32.const 16)))
        (local.set $v_u (mem.read_i64 (local.get $v_iter.sroa.0.03_0) (local.get $v_iter.sroa.0.03_1)))
        (local.set $v_v (mem.read_i64 (local.get $v_iter.sroa.0.03_0) (i32.add (local.get $v_iter.sroa.0.03_1) (i32.const 8))))
        (local.set $v__7 (call $fn__RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu5union (local.get $v_self_0) (local.get $v_self_1) (local.get $v_u) (local.get $v_v)))
        (local.set $v_spec.select (i64.add (local.get $v_merged.sroa.0.04) (i64.extend_i32_u (i32.and (local.get $v__7) (i32.const 1)))))
        (if (i32.and (mem.eq (local.get $v__27_0) (local.get $v_edges.0_0)) (i32.eq (local.get $v__27_1) (local.get $v__14_1)))
          (then
            (local.set $v_merged.sroa.0.0.lcssa (local.get $v_spec.select))
          )
          (else
            (local.set $v_merged.sroa.0.04 (local.get $v_spec.select))
            (local.set $v_iter.sroa.0.03_0 (local.get $v__27_0))
            (local.set $v_iter.sroa.0.03_1 (local.get $v__27_1))
            (br $__loop_1)
          ))
      )
    )
    ;; bb5
    (return (local.get $v_merged.sroa.0.0.lcssa))
  )
  (func $fn__RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu3new (export "_RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu3new") (param $v__0_0 handle) (param $v__0_1 i32) (param $v_n i64)
    (local $v__33.0.i i64)
    (local $v_0 i32)
    (local $v_1_0 handle)
    (local $v_1_1 i32)
    (local $v_3 i64)
    (local $v__14.sroa.4.0.ph i64)
    (local $v_self1.i.pre13 i64)
    (local $v__14.sroa.10.0 i64)
    (local $v_4_0 handle)
    (local $v_4_1 i32)
    (local $v_7_0 handle)
    (local $v_7_1 i32)
    (local $v_9 i64)
    (local $v__16.sroa.4.0.i i64)
    (local $v__16.sroa.10.0.i i64)
    (local $v_10_0 handle)
    (local $v_10_1 i32)
    (local $v__14.i16_0 handle)
    (local $v__14.i16_1 i32)
    (local $v_self1.i i64)
    (local $v_len.i i64)
    (local $v_i.sroa.0.011 i64)
    (local $v__7 i32)
    (local $v_self1.i.pre i64)
    (local $v__14.i.pre_0 handle)
    (local $v__14.i.pre_1 i32)
    (local $v__14.i_0 handle)
    (local $v__14.i_1 i32)
    (local $v_self1.i14 i64)
    (local $v_13 i64)
    (local $v_14 i64)
    (local $__frame handle)
    (local $__t0 i64)
    (local $__t1 i64)
    (local $__t2 i32)
    (local.set $__frame (mem.frame_alloc (i32.const 48)))
    (block $__blk_14
      ;; start
      (local.set $v__33.0.i (i64.shl (local.get $v_n) (i64.const 2)))
      (if (i32.eqz (i32.and (i32.and (i64.lt_u (local.get $v_n) (i64.const 4611686018427387904)) (i64.lt_u (local.get $v__33.0.i) (i64.const 9223372036854775805))) (i32.const 1))) (then
        (local.set $v__14.sroa.4.0.ph (i64.const 0))
        (br $__blk_14)
      ))
      (block $__blk_4
        ;; bb18.i
        (local.set $v_0 (i64.eqz (local.get $v__33.0.i)))
        (if (local.get $v_0) (then
          (local.set $v_self1.i.pre13 (i64.const 0))
          (local.set $v__14.sroa.10.0 (i64.const 4))
          (br $__blk_4)
        ))
        ;; bb3.i
        (local.set $v_1_0 (mem.alloc (i32.wrap_i64 (local.get $v__33.0.i))))
        (local.set $v_1_1 (i32.const 0))
        (if (i32.and (mem.eq (local.get $v_1_0) (handle.null)) (i32.eq (local.get $v_1_1) (i32.const 0))) (then
          (local.set $v__14.sroa.4.0.ph (i64.const 4))
          (br $__blk_14)
        ))
        ;; bb10.i
        (local.set $v_3 (i64.or (i64.shl (i64.extend_i32_u (handle.to_i32 (local.get $v_1_0))) (i64.const 32)) (i64.extend_i32_u (local.get $v_1_1))))
        (local.set $v_self1.i.pre13 (local.get $v_n))
        (local.set $v__14.sroa.10.0 (local.get $v_3))
      )
      (block $__blk_13
        (block $__blk_12
          ;; bb7
          (local.set $__t0 (local.get $v__14.sroa.10.0))
          (local.set $v_4_0 (handle.from_i32 (i32.wrap_i64 (i64.shr_u (local.get $__t0) (i64.const 32)))))
          (local.set $v_4_1 (i32.wrap_i64 (local.get $__t0)))
          (mem.write_i64 (local.get $__frame) (i32.const 24) (local.get $v_self1.i.pre13))
          (mem.write_i32 (local.get $__frame) (i32.const 32) (local.get $v_4_1))
          (mem.write_handle (local.get $__frame) (i32.const 36) (local.get $v_4_0))
          (mem.write_i64 (local.get $__frame) (i32.const 40) (i64.const 0))
          (if (i64.eqz (local.get $v_n))
            (then
              (br $__blk_12)
            )
            (else
              (local.set $v__14.i16_0 (local.get $v_4_0))
              (local.set $v__14.i16_1 (local.get $v_4_1))
              (local.set $v_self1.i (local.get $v_self1.i.pre13))
              (local.set $v_len.i (i64.const 0))
              (local.set $v_i.sroa.0.011 (i64.const 0))
            ))
          (loop $__loop_5
            (block $__blk_7
              ;; bb2
              (local.set $v__7 (i32.wrap_i64 (local.get $v_i.sroa.0.011)))
              (if (i32.eqz (i64.eq (local.get $v_len.i) (local.get $v_self1.i))) (then
                (local.set $v__14.i_0 (local.get $v__14.i16_0))
                (local.set $v__14.i_1 (local.get $v__14.i16_1))
                (local.set $v_self1.i14 (local.get $v_self1.i))
                (br $__blk_7)
              ))
              ;; bb1.i
              (call $fn__RNvMs7_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVecmE8grow_oneCslfuzh8brAd4_3dsu (local.get $__frame) (i32.const 24))
              (local.set $v_self1.i.pre (mem.read_i64 (local.get $__frame) (i32.const 24)))
              (local.set $v__14.i.pre_0 (mem.read_handle (local.get $__frame) (i32.const 36)))
              (local.set $v__14.i.pre_1 (mem.read_i32 (local.get $__frame) (i32.const 32)))
              (local.set $v__14.i_0 (local.get $v__14.i.pre_0))
              (local.set $v__14.i_1 (local.get $v__14.i.pre_1))
              (local.set $v_self1.i14 (local.get $v_self1.i.pre))
            )
            ;; _RNvMsG_NtCseXacos5ZgoL_5alloc3vecINtB5_3VecmE8push_mutCslfuzh8brAd4_3dsu.exit
            (mem.write_i32 (local.get $v__14.i_0) (i32.add (local.get $v__14.i_1) (i32.mul (i32.wrap_i64 (local.get $v_len.i)) (i32.const 4))) (local.get $v__7))
            (local.set $v_13 (i64.add (local.get $v_len.i) (i64.const 1)))
            (mem.write_i64 (local.get $__frame) (i32.const 40) (local.get $v_13))
            (local.set $v_14 (i64.add (local.get $v_i.sroa.0.011) (i64.const 1)))
            (if (i32.eqz (i64.eq (local.get $v_14) (local.get $v_n))) (then
              (local.set $v__14.i16_0 (local.get $v__14.i_0))
              (local.set $v__14.i16_1 (local.get $v__14.i_1))
              (local.set $v_self1.i (local.get $v_self1.i14))
              (local.set $v_len.i (local.get $v_13))
              (local.set $v_i.sroa.0.011 (local.get $v_14))
              (br $__loop_5)
            ))
          )
          ;; bb3
          (mem.copy (local.get $__frame) (i32.const 0) (local.get $__frame) (i32.const 24) (i32.const 24))
          (if (local.get $v_0) (then
            (local.set $v__16.sroa.4.0.i (i64.const 0))
            (local.set $v__16.sroa.10.0.i (i64.const 4))
            (br $__blk_13)
          ))
          (block $__blk_11
            ;; bb3.i1.i
            (local.set $v_7_0 (mem.alloc (i32.wrap_i64 (local.get $v__33.0.i))))
            (local.set $v_7_1 (i32.const 0))
            (br_if $__blk_11 (i32.and (mem.eq (local.get $v_7_0) (handle.null)) (i32.eq (local.get $v_7_1) (i32.const 0))))
            ;; bb10.i.i
            (local.set $v_9 (i64.or (i64.shl (i64.extend_i32_u (handle.to_i32 (local.get $v_7_0))) (i64.const 32)) (i64.extend_i32_u (local.get $v_7_1))))
            (local.set $v__16.sroa.4.0.i (local.get $v_n))
            (local.set $v__16.sroa.10.0.i (local.get $v_9))
            (br $__blk_13)
          )
          ;; bb14.i
          (unreachable)
          (unreachable)
        )
        ;; bb3.thread
        (mem.copy (local.get $__frame) (i32.const 0) (local.get $__frame) (i32.const 24) (i32.const 24))
        (local.set $v__16.sroa.4.0.i (i64.const 0))
        (local.set $v__16.sroa.10.0.i (i64.const 4))
      )
      ;; _RINvXs_NtNtCseXacos5ZgoL_5alloc3vec14spec_from_elemmNtB5_12SpecFromElem9from_elemNtNtB9_5alloc6GlobalECslfuzh8brAd4_3dsu.exit
      (local.set $__t1 (local.get $v__16.sroa.10.0.i))
      (local.set $v_10_0 (handle.from_i32 (i32.wrap_i64 (i64.shr_u (local.get $__t1) (i64.const 32)))))
      (local.set $v_10_1 (i32.wrap_i64 (local.get $__t1)))
      (mem.copy (local.get $v__0_0) (local.get $v__0_1) (local.get $__frame) (i32.const 0) (i32.const 24))
      (mem.write_i64 (local.get $v__0_0) (i32.add (local.get $v__0_1) (i32.const 24)) (local.get $v__16.sroa.4.0.i))
      (local.set $__t2 (i32.add (local.get $v__0_1) (i32.const 32)))
      (mem.write_i32 (local.get $v__0_0) (local.get $__t2) (local.get $v_10_1))
      (mem.write_handle (local.get $v__0_0) (i32.add (local.get $__t2) (i32.const 4)) (local.get $v_10_0))
      (mem.write_i64 (local.get $v__0_0) (i32.add (local.get $v__0_1) (i32.const 40)) (local.get $v_n))
      (mem.write_i32 (local.get $v__0_0) (i32.add (local.get $v__0_1) (i32.const 48)) (i32.wrap_i64 (local.get $v_n)))
      (mem.frame_free (local.get $__frame))
      (return)
    )
    ;; bb6
    (unreachable)
    (unreachable)
  )
  (func $fn__RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu4find (export "_RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu4find") (param $v_self_0 handle) (param $v_self_1 i32) (param $v_0 i64) (result i64)
    (local $v__25 i64)
    (local $v__26_0 handle)
    (local $v__26_1 i32)
    (local $v_root.sroa.0.0 i64)
    (local $v__5 i32)
    (local $v__4 i64)
    (local $v_3 i32)
    (local $v_x.sroa.0.021 i64)
    (local $v__14_1 i32)
    (local $v__13 i32)
    (local $v__12 i64)
    (local $v_x.sroa.0.0.lcssa i64)
    (local $__t0 i32)
    ;; start
    (local.set $v__25 (mem.read_i64 (local.get $v_self_0) (i32.add (local.get $v_self_1) (i32.const 16))))
    (local.set $__t0 (i32.add (local.get $v_self_1) (i32.const 8)))
    (local.set $v__26_0 (mem.read_handle (local.get $v_self_0) (i32.add (local.get $__t0) (i32.const 4))))
    (local.set $v__26_1 (mem.read_i32 (local.get $v_self_0) (local.get $__t0)))
    (local.set $v_root.sroa.0.0 (local.get $v_0))
    (block $__blk_9
      (loop $__loop_1
        ;; bb1
        (br_if $__blk_9 (i32.eqz (i64.lt_u (local.get $v_root.sroa.0.0) (local.get $v__25))))
        ;; bb7
        (local.set $v__5 (mem.read_i32 (local.get $v__26_0) (i32.add (local.get $v__26_1) (i32.mul (i32.wrap_i64 (local.get $v_root.sroa.0.0)) (i32.const 4)))))
        (local.set $v__4 (i64.extend_i32_u (local.get $v__5)))
        (if (i32.eqz (i64.eq (local.get $v_root.sroa.0.0) (local.get $v__4))) (then
          (local.set $v_root.sroa.0.0 (local.get $v__4))
          (br $__loop_1)
        ))
      )
      (block $__blk_8
        ;; bb4.preheader
        (if (i32.eqz (i64.lt_u (local.get $v_0) (local.get $v__25))) (then
          (local.set $v_x.sroa.0.0.lcssa (local.get $v_0))
          (br $__blk_8)
        ))
        ;; bb9.lr.ph
        (local.set $v_3 (i32.wrap_i64 (local.get $v_root.sroa.0.0)))
        (local.set $v_x.sroa.0.021 (local.get $v_0))
        (block $__blk_7
          (loop $__loop_5
            ;; bb9
            (local.set $v__14_1 (i32.add (local.get $v__26_1) (i32.mul (i32.wrap_i64 (local.get $v_x.sroa.0.021)) (i32.const 4))))
            (local.set $v__13 (mem.read_i32 (local.get $v__26_0) (local.get $v__14_1)))
            (local.set $v__12 (i64.extend_i32_u (local.get $v__13)))
            (br_if $__blk_7 (i64.eq (local.get $v_root.sroa.0.0) (local.get $v__12)))
            ;; bb11
            (mem.write_i32 (local.get $v__26_0) (local.get $v__14_1) (local.get $v_3))
            (if (i64.gt_u (local.get $v__25) (local.get $v__12))
              (then
                (local.set $v_x.sroa.0.021 (local.get $v__12))
                (br $__loop_5)
              )
              (else
                (local.set $v_x.sroa.0.0.lcssa (local.get $v__12))
                (br $__blk_8)
              ))
          )
        )
        ;; bb6
        (return (local.get $v_root.sroa.0.0))
      )
      ;; panic1
      (unreachable)
      (unreachable)
    )
    ;; panic
    (unreachable)
    (unreachable)
  )
  (func $fn__RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu5union (export "_RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu5union") (param $v_self_0 handle) (param $v_self_1 i32) (param $v_a i64) (param $v_b i64) (result i32)
    (local $v_ra i64)
    (local $v_rb i64)
    (local $v__6 i32)
    (local $v__24_0 handle)
    (local $v__24_1 i32)
    (local $v__23 i64)
    (local $v__9_1 i32)
    (local $v__8 i32)
    (local $v__10 i32)
    (local $v__34 i64)
    (local $v__50 i64)
    (local $v__52 i32)
    (local $v__57_0 handle)
    (local $v__57_1 i32)
    (local $v_6 i32)
    (local $v__51_0 handle)
    (local $v__51_1 i32)
    (local $v_10_1 i32)
    (local $v_11 i32)
    (local $v__35_0 handle)
    (local $v__35_1 i32)
    (local $__t0 i32)
    (local $__t1 i32)
    (local $__t2 i32)
    (local $__t3 i32)
    (block $__blk_17
      (block $__blk_16
        (block $__blk_15
          (block $__blk_14
            ;; start
            (local.set $v_ra (call $fn__RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu4find (local.get $v_self_0) (local.get $v_self_1) (local.get $v_a)))
            (local.set $v_rb (call $fn__RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu4find (local.get $v_self_0) (local.get $v_self_1) (local.get $v_b)))
            (local.set $v__6 (i64.ne (local.get $v_ra) (local.get $v_rb)))
            (br_if $__blk_14 (i32.eqz (local.get $v__6)))
            ;; bb4
            (local.set $__t0 (i32.add (local.get $v_self_1) (i32.const 32)))
            (local.set $v__24_0 (mem.read_handle (local.get $v_self_0) (i32.add (local.get $__t0) (i32.const 4))))
            (local.set $v__24_1 (mem.read_i32 (local.get $v_self_0) (local.get $__t0)))
            (local.set $v__23 (mem.read_i64 (local.get $v_self_0) (i32.add (local.get $v_self_1) (i32.const 40))))
            (br_if $__blk_17 (i32.eqz (i64.lt_u (local.get $v_ra) (local.get $v__23))))
            ;; bb12
            (local.set $v__9_1 (i32.add (local.get $v__24_1) (i32.mul (i32.wrap_i64 (local.get $v_ra)) (i32.const 4))))
            (local.set $v__8 (mem.read_i32 (local.get $v__24_0) (local.get $v__9_1)))
            (br_if $__blk_16 (i32.eqz (i64.lt_u (local.get $v_rb) (local.get $v__23))))
            (block $__blk_13
              (block $__blk_11
                ;; bb13
                (local.set $v__10 (mem.read_i32 (local.get $v__24_0) (i32.add (local.get $v__24_1) (i32.mul (i32.wrap_i64 (local.get $v_rb)) (i32.const 4)))))
                (br_if $__blk_11 (i32.lt_u (local.get $v__8) (local.get $v__10)))
                (block $__blk_8
                  ;; bb16
                  (local.set $v__50 (mem.read_i64 (local.get $v_self_0) (i32.add (local.get $v_self_1) (i32.const 16))))
                  (local.set $v__52 (i64.lt_u (local.get $v_rb) (local.get $v__50)))
                  (br_if $__blk_8 (i32.gt_u (local.get $v__8) (local.get $v__10)))
                  (block $__blk_7
                    ;; bb8
                    (br_if $__blk_7 (i32.eqz (local.get $v__52)))
                    ;; bb19
                    (local.set $__t1 (i32.add (local.get $v_self_1) (i32.const 8)))
                    (local.set $v__57_0 (mem.read_handle (local.get $v_self_0) (i32.add (local.get $__t1) (i32.const 4))))
                    (local.set $v__57_1 (mem.read_i32 (local.get $v_self_0) (local.get $__t1)))
                    (mem.write_i32 (local.get $v__57_0) (i32.add (local.get $v__57_1) (i32.mul (i32.wrap_i64 (local.get $v_rb)) (i32.const 4))) (i32.wrap_i64 (local.get $v_ra)))
                    (local.set $v_6 (mem.read_i32 (local.get $v__24_0) (local.get $v__9_1)))
                    (mem.write_i32 (local.get $v__24_0) (local.get $v__9_1) (i32.add (local.get $v_6) (i32.const 1)))
                    (br $__blk_13)
                  )
                  ;; panic4
                  (unreachable)
                  (unreachable)
                )
                (block $__blk_10
                  ;; bb7
                  (br_if $__blk_10 (i32.eqz (local.get $v__52)))
                  ;; bb17
                  (local.set $__t2 (i32.add (local.get $v_self_1) (i32.const 8)))
                  (local.set $v__51_0 (mem.read_handle (local.get $v_self_0) (i32.add (local.get $__t2) (i32.const 4))))
                  (local.set $v__51_1 (mem.read_i32 (local.get $v_self_0) (local.get $__t2)))
                  (mem.write_i32 (local.get $v__51_0) (i32.add (local.get $v__51_1) (i32.mul (i32.wrap_i64 (local.get $v_rb)) (i32.const 4))) (i32.wrap_i64 (local.get $v_ra)))
                  (br $__blk_13)
                )
                ;; panic6
                (unreachable)
                (unreachable)
              )
              ;; bb5
              (local.set $v__34 (mem.read_i64 (local.get $v_self_0) (i32.add (local.get $v_self_1) (i32.const 16))))
              (br_if $__blk_15 (i32.eqz (i64.lt_u (local.get $v_ra) (local.get $v__34))))
              ;; bb14
              (local.set $__t3 (i32.add (local.get $v_self_1) (i32.const 8)))
              (local.set $v__35_0 (mem.read_handle (local.get $v_self_0) (i32.add (local.get $__t3) (i32.const 4))))
              (local.set $v__35_1 (mem.read_i32 (local.get $v_self_0) (local.get $__t3)))
              (mem.write_i32 (local.get $v__35_0) (i32.add (local.get $v__35_1) (i32.mul (i32.wrap_i64 (local.get $v_ra)) (i32.const 4))) (i32.wrap_i64 (local.get $v_rb)))
            )
            ;; bb10
            (local.set $v_10_1 (i32.add (local.get $v_self_1) (i32.const 48)))
            (local.set $v_11 (mem.read_i32 (local.get $v_self_0) (local.get $v_10_1)))
            (mem.write_i32 (local.get $v_self_0) (local.get $v_10_1) (i32.add (local.get $v_11) (i32.const -1)))
          )
          ;; bb11
          (return (local.get $v__6))
        )
        ;; panic7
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
  (func $fn__RNvMs7_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVecmE8grow_oneCslfuzh8brAd4_3dsu (export "_RNvMs7_NtCseXacos5ZgoL_5alloc7raw_vecINtB5_6RawVecmE8grow_oneCslfuzh8brAd4_3dsu") (param $v_self_0 handle) (param $v_self_1 i32)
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
    (local.set $__frame (mem.frame_alloc (i32.const 24)))
    (block $__blk_2
      ;; start
      (local.set $v_self1 (mem.read_i64 (local.get $v_self_0) (local.get $v_self_1)))
      (local.set $__t0 (i64.shl (local.get $v_self1) (i64.const 1)))
      (local.set $__t1 (i64.const 4))
      (local.set $v_0 (select (local.get $__t0) (local.get $__t1) (i64.gt_u (local.get $__t0) (local.get $__t1))))
      (call $fn__RNvMs8_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner11finish_growCslfuzh8brAd4_3dsu (local.get $__frame) (i32.const 0) (local.get $v_self_0) (local.get $v_self_1) (local.get $v_0))
      (local.set $v__37.i (mem.read_i64 (local.get $__frame) (i32.const 0)))
      (br_if $__blk_2 (i32.and (i32.wrap_i64 (local.get $v__37.i)) (i32.const 1)))
      ;; bb3
      (local.set $v_v.0.i_0 (mem.read_handle (local.get $__frame) (i32.const 12)))
      (local.set $v_v.0.i_1 (mem.read_i32 (local.get $__frame) (i32.const 8)))
      (local.set $__t2 (i32.add (local.get $v_self_1) (i32.const 8)))
      (mem.write_i32 (local.get $v_self_0) (local.get $__t2) (local.get $v_v.0.i_1))
      (mem.write_handle (local.get $v_self_0) (i32.add (local.get $__t2) (i32.const 4)) (local.get $v_v.0.i_0))
      (mem.write_i64 (local.get $v_self_0) (local.get $v_self_1) (local.get $v_0))
      (mem.frame_free (local.get $__frame))
      (return)
    )
    ;; bb18.i
    (local.set $v_e.0.i (mem.read_i64 (local.get $__frame) (i32.const 8)))
    (local.set $v_e.1.i (mem.read_i64 (local.get $__frame) (i32.const 16)))
    (unreachable)
    (unreachable)
  )
  (func $fn__RNvMs8_NtCseXacos5ZgoL_5alloc7raw_vecNtB5_11RawVecInner11finish_growCslfuzh8brAd4_3dsu (param $v__0_0 handle) (param $v__0_1 i32) (param $v_self_0 handle) (param $v_self_1 i32) (param $v_cap i64)
    (local $v__32.0 i64)
    (local $v_self1.i i64)
    (local $v_alloc_size.i i64)
    (local $v_self3.i_0 handle)
    (local $v_self3.i_1 i32)
    (local $v_raw_ptr.i.i_0 handle)
    (local $v_raw_ptr.i.i_1 i32)
    (local $v_3_0 handle)
    (local $v_3_1 i32)
    (local $v_raw_ptr.i.i.pn_0 handle)
    (local $v_raw_ptr.i.i.pn_1 i32)
    (local $v_5_1 i32)
    (local $v_6_1 i32)
    (local $v_.sink i64)
    (local $__t0 i32)
    (block $__blk_8
      (block $__blk_2
        ;; start
        (local.set $v__32.0 (i64.shl (local.get $v_cap) (i64.const 2)))
        (br_if $__blk_2 (i32.and (i32.and (i64.lt_u (local.get $v_cap) (i64.const 4611686018427387904)) (i64.lt_u (local.get $v__32.0) (i64.const 9223372036854775805))) (i32.const 1)))
        ;; bb14
        (mem.write_i64 (local.get $v__0_0) (i32.add (local.get $v__0_1) (i32.const 8)) (i64.const 0))
        (local.set $v_.sink (i64.const 1))
        (br $__blk_8)
      )
      (block $__blk_5
        (block $__blk_4
          ;; bb12
          (local.set $v_self1.i (mem.read_i64 (local.get $v_self_0) (local.get $v_self_1)))
          (br_if $__blk_4 (i64.eqz (local.get $v_self1.i)))
          ;; bb3
          (local.set $v_alloc_size.i (i64.shl (local.get $v_self1.i) (i64.const 2)))
          (local.set $__t0 (i32.add (local.get $v_self_1) (i32.const 8)))
          (local.set $v_self3.i_0 (mem.read_handle (local.get $v_self_0) (i32.add (local.get $__t0) (i32.const 4))))
          (local.set $v_self3.i_1 (mem.read_i32 (local.get $v_self_0) (local.get $__t0)))
          (if (mem.is_null (local.get $v_self3.i_0))
            (then (local.set $v_raw_ptr.i.i_0 (mem.alloc (i32.wrap_i64 (local.get $v__32.0)))))
            (else (local.set $v_raw_ptr.i.i_0 (mem.realloc (local.get $v_self3.i_0) (i32.wrap_i64 (local.get $v__32.0))))))
          (local.set $v_raw_ptr.i.i_1 (i32.const 0))
          (local.set $v_raw_ptr.i.i.pn_0 (local.get $v_raw_ptr.i.i_0))
          (local.set $v_raw_ptr.i.i.pn_1 (local.get $v_raw_ptr.i.i_1))
          (br $__blk_5)
        )
        ;; bb1.i.i
        (local.set $v_3_0 (mem.alloc (i32.wrap_i64 (local.get $v__32.0))))
        (local.set $v_3_1 (i32.const 0))
        (local.set $v_raw_ptr.i.i.pn_0 (local.get $v_3_0))
        (local.set $v_raw_ptr.i.i.pn_1 (local.get $v_3_1))
      )
      (block $__blk_7
        ;; bb7
        (local.set $v_5_1 (i32.add (local.get $v__0_1) (i32.const 8)))
        (local.set $v_6_1 (i32.add (local.get $v__0_1) (i32.const 16)))
        (br_if $__blk_7 (i32.and (mem.eq (local.get $v_raw_ptr.i.i.pn_0) (handle.null)) (i32.eq (local.get $v_raw_ptr.i.i.pn_1) (i32.const 0))))
        ;; bb19
        (mem.write_i32 (local.get $v__0_0) (local.get $v_5_1) (local.get $v_raw_ptr.i.i.pn_1))
        (mem.write_handle (local.get $v__0_0) (i32.add (local.get $v_5_1) (i32.const 4)) (local.get $v_raw_ptr.i.i.pn_0))
        (mem.write_i64 (local.get $v__0_0) (local.get $v_6_1) (local.get $v__32.0))
        (local.set $v_.sink (i64.const 0))
        (br $__blk_8)
      )
      ;; bb18
      (mem.write_i64 (local.get $v__0_0) (local.get $v_5_1) (i64.const 4))
      (mem.write_i64 (local.get $v__0_0) (local.get $v_6_1) (local.get $v__32.0))
      (local.set $v_.sink (i64.const 1))
    )
    ;; bb8
    (mem.write_i64 (local.get $v__0_0) (local.get $v__0_1) (local.get $v_.sink))
    (return)
  )
)
