(module
  (func $fn__RNvMCscIkwAuONPWh_5arenaNtB2_5Arena3new (export "_RNvMCscIkwAuONPWh_5arenaNtB2_5Arena3new") (param $v__0_0 handle) (param $v__0_1 i32) (param $v_cap i64)
    (local $v_1_0 handle)
    (local $v_1_1 i32)
    (local $v_3 i64)
    (local $v__10.sroa.4.0.ph.i i64)
    (local $v__10.sroa.10.0.i i64)
    (local $v_4_0 handle)
    (local $v_4_1 i32)
    (local $__t0 i64)
    (local $__t1 i32)
    (block $__blk_5
      ;; start
      (if (i32.eqz (i64.gt_s (local.get $v_cap) (i64.const -1))) (then
        (local.set $v__10.sroa.4.0.ph.i (i64.const 0))
        (br $__blk_5)
      ))
      (block $__blk_4
        ;; bb18.i.i
        (if (i64.eqz (local.get $v_cap)) (then
          (local.set $v__10.sroa.10.0.i (i64.const 1))
          (br $__blk_4)
        ))
        ;; bb4.i.i
        (local.set $v_1_0 (mem.alloc (i32.wrap_i64 (local.get $v_cap))))
        (local.set $v_1_1 (i32.const 0))
        (if (i32.and (mem.eq (local.get $v_1_0) (handle.null)) (i32.eq (local.get $v_1_1) (i32.const 0))) (then
          (local.set $v__10.sroa.4.0.ph.i (i64.const 1))
          (br $__blk_5)
        ))
        ;; bb10.i.i
        (local.set $v_3 (i64.or (i64.shl (i64.extend_i32_u (handle.to_i32 (local.get $v_1_0))) (i64.const 32)) (i64.extend_i32_u (local.get $v_1_1))))
        (local.set $v__10.sroa.10.0.i (local.get $v_3))
      )
      ;; _RINvXs1_NtNtCseXacos5ZgoL_5alloc3vec14spec_from_elemhNtB6_12SpecFromElem9from_elemNtNtBa_5alloc6GlobalECscIkwAuONPWh_5arena.exit
      (local.set $__t0 (local.get $v__10.sroa.10.0.i))
      (local.set $v_4_0 (handle.from_i32 (i32.wrap_i64 (i64.shr_u (local.get $__t0) (i64.const 32)))))
      (local.set $v_4_1 (i32.wrap_i64 (local.get $__t0)))
      (mem.write_i64 (local.get $v__0_0) (local.get $v__0_1) (local.get $v_cap))
      (local.set $__t1 (i32.add (local.get $v__0_1) (i32.const 8)))
      (mem.write_i32 (local.get $v__0_0) (local.get $__t1) (local.get $v_4_1))
      (mem.write_handle (local.get $v__0_0) (i32.add (local.get $__t1) (i32.const 4)) (local.get $v_4_0))
      (mem.write_i64 (local.get $v__0_0) (i32.add (local.get $v__0_1) (i32.const 16)) (local.get $v_cap))
      (mem.write_i64 (local.get $v__0_0) (i32.add (local.get $v__0_1) (i32.const 24)) (i64.const 0))
      (return)
    )
    ;; bb6.i
    (unreachable)
    (unreachable)
  )
  (func $fn__RNvMCscIkwAuONPWh_5arenaNtB2_5Arena9alloc_raw (export "_RNvMCscIkwAuONPWh_5arenaNtB2_5Arena9alloc_raw") (param $v_self_0 handle) (param $v_self_1 i32) (param $v_size i64) (result handle i32)
    (local $v_0_1 i32)
    (local $v__5 i64)
    (local $v_off i64)
    (local $v_next i64)
    (local $v__8 i64)
    (local $v__11_0 handle)
    (local $v__11_1 i32)
    (local $v_3_1 i32)
    (local $v__0.sroa.0.0_0 handle)
    (local $v__0.sroa.0.0_1 i32)
    (local $__t0 i32)
    (block $__blk_2
      ;; start
      (local.set $v_0_1 (i32.add (local.get $v_self_1) (i32.const 24)))
      (local.set $v__5 (mem.read_i64 (local.get $v_self_0) (local.get $v_0_1)))
      (local.set $v_off (i64.and (i64.add (local.get $v__5) (i64.const 7)) (i64.const -8)))
      (local.set $v_next (i64.add (local.get $v_off) (local.get $v_size)))
      (local.set $v__8 (mem.read_i64 (local.get $v_self_0) (i32.add (local.get $v_self_1) (i32.const 16))))
      (if (i64.gt_u (local.get $v_next) (local.get $v__8)) (then
        (local.set $v__0.sroa.0.0_0 (handle.null))
        (local.set $v__0.sroa.0.0_1 (i32.const 0))
        (br $__blk_2)
      ))
      ;; bb2
      (mem.write_i64 (local.get $v_self_0) (local.get $v_0_1) (local.get $v_next))
      (local.set $__t0 (i32.add (local.get $v_self_1) (i32.const 8)))
      (local.set $v__11_0 (mem.read_handle (local.get $v_self_0) (i32.add (local.get $__t0) (i32.const 4))))
      (local.set $v__11_1 (mem.read_i32 (local.get $v_self_0) (local.get $__t0)))
      (local.set $v_3_1 (i32.add (local.get $v__11_1) (i32.wrap_i64 (local.get $v_off))))
      (local.set $v__0.sroa.0.0_0 (local.get $v__11_0))
      (local.set $v__0.sroa.0.0_1 (local.get $v_3_1))
    )
    ;; bb3
    (return (local.get $v__0.sroa.0.0_0) (local.get $v__0.sroa.0.0_1))
  )
)
