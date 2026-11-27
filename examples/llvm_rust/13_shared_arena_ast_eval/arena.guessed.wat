;; Hand-lowered Optrich WAT from real idiomatic rustc LLVM IR: 13_shared_arena_ast_eval/arena.ll
;; Arena (32 bytes): buf Vec<u8> [cap@+0, ptr(off@+8, h@+12), len@+16], used@+24
(module
  ;; <arena::Arena>::new(sret([32 x i8]), cap: usize)
  (func (export "_RNvMCscIkwAuONPWh_5arenaNtB2_5Arena3new")
    (param $sret_h handle) (param $sret_off i32) (param $cap i64)
    (local $buf_h handle)
    (local.set $buf_h (mem.alloc (i32.wrap_i64 (local.get $cap))))
    (mem.write_i64    (local.get $sret_h) (local.get $sret_off)                         (local.get $cap))
    (mem.write_i32    (local.get $sret_h) (i32.add (local.get $sret_off) (i32.const 8))  (i32.const 0))
    (mem.write_handle (local.get $sret_h) (i32.add (local.get $sret_off) (i32.const 12)) (local.get $buf_h))
    (mem.write_i64    (local.get $sret_h) (i32.add (local.get $sret_off) (i32.const 16)) (local.get $cap))
    (mem.write_i64    (local.get $sret_h) (i32.add (local.get $sret_off) (i32.const 24)) (i64.const 0))
  )

  ;; <arena::Arena>::alloc_raw(&mut self, size: usize) -> *mut u8
  (func (export "_RNvMCscIkwAuONPWh_5arenaNtB2_5Arena9alloc_raw")
    (param $a_h handle) (param $a_off i32) (param $size i64) (result handle i32)
    (local $off i64) (local $next i64) (local $cap i64)
    (local.set $off (i64.and (i64.add (mem.read_i64 (local.get $a_h) (i32.add (local.get $a_off) (i32.const 24))) (i64.const 7)) (i64.const -8)))
    (local.set $next (i64.add (local.get $off) (local.get $size)))
    (local.set $cap (mem.read_i64 (local.get $a_h) (i32.add (local.get $a_off) (i32.const 16))))
    (if (i64.gt_u (local.get $next) (local.get $cap))
      (then (return (handle.null) (i32.const 0))))
    (mem.write_i64 (local.get $a_h) (i32.add (local.get $a_off) (i32.const 24)) (local.get $next))
    (mem.read_handle (local.get $a_h) (i32.add (local.get $a_off) (i32.const 12)))
    (i32.add (mem.read_i32 (local.get $a_h) (i32.add (local.get $a_off) (i32.const 8))) (i32.wrap_i64 (local.get $off)))
  )
)
