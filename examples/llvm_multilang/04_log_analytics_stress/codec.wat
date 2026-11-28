(module
  (func $fn_rle_compress (export "rle_compress") (param $v_0_0 handle) (param $v_0_1 i32) (param $v_1 i64) (param $v_2_0 handle) (param $v_2_1 i32) (param $v_3 i64) (result i64)
    (local $v_7_1 i32)
    (local $v_8_1 i32)
    (local $v_9_1 i32)
    (local $v_11 i64)
    (local $v_12 i64)
    (local $v_13 i64)
    (local $v_17 i32)
    (local $v_19 i64)
    (local $v_20 i64)
    (local $v_22 i32)
    (local $v_25 i64)
    (local $v_26 i64)
    (local $v_31 i64)
    (local $v_32 i64)
    (local $v_37 i64)
    (local $v_42_1 i32)
    (local $v_44 i32)
    (local $v_47 i64)
    (local $v_48 i64)
    (local $v_49 i64)
    (local $v_52_1 i32)
    (local $v_53 i32)
    (local $v_55 i32)
    (local $v_59 i32)
    (local $v_62 i64)
    (local $v_63 i64)
    (local $v_68 i64)
    (local $v_69 i64)
    (local $v_70 i64)
    (local $v_79_1 i32)
    (local $v_80 i64)
    (local $v_83 i64)
    (local $v_85 i64)
    (local $v_86 i64)
    (local $v_87 i64)
    (local $v_89 i32)
    (local $v_93 i32)
    (local $v_97 i32)
    (local $v_101 i32)
    (local $v_102 i64)
    (local $v_104 i64)
    (local $v_105 i64)
    (local $v_108 i64)
    (local $v_109 i64)
    (local $v_110 i64)
    (local $v_113 i64)
    (local $v_114 i64)
    (local $v_115 i64)
    (local $v_117 i32)
    (local $v_118 i64)
    (local $v_120 i64)
    (local $v_121 i64)
    (local $v_124 i64)
    (local $v_125 i64)
    (local $v_128 i64)
    (block $__blk_22
      ;; 0
      (br_if $__blk_22 (i64.eqz (local.get $v_1)))
      ;; 6
      (local.set $v_7_1 (i32.add (local.get $v_2_1) (i32.const 1)))
      (local.set $v_8_1 (i32.add (local.get $v_2_1) (i32.const 2)))
      (local.set $v_9_1 (i32.add (local.get $v_2_1) (i32.const 3)))
      (local.set $v_11 (i64.const 0))
      (local.set $v_12 (i64.const 0))
      (loop $__loop_2
        (block $__blk_21
          (block $__blk_19
            (block $__blk_7
              ;; 10
              (local.set $v_13 (i64.add (local.get $v_12) (i64.const 1)))
              (br_if $__blk_7 (i32.eqz (i64.lt_u (local.get $v_13) (local.get $v_1))))
              ;; 15
              (local.set $v_17 (mem.read_u8 (local.get $v_0_0) (i32.add (local.get $v_0_1) (i32.wrap_i64 (local.get $v_12)))))
              (local.set $v_19 (local.get $v_13))
              (local.set $v_20 (i64.const 1))
              (block $__blk_6
                (loop $__loop_4
                  ;; 18
                  (local.set $v_22 (mem.read_u8 (local.get $v_0_0) (i32.add (local.get $v_0_1) (i32.wrap_i64 (local.get $v_19)))))
                  (if (i32.eqz (i32.eq (i32.and (local.get $v_22) (i32.const 255)) (i32.and (local.get $v_17) (i32.const 255)))) (then
                    (local.set $v_31 (local.get $v_20))
                    (local.set $v_32 (local.get $v_19))
                    (br $__blk_6)
                  ))
                  ;; 24
                  (local.set $v_25 (i64.add (local.get $v_20) (i64.const 1)))
                  (local.set $v_26 (i64.add (local.get $v_25) (local.get $v_12)))
                  (if (i32.and (i32.and (i64.lt_u (local.get $v_20) (i64.const 129)) (i64.lt_u (local.get $v_26) (local.get $v_1))) (i32.const 1))
                    (then
                      (local.set $v_19 (local.get $v_26))
                      (local.set $v_20 (local.get $v_25))
                      (br $__loop_4)
                    )
                    (else
                      (local.set $v_31 (local.get $v_25))
                      (local.set $v_32 (local.get $v_26))
                    ))
                )
              )
              ;; 30
              (br_if $__blk_19 (i64.gt_u (local.get $v_31) (i64.const 2)))
            )
            (block $__blk_12
              ;; 34
              (if (i64.lt_u (local.get $v_12) (local.get $v_1))
                (then
                  (local.set $v_47 (i64.const 0))
                  (local.set $v_48 (local.get $v_12))
                )
                (else
                  (local.set $v_68 (local.get $v_12))
                  (local.set $v_69 (i64.const 0))
                  (br $__blk_12)
                ))
              (loop $__loop_8
                (block $__blk_11
                  ;; 46
                  (local.set $v_49 (i64.add (local.get $v_48) (i64.const 2)))
                  (br_if $__blk_11 (i32.eqz (i64.lt_u (local.get $v_49) (local.get $v_1))))
                  ;; 51
                  (local.set $v_52_1 (i32.add (local.get $v_0_1) (i32.wrap_i64 (local.get $v_48))))
                  (local.set $v_53 (mem.read_u8 (local.get $v_0_0) (local.get $v_52_1)))
                  (local.set $v_55 (mem.read_u8 (local.get $v_0_0) (i32.add (local.get $v_52_1) (i32.const 1))))
                  (br_if $__blk_11 (i32.eqz (i32.eq (i32.and (local.get $v_53) (i32.const 255)) (i32.and (local.get $v_55) (i32.const 255)))))
                  ;; 57
                  (local.set $v_59 (mem.read_u8 (local.get $v_0_0) (i32.add (local.get $v_0_1) (i32.wrap_i64 (local.get $v_49)))))
                  (if (i32.eq (i32.and (local.get $v_53) (i32.const 255)) (i32.and (local.get $v_59) (i32.const 255))) (then
                    (local.set $v_68 (local.get $v_48))
                    (local.set $v_69 (local.get $v_47))
                    (br $__blk_12)
                  ))
                )
                ;; 61
                (local.set $v_62 (i64.add (local.get $v_48) (i64.const 1)))
                (local.set $v_63 (i64.add (local.get $v_47) (i64.const 1)))
                (if (select (i64.lt_u (local.get $v_47) (i64.const 127)) (i32.const 0) (i64.lt_u (local.get $v_62) (local.get $v_1)))
                  (then
                    (local.set $v_47 (local.get $v_63))
                    (local.set $v_48 (local.get $v_62))
                    (br $__loop_8)
                  )
                  (else
                    (local.set $v_68 (local.get $v_62))
                    (local.set $v_69 (local.get $v_63))
                  ))
              )
            )
            ;; 67
            (local.set $v_70 (i64.add (local.get $v_11) (i64.const 1)))
            (if (i64.gt_u (i64.add (local.get $v_69) (local.get $v_70)) (local.get $v_3)) (then
              (local.set $v_128 (i64.const 0))
              (br $__blk_22)
            ))
            ;; 73
            (mem.write_u8 (local.get $v_2_0) (i32.add (local.get $v_2_1) (i32.wrap_i64 (local.get $v_11))) (i32.add (i32.and (i32.wrap_i64 (local.get $v_69)) (i32.const 255)) (i32.const -1)))
            (if (i64.eqz (local.get $v_69)) (then
              (local.set $v_124 (local.get $v_68))
              (local.set $v_125 (local.get $v_70))
              (br $__blk_21)
            ))
            (block $__blk_17
              ;; 78
              (local.set $v_79_1 (i32.add (local.get $v_0_1) (i32.wrap_i64 (local.get $v_12))))
              (local.set $v_80 (i64.and (local.get $v_69) (i64.const 3)))
              (if (i64.lt_u (local.get $v_69) (i64.const 4)) (then
                (local.set $v_108 (i64.const 0))
                (local.set $v_109 (i64.const 0))
                (local.set $v_110 (local.get $v_70))
                (br $__blk_17)
              ))
              ;; 82
              (local.set $v_83 (i64.and (local.get $v_69) (i64.const -4)))
              (local.set $v_85 (i64.const 0))
              (local.set $v_86 (local.get $v_70))
              (local.set $v_87 (i64.const 0))
              (loop $__loop_16
                ;; 84
                (local.set $v_89 (mem.read_u8 (local.get $v_0_0) (i32.add (local.get $v_79_1) (i32.wrap_i64 (local.get $v_85)))))
                (mem.write_u8 (local.get $v_2_0) (i32.add (local.get $v_2_1) (i32.wrap_i64 (local.get $v_86))) (local.get $v_89))
                (local.set $v_93 (mem.read_u8 (local.get $v_0_0) (i32.add (local.get $v_79_1) (i32.wrap_i64 (i64.or (local.get $v_85) (i64.const 1))))))
                (mem.write_u8 (local.get $v_2_0) (i32.add (local.get $v_7_1) (i32.wrap_i64 (local.get $v_86))) (local.get $v_93))
                (local.set $v_97 (mem.read_u8 (local.get $v_0_0) (i32.add (local.get $v_79_1) (i32.wrap_i64 (i64.or (local.get $v_85) (i64.const 2))))))
                (mem.write_u8 (local.get $v_2_0) (i32.add (local.get $v_8_1) (i32.wrap_i64 (local.get $v_86))) (local.get $v_97))
                (local.set $v_101 (mem.read_u8 (local.get $v_0_0) (i32.add (local.get $v_79_1) (i32.wrap_i64 (i64.or (local.get $v_85) (i64.const 3))))))
                (local.set $v_102 (i64.add (local.get $v_86) (i64.const 4)))
                (mem.write_u8 (local.get $v_2_0) (i32.add (local.get $v_9_1) (i32.wrap_i64 (local.get $v_86))) (local.get $v_101))
                (local.set $v_104 (i64.add (local.get $v_85) (i64.const 4)))
                (local.set $v_105 (i64.add (local.get $v_87) (i64.const 4)))
                (if (i64.eq (local.get $v_105) (local.get $v_83))
                  (then
                    (local.set $v_108 (local.get $v_102))
                    (local.set $v_109 (local.get $v_104))
                    (local.set $v_110 (local.get $v_102))
                  )
                  (else
                    (local.set $v_85 (local.get $v_104))
                    (local.set $v_86 (local.get $v_102))
                    (local.set $v_87 (local.get $v_105))
                    (br $__loop_16)
                  ))
              )
            )
            ;; 107
            (if (i64.eqz (local.get $v_80))
              (then
                (local.set $v_124 (local.get $v_68))
                (local.set $v_125 (local.get $v_108))
                (br $__blk_21)
              )
              (else
                (local.set $v_113 (local.get $v_109))
                (local.set $v_114 (local.get $v_110))
                (local.set $v_115 (i64.const 0))
              ))
            (loop $__loop_18
              ;; 112
              (local.set $v_117 (mem.read_u8 (local.get $v_0_0) (i32.add (local.get $v_79_1) (i32.wrap_i64 (local.get $v_113)))))
              (local.set $v_118 (i64.add (local.get $v_114) (i64.const 1)))
              (mem.write_u8 (local.get $v_2_0) (i32.add (local.get $v_2_1) (i32.wrap_i64 (local.get $v_114))) (local.get $v_117))
              (local.set $v_120 (i64.add (local.get $v_113) (i64.const 1)))
              (local.set $v_121 (i64.add (local.get $v_115) (i64.const 1)))
              (if (i64.eq (local.get $v_121) (local.get $v_80))
                (then
                  (local.set $v_124 (local.get $v_68))
                  (local.set $v_125 (local.get $v_118))
                  (br $__blk_21)
                )
                (else
                  (local.set $v_113 (local.get $v_120))
                  (local.set $v_114 (local.get $v_118))
                  (local.set $v_115 (local.get $v_121))
                  (br $__loop_18)
                ))
            )
          )
          ;; 36
          (local.set $v_37 (i64.add (local.get $v_11) (i64.const 2)))
          (if (i64.gt_u (local.get $v_37) (local.get $v_3)) (then
            (local.set $v_128 (i64.const 0))
            (br $__blk_22)
          ))
          ;; 39
          (local.set $v_42_1 (i32.add (local.get $v_2_1) (i32.wrap_i64 (local.get $v_11))))
          (mem.write_u8 (local.get $v_2_0) (local.get $v_42_1) (i32.add (i32.and (i32.wrap_i64 (local.get $v_31)) (i32.const 255)) (i32.const 125)))
          (local.set $v_44 (mem.read_u8 (local.get $v_0_0) (i32.add (local.get $v_0_1) (i32.wrap_i64 (local.get $v_12)))))
          (mem.write_u8 (local.get $v_2_0) (i32.add (local.get $v_42_1) (i32.const 1)) (local.get $v_44))
          (local.set $v_124 (local.get $v_32))
          (local.set $v_125 (local.get $v_37))
        )
        ;; 123
        (if (i64.lt_u (local.get $v_124) (local.get $v_1))
          (then
            (local.set $v_11 (local.get $v_125))
            (local.set $v_12 (local.get $v_124))
            (br $__loop_2)
          )
          (else
            (local.set $v_128 (local.get $v_125))
          ))
      )
    )
    ;; 127
    (return (local.get $v_128))
  )
  (func $fn_rle_decompress (export "rle_decompress") (param $v_0_0 handle) (param $v_0_1 i32) (param $v_1 i64) (param $v_2_0 handle) (param $v_2_1 i32) (param $v_3 i64) (result i64)
    (local $v_7_1 i32)
    (local $v_8_1 i32)
    (local $v_9_1 i32)
    (local $v_10_1 i32)
    (local $v_11_1 i32)
    (local $v_12_1 i32)
    (local $v_14 i64)
    (local $v_15 i64)
    (local $v_16 i64)
    (local $v_18 i32)
    (local $v_22 i64)
    (local $v_23 i64)
    (local $v_29 i64)
    (local $v_32 i64)
    (local $v_33 i64)
    (local $v_34 i64)
    (local $v_35 i64)
    (local $v_37 i32)
    (local $v_38 i64)
    (local $v_40 i64)
    (local $v_43 i64)
    (local $v_44 i64)
    (local $v_45 i64)
    (local $v_48 i64)
    (local $v_49 i64)
    (local $v_51 i32)
    (local $v_54 i32)
    (local $v_57 i32)
    (local $v_59 i64)
    (local $v_61 i32)
    (local $v_62 i64)
    (local $v_70 i64)
    (local $v_71 i64)
    (local $v_75 i32)
    (local $v_76 i64)
    (local $v_79 i64)
    (local $v_80 i64)
    (local $v_83 i64)
    (local $__t0 i32)
    (block $__blk_12
      ;; 0
      (br_if $__blk_12 (i64.eqz (local.get $v_1)))
      ;; 6
      (local.set $v_7_1 (i32.add (local.get $v_0_1) (i32.const 1)))
      (local.set $v_8_1 (i32.add (local.get $v_2_1) (i32.const 1)))
      (local.set $v_9_1 (i32.add (local.get $v_0_1) (i32.const 2)))
      (local.set $v_10_1 (i32.add (local.get $v_2_1) (i32.const 2)))
      (local.set $v_11_1 (i32.add (local.get $v_0_1) (i32.const 3)))
      (local.set $v_12_1 (i32.add (local.get $v_2_1) (i32.const 3)))
      (local.set $v_14 (i64.const 0))
      (local.set $v_15 (i64.const 0))
      (loop $__loop_2
        (block $__blk_11
          (block $__blk_6
            ;; 13
            (local.set $v_16 (i64.add (local.get $v_14) (i64.const 1)))
            (local.set $v_18 (mem.read_u8 (local.get $v_0_0) (i32.add (local.get $v_0_1) (i32.wrap_i64 (local.get $v_14)))))
            (br_if $__blk_6 (i32.gt_s (i32.extend8_s (local.get $v_18)) (i32.const -1)))
            ;; 65
            (if (i32.eqz (i64.lt_u (local.get $v_16) (local.get $v_1))) (then
              (local.set $v_83 (i64.const 0))
              (br $__blk_12)
            ))
            ;; 67
            (local.set $v_70 (i64.extend_i32_u (i32.and (i32.add (i32.and (local.get $v_18) (i32.const 127)) (i32.const 3)) (i32.const 255))))
            (local.set $v_71 (i64.add (local.get $v_15) (local.get $v_70)))
            (if (i64.gt_u (local.get $v_71) (local.get $v_3)) (then
              (local.set $v_83 (i64.const 0))
              (br $__blk_12)
            ))
            ;; 73
            (local.set $v_75 (mem.read_u8 (local.get $v_0_0) (i32.add (local.get $v_0_1) (i32.wrap_i64 (local.get $v_16)))))
            (local.set $v_76 (i64.add (local.get $v_14) (i64.const 2)))
            (local.set $__t0 (i32.wrap_i64 (local.get $v_70)))
            (if (local.get $__t0) (then (mem.fill (local.get $v_2_0) (i32.add (local.get $v_2_1) (i32.wrap_i64 (local.get $v_15))) (local.get $v_75) (local.get $__t0))))
            (local.set $v_79 (local.get $v_71))
            (local.set $v_80 (local.get $v_76))
            (br $__blk_11)
          )
          ;; 20
          (local.set $v_22 (i64.extend_i32_u (i32.and (i32.add (local.get $v_18) (i32.const 1)) (i32.const 255))))
          (local.set $v_23 (i64.add (local.get $v_16) (local.get $v_22)))
          (if (i32.and (i32.or (i64.gt_u (local.get $v_23) (local.get $v_1)) (i64.gt_u (i64.add (local.get $v_15) (local.get $v_22)) (local.get $v_3))) (i32.const 1)) (then
            (local.set $v_83 (i64.const 0))
            (br $__blk_12)
          ))
          (block $__blk_9
            ;; 28
            (local.set $v_29 (i64.and (local.get $v_22) (i64.const 3)))
            (if (i64.eqz (local.get $v_29))
              (then
                (local.set $v_43 (i64.const 0))
                (local.set $v_44 (local.get $v_16))
                (local.set $v_45 (local.get $v_15))
                (br $__blk_9)
              )
              (else
                (local.set $v_32 (local.get $v_16))
                (local.set $v_33 (local.get $v_15))
                (local.set $v_34 (i64.const 0))
              ))
            (loop $__loop_8
              ;; 31
              (local.set $v_35 (i64.add (local.get $v_32) (i64.const 1)))
              (local.set $v_37 (mem.read_u8 (local.get $v_0_0) (i32.add (local.get $v_0_1) (i32.wrap_i64 (local.get $v_32)))))
              (local.set $v_38 (i64.add (local.get $v_33) (i64.const 1)))
              (mem.write_u8 (local.get $v_2_0) (i32.add (local.get $v_2_1) (i32.wrap_i64 (local.get $v_33))) (local.get $v_37))
              (local.set $v_40 (i64.add (local.get $v_34) (i64.const 1)))
              (if (i64.eq (local.get $v_40) (local.get $v_29))
                (then
                  (local.set $v_43 (local.get $v_38))
                  (local.set $v_44 (local.get $v_35))
                  (local.set $v_45 (local.get $v_38))
                )
                (else
                  (local.set $v_32 (local.get $v_35))
                  (local.set $v_33 (local.get $v_38))
                  (local.set $v_34 (local.get $v_40))
                  (br $__loop_8)
                ))
            )
          )
          ;; 42
          (if (i32.lt_u (i32.and (local.get $v_18) (i32.const 255)) (i32.const 3))
            (then
              (local.set $v_79 (local.get $v_43))
              (local.set $v_80 (local.get $v_23))
              (br $__blk_11)
            )
            (else
              (local.set $v_48 (local.get $v_44))
              (local.set $v_49 (local.get $v_45))
            ))
          (loop $__loop_10
            ;; 47
            (local.set $v_51 (mem.read_u8 (local.get $v_0_0) (i32.add (local.get $v_0_1) (i32.wrap_i64 (local.get $v_48)))))
            (mem.write_u8 (local.get $v_2_0) (i32.add (local.get $v_2_1) (i32.wrap_i64 (local.get $v_49))) (local.get $v_51))
            (local.set $v_54 (mem.read_u8 (local.get $v_0_0) (i32.add (local.get $v_7_1) (i32.wrap_i64 (local.get $v_48)))))
            (mem.write_u8 (local.get $v_2_0) (i32.add (local.get $v_8_1) (i32.wrap_i64 (local.get $v_49))) (local.get $v_54))
            (local.set $v_57 (mem.read_u8 (local.get $v_0_0) (i32.add (local.get $v_9_1) (i32.wrap_i64 (local.get $v_48)))))
            (mem.write_u8 (local.get $v_2_0) (i32.add (local.get $v_10_1) (i32.wrap_i64 (local.get $v_49))) (local.get $v_57))
            (local.set $v_59 (i64.add (local.get $v_48) (i64.const 4)))
            (local.set $v_61 (mem.read_u8 (local.get $v_0_0) (i32.add (local.get $v_11_1) (i32.wrap_i64 (local.get $v_48)))))
            (local.set $v_62 (i64.add (local.get $v_49) (i64.const 4)))
            (mem.write_u8 (local.get $v_2_0) (i32.add (local.get $v_12_1) (i32.wrap_i64 (local.get $v_49))) (local.get $v_61))
            (if (i64.eq (local.get $v_59) (local.get $v_23))
              (then
                (local.set $v_79 (local.get $v_62))
                (local.set $v_80 (local.get $v_23))
              )
              (else
                (local.set $v_48 (local.get $v_59))
                (local.set $v_49 (local.get $v_62))
                (br $__loop_10)
              ))
          )
        )
        ;; 78
        (if (i64.lt_u (local.get $v_80) (local.get $v_1))
          (then
            (local.set $v_14 (local.get $v_80))
            (local.set $v_15 (local.get $v_79))
            (br $__loop_2)
          )
          (else
            (local.set $v_83 (local.get $v_79))
          ))
      )
    )
    ;; 82
    (return (local.get $v_83))
  )
  (func $fn_fnv1a_32 (export "fnv1a_32") (param $v_0_0 handle) (param $v_0_1 i32) (param $v_1 i64) (result i32)
    (local $v_5 i64)
    (local $v_8 i64)
    (local $v_10 i32)
    (local $v_11 i64)
    (local $v_12 i32)
    (local $v_15 i64)
    (local $v_16 i32)
    (local $v_17 i64)
    (local $v_19 i32)
    (local $v_22 i32)
    (local $v_23 i64)
    (local $v_24 i64)
    (local $v_27 i32)
    (local $v_29 i64)
    (local $v_30 i32)
    (local $v_31 i64)
    (local $v_33 i32)
    (local $v_39 i32)
    (local $v_45 i32)
    (local $v_51 i32)
    (local $v_54 i32)
    (local $v_55 i64)
    (local $v_56 i64)
    (block $__blk_6
      ;; 0
      (br_if $__blk_6 (i64.eqz (local.get $v_1)))
      (block $__blk_4
        ;; 4
        (local.set $v_5 (i64.and (local.get $v_1) (i64.const 3)))
        (if (i64.lt_u (local.get $v_1) (i64.const 4)) (then
          (local.set $v_10 (i32.const 0))
          (local.set $v_11 (i64.const 0))
          (local.set $v_12 (i32.const -2128831035))
          (br $__blk_4)
        ))
        ;; 7
        (local.set $v_8 (i64.and (local.get $v_1) (i64.const -4)))
        (local.set $v_29 (i64.const 0))
        (local.set $v_30 (i32.const -2128831035))
        (local.set $v_31 (i64.const 0))
        (loop $__loop_3
          ;; 28
          (local.set $v_33 (mem.read_u8 (local.get $v_0_0) (i32.add (local.get $v_0_1) (i32.wrap_i64 (local.get $v_29)))))
          (local.set $v_39 (mem.read_u8 (local.get $v_0_0) (i32.add (local.get $v_0_1) (i32.wrap_i64 (i64.or (local.get $v_29) (i64.const 1))))))
          (local.set $v_45 (mem.read_u8 (local.get $v_0_0) (i32.add (local.get $v_0_1) (i32.wrap_i64 (i64.or (local.get $v_29) (i64.const 2))))))
          (local.set $v_51 (mem.read_u8 (local.get $v_0_0) (i32.add (local.get $v_0_1) (i32.wrap_i64 (i64.or (local.get $v_29) (i64.const 3))))))
          (local.set $v_54 (i32.mul (i32.xor (i32.mul (i32.xor (i32.mul (i32.xor (i32.mul (i32.xor (local.get $v_30) (i32.and (local.get $v_33) (i32.const 255))) (i32.const 16777619)) (i32.and (local.get $v_39) (i32.const 255))) (i32.const 16777619)) (i32.and (local.get $v_45) (i32.const 255))) (i32.const 16777619)) (i32.and (local.get $v_51) (i32.const 255))) (i32.const 16777619)))
          (local.set $v_55 (i64.add (local.get $v_29) (i64.const 4)))
          (local.set $v_56 (i64.add (local.get $v_31) (i64.const 4)))
          (if (i64.eq (local.get $v_56) (local.get $v_8))
            (then
              (local.set $v_10 (local.get $v_54))
              (local.set $v_11 (local.get $v_55))
              (local.set $v_12 (local.get $v_54))
            )
            (else
              (local.set $v_29 (local.get $v_55))
              (local.set $v_30 (local.get $v_54))
              (local.set $v_31 (local.get $v_56))
              (br $__loop_3)
            ))
        )
      )
      ;; 9
      (if (i64.eqz (local.get $v_5))
        (then
          (local.set $v_27 (local.get $v_10))
          (br $__blk_6)
        )
        (else
          (local.set $v_15 (local.get $v_11))
          (local.set $v_16 (local.get $v_12))
          (local.set $v_17 (i64.const 0))
        ))
      (loop $__loop_5
        ;; 14
        (local.set $v_19 (mem.read_u8 (local.get $v_0_0) (i32.add (local.get $v_0_1) (i32.wrap_i64 (local.get $v_15)))))
        (local.set $v_22 (i32.mul (i32.xor (local.get $v_16) (i32.and (local.get $v_19) (i32.const 255))) (i32.const 16777619)))
        (local.set $v_23 (i64.add (local.get $v_15) (i64.const 1)))
        (local.set $v_24 (i64.add (local.get $v_17) (i64.const 1)))
        (if (i64.eq (local.get $v_24) (local.get $v_5))
          (then
            (local.set $v_27 (local.get $v_22))
          )
          (else
            (local.set $v_15 (local.get $v_23))
            (local.set $v_16 (local.get $v_22))
            (local.set $v_17 (local.get $v_24))
            (br $__loop_5)
          ))
      )
    )
    ;; 26
    (return (local.get $v_27))
  )
)
