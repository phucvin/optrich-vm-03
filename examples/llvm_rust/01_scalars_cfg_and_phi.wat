(module
  (import "host" "trace_i32" (func $fn__RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32 (param handle i32 i32 i32)))
  (import "host" "trace_i64" (func $fn__RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i64 (param handle i32 i32 i64)))
  (import "host" "trace_f64" (func $fn__RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_f64 (param handle i32 i32 f64)))
  (data $g_alloc_3e8127a0080dc0e15f0fe82a16145fd1 "fib10")
  (data $g_alloc_117ff4180158c6cec9261fdb2b254639 "op_add")
  (data $g_alloc_7ced08b9f906ae5e497da7c7ac7076c5 "op_mul")
  (data $g_alloc_a8e15f605e71e0f9adb68bed591a3106 "op_xor")
  (data $g_alloc_16ed8eacd08657a14856cae9c441c776 "sat_sum")
  (data $g_alloc_d975bacbd8c26838f5cb26807b831b6b "ratio")
  (func $fn_classify_op (export "classify_op") (param $v_op i32) (param $v_x i32) (param $v_y i32) (result i32)
    (local $v_0 i32)
    (local $v_1 i32)
    (local $v_2 i32)
    (local $v_3 i32)
    (local $v__0.sroa.0.0 i32)
    (local $v_5 i32)
    (block $__blk_9
      (block $__blk_8
        (block $__blk_7
          (block $__blk_6
            (block $__blk_5
              (block $__blk_1
                ;; start
                (br_table $__blk_7 $__blk_6 $__blk_5 $__blk_1 $__blk_8 (i32.and (local.get $v_op) (i32.const 255)))
              )
              ;; bb2
              (if (i32.eqz (local.get $v_y)) (then
                (local.set $v__0.sroa.0.0 (i32.const -1))
                (br $__blk_9)
              ))
              (block $__blk_4
                ;; bb7
                (br_if $__blk_4 (i32.and (i32.and (i32.eq (local.get $v_x) (i32.const -2147483648)) (i32.eq (local.get $v_y) (i32.const -1))) (i32.const 1)))
                ;; bb8
                (local.set $v_5 (i32.div_s (local.get $v_x) (local.get $v_y)))
                (local.set $v__0.sroa.0.0 (local.get $v_5))
                (br $__blk_9)
              )
              ;; panic1
              (unreachable)
              (unreachable)
            )
            ;; bb3
            (local.set $v_3 (i32.mul (local.get $v_y) (local.get $v_x)))
            (local.set $v__0.sroa.0.0 (local.get $v_3))
            (br $__blk_9)
          )
          ;; bb4
          (local.set $v_2 (i32.sub (local.get $v_x) (local.get $v_y)))
          (local.set $v__0.sroa.0.0 (local.get $v_2))
          (br $__blk_9)
        )
        ;; bb5
        (local.set $v_1 (i32.add (local.get $v_y) (local.get $v_x)))
        (local.set $v__0.sroa.0.0 (local.get $v_1))
        (br $__blk_9)
      )
      ;; bb1
      (local.set $v_0 (i32.and (i32.xor (local.get $v_y) (local.get $v_x)) (i32.const 255)))
      (local.set $v__0.sroa.0.0 (local.get $v_0))
    )
    ;; bb11
    (return (local.get $v__0.sroa.0.0))
  )
  (func $fn_fib (export "fib") (param $v_n i32) (result i32)
    (local $v_b.sroa.0.06 i32)
    (local $v_a.sroa.0.05 i32)
    (local $v_i.sroa.0.04 i32)
    (local $v_next i32)
    (local $v_0 i32)
    (local $v_b.sroa.0.1 i32)
    (block $__blk_2
      ;; start
      (if (i32.lt_s (local.get $v_n) (i32.const 2))
        (then
          (local.set $v_b.sroa.0.1 (local.get $v_n))
          (br $__blk_2)
        )
        (else
          (local.set $v_b.sroa.0.06 (i32.const 1))
          (local.set $v_a.sroa.0.05 (i32.const 0))
          (local.set $v_i.sroa.0.04 (i32.const 2))
        ))
      (loop $__loop_1
        ;; bb4
        (local.set $v_next (i32.add (local.get $v_b.sroa.0.06) (local.get $v_a.sroa.0.05)))
        (local.set $v_0 (i32.add (local.get $v_i.sroa.0.04) (i32.const 1)))
        (if (i32.lt_s (local.get $v_n) (local.get $v_0))
          (then
            (local.set $v_b.sroa.0.1 (local.get $v_next))
          )
          (else
            (local.set $v_a.sroa.0.05 (local.get $v_b.sroa.0.06))
            (local.set $v_i.sroa.0.04 (local.get $v_0))
            (local.set $v_b.sroa.0.06 (local.get $v_next))
            (br $__loop_1)
          ))
      )
    )
    ;; bb6
    (return (local.get $v_b.sroa.0.1))
  )
  (func $fn_main (export "main") (result i32)
    (local $v_f10 i32)
    (local $v_c0 i32)
    (local $v_c2 i32)
    (local $v_c9 i32)
    (local $v_sat i64)
    (local.set $v_f10 (call $fn_fib (i32.const 10)))
    (local.set $v_c0 (call $fn_classify_op (i32.const 0) (i32.const 17) (i32.const 25)))
    (local.set $v_c2 (call $fn_classify_op (i32.const 2) (i32.const 6) (i32.const 7)))
    (local.set $v_c9 (call $fn_classify_op (i32.const 9) (i32.const 53) (i32.const 15)))
    (local.set $v_sat (call $fn_sat_casts (f64.const 1e+20) (f64.const -12.5)))
    (call $fn__RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32 (mem.data $g_alloc_3e8127a0080dc0e15f0fe82a16145fd1) (i32.const 0) (i32.const 5) (local.get $v_f10))
    (call $fn__RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32 (mem.data $g_alloc_117ff4180158c6cec9261fdb2b254639) (i32.const 0) (i32.const 6) (local.get $v_c0))
    (call $fn__RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32 (mem.data $g_alloc_7ced08b9f906ae5e497da7c7ac7076c5) (i32.const 0) (i32.const 6) (local.get $v_c2))
    (call $fn__RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i32 (mem.data $g_alloc_a8e15f605e71e0f9adb68bed591a3106) (i32.const 0) (i32.const 6) (local.get $v_c9))
    (call $fn__RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_i64 (mem.data $g_alloc_16ed8eacd08657a14856cae9c441c776) (i32.const 0) (i32.const 7) (local.get $v_sat))
    (call $fn__RNvNtCsc89O49cxddB_12optrich_host3ffi9trace_f64 (mem.data $g_alloc_d975bacbd8c26838f5cb26807b831b6b) (i32.const 0) (i32.const 5) (f64.mul (f64.convert_i32_s (local.get $v_f10)) (f64.const 0.5)))
    (return (i32.add (i32.add (i32.add (local.get $v_c0) (local.get $v_f10)) (local.get $v_c2)) (local.get $v_c9)))
  )
  (func $fn_sat_casts (export "sat_casts") (param $v_a f64) (param $v_b f64) (result i64)
    (local $v_hi i32)
    (local $v_lo i32)
    (local.set $v_hi (i32.trunc_sat_f64_s (local.get $v_a)))
    (local.set $v_lo (i32.trunc_sat_f64_u (local.get $v_b)))
    (return (i64.add (i64.extend_i32_u (local.get $v_lo)) (i64.extend_i32_s (local.get $v_hi))))
  )
)
