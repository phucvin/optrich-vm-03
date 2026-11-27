;; Hand-lowered Optrich WAT from real rustc LLVM IR: 01_scalars_cfg_and_phi.ll
;; Exercises: i8/i32/i64/f64, switch/br_table, phi elimination, loops, llvm.fptosi.sat/fptoui.sat
(module
  (import "host" "trace_i32" (func $trace_i32 (param handle i32 i32 i32)))
  (import "host" "trace_i64" (func $trace_i64 (param handle i32 i32 i64)))
  (import "host" "trace_f64" (func $trace_f64 (param handle i32 i32 f64)))

  (data $lbl_fib10   "fib10")
  (data $lbl_op_add  "op_add")
  (data $lbl_op_mul  "op_mul")
  (data $lbl_op_xor  "op_xor")
  (data $lbl_sat_sum "sat_sum")
  (data $lbl_ratio   "ratio")

  ;; Lowered from define i32 @classify_op(i8 %op, i32 %x, i32 %y)
  (func $classify_op (export "classify_op") (param $op i32) (param $x i32) (param $y i32) (result i32)
    (local $res i32)
    (block $bb11
      (block $bb1
        (block $bb2
          (block $bb3
            (block $bb4
              (block $bb5
                (br_table $bb5 $bb4 $bb3 $bb2 $bb1 (i32.and (local.get $op) (i32.const 255)))
              )
              ;; bb5: op == 0
              (local.set $res (i32.add (local.get $y) (local.get $x)))
              (br $bb11)
            )
            ;; bb4: op == 1
            (local.set $res (i32.sub (local.get $x) (local.get $y)))
            (br $bb11)
          )
          ;; bb3: op == 2
          (local.set $res (i32.mul (local.get $y) (local.get $x)))
          (br $bb11)
        )
        ;; bb2: op == 3
        (if (i32.eqz (local.get $y))
          (then
            (local.set $res (i32.const -1))
            (br $bb11))
          (else
            ;; bb7/bb8: div overflow guard + sdiv
            (if (i32.and (i32.eq (local.get $x) (i32.const -2147483648))
                         (i32.eq (local.get $y) (i32.const -1)))
              (then (unreachable)))
            (local.set $res (i32.div_s (local.get $x) (local.get $y)))
            (br $bb11)))
      )
      ;; bb1: default
      (local.set $res (i32.and (i32.xor (local.get $y) (local.get $x)) (i32.const 255)))
    )
    (local.get $res)
  )

  ;; Lowered from define i32 @fib(i32 %n)
  (func $fib (export "fib") (param $n i32) (result i32)
    (local $a i32)
    (local $b i32)
    (local $i i32)
    (local $next i32)
    (if (i32.lt_s (local.get $n) (i32.const 2))
      (then (return (local.get $n))))
    (local.set $a (i32.const 0))
    (local.set $b (i32.const 1))
    (local.set $i (i32.const 2))
    (block $bb6
      (loop $bb4
        (local.set $next (i32.add (local.get $b) (local.get $a)))
        (local.set $a (local.get $b))
        (local.set $b (local.get $next))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br_if $bb6 (i32.gt_s (local.get $i) (local.get $n)))
        (br $bb4)
      )
    )
    (local.get $b)
  )

  ;; Lowered from define i64 @sat_casts(double %a, double %b)
  (func $sat_casts (export "sat_casts") (param $a f64) (param $b f64) (result i64)
    (local $hi i32)
    (local $lo i32)
    (local.set $hi (i32.trunc_sat_f64_s (local.get $a)))
    (local.set $lo (i32.trunc_sat_f64_u (local.get $b)))
    (i64.add (i64.extend_i32_u (local.get $lo)) (i64.extend_i32_s (local.get $hi)))
  )

  (func (export "main") (result i32)
    (local $f10 i32)
    (local $c0 i32)
    (local $c2 i32)
    (local $c9 i32)
    (local $sat i64)
    (local $ratio f64)

    (local.set $f10 (call $fib (i32.const 10)))
    (local.set $c0 (call $classify_op (i32.const 0) (i32.const 17) (i32.const 25)))
    (local.set $c2 (call $classify_op (i32.const 2) (i32.const 6) (i32.const 7)))
    (local.set $c9 (call $classify_op (i32.const 9) (i32.const 53) (i32.const 15)))
    (local.set $sat (call $sat_casts (f64.const 1e20) (f64.const -12.5)))
    (local.set $ratio (f64.mul (f64.convert_i32_s (local.get $f10)) (f64.const 0.5)))

    (call $trace_i32 (mem.data $lbl_fib10)   (i32.const 0) (i32.const 5) (local.get $f10))
    (call $trace_i32 (mem.data $lbl_op_add)  (i32.const 0) (i32.const 6) (local.get $c0))
    (call $trace_i32 (mem.data $lbl_op_mul)  (i32.const 0) (i32.const 6) (local.get $c2))
    (call $trace_i32 (mem.data $lbl_op_xor)  (i32.const 0) (i32.const 6) (local.get $c9))
    (call $trace_i64 (mem.data $lbl_sat_sum) (i32.const 0) (i32.const 7) (local.get $sat))
    (call $trace_f64 (mem.data $lbl_ratio)   (i32.const 0) (i32.const 5) (local.get $ratio))

    (i32.add (i32.add (i32.add (local.get $c0) (local.get $f10)) (local.get $c2)) (local.get $c9))
  )
)
