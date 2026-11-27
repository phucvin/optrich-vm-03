;; Example 06 (Negative Trap) — Use-After-Free Host Safety (Phase 1 & 2)
;; Showcases: Reading from a freed handle traps deterministically.
;;
;; Run: ./build/optrich examples/06_trap_use_after_free.trap.wat main
(module
  (func (export "main") (result i32)
    (local $h handle)
    (local.set $h (mem.alloc (i32.const 16)))
    (mem.write_i32 (local.get $h) (i32.const 0) (i32.const 42))
    (mem.free (local.get $h))
    ;; Traps cleanly: freed block has { nullptr, 0 }
    (mem.read_i32 (local.get $h) (i32.const 0)))
)
