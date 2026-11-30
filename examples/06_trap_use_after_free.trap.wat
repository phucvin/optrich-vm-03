;; Example 06 (Negative Trap) — Use-After-Free Host Safety (Phase 1 & 2)
;; Showcases: Reading from a freed pointer traps deterministically.
;;
;; Run: ./build/optrich examples/06_trap_use_after_free.trap.wat main
(module
  (func (export "main") (result i32)
    (local $p ptr)
    (local.set $p (ptr.alloc (i32.const 16)))
    (ptr.write_i32 (local.get $p) (i32.const 0) (i32.const 42))
    (ptr.free (local.get $p))
    ;; Traps cleanly: freed block has { nullptr, 0 }
    (ptr.read_i32 (local.get $p) (i32.const 0)))
)
