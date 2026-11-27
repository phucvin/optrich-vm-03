;; Transpiled from wasm32 binary by optrich-vm-03
(module
  (type $t0 (func (param i32) (result i32)))
  (type $t1 (func (param i32 i32 i32) (result i32)))
  (type $t2 (func (param i32 i32) (result i32)))
  (global $mem_0 (mut handle) (handle.null))

  (func $__wasm_init
    (global.set $mem_0 (mem.alloc (i32.const 1179648)))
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

  (func $f0 (type $t0) ;; dsu_components
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    block
      local.get 0
      br_if 0
      i32.const 0
      return
    end
    local.get 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 4 i32.add mem.read_i32
  )

  (func $f1 (type $t1) ;; dsu_connected
    (local i32 i32 i32 i32)
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    i32.const -1
    local.set 3
    i32.const -1
    local.set 4
    block
      local.get 0
      i32.eqz
      br_if 0
      i32.const -1
      local.set 4
      i32.const -1
      local.set 3
      block
        local.get 1
        i32.const 0
        i32.lt_s
        br_if 0
        i32.const -1
        local.set 3
        local.get 1
        local.get 0
        local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
        i32.ge_s
        br_if 0
        local.get 0
        local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 8 i32.add mem.read_i32
        local.set 5
        local.get 1
        local.set 6
        loop
          local.get 6
          local.tee 3
          local.get 5
          local.get 3
          i32.const 2
          i32.shl
          i32.add
          local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
          local.tee 6
          i32.ne
          br_if 0
        end
        local.get 5
        local.get 1
        i32.const 2
        i32.shl
        i32.add
        local.tee 6
        local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
        local.tee 1
        local.get 3
        i32.eq
        br_if 0
        loop
          local.get 6
          local.get 3
          local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
          local.get 5
          local.get 1
          i32.const 2
          i32.shl
          i32.add
          local.tee 6
          local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
          local.tee 1
          local.get 3
          i32.ne
          br_if 0
        end
      end
      local.get 2
      i32.const 0
      i32.lt_s
      br_if 0
      local.get 2
      local.get 0
      local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
      i32.ge_s
      br_if 0
      local.get 0
      local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 8 i32.add mem.read_i32
      local.set 5
      local.get 2
      local.set 6
      loop
        local.get 6
        local.tee 4
        local.get 5
        local.get 4
        i32.const 2
        i32.shl
        i32.add
        local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
        local.tee 6
        i32.ne
        br_if 0
      end
      local.get 5
      local.get 2
      i32.const 2
      i32.shl
      i32.add
      local.tee 6
      local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
      local.tee 1
      local.get 4
      i32.eq
      br_if 0
      loop
        local.get 6
        local.get 4
        local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
        local.get 5
        local.get 1
        i32.const 2
        i32.shl
        i32.add
        local.tee 6
        local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
        local.tee 1
        local.get 4
        i32.ne
        br_if 0
      end
    end
    local.get 3
    i32.const -1
    i32.gt_s
    local.get 3
    local.get 4
    i32.eq
    i32.and
  )

  (func $f2 (type $t0) ;; dsu_create
    (local i32 i32 i32 i32 i32 i32 i32 i32 i32 i32 i32)
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    i32.const 0
    local.set 1
    block
      local.get 0
      i32.const 1
      i32.lt_s
      br_if 0
      local.get 0
      i32.const 1073741823
      i32.gt_u
      br_if 0
      local.get 0
      i32.const 2
      i32.shl
      local.set 2
      i32.const 0
      local.set 3
      block
        block
          i32.const 0
          local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1114112 i32.add mem.read_i32
          i32.const 1048579
          i32.add
          i32.const -4
          i32.and
          local.tee 4
          i32.const 1048576
          i32.sub
          local.tee 1
          i32.const 20
          i32.add
          local.tee 5
          i32.const 65536
          i32.le_u
          br_if 0
          local.get 4
          local.set 5
          i32.const 0
          local.set 4
          br 1
        end
        i32.const 0
        local.get 5
        local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1114112 i32.add local.get $__t1 mem.write_i32
        local.get 1
        i32.const 1048599
        i32.add
        i32.const -4
        i32.and
        local.tee 5
        i32.const 1048576
        i32.sub
        local.set 1
      end
      i32.const 0
      local.set 6
      i32.const 0
      local.set 7
      block
        local.get 1
        local.get 2
        i32.add
        local.tee 1
        i32.const 65536
        i32.gt_u
        br_if 0
        i32.const 0
        local.set 3
        i32.const 0
        local.get 1
        local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1114112 i32.add local.get $__t1 mem.write_i32
        block
          local.get 1
          i32.const 1048579
          i32.add
          i32.const -4
          i32.and
          local.tee 8
          i32.const 1048576
          i32.sub
          local.get 2
          i32.add
          local.tee 1
          i32.const 65536
          i32.le_u
          br_if 0
          local.get 5
          local.set 6
          i32.const 0
          local.set 7
          br 1
        end
        i32.const 0
        local.set 7
        i32.const 0
        local.get 1
        local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1114112 i32.add local.get $__t1 mem.write_i32
        block
          local.get 1
          i32.const 1048579
          i32.add
          i32.const -4
          i32.and
          local.tee 1
          i32.const 1048576
          i32.sub
          local.get 2
          i32.add
          local.tee 2
          i32.const 65536
          i32.le_u
          br_if 0
          local.get 8
          local.set 3
          local.get 5
          local.set 6
          br 1
        end
        i32.const 0
        local.get 2
        local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1114112 i32.add local.get $__t1 mem.write_i32
        local.get 8
        local.set 3
        local.get 5
        local.set 6
        local.get 1
        local.set 7
      end
      i32.const 0
      local.set 1
      local.get 7
      i32.eqz
      br_if 0
      local.get 3
      i32.eqz
      br_if 0
      local.get 4
      i32.eqz
      br_if 0
      local.get 6
      i32.eqz
      br_if 0
      local.get 0
      i32.const 3
      i32.and
      local.set 9
      i32.const 0
      local.set 1
      block
        block
          local.get 0
          i32.const 4
          i32.lt_u
          br_if 0
          local.get 0
          i32.const 1073741820
          i32.and
          local.set 10
          i32.const 0
          local.set 2
          i32.const 0
          local.set 1
          loop
            local.get 6
            local.get 2
            i32.add
            local.tee 5
            local.get 1
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
            local.get 3
            local.get 2
            i32.add
            local.tee 8
            i32.const 0
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
            local.get 7
            local.get 2
            i32.add
            local.tee 11
            i32.const 1
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
            local.get 5
            i32.const 4
            i32.add
            local.get 1
            i32.const 1
            i32.add
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
            local.get 8
            i32.const 4
            i32.add
            i32.const 0
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
            local.get 11
            i32.const 4
            i32.add
            i32.const 1
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
            local.get 5
            i32.const 8
            i32.add
            local.get 1
            i32.const 2
            i32.add
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
            local.get 8
            i32.const 8
            i32.add
            i32.const 0
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
            local.get 11
            i32.const 8
            i32.add
            i32.const 1
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
            local.get 5
            i32.const 12
            i32.add
            local.get 1
            i32.const 3
            i32.add
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
            local.get 8
            i32.const 12
            i32.add
            i32.const 0
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
            local.get 11
            i32.const 12
            i32.add
            i32.const 1
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
            local.get 2
            i32.const 16
            i32.add
            local.set 2
            local.get 1
            i32.const 4
            i32.add
            local.tee 1
            local.get 10
            i32.ne
            br_if 0
          end
          local.get 9
          i32.eqz
          br_if 1
        end
        local.get 6
        local.get 1
        i32.const 2
        i32.shl
        local.tee 8
        i32.add
        local.set 2
        local.get 3
        local.get 8
        i32.add
        local.set 5
        local.get 7
        local.get 8
        i32.add
        local.set 8
        loop
          local.get 2
          local.get 1
          local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
          local.get 5
          i32.const 0
          local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
          local.get 8
          i32.const 1
          local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
          local.get 2
          i32.const 4
          i32.add
          local.set 2
          local.get 5
          i32.const 4
          i32.add
          local.set 5
          local.get 8
          i32.const 4
          i32.add
          local.set 8
          local.get 1
          i32.const 1
          i32.add
          local.set 1
          local.get 9
          i32.const -1
          i32.add
          local.tee 9
          br_if 0
        end
      end
      local.get 4
      local.get 7
      local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 16 i32.add local.get $__t1 mem.write_i32
      local.get 4
      local.get 3
      local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 12 i32.add local.get $__t1 mem.write_i32
      local.get 4
      local.get 6
      local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 8 i32.add local.get $__t1 mem.write_i32
      local.get 4
      local.get 0
      local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 4 i32.add local.get $__t1 mem.write_i32
      local.get 4
      local.get 0
      local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
      local.get 4
      local.set 1
    end
    local.get 1
  )

  (func $f3 (type $t2) ;; dsu_find
    (local i32 i32)
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    block
      local.get 0
      br_if 0
      i32.const -1
      return
    end
    i32.const -1
    local.set 2
    block
      local.get 1
      i32.const -1
      i32.le_s
      br_if 0
      local.get 1
      local.get 0
      local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
      i32.ge_s
      br_if 0
      local.get 0
      local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 8 i32.add mem.read_i32
      local.set 3
      local.get 1
      local.set 0
      loop
        local.get 0
        local.tee 2
        local.get 3
        local.get 2
        i32.const 2
        i32.shl
        i32.add
        local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
        local.tee 0
        i32.ne
        br_if 0
      end
      local.get 3
      local.get 1
      i32.const 2
      i32.shl
      i32.add
      local.tee 0
      local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
      local.tee 1
      local.get 2
      i32.eq
      br_if 0
      loop
        local.get 0
        local.get 2
        local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
        local.get 3
        local.get 1
        i32.const 2
        i32.shl
        i32.add
        local.tee 0
        local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
        local.tee 1
        local.get 2
        i32.ne
        br_if 0
      end
    end
    local.get 2
  )

  (func $f4 (type $t2) ;; dsu_set_size
    (local i32 i32 i32)
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    block
      local.get 0
      br_if 0
      i32.const 0
      return
    end
    i32.const 0
    local.set 2
    block
      local.get 1
      i32.const 0
      i32.lt_s
      br_if 0
      local.get 1
      local.get 0
      local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
      i32.ge_s
      br_if 0
      local.get 0
      local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 8 i32.add mem.read_i32
      local.set 3
      local.get 1
      local.set 2
      loop
        local.get 2
        local.tee 4
        local.get 3
        local.get 4
        i32.const 2
        i32.shl
        i32.add
        local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
        local.tee 2
        i32.ne
        br_if 0
      end
      block
        local.get 3
        local.get 1
        i32.const 2
        i32.shl
        i32.add
        local.tee 2
        local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
        local.tee 1
        local.get 4
        i32.eq
        br_if 0
        loop
          local.get 2
          local.get 4
          local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
          local.get 3
          local.get 1
          i32.const 2
          i32.shl
          i32.add
          local.tee 2
          local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
          local.tee 1
          local.get 4
          i32.ne
          br_if 0
        end
      end
      i32.const 0
      local.set 2
      local.get 4
      i32.const 0
      i32.lt_s
      br_if 0
      local.get 0
      local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 16 i32.add mem.read_i32
      local.get 4
      i32.const 2
      i32.shl
      i32.add
      local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
      local.set 2
    end
    local.get 2
  )

  (func $f5 (type $t1) ;; dsu_union
    (local i32 i32 i32 i32 i32 i32 i32)
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    block
      local.get 0
      br_if 0
      i32.const 0
      return
    end
    i32.const -1
    local.set 3
    i32.const -1
    local.set 4
    block
      local.get 1
      i32.const 0
      i32.lt_s
      br_if 0
      i32.const -1
      local.set 4
      local.get 1
      local.get 0
      local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
      i32.ge_s
      br_if 0
      local.get 0
      local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 8 i32.add mem.read_i32
      local.set 5
      local.get 1
      local.set 6
      loop
        local.get 6
        local.tee 4
        local.get 5
        local.get 4
        i32.const 2
        i32.shl
        i32.add
        local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
        local.tee 6
        i32.ne
        br_if 0
      end
      local.get 5
      local.get 1
      i32.const 2
      i32.shl
      i32.add
      local.tee 6
      local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
      local.tee 1
      local.get 4
      i32.eq
      br_if 0
      loop
        local.get 6
        local.get 4
        local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
        local.get 5
        local.get 1
        i32.const 2
        i32.shl
        i32.add
        local.tee 6
        local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
        local.tee 1
        local.get 4
        i32.ne
        br_if 0
      end
    end
    block
      local.get 2
      i32.const 0
      i32.lt_s
      br_if 0
      local.get 2
      local.get 0
      local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
      i32.ge_s
      br_if 0
      local.get 0
      local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 8 i32.add mem.read_i32
      local.set 5
      local.get 2
      local.set 6
      loop
        local.get 6
        local.tee 3
        local.get 5
        local.get 3
        i32.const 2
        i32.shl
        i32.add
        local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
        local.tee 6
        i32.ne
        br_if 0
      end
      local.get 5
      local.get 2
      i32.const 2
      i32.shl
      i32.add
      local.tee 6
      local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
      local.tee 1
      local.get 3
      i32.eq
      br_if 0
      loop
        local.get 6
        local.get 3
        local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
        local.get 5
        local.get 1
        i32.const 2
        i32.shl
        i32.add
        local.tee 6
        local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
        local.tee 1
        local.get 3
        i32.ne
        br_if 0
      end
    end
    i32.const 0
    local.set 6
    block
      local.get 4
      local.get 3
      i32.eq
      br_if 0
      local.get 3
      local.get 4
      i32.or
      i32.const 0
      i32.lt_s
      br_if 0
      local.get 0
      local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 16 i32.add mem.read_i32
      local.set 6
      local.get 0
      local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 8 i32.add mem.read_i32
      local.set 5
      block
        block
          local.get 0
          local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 12 i32.add mem.read_i32
          local.tee 1
          local.get 4
          i32.const 2
          i32.shl
          local.tee 7
          i32.add
          local.tee 8
          local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
          local.tee 2
          local.get 1
          local.get 3
          i32.const 2
          i32.shl
          local.tee 9
          i32.add
          local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
          local.tee 1
          i32.lt_s
          br_if 0
          local.get 5
          local.get 9
          i32.add
          local.get 4
          local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
          block
            local.get 2
            local.get 1
            i32.gt_s
            br_if 0
            local.get 8
            local.get 2
            i32.const 1
            i32.add
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
          end
          local.get 3
          local.set 5
          local.get 4
          local.set 3
          br 1
        end
        local.get 5
        local.get 7
        i32.add
        local.get 3
        local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
        local.get 4
        local.set 5
      end
      local.get 6
      local.get 3
      i32.const 2
      i32.shl
      i32.add
      local.tee 4
      local.get 4
      local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
      local.get 6
      local.get 5
      i32.const 2
      i32.shl
      i32.add
      local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
      i32.add
      local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
      local.get 0
      local.get 0
      local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 4 i32.add mem.read_i32
      i32.const -1
      i32.add
      local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 4 i32.add local.get $__t1 mem.write_i32
      i32.const 1
      local.set 6
    end
    local.get 6
  )

  (export "memory" (global $mem_0))
  (export "dsu_components" (func $f0))
  (export "dsu_connected" (func $f1))
  (export "dsu_create" (func $f2))
  (export "dsu_find" (func $f3))
  (export "dsu_set_size" (func $f4))
  (export "dsu_union" (func $f5))
)
