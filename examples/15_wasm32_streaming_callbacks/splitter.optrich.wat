;; Transpiled from wasm32 binary by optrich-vm-03
(module
  (type $t0 (func (param i32 i32) (result i32)))
  (type $t1 (func (result i32)))
  (import "collector" "on_token" (func $f0 (type $t0)))
  (global $mem_0 (mut handle) (handle.null))
  (data $data_0 "alpha,beta,gamma,delta")

  (func $__wasm_init
    (global.set $mem_0 (mem.alloc (i32.const 1114112)))
    (mem.copy (global.get $mem_0) (i32.const 1048576) (mem.data $data_0) (i32.const 0) (i32.const 22))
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

  (func $f1 (type $t1) ;; split_csv
    (local i32 i32 i32)
    (local $__t0 i32) (local $__t1 i32) (local $__t2 i32) (local $__t64 i64) (local $__tf32 f32) (local $__tf64 f64)
    i32.const 0
    local.set 0
    i32.const 0
    local.set 1
    i32.const 0
    local.set 2
    loop
      block
        i32.const 1
        local.get 0
        i32.shl
        i32.const 66592
        i32.and
        i32.eqz
        br_if 0
        local.get 2
        i32.const 1048576
        i32.add
        local.get 0
        local.get 2
        i32.sub
        call $f0
        local.get 1
        i32.add
        local.set 1
        local.get 0
        i32.const 1
        i32.add
        local.set 2
      end
      local.get 0
      i32.const 1
      i32.add
      local.tee 0
      i32.const 22
      i32.ne
      br_if 0
    end
    local.get 2
    i32.const 1048576
    i32.add
    i32.const 22
    local.get 2
    i32.sub
    call $f0
    local.get 1
    i32.add
  )

  (export "memory" (global $mem_0))
  (export "split_csv" (func $f1))
)
