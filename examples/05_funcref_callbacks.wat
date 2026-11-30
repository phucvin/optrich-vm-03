;; Example 05 — First-Class Function Pointers & call_ref (Phase 2)
;; Showcases: (type ...), ref.func, funcref.to_i32 / funcref.from_i32 inside
;;            a flat struct buffer, ptr.copy preserving function pointers,
;;            and indirect dispatch via call_ref.
;;
;; Run: ./build/optrich examples/05_funcref_callbacks.wat main
(module
  (type $binop (func (param i32 i32) (result i32)))

  (func $add (type $binop) (param $a i32) (param $b i32) (result i32)
    (i32.add (local.get $a) (local.get $b)))

  (func $mul (type $binop) (param $a i32) (param $b i32) (result i32)
    (i32.mul (local.get $a) (local.get $b)))

  ;; struct Task { int32_t x; int32_t y; int (*op)(int, int); } (12 bytes)
  (func $run_task (param $t i64) (result i32)
    (call_ref (type $binop)
      (ptr.read_i32 (local.get $t) (i32.const 0))
      (ptr.read_i32 (local.get $t) (i32.const 4))
      (funcref.from_i32 (ptr.read_i32 (local.get $t) (i32.const 8)))))

  (func (export "main") (result i32)
    (local $t1 i64)
    (local $t2 i64)
    (local $r1 i32)
    (local $r2 i32)

    ;; t1 = { 6, 7, &add }
    (local.set $t1 (ptr.alloc (i32.const 12)))
    (ptr.write_i32 (local.get $t1) (i32.const 0) (i32.const 6))
    (ptr.write_i32 (local.get $t1) (i32.const 4) (i32.const 7))
    (ptr.write_i32 (local.get $t1) (i32.const 8) (funcref.to_i32 (ref.func $add)))

    ;; Clone t1 -> t2 via raw ptr.copy, then swap callback to &mul
    (local.set $t2 (ptr.alloc (i32.const 12)))
    (ptr.copy (local.get $t2) (local.get $t1) (i32.const 12))
    (ptr.write_i32 (local.get $t2) (i32.const 8) (funcref.to_i32 (ref.func $mul)))

    ;; add(6, 7) = 13, mul(6, 7) = 42 => 55
    (local.set $r1 (call $run_task (local.get $t1)))
    (local.set $r2 (call $run_task (local.get $t2)))

    (ptr.free (local.get $t1))
    (ptr.free (local.get $t2))
    (i32.add (local.get $r1) (local.get $r2)))
)
