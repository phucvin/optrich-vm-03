;; Example 07 (Negative Trap) — Integer-Overflow Offset Bounds Check (Phase 1 & 2)
;; Showcases: Offset 0xFFFFFFFC + width 4 wraps 32-bit unsigned arithmetic,
;;            but MemoryStore's overflow-safe check traps cleanly.
;;
;; Run: ./build/optrich examples/07_trap_oob_overflow.trap.wat main
(module
  (func (export "main") (result i32)
    (local $h handle)
    (local.set $h (mem.alloc (i32.const 16)))
    (mem.read_i32 (local.get $h) (i32.const -4)))
)
