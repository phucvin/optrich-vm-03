;; Hand-lowered from 15_host_safety_and_trap_guards/traps.ll (@trap_forged_handle)
(module
  (func (export "main") (result i32)
    (mem.read_i32 (handle.from_i32 (i32.const 999)) (i32.const 0))
  )
)
