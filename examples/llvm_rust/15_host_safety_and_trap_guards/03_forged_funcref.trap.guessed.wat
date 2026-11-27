;; Hand-lowered from 15_host_safety_and_trap_guards/traps.ll (@trap_forged_funcref)
(module
  (type $sig1 (func (param i32) (result i32)))
  (func (export "main") (result i32)
    (call_ref (type $sig1) (i32.const 10) (funcref.from_i32 (i32.const 777)))
  )
)
