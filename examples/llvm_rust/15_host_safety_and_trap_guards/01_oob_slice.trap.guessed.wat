;; Hand-lowered from 15_host_safety_and_trap_guards/traps.ll (@trap_oob)
(module
  (func (export "main") (result i32)
    (local $h handle)
    (local.set $h (mem.alloc (i32.const 8)))
    (mem.read_i32 (local.get $h) (i32.const 16))
  )
)
