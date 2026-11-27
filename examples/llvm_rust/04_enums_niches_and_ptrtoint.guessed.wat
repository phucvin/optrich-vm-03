;; Hand-lowered Optrich WAT from real rustc LLVM IR: 04_enums_niches_and_ptrtoint.ll
;; Exercises: ptrtoint/inttoptr 64-bit (handle<<32)|off, low-bit tagging, Option<&T> niche, Result<i32,i32>
(module
  (import "host" "trace_i32"       (func $trace_i32       (param handle i32 i32 i32)))
  (import "host" "trace_mem_stats" (func $trace_mem_stats (param handle i32 i32)))

  (data $lbl_tag        "tag")
  (data $lbl_ptr_eq     "ptr_eq")
  (data $lbl_some       "some")
  (data $lbl_none       "none")
  (data $lbl_ok         "ok")
  (data $lbl_err        "err")
  (data $lbl_after_free "after_free")

  ;; define i64 @tag_ptr(ptr %p, i64 %tag)
  (func $tag_ptr (export "tag_ptr") (param $p_h handle) (param $p_off i32) (param $tag i64) (result i64)
    (local $packed i64)
    ;; ptrtoint ptr %p to i64 -> (u64(handle.to_i32(h)) << 32) | u64(u32(off))
    (local.set $packed
      (i64.or
        (i64.shl (i64.extend_i32_u (handle.to_i32 (local.get $p_h))) (i64.const 32))
        (i64.extend_i32_u (local.get $p_off))))
    (i64.or (i64.and (local.get $tag) (i64.const 3)) (local.get $packed))
  )

  ;; define ptr @untag_ptr(i64 %tagged)
  (func $untag_ptr (export "untag_ptr") (param $tagged i64) (result handle i32)
    (local $clean i64)
    (local.set $clean (i64.and (local.get $tagged) (i64.const -4)))
    ;; inttoptr i64 -> (handle, i32)
    (handle.from_i32 (i32.wrap_i64 (i64.shr_u (local.get $clean) (i64.const 32))))
    (i32.wrap_i64 (local.get $clean))
  )

  ;; define i32 @read_opt_ref(ptr %0)
  (func $read_opt_ref (export "read_opt_ref") (param $p_h handle) (param $p_off i32) (result i32)
    (if (result i32) (i32.and (mem.is_null (local.get $p_h)) (i32.eqz (local.get $p_off)))
      (then (i32.const -1))
      (else (mem.read_i32 (local.get $p_h) (local.get $p_off))))
  )

  ;; define i64 @checked_div(i32 %a, i32 %b)  (packed Result<i32, i32>: tag in lo32, val in hi32)
  (func $checked_div (export "checked_div") (param $a i32) (param $b i32) (result i64)
    (if (result i64) (i32.eqz (local.get $b))
      (then (i64.const -425201762303)) ;; (i64(-99) << 32) | 1
      (else
        (if (i32.and (i32.eq (local.get $a) (i32.const -2147483648))
                     (i32.eq (local.get $b) (i32.const -1)))
          (then (unreachable)))
        (i64.shl (i64.extend_i32_u (i32.div_s (local.get $a) (local.get $b))) (i64.const 32))))
  )

  (func (export "main") (result i32)
    (local $raw_h handle)
    (local $raw_off i32)
    (local $tagged i64)
    (local $p2_h handle)
    (local $p2_off i32)
    (local $some_v i32)
    (local $none_v i32)
    (local $r1 i64)
    (local $r2 i64)
    (local $ok_v i32)
    (local $err_v i32)
    (local $same i32)
    (local $rec_tag i32)

    (local.set $raw_h (mem.alloc (i32.const 8)))
    (local.set $raw_off (i32.const 0))
    (mem.write_i32 (local.get $raw_h) (i32.const 0) (i32.const 77))
    (mem.write_i32 (local.get $raw_h) (i32.const 4) (i32.const 3))

    (local.set $tagged (call $tag_ptr (local.get $raw_h) (local.get $raw_off) (i64.const 2)))
    (call $untag_ptr (local.get $tagged))
    (local.set $p2_off)
    (local.set $p2_h)

    (local.set $some_v (call $read_opt_ref (local.get $p2_h) (local.get $p2_off)))
    (local.set $none_v (call $read_opt_ref (handle.null) (i32.const 0)))

    (local.set $r1 (call $checked_div (i32.const 84) (i32.const 2)))
    (local.set $r2 (call $checked_div (i32.const 10) (i32.const 0)))
    (local.set $ok_v  (i32.wrap_i64 (i64.shr_u (local.get $r1) (i64.const 32))))
    (local.set $err_v (i32.wrap_i64 (i64.shr_u (local.get $r2) (i64.const 32))))

    (local.set $same
      (i32.and (mem.eq (local.get $p2_h) (local.get $raw_h))
               (i32.eq (local.get $p2_off) (local.get $raw_off))))
    (local.set $rec_tag (i32.and (i32.wrap_i64 (local.get $tagged)) (i32.const 3)))

    (call $trace_i32 (mem.data $lbl_tag)    (i32.const 0) (i32.const 3) (local.get $rec_tag))
    (call $trace_i32 (mem.data $lbl_ptr_eq) (i32.const 0) (i32.const 6) (local.get $same))
    (call $trace_i32 (mem.data $lbl_some)   (i32.const 0) (i32.const 4) (local.get $some_v))
    (call $trace_i32 (mem.data $lbl_none)   (i32.const 0) (i32.const 4) (local.get $none_v))
    (call $trace_i32 (mem.data $lbl_ok)     (i32.const 0) (i32.const 2) (local.get $ok_v))
    (call $trace_i32 (mem.data $lbl_err)    (i32.const 0) (i32.const 3) (local.get $err_v))

    (mem.free (local.get $raw_h))
    (call $trace_mem_stats (mem.data $lbl_after_free) (i32.const 0) (i32.const 10))

    (i32.add (i32.add (local.get $some_v) (local.get $rec_tag)) (local.get $ok_v))
  )
)
