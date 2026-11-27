;; Example 05 — First-Class Function Pointers & call_ref (Phase 2)
;; Showcases: (type ...), ref.func, mem.write_func / mem.read_func inside
;;            a flat struct buffer, mem.copy preserving function pointers,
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
  (func $run_task (param $t handle) (result i32)
    (call_ref (type $binop)
      (mem.read_i32  (local.get $t) (i32.const 0))
      (mem.read_i32  (local.get $t) (i32.const 4))
      (mem.read_func (local.get $t) (i32.const 8))))

  (func (export "main") (result i32)
    (local $t1 handle)
    (local $t2 handle)
    (local $r1 i32)
    (local $r2 i32)

    ;; t1 = { 6, 7, &add }
    (local.set $t1 (mem.alloc (i32.const 12)))
    (mem.write_i32  (local.get $t1) (i32.const 0) (i32.const 6))
    (mem.write_i32  (local.get $t1) (i32.const 4) (i32.const 7))
    (mem.write_func (local.get $t1) (i32.const 8) (ref.func $add))

    ;; Clone t1 -> t2 via raw mem.copy, then swap callback to &mul
    (local.set $t2 (mem.alloc (i32.const 12)))
    (mem.copy (local.get $t2) (i32.const 0) (local.get $t1) (i32.const 0) (i32.const 12))
    (mem.write_func (local.get $t2) (i32.const 8) (ref.func $mul))

    ;; add(6, 7) = 13, mul(6, 7) = 42 => 55
    (local.set $r1 (call $run_task (local.get $t1)))
    (local.set $r2 (call $run_task (local.get $t2)))

    (mem.free (local.get $t1))
    (mem.free (local.get $t2))
    (i32.add (local.get $r1) (local.get $r2)))
)
