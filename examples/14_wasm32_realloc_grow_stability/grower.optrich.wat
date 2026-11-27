;; Transpiled from wasm32 binary by optrich-vm-03
(module
  (type $t0 (func (result i32)))
  (global $mem_0 (mut handle) (handle.null))
  (data $data_0 "D3\22\11")

  (func $__wasm_init
    (global.set $mem_0 (mem.alloc (i32.const 1114112)))
    (mem.copy (global.get $mem_0) (i32.const 1048576) (mem.data $data_0) (i32.const 0) (i32.const 4))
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

  (func $f0 (type $t0) ;; grow_and_write
    (local i32 i32)
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    i32.const -1
    local.set 0
    block
      i32.const 2
      call $__wasm_grow_0
      local.tee 1
      i32.const -1
      i32.eq
      br_if 0
      local.get 1
      i32.const 16
      i32.shl
      local.tee 0
      i32.const 1432778632
      local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
    end
    local.get 0
  )

  (func $f1 (type $t0) ;; header_ptr
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    i32.const 1048576
  )

  (func $f2 (type $t0) ;; page_count
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    global.get $mem_0 mem.len i32.const 16 i32.shr_u
  )

  (export "memory" (global $mem_0))
  (export "grow_and_write" (func $f0))
  (export "header_ptr" (func $f1))
  (export "page_count" (func $f2))
)
