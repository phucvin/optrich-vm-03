;; Transpiled from wasm32 binary by optrich-vm-03
(module
  (type $t0 (func (result i32)))
  (global $mem_0 (mut handle) (handle.null))
  (data $data_0 "hello optrich from rust wasm32!!")

  (func $__wasm_init
    (global.set $mem_0 (mem.alloc (i32.const 1114112)))
    (mem.copy (global.get $mem_0) (i32.const 1048576) (mem.data $data_0) (i32.const 0) (i32.const 32))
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

  (func $f0 (type $t0) ;; checksum
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048577 i32.add mem.read_u8
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048576 i32.add mem.read_u8
    i32.add
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048578 i32.add mem.read_u8
    i32.add
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048579 i32.add mem.read_u8
    i32.add
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048580 i32.add mem.read_u8
    i32.add
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048581 i32.add mem.read_u8
    i32.add
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048582 i32.add mem.read_u8
    i32.add
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048583 i32.add mem.read_u8
    i32.add
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048584 i32.add mem.read_u8
    i32.add
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048585 i32.add mem.read_u8
    i32.add
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048586 i32.add mem.read_u8
    i32.add
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048587 i32.add mem.read_u8
    i32.add
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048588 i32.add mem.read_u8
    i32.add
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048589 i32.add mem.read_u8
    i32.add
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048590 i32.add mem.read_u8
    i32.add
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048591 i32.add mem.read_u8
    i32.add
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048592 i32.add mem.read_u8
    i32.add
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048593 i32.add mem.read_u8
    i32.add
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048594 i32.add mem.read_u8
    i32.add
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048595 i32.add mem.read_u8
    i32.add
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048596 i32.add mem.read_u8
    i32.add
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048597 i32.add mem.read_u8
    i32.add
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048598 i32.add mem.read_u8
    i32.add
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048599 i32.add mem.read_u8
    i32.add
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048600 i32.add mem.read_u8
    i32.add
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048601 i32.add mem.read_u8
    i32.add
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048602 i32.add mem.read_u8
    i32.add
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048603 i32.add mem.read_u8
    i32.add
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048604 i32.add mem.read_u8
    i32.add
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048605 i32.add mem.read_u8
    i32.add
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048606 i32.add mem.read_u8
    i32.add
    i32.const 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1048607 i32.add mem.read_u8
    i32.add
  )

  (func $f1 (type $t0) ;; get_buf_len
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    i32.const 32
  )

  (func $f2 (type $t0) ;; get_buf_ptr
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    i32.const 1048576
  )

  (export "memory" (global $mem_0))
  (export "checksum" (func $f0))
  (export "get_buf_len" (func $f1))
  (export "get_buf_ptr" (func $f2))
)
