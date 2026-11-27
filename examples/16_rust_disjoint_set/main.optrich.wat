;; Transpiled from wasm32 binary by optrich-vm-03
(module
  (type $t0 (func (param i32) (result i32)))
  (type $t1 (func (param i32 i32 i32) (result i32)))
  (type $t2 (func (param i32)))
  (type $t3 (func (param i32 i32) (result i32)))
  (type $t4 (func (result i32)))
  (import "dsu" "dsu_create" (func $f0 (type $t0)))
  (import "dsu" "dsu_union" (func $f1 (type $t1)))
  (import "dsu" "dsu_connected" (func $f2 (type $t1)))
  (import "env" "print_i32" (func $f3 (type $t2)))
  (import "dsu" "dsu_components" (func $f4 (type $t0)))
  (import "dsu" "dsu_set_size" (func $f5 (type $t3)))
  (import "dsu" "dsu_find" (func $f6 (type $t3)))
  (import "dsu" "dsu_drop" (func $f7 (type $t2)))
  (global $mem_0 (mut handle) (handle.null))

  (func $__wasm_init
    (global.set $mem_0 (mem.alloc (i32.const 1048576)))
  )
  (start $__wasm_init)

  (func $__wasm_grow_0 (param $delta i32) (result i32)
    (local $old_bytes i32) (local $old_pages i32) (local $new_pages i32) (local $new_bytes i32)
    (local.set $old_bytes (mem.len (global.get $mem_0)))
    (local.set $old_pages (i32.shr_u (local.get $old_bytes) (i32.const 16)))
    (local.set $new_pages (i32.add (local.get $old_pages) (local.get $delta)))
    (if (i32.or (i32.lt_u (local.get $new_pages) (local.get $old_pages))
                (i32.gt_u (local.get $new_pages) (i32.const 65536)))
      (then (return (i32.const -1))))
    (if (i32.eqz (local.get $delta))
      (then (return (local.get $old_pages))))
    (local.set $new_bytes (i32.shl (local.get $new_pages) (i32.const 16)))
    (global.set $mem_0 (mem.realloc (global.get $mem_0) (local.get $new_bytes)))
    (mem.fill (global.get $mem_0) (local.get $old_bytes) (i32.const 0)
              (i32.sub (local.get $new_bytes) (local.get $old_bytes)))
    (local.get $old_pages)
  )

  (func $f8 (type $t4) ;; run
    (local i32 i32 i32 i32 i32 i32)
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    i32.const 6
    call $f0
    local.set 0
    i32.const 8
    call $f0
    local.set 1
    local.get 0
    i32.const 0
    i32.const 1
    call $f1
    drop
    local.get 0
    i32.const 1
    i32.const 2
    call $f1
    drop
    local.get 0
    i32.const 3
    i32.const 4
    call $f1
    drop
    local.get 1
    i32.const 0
    i32.const 4
    call $f1
    drop
    local.get 1
    i32.const 4
    i32.const 7
    call $f1
    drop
    local.get 1
    i32.const 1
    i32.const 2
    call $f1
    drop
    local.get 1
    i32.const 2
    i32.const 3
    call $f1
    drop
    local.get 1
    i32.const 3
    i32.const 5
    call $f1
    drop
    local.get 0
    i32.const 0
    i32.const 2
    call $f2
    i32.const 0
    i32.ne
    call $f3
    local.get 1
    i32.const 0
    i32.const 2
    call $f2
    i32.const 0
    i32.ne
    call $f3
    local.get 0
    i32.const 0
    i32.const 4
    call $f2
    i32.const 0
    i32.ne
    call $f3
    local.get 1
    i32.const 0
    i32.const 4
    call $f2
    i32.const 0
    i32.ne
    call $f3
    local.get 0
    i32.const 2
    i32.const 3
    call $f1
    i32.const 0
    i32.ne
    call $f3
    local.get 0
    i32.const 0
    i32.const 4
    call $f1
    i32.const 0
    i32.ne
    call $f3
    local.get 0
    call $f4
    call $f3
    local.get 1
    call $f4
    call $f3
    local.get 1
    i32.const 0
    i32.const 1
    call $f1
    i32.const 0
    i32.ne
    call $f3
    local.get 0
    i32.const 0
    call $f5
    local.set 2
    local.get 1
    i32.const 0
    call $f5
    local.set 3
    local.get 0
    call $f4
    local.set 4
    local.get 1
    call $f4
    local.set 5
    local.get 2
    call $f3
    local.get 3
    call $f3
    local.get 1
    i32.const 0
    call $f6
    local.get 1
    i32.const 5
    call $f6
    i32.eq
    call $f3
    local.get 1
    call $f7
    local.get 0
    call $f7
    local.get 5
    local.get 4
    local.get 3
    i32.const 10
    i32.mul
    local.get 2
    i32.const 100
    i32.mul
    i32.add
    i32.add
    i32.add
  )

  (export "memory" (global $mem_0))
  (export "run" (func $f8))
)
