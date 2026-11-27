;; Transpiled from wasm32 binary by optrich-vm-03
(module
  (type $t0 (func (param i32) (result i32)))
  (type $t1 (func (result i32)))
  (global $mem_0 (mut handle) (handle.null))

  (func $__wasm_init
    (global.set $mem_0 (mem.alloc (i32.const 1114112)))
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

  (func $f0 (type $t0) ;; avg_trunc_sat
    (local i32 i32 i32 i32 i32)
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    block
      local.get 0
      i32.const 1
      i32.ge_s
      br_if 0
      i32.const 0
      return
    end
    local.get 0
    i32.const 64
    local.get 0
    i32.const 64
    i32.lt_u
    select
    local.tee 1
    i32.const 3
    i32.and
    local.set 2
    i32.const 0
    local.set 3
    i32.const 0
    local.set 4
    block
      block
        local.get 0
        i32.const 4
        i32.lt_u
        br_if 0
        local.get 1
        i32.const 124
        i32.and
        local.set 5
        i32.const 0
        local.set 3
        i32.const 1048576
        local.set 1
        i32.const 0
        local.set 4
        loop
          local.get 1
          i32.const 12
          i32.add
          local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
          local.get 1
          i32.const 8
          i32.add
          local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
          local.get 1
          i32.const 4
          i32.add
          local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
          local.get 1
          local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
          local.get 3
          i32.add
          i32.add
          i32.add
          i32.add
          local.set 3
          local.get 1
          i32.const 16
          i32.add
          local.set 1
          local.get 5
          local.get 4
          i32.const 4
          i32.add
          local.tee 4
          i32.ne
          br_if 0
        end
        local.get 2
        i32.eqz
        br_if 1
      end
      local.get 4
      i32.const 2
      i32.shl
      i32.const 1048576
      i32.add
      local.set 1
      loop
        local.get 1
        local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
        local.get 3
        i32.add
        local.set 3
        local.get 1
        i32.const 4
        i32.add
        local.set 1
        local.get 2
        i32.const -1
        i32.add
        local.tee 2
        br_if 0
      end
    end
    local.get 3
    f64.convert_i32_s
    local.get 0
    f64.convert_i32_u
    f64.div
    i32.trunc_sat_f64_s
  )

  (func $f1 (type $t1) ;; inbox_ptr
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    i32.const 1048576
  )

  (func $f2 (type $t0) ;; sum
    (local i32 i32 i32 i32)
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    i32.const 0
    local.set 1
    block
      local.get 0
      i32.const 1
      i32.lt_s
      br_if 0
      local.get 0
      i32.const 0
      local.get 0
      i32.const 0
      i32.gt_s
      select
      local.tee 1
      i32.const 64
      local.get 1
      i32.const 64
      i32.lt_s
      select
      local.tee 2
      i32.const 3
      i32.and
      local.set 3
      i32.const 0
      local.set 1
      i32.const 0
      local.set 4
      block
        local.get 0
        i32.const 4
        i32.lt_s
        br_if 0
        local.get 2
        i32.const 124
        i32.and
        local.set 2
        i32.const 0
        local.set 1
        i32.const 1048576
        local.set 0
        i32.const 0
        local.set 4
        loop
          local.get 0
          i32.const 12
          i32.add
          local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
          local.get 0
          i32.const 8
          i32.add
          local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
          local.get 0
          i32.const 4
          i32.add
          local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
          local.get 0
          local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
          local.get 1
          i32.add
          i32.add
          i32.add
          i32.add
          local.set 1
          local.get 0
          i32.const 16
          i32.add
          local.set 0
          local.get 2
          local.get 4
          i32.const 4
          i32.add
          local.tee 4
          i32.ne
          br_if 0
        end
        local.get 3
        i32.eqz
        br_if 1
      end
      local.get 4
      i32.const 2
      i32.shl
      i32.const 1048576
      i32.add
      local.set 0
      loop
        local.get 0
        local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
        local.get 1
        i32.add
        local.set 1
        local.get 0
        i32.const 4
        i32.add
        local.set 0
        local.get 3
        i32.const -1
        i32.add
        local.tee 3
        br_if 0
      end
    end
    local.get 1
  )

  (export "memory" (global $mem_0))
  (export "avg_trunc_sat" (func $f0))
  (export "inbox_ptr" (func $f1))
  (export "sum" (func $f2))
)
