;; Transpiled from wasm32 binary by optrich-vm-03
(module
  (type $t0 (func (param i32 i32) (result i32)))
  (type $t1 (func (result i32)))
  (global $mem_0 (mut handle) (handle.null))
  (global $table_0 (mut handle) (handle.null))

  (func $__wasm_init
    (global.set $mem_0 (mem.alloc (i32.const 1114112)))
    (global.set $table_0 (mem.alloc (i32.const 12)))
    (mem.write_func (global.get $table_0) (i32.shl (i32.add (i32.const 1) (i32.const 0)) (i32.const 2)) (ref.func $f0))
    (mem.write_func (global.get $table_0) (i32.shl (i32.add (i32.const 1) (i32.const 1)) (i32.const 2)) (ref.func $f1))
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

  (func $f0 (type $t0) ;; _RNvCs2tfAr7i8FeR_8rust_ops16linear_transform
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    local.get 0
    local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
    local.get 1
    i32.mul
    local.get 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 4 i32.add mem.read_i32
    i32.add
  )

  (func $f1 (type $t0) ;; _RNvCs2tfAr7i8FeR_8rust_ops16square_plus_bias
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    local.get 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 4 i32.add mem.read_i32
    local.get 1
    local.get 1
    i32.mul
    i32.add
  )

  (func $f2 (type $t1) ;; get_linear_fn_idx
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    i32.const 1
  )

  (func $f3 (type $t1) ;; get_square_fn_idx
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    i32.const 2
  )

  (func $f4 (type $t0) ;; set_ctx
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    i32.const 0
    local.get 1
    local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048580 i32.add local.get $__t1 mem.write_i32
    i32.const 0
    local.get 0
    local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048576 i32.add local.get $__t1 mem.write_i32
    i32.const 1048576
  )

  (export "memory" (global $mem_0))
  (export "get_linear_fn_idx" (func $f2))
  (export "get_square_fn_idx" (func $f3))
  (export "set_ctx" (func $f4))
  (export "__indirect_function_table" (global $table_0))
)
