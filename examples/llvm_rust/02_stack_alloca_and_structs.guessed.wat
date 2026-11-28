;; Hand-lowered Optrich WAT from real rustc LLVM IR: 02_stack_alloca_and_structs.ll
;; Exercises: per-function alloca frame block (r @ +0, arr @ +16, address-taken scalar bonus @ +48 -> 52 bytes), GEP, load/store
(module
  (import "host" "trace_i32"       (func $trace_i32       (param handle i32 i32 i32)))
  (import "host" "trace_mem_stats" (func $trace_mem_stats (param handle i32 i32)))

  (data $lbl_origin_x "origin_x")
  (data $lbl_origin_y "origin_y")
  (data $lbl_area     "area")
  (data $lbl_bonus    "bonus")
  (data $lbl_arr_sum  "arr_sum")
  (data $lbl_in_frame "in_frame")

  (func $translate_point (param $p_h handle) (param $p_off i32) (param $dx i32) (param $dy i32)
    (mem.write_i32 (local.get $p_h) (local.get $p_off)
      (i32.add (mem.read_i32 (local.get $p_h) (local.get $p_off)) (local.get $dx)))
    (mem.write_i32 (local.get $p_h) (i32.add (local.get $p_off) (i32.const 4))
      (i32.add (mem.read_i32 (local.get $p_h) (i32.add (local.get $p_off) (i32.const 4))) (local.get $dy)))
  )

  ;; Updates an address-taken scalar local (&mut i32) in the caller's stack frame
  (func $add_in_place (param $dst_h handle) (param $dst_off i32) (param $delta i32)
    (mem.write_i32 (local.get $dst_h) (local.get $dst_off)
      (i32.add (mem.read_i32 (local.get $dst_h) (local.get $dst_off)) (local.get $delta)))
  )

  (func $rect_area (param $r_h handle) (param $r_off i32) (result i32)
    (i32.mul
      (mem.read_i32 (local.get $r_h) (i32.add (local.get $r_off) (i32.const 12)))
      (mem.read_i32 (local.get $r_h) (i32.add (local.get $r_off) (i32.const 8))))
  )

  (func $sum_array (param $arr_h handle) (param $arr_off i32) (result i32)
    (local $s i32)
    (local $i i32)
    (block $done
      (loop $hdr
        (br_if $done (i32.ge_u (local.get $i) (i32.const 8)))
        (local.set $s
          (i32.add (local.get $s)
            (mem.read_i32 (local.get $arr_h)
              (i32.add (local.get $arr_off) (i32.shl (local.get $i) (i32.const 2))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $hdr)
      )
    )
    (local.get $s)
  )

  ;; Frame layout: %r [16 x i8] @ +0, %arr [32 x i8] @ +16, %bonus [4 x i8] @ +48 (total 52 bytes)
  (func (export "main") (result i32)
    (local $frame handle)
    (local $area i32)
    (local $bonus i32)
    (local $total i32)
    (local $rx i32)
    (local $ry i32)
    (local $ret i32)

    (local.set $frame (mem.alloc (i32.const 52)))

    ;; store Rect r = { {10, 20}, 7, 6 } at frame + 0
    (mem.write_i32 (local.get $frame) (i32.const 0)  (i32.const 10))
    (mem.write_i32 (local.get $frame) (i32.const 4)  (i32.const 20))
    (mem.write_i32 (local.get $frame) (i32.const 8)  (i32.const 7))
    (mem.write_i32 (local.get $frame) (i32.const 12) (i32.const 6))

    (call $translate_point (local.get $frame) (i32.const 0) (i32.const 5) (i32.const -3))
    (local.set $area (call $rect_area (local.get $frame) (i32.const 0)))

    ;; Address-taken scalar local `bonus` at frame + 48, passed as (&mut bonus) = ($frame, 48)
    (mem.write_i32 (local.get $frame) (i32.const 48) (i32.const 10))
    (call $add_in_place (local.get $frame) (i32.const 48) (i32.const 15))
    (local.set $bonus (mem.read_i32 (local.get $frame) (i32.const 48)))

    ;; store arr at frame + 16
    (local.set $rx (mem.read_i32 (local.get $frame) (i32.const 0)))
    (local.set $ry (mem.read_i32 (local.get $frame) (i32.const 4)))
    (mem.write_i32 (local.get $frame) (i32.const 16) (local.get $rx))
    (mem.write_i32 (local.get $frame) (i32.const 20) (i32.const 2))
    (mem.write_i32 (local.get $frame) (i32.const 24) (i32.const 3))
    (mem.write_i32 (local.get $frame) (i32.const 28) (i32.const 4))
    (mem.write_i32 (local.get $frame) (i32.const 32) (i32.const 5))
    (mem.write_i32 (local.get $frame) (i32.const 36) (i32.const 6))
    (mem.write_i32 (local.get $frame) (i32.const 40) (i32.const 7))
    (mem.write_i32 (local.get $frame) (i32.const 44) (local.get $ry))

    (local.set $total (call $sum_array (local.get $frame) (i32.const 16)))

    (call $trace_i32       (mem.data $lbl_origin_x) (i32.const 0) (i32.const 8) (local.get $rx))
    (call $trace_i32       (mem.data $lbl_origin_y) (i32.const 0) (i32.const 8) (local.get $ry))
    (call $trace_i32       (mem.data $lbl_area)     (i32.const 0) (i32.const 4) (local.get $area))
    (call $trace_i32       (mem.data $lbl_bonus)    (i32.const 0) (i32.const 5) (local.get $bonus))
    (call $trace_i32       (mem.data $lbl_arr_sum)  (i32.const 0) (i32.const 7) (local.get $total))
    (call $trace_mem_stats (mem.data $lbl_in_frame) (i32.const 0) (i32.const 8))

    (local.set $ret (i32.add (i32.add (local.get $total) (local.get $area)) (local.get $bonus)))
    (mem.free (local.get $frame))
    (local.get $ret)
  )
)
