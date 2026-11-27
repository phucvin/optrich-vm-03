;; Hand-lowered Optrich WAT from real idiomatic rustc LLVM IR: 07_disjoint_set_library/main.ll
;; Imports normal Rust methods from `dsu` crate (exact mangled symbols, sret, &[T] slice, automatic Drop)
(module
  (import "dsu"  "_RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu3new"         (func $Dsu_new         (param handle i32 i64)))
  (import "dsu"  "_RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu11union_batch" (func $Dsu_union_batch (param handle i32 handle i32 i64) (result i64)))
  (import "dsu"  "_RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu10components"  (func $Dsu_components  (param handle i32) (result i32)))
  (import "dsu"  "_RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu4find"        (func $Dsu_find        (param handle i32 i64) (result i64)))
  (import "host" "trace_i32"       (func $trace_i32       (param handle i32 i32 i32)))
  (import "host" "trace_mem_stats" (func $trace_mem_stats (param handle i32 i32)))

  (data $lbl_before     "before")
  (data $lbl_merged     "merged")
  (data $lbl_components "components")
  (data $lbl_same_0_2   "same_0_2")
  (data $lbl_same_3_7   "same_3_7")
  (data $lbl_same_0_7   "same_0_7")
  (data $lbl_after_drop "after_drop")

  ;; Frame layout (from main.ll):
  ;;   %d     = [56 x i8]  @ +0   (Dsu)
  ;;   %edges = [112 x i8] @ +56  ([(usize, usize); 7])
  (func (export "main") (result i32)
    (local $frame handle)
    (local $merged i64)
    (local $comps i32)
    (local $same_0_2 i32)
    (local $same_3_7 i32)
    (local $same_0_7 i32)
    (local $ret i32)

    (local.set $frame (mem.alloc (i32.const 168)))
    (call $trace_mem_stats (mem.data $lbl_before) (i32.const 0) (i32.const 6))

    ;; let mut d = Dsu::new(8);  (sret into $frame + 0)
    (call $Dsu_new (local.get $frame) (i32.const 0) (i64.const 8))

    ;; let edges = [(0,1), (1,2), (2,0), (3,4), (5,6), (6,7), (4,5)];
    (mem.write_i64 (local.get $frame) (i32.const 56)  (i64.const 0)) (mem.write_i64 (local.get $frame) (i32.const 64)  (i64.const 1))
    (mem.write_i64 (local.get $frame) (i32.const 72)  (i64.const 1)) (mem.write_i64 (local.get $frame) (i32.const 80)  (i64.const 2))
    (mem.write_i64 (local.get $frame) (i32.const 88)  (i64.const 2)) (mem.write_i64 (local.get $frame) (i32.const 96)  (i64.const 0))
    (mem.write_i64 (local.get $frame) (i32.const 104) (i64.const 3)) (mem.write_i64 (local.get $frame) (i32.const 112) (i64.const 4))
    (mem.write_i64 (local.get $frame) (i32.const 120) (i64.const 5)) (mem.write_i64 (local.get $frame) (i32.const 128) (i64.const 6))
    (mem.write_i64 (local.get $frame) (i32.const 136) (i64.const 6)) (mem.write_i64 (local.get $frame) (i32.const 144) (i64.const 7))
    (mem.write_i64 (local.get $frame) (i32.const 152) (i64.const 4)) (mem.write_i64 (local.get $frame) (i32.const 160) (i64.const 5))

    ;; Zero-copy cross-module call passing &mut d and &edges directly
    (local.set $merged   (call $Dsu_union_batch (local.get $frame) (i32.const 0) (local.get $frame) (i32.const 56) (i64.const 7)))
    (local.set $comps    (call $Dsu_components  (local.get $frame) (i32.const 0)))
    (local.set $same_0_2 (i64.eq (call $Dsu_find (local.get $frame) (i32.const 0) (i64.const 0))
                                 (call $Dsu_find (local.get $frame) (i32.const 0) (i64.const 2))))
    (local.set $same_3_7 (i64.eq (call $Dsu_find (local.get $frame) (i32.const 0) (i64.const 3))
                                 (call $Dsu_find (local.get $frame) (i32.const 0) (i64.const 7))))
    (local.set $same_0_7 (i64.eq (call $Dsu_find (local.get $frame) (i32.const 0) (i64.const 0))
                                 (call $Dsu_find (local.get $frame) (i32.const 0) (i64.const 7))))

    (call $trace_i32 (mem.data $lbl_merged)     (i32.const 0) (i32.const 6)  (i32.wrap_i64 (local.get $merged)))
    (call $trace_i32 (mem.data $lbl_components) (i32.const 0) (i32.const 10) (local.get $comps))
    (call $trace_i32 (mem.data $lbl_same_0_2)   (i32.const 0) (i32.const 8)  (local.get $same_0_2))
    (call $trace_i32 (mem.data $lbl_same_3_7)   (i32.const 0) (i32.const 8)  (local.get $same_3_7))
    (call $trace_i32 (mem.data $lbl_same_0_7)   (i32.const 0) (i32.const 8)  (local.get $same_0_7))

    ;; Inlined Rust Drop glue for Dsu: frees d.parent and d.rank handles allocated inside `dsu`
    (if (i64.ne (mem.read_i64 (local.get $frame) (i32.const 0)) (i64.const 0))
      (then (mem.free (mem.read_handle (local.get $frame) (i32.const 12)))))
    (if (i64.ne (mem.read_i64 (local.get $frame) (i32.const 24)) (i64.const 0))
      (then (mem.free (mem.read_handle (local.get $frame) (i32.const 36)))))

    (call $trace_mem_stats (mem.data $lbl_after_drop) (i32.const 0) (i32.const 10))

    (local.set $ret (i32.add (i32.mul (i32.wrap_i64 (local.get $merged)) (i32.const 10)) (local.get $comps)))
    (mem.free (local.get $frame))
    (local.get $ret)
  )
)
