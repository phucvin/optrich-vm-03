;; Hand-lowered from 15_host_safety_and_trap_guards/traps.ll (@trap_double_free)
(module
  (func (export "main")
    (local $h handle)
    (local.set $h (mem.alloc (i32.const 8)))
    (mem.free (local.get $h))
    (mem.free (local.get $h))
  )
)
