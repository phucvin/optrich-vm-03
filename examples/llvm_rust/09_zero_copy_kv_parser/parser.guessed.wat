;; Hand-lowered Optrich WAT from real rustc LLVM IR: 09_zero_copy_kv_parser/parser.ll
;; KvEntry (32 bytes): key_ptr [off@+0, h@+4], key_len u32 @+8, val_ptr [off@+16, h@+20], val_len u32 @+24
(module
  (func (export "parse_kv")
    (param $in_h handle) (param $in_off i32) (param $len i32)
    (param $out_h handle) (param $out_off i32) (param $max_entries i32) (result i32)
    (local $pos i32)
    (local $count i32)
    (local $ks i32) (local $kl i32)
    (local $vs i32) (local $vl i32)
    (local $eoff i32)

    (block $done
      (loop $outer
        (br_if $done (i32.ge_u (local.get $pos) (local.get $len)))
        (br_if $done (i32.ge_u (local.get $count) (local.get $max_entries)))

        (local.set $ks (local.get $pos))
        (block $k_done
          (loop $k_lp
            (br_if $k_done (i32.ge_u (local.get $pos) (local.get $len)))
            (br_if $k_done (i32.eq (mem.read_u8 (local.get $in_h) (i32.add (local.get $in_off) (local.get $pos))) (i32.const 61))) ;; '='
            (local.set $pos (i32.add (local.get $pos) (i32.const 1)))
            (br $k_lp)
          )
        )
        (local.set $kl (i32.sub (local.get $pos) (local.get $ks)))
        (if (i32.lt_u (local.get $pos) (local.get $len))
          (then (local.set $pos (i32.add (local.get $pos) (i32.const 1)))))

        (local.set $vs (local.get $pos))
        (block $v_done
          (loop $v_lp
            (br_if $v_done (i32.ge_u (local.get $pos) (local.get $len)))
            (br_if $v_done (i32.eq (mem.read_u8 (local.get $in_h) (i32.add (local.get $in_off) (local.get $pos))) (i32.const 59))) ;; ';'
            (local.set $pos (i32.add (local.get $pos) (i32.const 1)))
            (br $v_lp)
          )
        )
        (local.set $vl (i32.sub (local.get $pos) (local.get $vs)))
        (if (i32.lt_u (local.get $pos) (local.get $len))
          (then (local.set $pos (i32.add (local.get $pos) (i32.const 1)))))

        ;; Write KvEntry pointing directly into caller's $in_h handle (zero copy!)
        (local.set $eoff (i32.add (local.get $out_off) (i32.mul (local.get $count) (i32.const 32))))
        (mem.write_i32    (local.get $out_h) (local.get $eoff)                        (i32.add (local.get $in_off) (local.get $ks)))
        (mem.write_handle (local.get $out_h) (i32.add (local.get $eoff) (i32.const 4)) (local.get $in_h))
        (mem.write_i32    (local.get $out_h) (i32.add (local.get $eoff) (i32.const 8)) (local.get $kl))
        (mem.write_i32    (local.get $out_h) (i32.add (local.get $eoff) (i32.const 16)) (i32.add (local.get $in_off) (local.get $vs)))
        (mem.write_handle (local.get $out_h) (i32.add (local.get $eoff) (i32.const 20)) (local.get $in_h))
        (mem.write_i32    (local.get $out_h) (i32.add (local.get $eoff) (i32.const 24)) (local.get $vl))

        (local.set $count (i32.add (local.get $count) (i32.const 1)))
        (br $outer)
      )
    )
    (local.get $count)
  )
)
