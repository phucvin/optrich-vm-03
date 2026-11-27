;; Hand-lowered Optrich WAT from real rustc LLVM IR: 07_disjoint_set_library/main.ll
;; Calls external `dsu` module passing opaque *mut Dsu handle + zero-copy stack &[Edge] slice
(module
  (import "dsu"  "dsu_new"         (func $dsu_new         (param i32) (result handle i32)))
  (import "dsu"  "dsu_find"        (func $dsu_find        (param handle i32 i32) (result i32)))
  (import "dsu"  "dsu_union_batch" (func $dsu_union_batch (param handle i32 handle i32 i32) (result i32)))
  (import "dsu"  "dsu_components"  (func $dsu_components  (param handle i32) (result i32)))
  (import "dsu"  "dsu_free"        (func $dsu_free        (param handle i32)))
  (import "host" "trace_i32"       (func $trace_i32       (param handle i32 i32 i32)))
  (import "host" "trace_mem_stats" (func $trace_mem_stats (param handle i32 i32)))

  (data $lbl_before     "before")
  (data $lbl_merged     "merged")
  (data $lbl_components "components")
  (data $lbl_same_0_2   "same_0_2")
  (data $lbl_same_3_7   "same_3_7")
  (data $lbl_same_0_7   "same_0_7")
  (data $lbl_after_free "after_free")

  (func (export "main") (result i32)
    (local $frame handle)
    (local $dsu_h handle)
    (local $dsu_off i32)
    (local $merged i32)
    (local $comps i32)
    (local $same_0_2 i32)
    (local $same_3_7 i32)
    (local $same_0_7 i32)
    (local $ret i32)

    ;; Frame block for [Edge; 7] = 56 bytes
    (local.set $frame (mem.alloc (i32.const 56)))
    (call $trace_mem_stats (mem.data $lbl_before) (i32.const 0) (i32.const 6))

    (call $dsu_new (i32.const 8))
    (local.set $dsu_off)
    (local.set $dsu_h)

    ;; Populate edges in stack frame: (0,1), (1,2), (2,0), (3,4), (5,6), (6,7), (4,5)
    (mem.write_i32 (local.get $frame) (i32.const 0)  (i32.const 0)) (mem.write_i32 (local.get $frame) (i32.const 4)  (i32.const 1))
    (mem.write_i32 (local.get $frame) (i32.const 8)  (i32.const 1)) (mem.write_i32 (local.get $frame) (i32.const 12) (i32.const 2))
    (mem.write_i32 (local.get $frame) (i32.const 16) (i32.const 2)) (mem.write_i32 (local.get $frame) (i32.const 20) (i32.const 0))
    (mem.write_i32 (local.get $frame) (i32.const 24) (i32.const 3)) (mem.write_i32 (local.get $frame) (i32.const 28) (i32.const 4))
    (mem.write_i32 (local.get $frame) (i32.const 32) (i32.const 5)) (mem.write_i32 (local.get $frame) (i32.const 36) (i32.const 6))
    (mem.write_i32 (local.get $frame) (i32.const 40) (i32.const 6)) (mem.write_i32 (local.get $frame) (i32.const 44) (i32.const 7))
    (mem.write_i32 (local.get $frame) (i32.const 48) (i32.const 4)) (mem.write_i32 (local.get $frame) (i32.const 52) (i32.const 5))

    ;; Zero-copy cross-module call passing stack frame handle directly to dsu library
    (local.set $merged (call $dsu_union_batch (local.get $dsu_h) (local.get $dsu_off) (local.get $frame) (i32.const 0) (i32.const 7)))
    (local.set $comps  (call $dsu_components (local.get $dsu_h) (local.get $dsu_off)))
    (local.set $same_0_2 (i32.eq (call $dsu_find (local.get $dsu_h) (local.get $dsu_off) (i32.const 0))
                                 (call $dsu_find (local.get $dsu_h) (local.get $dsu_off) (i32.const 2))))
    (local.set $same_3_7 (i32.eq (call $dsu_find (local.get $dsu_h) (local.get $dsu_off) (i32.const 3))
                                 (call $dsu_find (local.get $dsu_h) (local.get $dsu_off) (i32.const 7))))
    (local.set $same_0_7 (i32.eq (call $dsu_find (local.get $dsu_h) (local.get $dsu_off) (i32.const 0))
                                 (call $dsu_find (local.get $dsu_h) (local.get $dsu_off) (i32.const 7))))

    (call $trace_i32 (mem.data $lbl_merged)     (i32.const 0) (i32.const 6)  (local.get $merged))
    (call $trace_i32 (mem.data $lbl_components) (i32.const 0) (i32.const 10) (local.get $comps))
    (call $trace_i32 (mem.data $lbl_same_0_2)   (i32.const 0) (i32.const 8)  (local.get $same_0_2))
    (call $trace_i32 (mem.data $lbl_same_3_7)   (i32.const 0) (i32.const 8)  (local.get $same_3_7))
    (call $trace_i32 (mem.data $lbl_same_0_7)   (i32.const 0) (i32.const 8)  (local.get $same_0_7))

    (call $dsu_free (local.get $dsu_h) (local.get $dsu_off))
    (call $trace_mem_stats (mem.data $lbl_after_free) (i32.const 0) (i32.const 10))

    (local.set $ret (i32.add (i32.mul (local.get $merged) (i32.const 10)) (local.get $comps)))
    (mem.free (local.get $frame))
    (local.get $ret)
  )
)
