;; Hand-lowered Optrich WAT from real idiomatic rustc LLVM IR: 09_zero_copy_kv_parser/parser.ll
;; KvEntry<'a> (32 bytes): key (&[u8]: ptr [off@+0, h@+4], len:i64 @+8), val (&[u8]: ptr [off@+16, h@+20], len:i64 @+24)
(module
  ;; parser::parse_kv(input: &[u8], out: &mut [KvEntry]) -> usize
  (func (export "_RNvCshDcDplxbnx4_6parser8parse_kv")
    (param $in_h handle) (param $in_off i32) (param $in_len i64)
    (param $out_h handle) (param $out_off i32) (param $out_len i64) (result i64)
    (local $pos i64)
    (local $count i64)
    (local $ks i64) (local $kl i64)
    (local $vs i64) (local $vl i64)
    (local $eoff i32)

    (block $done
      (loop $outer
        (br_if $done (i64.ge_u (local.get $pos) (local.get $in_len)))
        (br_if $done (i64.ge_u (local.get $count) (local.get $out_len)))

        (local.set $ks (local.get $pos))
        (block $k_done
          (loop $k_lp
            (br_if $k_done (i64.ge_u (local.get $pos) (local.get $in_len)))
            (br_if $k_done (i32.eq (mem.read_u8 (local.get $in_h) (i32.add (local.get $in_off) (i32.wrap_i64 (local.get $pos)))) (i32.const 61))) ;; '='
            (local.set $pos (i64.add (local.get $pos) (i64.const 1)))
            (br $k_lp)
          )
        )
        (local.set $kl (i64.sub (local.get $pos) (local.get $ks)))
        (if (i64.lt_u (local.get $pos) (local.get $in_len))
          (then (local.set $pos (i64.add (local.get $pos) (i64.const 1)))))

        (local.set $vs (local.get $pos))
        (block $v_done
          (loop $v_lp
            (br_if $v_done (i64.ge_u (local.get $pos) (local.get $in_len)))
            (br_if $v_done (i32.eq (mem.read_u8 (local.get $in_h) (i32.add (local.get $in_off) (i32.wrap_i64 (local.get $pos)))) (i32.const 59))) ;; ';'
            (local.set $pos (i64.add (local.get $pos) (i64.const 1)))
            (br $v_lp)
          )
        )
        (local.set $vl (i64.sub (local.get $pos) (local.get $vs)))
        (if (i64.lt_u (local.get $pos) (local.get $in_len))
          (then (local.set $pos (i64.add (local.get $pos) (i64.const 1)))))

        ;; Write KvEntry<'a> sub-slices pointing directly into caller's $in_h handle
        (local.set $eoff (i32.add (local.get $out_off) (i32.mul (i32.wrap_i64 (local.get $count)) (i32.const 32))))
        (mem.write_i32    (local.get $out_h) (local.get $eoff)                        (i32.add (local.get $in_off) (i32.wrap_i64 (local.get $ks))))
        (mem.write_handle (local.get $out_h) (i32.add (local.get $eoff) (i32.const 4)) (local.get $in_h))
        (mem.write_i64    (local.get $out_h) (i32.add (local.get $eoff) (i32.const 8)) (local.get $kl))
        (mem.write_i32    (local.get $out_h) (i32.add (local.get $eoff) (i32.const 16)) (i32.add (local.get $in_off) (i32.wrap_i64 (local.get $vs))))
        (mem.write_handle (local.get $out_h) (i32.add (local.get $eoff) (i32.const 20)) (local.get $in_h))
        (mem.write_i64    (local.get $out_h) (i32.add (local.get $eoff) (i32.const 24)) (local.get $vl))

        (local.set $count (i64.add (local.get $count) (i64.const 1)))
        (br $outer)
      )
    )
    (local.get $count)
  )
)
