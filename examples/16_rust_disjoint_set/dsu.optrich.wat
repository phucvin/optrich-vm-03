;; Transpiled from wasm32 binary by optrich-vm-03
(module
  (type $t0 (func (param i32 i32) (result i32)))
  (type $t1 (func (param i32 i32 i32) (result i32)))
  (type $t2 (func (param i32)))
  (type $t3 (func (param i32) (result i32)))
  (type $t4 (func (param i32 i32)))
  (type $t5 (func))
  (type $t6 (func (param i32 i32 i32)))
  (type $t7 (func (param i32 i32 i32 i32 i32 i32) (result i32)))
  (type $t8 (func (param i32 i32 i32 i32 i32) (result i32)))
  (type $t9 (func (param i32 i32 i32 i32)))
  (global $g0 (mut i32) (i32.const 1048576))
  (global $mem_0 (mut handle) (handle.null))
  (global $table_0 (mut handle) (handle.null))
  (data $data_0 " index out of bounds: the len is \c0\12 but the index is \c0\00examples/16_rust_disjoint_set/dsu.rs\00/rustc/0ef1bc386059596dada8fb65b50425aab2ea637a/library/alloc/src/raw_vec/mod.rs\00/rustc/0ef1bc386059596dada8fb65b50425aab2ea637a/library/alloc/src/alloc.rs\00\15memory allocation of \c0\0d bytes failed\00\00\007\00\10\00$\00\00\00N\00\00\00\1a\00\00\007\00\10\00$\00\00\00R\00\00\00\1a\00\00\007\00\10\00$\00\00\00a\00\00\00\15\00\00\007\00\10\00$\00\00\00a\00\00\00%\00\00\007\00\10\00$\00\00\00j\00\00\00'\00\00\007\00\10\00$\00\00\00j\00\00\00\16\00\00\007\00\10\00$\00\00\00f\00\00\00'\00\00\007\00\10\00$\00\00\00f\00\00\00\16\00\00\007\00\10\00$\00\00\00b\00\00\00\18\00\00\007\00\10\00$\00\00\00c\00\00\00'\00\00\007\00\10\00$\00\00\00c\00\00\00\16\00\00\007\00\10\00$\00\00\00v\00\00\00$\00\00\00\ad\00\10\00J\00\00\00\bb\02\00\00\09\00\00\00capacity overflow\00\00\00\5c\00\10\00P\00\00\00\1d\00\00\00\05\00\00\0000010203040506070809101112131415161718192021222324252627282930313233343536373839404142434445464748495051525354555657585960616263646566676869707172737475767778798081828384858687888990919293949596979899")

  (func $__wasm_init
    (global.set $mem_0 (mem.alloc (i32.const 1179648)))
    (global.set $table_0 (mem.alloc (i32.const 8)))
    (mem.copy (global.get $mem_0) (i32.const 1048576) (mem.data $data_0) (i32.const 0) (i32.const 732))
    (mem.write_func (global.get $table_0) (i32.shl (i32.add (i32.const 1) (i32.const 0)) (i32.const 2)) (ref.func $f19))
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

  (func $f0 (type $t2) ;; _RNvCs5WqGp7zLRnA_7___rustc17rust_begin_unwind
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    unreachable
  )

  (func $f1 (type $t3) ;; dsu_components
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    block
      local.get 0
      br_if 0
      i32.const 0
      return
    end
    local.get 0
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 36 i32.add mem.read_i32
  )

  (func $f2 (type $t1) ;; dsu_connected
    (local i32 i32 i32 i32 i32)
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    i32.const 0
    local.set 3
    block
      block
        block
          local.get 0
          i32.eqz
          br_if 0
          local.get 2
          local.get 1
          i32.or
          i32.const 0
          i32.lt_s
          br_if 0
          block
            local.get 1
            local.get 0
            local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 8 i32.add mem.read_i32
            local.tee 4
            i32.ge_u
            br_if 0
            local.get 0
            local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 4 i32.add mem.read_i32
            local.set 5
            local.get 1
            local.set 3
            loop
              local.get 3
              local.tee 6
              local.get 4
              i32.ge_u
              br_if 3
              local.get 5
              local.get 6
              i32.const 2
              i32.shl
              i32.add
              local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
              local.tee 3
              local.get 6
              i32.ne
              br_if 0
            end
            local.get 1
            local.set 3
            loop
              local.get 5
              local.get 3
              i32.const 2
              i32.shl
              i32.add
              local.tee 7
              local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
              local.tee 3
              local.get 6
              i32.eq
              br_if 1
              local.get 7
              local.get 6
              local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
              local.get 3
              local.get 4
              i32.lt_u
              br_if 0
            end
            local.get 3
            local.get 4
            i32.const 1048880
            call $f15
            unreachable
          end
          i32.const 0
          local.set 3
          local.get 2
          local.get 4
          i32.ge_u
          br_if 0
          local.get 0
          local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 4 i32.add mem.read_i32
          local.set 7
          local.get 2
          local.set 5
          loop
            local.get 5
            local.tee 3
            local.get 4
            i32.ge_u
            br_if 3
            local.get 7
            local.get 3
            i32.const 2
            i32.shl
            i32.add
            local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
            local.tee 5
            local.get 3
            i32.ne
            br_if 0
          end
          block
            loop
              local.get 7
              local.get 2
              i32.const 2
              i32.shl
              i32.add
              local.tee 5
              local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
              local.tee 2
              local.get 3
              i32.eq
              br_if 1
              local.get 5
              local.get 3
              local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
              local.get 2
              local.get 4
              i32.lt_u
              br_if 0
            end
            local.get 2
            local.get 4
            i32.const 1048880
            call $f15
            unreachable
          end
          local.get 1
          local.get 4
          i32.lt_u
          local.get 6
          local.get 3
          i32.eq
          i32.and
          local.set 3
        end
        local.get 3
        return
      end
      local.get 6
      local.get 4
      i32.const 1048864
      call $f15
      unreachable
    end
    local.get 3
    local.get 4
    i32.const 1048864
    call $f15
    unreachable
  )

  (func $f3 (type $t3) ;; dsu_create
    (local i32 i32 i32 i32 i32 i32 i32)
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
    i32.const 2
    i32.shl
    local.set 1
    i32.const 0
    local.set 2
    block
      local.get 0
      i32.const 1073741823
      i32.gt_u
      br_if 0
      local.get 1
      i32.const 2147483644
      i32.gt_u
      br_if 0
      call $f9
      i32.const 4
      local.set 2
      i32.const -1
      i32.const 0
      local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1114844 i32.add mem.read_i32
      local.tee 3
      i32.const 1049311
      i32.add
      i32.const -4
      i32.and
      local.tee 4
      i32.const 1049308
      i32.sub
      local.tee 5
      local.get 1
      i32.add
      local.tee 6
      local.get 6
      local.get 5
      i32.lt_u
      select
      local.tee 5
      i32.const 65536
      i32.gt_u
      br_if 0
      i32.const 0
      local.get 5
      i32.const 0
      local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1114844 i32.add mem.read_i32
      local.tee 6
      local.get 6
      local.get 3
      i32.eq
      local.tee 6
      select
      local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1114844 i32.add local.get $__t1 mem.write_i32
      block
        local.get 6
        br_if 0
        loop
          i32.const -1
          i32.const 0
          local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1114844 i32.add mem.read_i32
          local.tee 3
          i32.const 1049311
          i32.add
          i32.const -4
          i32.and
          local.tee 4
          i32.const 1049308
          i32.sub
          local.tee 5
          local.get 1
          i32.add
          local.tee 6
          local.get 6
          local.get 5
          i32.lt_u
          select
          local.tee 5
          i32.const 65536
          i32.gt_u
          br_if 2
          i32.const 0
          local.get 5
          i32.const 0
          local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1114844 i32.add mem.read_i32
          local.tee 6
          local.get 6
          local.get 3
          i32.eq
          local.tee 6
          select
          local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1114844 i32.add local.get $__t1 mem.write_i32
          local.get 6
          i32.eqz
          br_if 0
        end
      end
      local.get 4
      i32.eqz
      br_if 0
      local.get 0
      i32.const 7
      i32.and
      local.set 3
      i32.const 0
      local.set 5
      block
        block
          local.get 0
          i32.const 8
          i32.lt_u
          br_if 0
          local.get 0
          i32.const 1073741816
          i32.and
          local.set 2
          i32.const 0
          local.set 5
          local.get 4
          local.set 6
          loop
            local.get 6
            local.get 5
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
            local.get 6
            i32.const 28
            i32.add
            local.get 5
            i32.const 7
            i32.add
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
            local.get 6
            i32.const 24
            i32.add
            local.get 5
            i32.const 6
            i32.add
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
            local.get 6
            i32.const 20
            i32.add
            local.get 5
            i32.const 5
            i32.add
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
            local.get 6
            i32.const 16
            i32.add
            local.get 5
            i32.const 4
            i32.add
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
            local.get 6
            i32.const 12
            i32.add
            local.get 5
            i32.const 3
            i32.add
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
            local.get 6
            i32.const 8
            i32.add
            local.get 5
            i32.const 2
            i32.add
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
            local.get 6
            i32.const 4
            i32.add
            local.get 5
            i32.const 1
            i32.add
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
            local.get 6
            i32.const 32
            i32.add
            local.set 6
            local.get 5
            i32.const 8
            i32.add
            local.tee 5
            local.get 2
            i32.ne
            br_if 0
          end
          local.get 3
          i32.eqz
          br_if 1
        end
        local.get 4
        local.get 5
        i32.const 2
        i32.shl
        i32.add
        local.set 6
        loop
          local.get 6
          local.get 5
          local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
          local.get 6
          i32.const 4
          i32.add
          local.set 6
          local.get 5
          i32.const 1
          i32.add
          local.set 5
          local.get 3
          i32.const -1
          i32.add
          local.tee 3
          br_if 0
        end
      end
      call $f9
      block
        i32.const -1
        i32.const 0
        local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1114844 i32.add mem.read_i32
        local.tee 3
        i32.const 1049311
        i32.add
        i32.const -4
        i32.and
        local.tee 7
        i32.const 1049308
        i32.sub
        local.tee 5
        local.get 1
        i32.add
        local.tee 6
        local.get 6
        local.get 5
        i32.lt_u
        select
        local.tee 5
        i32.const 65536
        i32.gt_u
        br_if 0
        i32.const 0
        local.get 5
        i32.const 0
        local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1114844 i32.add mem.read_i32
        local.tee 6
        local.get 6
        local.get 3
        i32.eq
        local.tee 6
        select
        local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1114844 i32.add local.get $__t1 mem.write_i32
        block
          local.get 6
          br_if 0
          loop
            i32.const -1
            i32.const 0
            local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1114844 i32.add mem.read_i32
            local.tee 3
            i32.const 1049311
            i32.add
            i32.const -4
            i32.and
            local.tee 7
            i32.const 1049308
            i32.sub
            local.tee 5
            local.get 1
            i32.add
            local.tee 6
            local.get 6
            local.get 5
            i32.lt_u
            select
            local.tee 5
            i32.const 65536
            i32.gt_u
            br_if 2
            i32.const 0
            local.get 5
            i32.const 0
            local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1114844 i32.add mem.read_i32
            local.tee 6
            local.get 6
            local.get 3
            i32.eq
            local.tee 6
            select
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1114844 i32.add local.get $__t1 mem.write_i32
            local.get 6
            i32.eqz
            br_if 0
          end
        end
        local.get 7
        i32.eqz
        br_if 0
        block
          local.get 1
          i32.eqz
          br_if 0
          local.get 7
          i32.const 0
          local.get 1
          local.set $__t2 local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 local.get $__t2 mem.fill
        end
        call $f9
        block
          i32.const -1
          i32.const 0
          local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1114844 i32.add mem.read_i32
          local.tee 3
          i32.const 1049311
          i32.add
          i32.const -4
          i32.and
          local.tee 2
          i32.const 1049308
          i32.sub
          local.tee 5
          local.get 1
          i32.add
          local.tee 6
          local.get 6
          local.get 5
          i32.lt_u
          select
          local.tee 5
          i32.const 65536
          i32.gt_u
          br_if 0
          i32.const 0
          local.get 5
          i32.const 0
          local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1114844 i32.add mem.read_i32
          local.tee 6
          local.get 6
          local.get 3
          i32.eq
          local.tee 6
          select
          local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1114844 i32.add local.get $__t1 mem.write_i32
          block
            local.get 6
            br_if 0
            loop
              i32.const -1
              i32.const 0
              local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1114844 i32.add mem.read_i32
              local.tee 3
              i32.const 1049311
              i32.add
              i32.const -4
              i32.and
              local.tee 2
              i32.const 1049308
              i32.sub
              local.tee 5
              local.get 1
              i32.add
              local.tee 6
              local.get 6
              local.get 5
              i32.lt_u
              select
              local.tee 5
              i32.const 65536
              i32.gt_u
              br_if 2
              i32.const 0
              local.get 5
              i32.const 0
              local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1114844 i32.add mem.read_i32
              local.tee 6
              local.get 6
              local.get 3
              i32.eq
              local.tee 6
              select
              local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1114844 i32.add local.get $__t1 mem.write_i32
              local.get 6
              i32.eqz
              br_if 0
            end
          end
          local.get 2
          i32.eqz
          br_if 0
          local.get 2
          local.set 5
          block
            local.get 0
            i32.const 1
            i32.eq
            br_if 0
            local.get 0
            i32.const -1
            i32.add
            local.tee 1
            i32.const 7
            i32.and
            local.set 6
            local.get 2
            local.set 5
            block
              local.get 0
              i32.const -2
              i32.add
              i32.const 7
              i32.lt_u
              br_if 0
              local.get 1
              i32.const -8
              i32.and
              local.set 1
              local.get 2
              local.set 5
              loop
                local.get 5
                i64.const 4294967297
                local.set $__t64 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t64 mem.write_i64
                local.get 5
                i32.const 24
                i32.add
                i64.const 4294967297
                local.set $__t64 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t64 mem.write_i64
                local.get 5
                i32.const 16
                i32.add
                i64.const 4294967297
                local.set $__t64 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t64 mem.write_i64
                local.get 5
                i32.const 8
                i32.add
                i64.const 4294967297
                local.set $__t64 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t64 mem.write_i64
                local.get 5
                i32.const 32
                i32.add
                local.set 5
                local.get 1
                i32.const -8
                i32.add
                local.tee 1
                br_if 0
              end
              local.get 6
              i32.eqz
              br_if 1
            end
            loop
              local.get 5
              i32.const 1
              local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
              local.get 5
              i32.const 4
              i32.add
              local.set 5
              local.get 6
              i32.const -1
              i32.add
              local.tee 6
              br_if 0
            end
          end
          local.get 5
          i32.const 1
          local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
          call $f9
          block
            i32.const -1
            i32.const 0
            local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1114844 i32.add mem.read_i32
            local.tee 1
            i32.const 1049311
            i32.add
            i32.const -4
            i32.and
            local.tee 3
            i32.const 1049308
            i32.sub
            local.tee 5
            i32.const 40
            i32.add
            local.tee 6
            local.get 6
            local.get 5
            i32.lt_u
            select
            local.tee 5
            i32.const 65536
            i32.gt_u
            br_if 0
            i32.const 0
            local.get 5
            i32.const 0
            local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1114844 i32.add mem.read_i32
            local.tee 6
            local.get 6
            local.get 1
            i32.eq
            local.tee 6
            select
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1114844 i32.add local.get $__t1 mem.write_i32
            block
              local.get 6
              br_if 0
              loop
                i32.const -1
                i32.const 0
                local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1114844 i32.add mem.read_i32
                local.tee 1
                i32.const 1049311
                i32.add
                i32.const -4
                i32.and
                local.tee 3
                i32.const 1049308
                i32.sub
                local.tee 5
                i32.const 40
                i32.add
                local.tee 6
                local.get 6
                local.get 5
                i32.lt_u
                select
                local.tee 5
                i32.const 65536
                i32.gt_u
                br_if 2
                i32.const 0
                local.get 5
                i32.const 0
                local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1114844 i32.add mem.read_i32
                local.tee 6
                local.get 6
                local.get 1
                i32.eq
                local.tee 6
                select
                local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1114844 i32.add local.get $__t1 mem.write_i32
                local.get 6
                i32.eqz
                br_if 0
              end
            end
            local.get 3
            i32.eqz
            br_if 0
            local.get 3
            local.get 0
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 36 i32.add local.get $__t1 mem.write_i32
            local.get 3
            local.get 0
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 32 i32.add local.get $__t1 mem.write_i32
            local.get 3
            local.get 2
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 28 i32.add local.get $__t1 mem.write_i32
            local.get 3
            local.get 0
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 24 i32.add local.get $__t1 mem.write_i32
            local.get 3
            local.get 0
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 20 i32.add local.get $__t1 mem.write_i32
            local.get 3
            local.get 7
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 16 i32.add local.get $__t1 mem.write_i32
            local.get 3
            local.get 0
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 12 i32.add local.get $__t1 mem.write_i32
            local.get 3
            local.get 0
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 8 i32.add local.get $__t1 mem.write_i32
            local.get 3
            local.get 4
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 4 i32.add local.get $__t1 mem.write_i32
            local.get 3
            local.get 0
            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
            local.get 3
            return
          end
          i32.const 4
          i32.const 40
          call $f12
          unreachable
        end
        i32.const 4
        local.get 1
        call $f10
        unreachable
      end
      i32.const 4
      local.get 1
      call $f10
      unreachable
    end
    local.get 2
    local.get 1
    call $f10
    unreachable
  )

  (func $f4 (type $t2) ;; dsu_drop
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
  )

  (func $f5 (type $t0) ;; dsu_find
    (local i32 i32 i32)
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    i32.const -1
    local.set 2
    block
      block
        local.get 0
        i32.eqz
        br_if 0
        local.get 1
        i32.const 0
        i32.lt_s
        br_if 0
        local.get 1
        local.get 0
        local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 8 i32.add mem.read_i32
        local.tee 3
        i32.ge_u
        br_if 0
        local.get 0
        local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 4 i32.add mem.read_i32
        local.set 4
        local.get 1
        local.set 0
        loop
          local.get 0
          local.tee 2
          local.get 3
          i32.ge_u
          br_if 2
          local.get 4
          local.get 2
          i32.const 2
          i32.shl
          i32.add
          local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
          local.tee 0
          local.get 2
          i32.ne
          br_if 0
        end
        loop
          local.get 4
          local.get 1
          i32.const 2
          i32.shl
          i32.add
          local.tee 0
          local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
          local.tee 1
          local.get 2
          i32.eq
          br_if 1
          local.get 0
          local.get 2
          local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
          local.get 1
          local.get 3
          i32.lt_u
          br_if 0
        end
        local.get 1
        local.get 3
        i32.const 1048880
        call $f15
        unreachable
      end
      local.get 2
      return
    end
    local.get 2
    local.get 3
    i32.const 1048864
    call $f15
    unreachable
  )

  (func $f6 (type $t0) ;; dsu_set_size
    (local i32 i32 i32 i32)
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    i32.const 0
    local.set 2
    block
      block
        block
          local.get 0
          i32.eqz
          br_if 0
          local.get 1
          i32.const 0
          i32.lt_s
          br_if 0
          i32.const 0
          local.set 2
          local.get 1
          local.get 0
          local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 8 i32.add mem.read_i32
          local.tee 3
          i32.ge_u
          br_if 0
          local.get 0
          local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 4 i32.add mem.read_i32
          local.set 4
          local.get 1
          local.set 5
          loop
            local.get 5
            local.tee 2
            local.get 3
            i32.ge_u
            br_if 2
            local.get 4
            local.get 2
            i32.const 2
            i32.shl
            i32.add
            local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
            local.tee 5
            local.get 2
            i32.ne
            br_if 0
          end
          block
            loop
              local.get 4
              local.get 1
              i32.const 2
              i32.shl
              i32.add
              local.tee 5
              local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
              local.tee 1
              local.get 2
              i32.eq
              br_if 1
              local.get 5
              local.get 2
              local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
              local.get 1
              local.get 3
              i32.lt_u
              br_if 0
            end
            local.get 1
            local.get 3
            i32.const 1048880
            call $f15
            unreachable
          end
          local.get 2
          local.get 0
          local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 32 i32.add mem.read_i32
          local.tee 1
          i32.ge_u
          br_if 2
          local.get 0
          local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 28 i32.add mem.read_i32
          local.get 2
          i32.const 2
          i32.shl
          i32.add
          local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
          local.set 2
        end
        local.get 2
        return
      end
      local.get 2
      local.get 3
      i32.const 1048864
      call $f15
      unreachable
    end
    local.get 2
    local.get 1
    i32.const 1049040
    call $f15
    unreachable
  )

  (func $f7 (type $t1) ;; dsu_union
    (local i32 i32 i32 i32 i32 i32 i32)
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    i32.const 0
    local.set 3
    block
      local.get 0
      i32.eqz
      br_if 0
      local.get 2
      local.get 1
      i32.or
      i32.const 0
      i32.lt_s
      br_if 0
      block
        block
          block
            block
              block
                block
                  block
                    block
                      local.get 1
                      local.get 0
                      local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 8 i32.add mem.read_i32
                      local.tee 4
                      i32.ge_u
                      local.tee 5
                      br_if 0
                      local.get 0
                      local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 4 i32.add mem.read_i32
                      local.set 6
                      local.get 1
                      local.set 7
                      loop
                        local.get 7
                        local.tee 8
                        local.get 4
                        i32.ge_u
                        br_if 2
                        local.get 6
                        local.get 8
                        i32.const 2
                        i32.shl
                        i32.add
                        local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
                        local.tee 7
                        local.get 8
                        i32.ne
                        br_if 0
                      end
                      loop
                        local.get 6
                        local.get 1
                        i32.const 2
                        i32.shl
                        i32.add
                        local.tee 7
                        local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
                        local.tee 1
                        local.get 8
                        i32.eq
                        br_if 1
                        local.get 7
                        local.get 8
                        local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
                        local.get 1
                        local.get 4
                        i32.lt_u
                        br_if 0
                      end
                      local.get 1
                      local.get 4
                      i32.const 1048880
                      call $f15
                      unreachable
                    end
                    i32.const 0
                    local.set 3
                    local.get 2
                    local.get 4
                    i32.ge_u
                    br_if 7
                    local.get 0
                    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 4 i32.add mem.read_i32
                    local.set 7
                    local.get 2
                    local.set 6
                    loop
                      local.get 6
                      local.tee 1
                      local.get 4
                      i32.ge_u
                      br_if 2
                      local.get 7
                      local.get 1
                      i32.const 2
                      i32.shl
                      i32.add
                      local.tee 9
                      local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
                      local.tee 6
                      local.get 1
                      i32.ne
                      br_if 0
                    end
                    block
                      loop
                        local.get 7
                        local.get 2
                        i32.const 2
                        i32.shl
                        i32.add
                        local.tee 6
                        local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
                        local.tee 2
                        local.get 1
                        i32.eq
                        br_if 1
                        local.get 6
                        local.get 1
                        local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
                        local.get 2
                        local.get 4
                        i32.lt_u
                        br_if 0
                      end
                      local.get 2
                      local.get 4
                      i32.const 1048880
                      call $f15
                      unreachable
                    end
                    local.get 5
                    br_if 7
                    local.get 8
                    local.get 1
                    i32.eq
                    br_if 7
                    local.get 8
                    local.get 0
                    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 20 i32.add mem.read_i32
                    local.tee 2
                    i32.ge_u
                    br_if 2
                    local.get 1
                    local.get 2
                    i32.ge_u
                    br_if 3
                    block
                      block
                        block
                          block
                            local.get 0
                            local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 16 i32.add mem.read_i32
                            local.tee 2
                            local.get 8
                            i32.const 2
                            i32.shl
                            i32.add
                            local.tee 6
                            local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
                            local.tee 3
                            local.get 2
                            local.get 1
                            i32.const 2
                            i32.shl
                            i32.add
                            local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
                            local.tee 2
                            i32.ge_u
                            br_if 0
                            local.get 8
                            local.get 4
                            i32.ge_u
                            br_if 1
                            local.get 7
                            local.get 8
                            i32.const 2
                            i32.shl
                            i32.add
                            local.get 1
                            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
                            local.get 8
                            local.get 0
                            local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 32 i32.add mem.read_i32
                            local.tee 4
                            i32.ge_u
                            br_if 2
                            local.get 1
                            local.get 4
                            i32.ge_u
                            br_if 3
                            local.get 0
                            local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 28 i32.add mem.read_i32
                            local.tee 4
                            local.get 1
                            i32.const 2
                            i32.shl
                            i32.add
                            local.tee 1
                            local.get 1
                            local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
                            local.get 4
                            local.get 8
                            i32.const 2
                            i32.shl
                            i32.add
                            local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
                            i32.add
                            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
                            br 10
                          end
                          local.get 9
                          local.get 8
                          local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
                          block
                            local.get 3
                            local.get 2
                            i32.gt_u
                            br_if 0
                            local.get 6
                            local.get 6
                            local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
                            i32.const 1
                            i32.add
                            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
                            local.get 1
                            local.get 0
                            local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 32 i32.add mem.read_i32
                            local.tee 4
                            i32.ge_u
                            br_if 8
                            block
                              local.get 8
                              local.get 4
                              i32.ge_u
                              br_if 0
                              local.get 0
                              local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 28 i32.add mem.read_i32
                              local.tee 4
                              local.get 8
                              i32.const 2
                              i32.shl
                              i32.add
                              local.tee 8
                              local.get 8
                              local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
                              local.get 4
                              local.get 1
                              i32.const 2
                              i32.shl
                              i32.add
                              local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
                              i32.add
                              local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
                              br 11
                            end
                            local.get 8
                            local.get 4
                            i32.const 1048944
                            call $f15
                            unreachable
                          end
                          local.get 1
                          local.get 0
                          local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 32 i32.add mem.read_i32
                          local.tee 4
                          i32.ge_u
                          br_if 8
                          block
                            local.get 8
                            local.get 4
                            i32.ge_u
                            br_if 0
                            local.get 0
                            local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 28 i32.add mem.read_i32
                            local.tee 4
                            local.get 8
                            i32.const 2
                            i32.shl
                            i32.add
                            local.tee 8
                            local.get 8
                            local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
                            local.get 4
                            local.get 1
                            i32.const 2
                            i32.shl
                            i32.add
                            local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
                            i32.add
                            local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_i32
                            br 10
                          end
                          local.get 8
                          local.get 4
                          i32.const 1048976
                          call $f15
                          unreachable
                        end
                        local.get 8
                        local.get 4
                        i32.const 1048992
                        call $f15
                        unreachable
                      end
                      local.get 8
                      local.get 4
                      i32.const 1049008
                      call $f15
                      unreachable
                    end
                    local.get 1
                    local.get 4
                    i32.const 1049024
                    call $f15
                    unreachable
                  end
                  local.get 8
                  local.get 4
                  i32.const 1048864
                  call $f15
                  unreachable
                end
                local.get 1
                local.get 4
                i32.const 1048864
                call $f15
                unreachable
              end
              local.get 8
              local.get 2
              i32.const 1048896
              call $f15
              unreachable
            end
            local.get 1
            local.get 2
            i32.const 1048912
            call $f15
            unreachable
          end
          local.get 1
          local.get 4
          i32.const 1048928
          call $f15
          unreachable
        end
        local.get 1
        local.get 4
        i32.const 1048960
        call $f15
        unreachable
      end
      local.get 0
      local.get 0
      local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 36 i32.add mem.read_i32
      i32.const -1
      i32.add
      local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 36 i32.add local.get $__t1 mem.write_i32
      i32.const 1
      local.set 3
    end
    local.get 3
  )

  (func $f8 (type $t4) ;; _RNvCs5WqGp7zLRnA_7___rustc26___rust_alloc_error_handler
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    local.get 0
    local.get 1
    call $f11
    return
  )

  (func $f9 (type $t5) ;; _RNvCs5WqGp7zLRnA_7___rustc35___rust_no_alloc_shim_is_unstable_v2
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    return
  )

  (func $f10 (type $t4) ;; _RNvNtCsd7qzcshS4qx_5alloc7raw_vec12handle_error
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    block
      local.get 0
      i32.eqz
      br_if 0
      local.get 0
      local.get 1
      call $f12
      unreachable
    end
    call $f13
    unreachable
  )

  (func $f11 (type $t4) ;; _RNvCs5WqGp7zLRnA_7___rustc25___rdl_alloc_error_handler
    (local i32)
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    global.get $g0
    i32.const 16
    i32.sub
    local.tee 2
    global.set $g0
    local.get 2
    local.get 0
    local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 4 i32.add local.get $__t1 mem.write_i32
    local.get 2
    i32.const 1
    i64.extend_i32_u
    i64.const 32
    i64.shl
    local.get 2
    i32.const 4
    i32.add
    i64.extend_i32_u
    i64.or
    local.set $__t64 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 8 i32.add local.get $__t64 mem.write_i64
    i32.const 1048824
    local.get 2
    i32.const 8
    i32.add
    i32.const 0
    i32.const 1049056
    call $f20
    unreachable
  )

  (func $f12 (type $t4) ;; _RNvNtCsd7qzcshS4qx_5alloc5alloc18handle_alloc_error
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    local.get 1
    local.get 0
    call $f8
    unreachable
  )

  (func $f13 (type $t5) ;; _RNvNtCsd7qzcshS4qx_5alloc7raw_vec17capacity_overflow
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    i32.const 1049072
    i32.const 35
    i32.const 1049092
    call $f14
    unreachable
  )

  (func $f14 (type $t6) ;; _RNvNtCsiErZIu7dPQ0_4core9panicking9panic_fmt
    (local i32)
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    global.get $g0
    i32.const 32
    i32.sub
    local.tee 3
    global.set $g0
    local.get 3
    local.get 1
    local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 16 i32.add local.get $__t1 mem.write_i32
    local.get 3
    local.get 0
    local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 12 i32.add local.get $__t1 mem.write_i32
    local.get 3
    i32.const 1
    local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 28 i32.add local.get $__t1 mem.write_u16
    local.get 3
    local.get 2
    local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 24 i32.add local.get $__t1 mem.write_i32
    local.get 3
    local.get 3
    i32.const 12
    i32.add
    local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 20 i32.add local.get $__t1 mem.write_i32
    local.get 3
    i32.const 20
    i32.add
    call $f0
    unreachable
  )

  (func $f15 (type $t6) ;; _RNvNtCsiErZIu7dPQ0_4core9panicking18panic_bounds_check
    (local i32 i64)
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    global.get $g0
    i32.const 32
    i32.sub
    local.tee 3
    global.set $g0
    local.get 3
    local.get 1
    local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 12 i32.add local.get $__t1 mem.write_i32
    local.get 3
    local.get 0
    local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 8 i32.add local.get $__t1 mem.write_i32
    local.get 3
    i32.const 1
    i64.extend_i32_u
    i64.const 32
    i64.shl
    local.tee 4
    local.get 3
    i32.const 8
    i32.add
    i64.extend_i32_u
    i64.or
    local.set $__t64 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 24 i32.add local.get $__t64 mem.write_i64
    local.get 3
    local.get 4
    local.get 3
    i32.const 12
    i32.add
    i64.extend_i32_u
    i64.or
    local.set $__t64 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 16 i32.add local.get $__t64 mem.write_i64
    i32.const 1048576
    local.get 3
    i32.const 16
    i32.add
    local.get 2
    call $f14
    unreachable
  )

  (func $f16 (type $t7) ;; _RNvMsa_NtCsiErZIu7dPQ0_4core3fmtNtB5_9Formatter12pad_integral
    (local i32 i32 i32 i32 i32 i32 i32 i32 i64)
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    block
      block
        local.get 1
        br_if 0
        local.get 5
        i32.const 1
        i32.add
        local.set 6
        local.get 0
        local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 8 i32.add mem.read_i32
        local.set 7
        i32.const 45
        local.set 8
        br 1
      end
      i32.const 43
      i32.const -1
      local.get 0
      local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 8 i32.add mem.read_i32
      local.tee 7
      i32.const 2097152
      i32.and
      local.tee 1
      select
      local.set 8
      local.get 1
      i32.const 21
      i32.shr_u
      local.get 5
      i32.add
      local.set 6
    end
    block
      block
        local.get 7
        i32.const 8388608
        i32.and
        br_if 0
        i32.const 0
        local.set 2
        br 1
      end
      block
        block
          local.get 3
          i32.const 16
          i32.lt_u
          br_if 0
          local.get 2
          local.get 3
          call $f17
          local.set 1
          br 1
        end
        block
          local.get 3
          br_if 0
          i32.const 0
          local.set 1
          br 1
        end
        local.get 3
        i32.const 3
        i32.and
        local.set 9
        i32.const 0
        local.set 10
        i32.const 0
        local.set 1
        block
          local.get 3
          i32.const 4
          i32.lt_u
          br_if 0
          local.get 3
          i32.const 12
          i32.and
          local.set 11
          i32.const 0
          local.set 10
          i32.const 0
          local.set 1
          loop
            local.get 1
            local.get 2
            local.get 10
            i32.add
            local.tee 12
            local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i8
            i32.const -65
            i32.gt_s
            i32.add
            local.get 12
            i32.const 1
            i32.add
            local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i8
            i32.const -65
            i32.gt_s
            i32.add
            local.get 12
            i32.const 2
            i32.add
            local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i8
            i32.const -65
            i32.gt_s
            i32.add
            local.get 12
            i32.const 3
            i32.add
            local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i8
            i32.const -65
            i32.gt_s
            i32.add
            local.set 1
            local.get 11
            local.get 10
            i32.const 4
            i32.add
            local.tee 10
            i32.ne
            br_if 0
          end
          local.get 9
          i32.eqz
          br_if 1
        end
        local.get 2
        local.get 10
        i32.add
        local.set 12
        loop
          local.get 1
          local.get 12
          local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i8
          i32.const -65
          i32.gt_s
          i32.add
          local.set 1
          local.get 12
          i32.const 1
          i32.add
          local.set 12
          local.get 9
          i32.const -1
          i32.add
          local.tee 9
          br_if 0
        end
      end
      local.get 1
      local.get 6
      i32.add
      local.set 6
    end
    block
      block
        block
          block
            block
              block
                block
                  block
                    block
                      block
                        local.get 6
                        local.get 0
                        local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 12 i32.add mem.read_u16
                        local.tee 12
                        i32.ge_u
                        br_if 0
                        local.get 7
                        i32.const 16777216
                        i32.and
                        br_if 4
                        local.get 12
                        local.get 6
                        i32.sub
                        local.set 13
                        i32.const 0
                        local.set 6
                        local.get 7
                        i32.const 29
                        i32.shr_u
                        i32.const 3
                        i32.and
                        br_table 3 1 2 1 3
                      end
                      local.get 0
                      local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
                      local.tee 1
                      local.get 0
                      local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 4 i32.add mem.read_i32
                      local.tee 12
                      local.get 8
                      local.get 2
                      local.get 3
                      call $f18
                      i32.eqz
                      br_if 7
                      i32.const 1
                      return
                    end
                    local.get 13
                    local.set 6
                    br 1
                  end
                  local.get 13
                  i32.const 65534
                  i32.and
                  i32.const 1
                  i32.shr_u
                  local.set 6
                end
                local.get 7
                i32.const 2097151
                i32.and
                local.set 9
                local.get 0
                local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 4 i32.add mem.read_i32
                local.set 11
                local.get 0
                local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
                local.set 12
                local.get 6
                i32.const 65535
                i32.and
                local.tee 10
                i32.eqz
                br_if 1
                local.get 11
                local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 16 i32.add mem.read_i32
                local.set 0
                i32.const 0
                local.set 1
                i32.const 1
                local.set 7
                loop
                  local.get 12
                  local.get 9
                  local.get 0
                  local.set $__t0 global.get $table_0 local.get $__t0 i32.const 2 i32.shl mem.read_func call_ref (type $t0)
                  br_if 6
                  local.get 1
                  i32.const 1
                  i32.add
                  local.tee 1
                  i32.const 65535
                  i32.and
                  local.get 10
                  i32.ge_u
                  br_if 2
                  br 0
                end
              end
              local.get 0
              local.get 0
              local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 8 i32.add mem.read_i64
              local.tee 14
              i32.wrap_i64
              i32.const -1612709888
              i32.and
              i32.const 536870960
              i32.or
              local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 8 i32.add local.get $__t1 mem.write_i32
              i32.const 1
              local.set 7
              local.get 0
              local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
              local.tee 9
              local.get 0
              local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 4 i32.add mem.read_i32
              local.tee 11
              local.get 8
              local.get 2
              local.get 3
              call $f18
              br_if 4
              local.get 12
              local.get 6
              i32.const 65535
              i32.and
              i32.eq
              br_if 2
              local.get 11
              local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 16 i32.add mem.read_i32
              local.set 10
              i32.const 0
              local.set 1
              local.get 12
              local.get 6
              i32.sub
              i32.const 65535
              i32.and
              local.set 12
              br 1
            end
            i32.const 1
            local.set 7
            local.get 12
            local.get 11
            local.get 8
            local.get 2
            local.get 3
            call $f18
            br_if 3
            local.get 12
            local.get 4
            local.get 5
            local.get 11
            local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 12 i32.add mem.read_i32
            local.set $__t0 global.get $table_0 local.get $__t0 i32.const 2 i32.shl mem.read_func call_ref (type $t1)
            br_if 3
            block
              local.get 13
              i32.const 65535
              i32.and
              local.get 6
              i32.const 65535
              i32.and
              i32.ne
              br_if 0
              i32.const 0
              return
            end
            local.get 11
            local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 16 i32.add mem.read_i32
            local.set 10
            i32.const 0
            local.set 1
            local.get 13
            local.get 6
            i32.sub
            i32.const 65535
            i32.and
            local.set 0
            loop
              local.get 12
              local.get 9
              local.get 10
              local.set $__t0 global.get $table_0 local.get $__t0 i32.const 2 i32.shl mem.read_func call_ref (type $t0)
              local.tee 7
              br_if 4
              local.get 1
              i32.const 1
              i32.add
              local.tee 1
              i32.const 65535
              i32.and
              local.get 0
              i32.lt_u
              br_if 0
              br 4
            end
          end
          block
            loop
              local.get 9
              i32.const 48
              local.get 10
              local.set $__t0 global.get $table_0 local.get $__t0 i32.const 2 i32.shl mem.read_func call_ref (type $t0)
              br_if 1
              local.get 1
              i32.const 1
              i32.add
              local.tee 1
              i32.const 65535
              i32.and
              local.get 12
              i32.ge_u
              br_if 2
              br 0
            end
          end
          i32.const 1
          return
        end
        local.get 9
        local.get 4
        local.get 5
        local.get 11
        local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 12 i32.add mem.read_i32
        local.set $__t0 global.get $table_0 local.get $__t0 i32.const 2 i32.shl mem.read_func call_ref (type $t1)
        br_if 1
        local.get 0
        local.get 14
        local.set $__t64 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 8 i32.add local.get $__t64 mem.write_i64
        i32.const 0
        return
      end
      local.get 1
      local.get 4
      local.get 5
      local.get 12
      local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 12 i32.add mem.read_i32
      local.set $__t0 global.get $table_0 local.get $__t0 i32.const 2 i32.shl mem.read_func call_ref (type $t1)
      local.set 7
    end
    local.get 7
  )

  (func $f17 (type $t0) ;; _RNvNtNtCsiErZIu7dPQ0_4core3str5count14do_count_chars
    (local i32 i32 i32 i32 i32 i32 i32 i32)
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    block
      block
        local.get 1
        local.get 0
        i32.const 3
        i32.add
        i32.const -4
        i32.and
        local.tee 2
        local.get 0
        i32.sub
        local.tee 3
        i32.lt_u
        br_if 0
        local.get 1
        local.get 3
        i32.sub
        local.tee 4
        i32.const 2
        i32.shr_u
        local.tee 5
        i32.eqz
        br_if 0
        local.get 4
        i32.const 3
        i32.and
        local.set 6
        i32.const 0
        local.set 7
        i32.const 0
        local.set 1
        block
          local.get 2
          local.get 0
          i32.eq
          br_if 0
          i32.const 0
          local.set 8
          i32.const 0
          local.set 1
          block
            local.get 0
            local.get 2
            i32.sub
            local.tee 9
            i32.const -4
            i32.gt_u
            br_if 0
            i32.const 0
            local.set 8
            i32.const 0
            local.set 1
            loop
              local.get 1
              local.get 0
              local.get 8
              i32.add
              local.tee 2
              local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i8
              i32.const -65
              i32.gt_s
              i32.add
              local.get 2
              i32.const 1
              i32.add
              local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i8
              i32.const -65
              i32.gt_s
              i32.add
              local.get 2
              i32.const 2
              i32.add
              local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i8
              i32.const -65
              i32.gt_s
              i32.add
              local.get 2
              i32.const 3
              i32.add
              local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i8
              i32.const -65
              i32.gt_s
              i32.add
              local.set 1
              local.get 8
              i32.const 4
              i32.add
              local.tee 8
              br_if 0
            end
          end
          local.get 0
          local.get 8
          i32.add
          local.set 2
          loop
            local.get 1
            local.get 2
            local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i8
            i32.const -65
            i32.gt_s
            i32.add
            local.set 1
            local.get 2
            i32.const 1
            i32.add
            local.set 2
            local.get 9
            i32.const 1
            i32.add
            local.tee 9
            br_if 0
          end
        end
        local.get 0
        local.get 3
        i32.add
        local.set 9
        block
          local.get 6
          i32.eqz
          br_if 0
          local.get 9
          local.get 4
          i32.const 2147483644
          i32.and
          i32.add
          local.tee 2
          local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i8
          i32.const -65
          i32.gt_s
          local.set 7
          local.get 6
          i32.const 1
          i32.eq
          br_if 0
          local.get 7
          local.get 2
          local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1 i32.add mem.read_i8
          i32.const -65
          i32.gt_s
          i32.add
          local.set 7
          local.get 6
          i32.const 2
          i32.eq
          br_if 0
          local.get 7
          local.get 2
          local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 2 i32.add mem.read_i8
          i32.const -65
          i32.gt_s
          i32.add
          local.set 7
        end
        local.get 7
        local.get 1
        i32.add
        local.set 8
        loop
          local.get 9
          local.set 3
          local.get 5
          i32.eqz
          br_if 2
          local.get 5
          i32.const 192
          local.get 5
          i32.const 192
          i32.lt_u
          select
          local.tee 7
          i32.const 3
          i32.and
          local.set 6
          block
            block
              local.get 7
              i32.const 2
              i32.shl
              local.tee 4
              i32.const 1008
              i32.and
              local.tee 1
              br_if 0
              i32.const 0
              local.set 2
              br 1
            end
            local.get 3
            local.get 1
            i32.add
            local.set 0
            i32.const 0
            local.set 2
            local.get 3
            local.set 1
            loop
              local.get 1
              i32.const 12
              i32.add
              local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
              local.tee 9
              i32.const -1
              i32.xor
              i32.const 7
              i32.shr_u
              local.get 9
              i32.const 6
              i32.shr_u
              i32.or
              i32.const 16843009
              i32.and
              local.get 1
              i32.const 8
              i32.add
              local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
              local.tee 9
              i32.const -1
              i32.xor
              i32.const 7
              i32.shr_u
              local.get 9
              i32.const 6
              i32.shr_u
              i32.or
              i32.const 16843009
              i32.and
              local.get 1
              i32.const 4
              i32.add
              local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
              local.tee 9
              i32.const -1
              i32.xor
              i32.const 7
              i32.shr_u
              local.get 9
              i32.const 6
              i32.shr_u
              i32.or
              i32.const 16843009
              i32.and
              local.get 1
              local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
              local.tee 9
              i32.const -1
              i32.xor
              i32.const 7
              i32.shr_u
              local.get 9
              i32.const 6
              i32.shr_u
              i32.or
              i32.const 16843009
              i32.and
              local.get 2
              i32.add
              i32.add
              i32.add
              i32.add
              local.set 2
              local.get 1
              i32.const 16
              i32.add
              local.tee 1
              local.get 0
              i32.ne
              br_if 0
            end
          end
          local.get 5
          local.get 7
          i32.sub
          local.set 5
          local.get 3
          local.get 4
          i32.add
          local.set 9
          local.get 2
          i32.const 8
          i32.shr_u
          i32.const 16711935
          i32.and
          local.get 2
          i32.const 16711935
          i32.and
          i32.add
          i32.const 65537
          i32.mul
          i32.const 16
          i32.shr_u
          local.get 8
          i32.add
          local.set 8
          local.get 6
          i32.eqz
          br_if 0
        end
        local.get 3
        local.get 7
        i32.const 252
        i32.and
        i32.const 2
        i32.shl
        i32.add
        local.tee 2
        local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
        local.tee 1
        i32.const -1
        i32.xor
        i32.const 7
        i32.shr_u
        local.get 1
        i32.const 6
        i32.shr_u
        i32.or
        i32.const 16843009
        i32.and
        local.set 1
        block
          local.get 6
          i32.const 1
          i32.eq
          br_if 0
          local.get 2
          local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 4 i32.add mem.read_i32
          local.tee 9
          i32.const -1
          i32.xor
          i32.const 7
          i32.shr_u
          local.get 9
          i32.const 6
          i32.shr_u
          i32.or
          i32.const 16843009
          i32.and
          local.get 1
          i32.add
          local.set 1
          local.get 6
          i32.const 2
          i32.eq
          br_if 0
          local.get 2
          local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 8 i32.add mem.read_i32
          local.tee 2
          i32.const -1
          i32.xor
          i32.const 7
          i32.shr_u
          local.get 2
          i32.const 6
          i32.shr_u
          i32.or
          i32.const 16843009
          i32.and
          local.get 1
          i32.add
          local.set 1
        end
        local.get 1
        i32.const 8
        i32.shr_u
        i32.const 459007
        i32.and
        local.get 1
        i32.const 16711935
        i32.and
        i32.add
        i32.const 65537
        i32.mul
        i32.const 16
        i32.shr_u
        local.get 8
        i32.add
        local.set 8
        br 1
      end
      block
        local.get 1
        br_if 0
        i32.const 0
        return
      end
      local.get 1
      i32.const 3
      i32.and
      local.set 2
      i32.const 0
      local.set 9
      i32.const 0
      local.set 8
      block
        local.get 1
        i32.const 4
        i32.lt_u
        br_if 0
        local.get 1
        i32.const -4
        i32.and
        local.set 5
        i32.const 0
        local.set 8
        i32.const 0
        local.set 9
        loop
          local.get 8
          local.get 0
          local.get 9
          i32.add
          local.tee 1
          local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i8
          i32.const -65
          i32.gt_s
          i32.add
          local.get 1
          i32.const 1
          i32.add
          local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i8
          i32.const -65
          i32.gt_s
          i32.add
          local.get 1
          i32.const 2
          i32.add
          local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i8
          i32.const -65
          i32.gt_s
          i32.add
          local.get 1
          i32.const 3
          i32.add
          local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i8
          i32.const -65
          i32.gt_s
          i32.add
          local.set 8
          local.get 5
          local.get 9
          i32.const 4
          i32.add
          local.tee 9
          i32.ne
          br_if 0
        end
        local.get 2
        i32.eqz
        br_if 1
      end
      local.get 0
      local.get 9
      i32.add
      local.set 1
      loop
        local.get 8
        local.get 1
        local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i8
        i32.const -65
        i32.gt_s
        i32.add
        local.set 8
        local.get 1
        i32.const 1
        i32.add
        local.set 1
        local.get 2
        i32.const -1
        i32.add
        local.tee 2
        br_if 0
      end
    end
    local.get 8
  )

  (func $f18 (type $t8) ;; _RNvNvMsa_NtCsiErZIu7dPQ0_4core3fmtNtB7_9Formatter12pad_integral12write_prefix
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    block
      local.get 2
      i32.const -1
      i32.eq
      br_if 0
      local.get 0
      local.get 2
      local.get 1
      local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 16 i32.add mem.read_i32
      local.set $__t0 global.get $table_0 local.get $__t0 i32.const 2 i32.shl mem.read_func call_ref (type $t0)
      i32.eqz
      br_if 0
      i32.const 1
      return
    end
    block
      local.get 3
      br_if 0
      i32.const 0
      return
    end
    local.get 0
    local.get 3
    local.get 4
    local.get 1
    local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 12 i32.add mem.read_i32
    local.set $__t0 global.get $table_0 local.get $__t0 i32.const 2 i32.shl mem.read_func call_ref (type $t1)
  )

  (func $f19 (type $t0) ;; _RNvXs8_NtNtNtCsiErZIu7dPQ0_4core3fmt3num3impmNtB9_7Display3fmt
    (local i32 i32 i32 i32 i32 i32 i32)
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    global.get $g0
    i32.const 16
    i32.sub
    local.tee 2
    global.set $g0
    i32.const 10
    local.set 3
    local.get 0
    local.set $__t0 global.get $mem_0 local.get $__t0 mem.read_i32
    local.tee 4
    local.set 5
    block
      local.get 4
      i32.const 1000
      i32.lt_u
      br_if 0
      i32.const 10
      local.set 3
      local.get 4
      local.set 5
      loop
        local.get 2
        i32.const 6
        i32.add
        local.get 3
        i32.add
        local.tee 6
        i32.const -4
        i32.add
        local.get 5
        local.tee 0
        local.get 0
        i32.const 10000
        i32.div_u
        local.tee 5
        i32.const 10000
        i32.mul
        i32.sub
        local.tee 7
        i32.const 65535
        i32.and
        i32.const 100
        i32.div_u
        local.tee 8
        i32.const 1
        i32.shl
        local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1049108 i32.add mem.read_u16
        local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_u16
        local.get 6
        i32.const -2
        i32.add
        local.get 7
        local.get 8
        i32.const 100
        i32.mul
        i32.sub
        i32.const 65535
        i32.and
        i32.const 1
        i32.shl
        local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1049108 i32.add mem.read_u16
        local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_u16
        local.get 3
        i32.const -4
        i32.add
        local.set 3
        local.get 0
        i32.const 9999999
        i32.gt_u
        br_if 0
      end
    end
    block
      block
        local.get 5
        i32.const 9
        i32.gt_u
        br_if 0
        local.get 5
        local.set 0
        br 1
      end
      local.get 2
      i32.const 6
      i32.add
      local.get 3
      i32.const -2
      i32.add
      local.tee 3
      i32.add
      local.get 5
      local.get 5
      i32.const 65535
      i32.and
      i32.const 100
      i32.div_u
      local.tee 0
      i32.const 100
      i32.mul
      i32.sub
      i32.const 65535
      i32.and
      i32.const 1
      i32.shl
      local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1049108 i32.add mem.read_u16
      local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_u16
    end
    block
      block
        local.get 4
        i32.eqz
        br_if 0
        local.get 0
        i32.eqz
        br_if 1
      end
      local.get 2
      i32.const 6
      i32.add
      local.get 3
      i32.const -1
      i32.add
      local.tee 3
      i32.add
      local.get 0
      i32.const 1
      i32.shl
      local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 1049109 i32.add mem.read_u8
      local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 local.get $__t1 mem.write_u8
    end
    local.get 1
    i32.const 1
    i32.const 1
    i32.const 0
    local.get 2
    i32.const 6
    i32.add
    local.get 3
    i32.add
    i32.const 10
    local.get 3
    i32.sub
    call $f16
    local.set 3
    local.get 2
    i32.const 16
    i32.add
    global.set $g0
    local.get 3
  )

  (func $f20 (type $t9) ;; _RNvNtCsiErZIu7dPQ0_4core9panicking18panic_nounwind_fmt
    (local i32)
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    global.get $g0
    i32.const 32
    i32.sub
    local.tee 4
    global.set $g0
    local.get 4
    local.get 1
    local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 16 i32.add local.get $__t1 mem.write_i32
    local.get 4
    local.get 0
    local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 12 i32.add local.get $__t1 mem.write_i32
    local.get 4
    local.get 2
    local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 29 i32.add local.get $__t1 mem.write_u8
    local.get 4
    i32.const 0
    local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 28 i32.add local.get $__t1 mem.write_u8
    local.get 4
    local.get 3
    local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 24 i32.add local.get $__t1 mem.write_i32
    local.get 4
    local.get 4
    i32.const 12
    i32.add
    local.set $__t1 local.set $__t0 global.get $mem_0 local.get $__t0 i32.const 20 i32.add local.get $__t1 mem.write_i32
    local.get 4
    i32.const 20
    i32.add
    call $f0
    unreachable
  )

  (export "memory" (global $mem_0))
  (export "dsu_components" (func $f1))
  (export "dsu_connected" (func $f2))
  (export "dsu_create" (func $f3))
  (export "dsu_drop" (func $f4))
  (export "dsu_find" (func $f5))
  (export "dsu_set_size" (func $f6))
  (export "dsu_union" (func $f7))
)
