;; Example 02 — Flat Memory, Realloc & Bulk Operations (Phase 1 & 2)
;; Showcases: mem.alloc, mem.realloc (growth preserves bytes & zero-fills tail),
;;            mem.fill, overlapping mem.copy (memmove), mem.cmp, mem.len, mem.free.
;;
;; Run: ./build/optrich examples/02_flat_memory_and_realloc.wat main
(module
  (import "host" "print_i32" (func $print_i32 (param i32)))
  (import "host" "print_str" (func $print_str (param handle i32 i32)))

  (func (export "main") (result i32)
    (local $buf handle)
    (local $copy handle)
    (local $i i32)

    ;; Allocate 8-byte buffer and fill with "ABCDEFGH"
    (local.set $buf (mem.alloc (i32.const 8)))
    (loop $init
      (if (i32.lt_s (local.get $i) (i32.const 8))
        (then
          (mem.write_u8 (local.get $buf) (local.get $i) (i32.add (i32.const 65) (local.get $i)))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $init))))
    (call $print_str (local.get $buf) (i32.const 0) (i32.const 8))

    ;; Overlapping mem.copy (shift right by 2): "ABABCDEF"
    (mem.copy (local.get $buf) (i32.const 2) (local.get $buf) (i32.const 0) (i32.const 6))
    (call $print_str (local.get $buf) (i32.const 0) (i32.const 8))

    ;; Grow via mem.realloc to 12 bytes (tail is zero-filled), then fill tail with '!'
    (local.set $buf (mem.realloc (local.get $buf) (i32.const 12)))
    (call $print_i32 (mem.len (local.get $buf)))
    (mem.fill (local.get $buf) (i32.const 8) (i32.const 33) (i32.const 4))
    (call $print_str (local.get $buf) (i32.const 0) (i32.const 12))

    ;; Clone into a second block and compare (0 == equal)
    (local.set $copy (mem.alloc (i32.const 12)))
    (mem.copy (local.get $copy) (i32.const 0) (local.get $buf) (i32.const 0) (i32.const 12))
    (local.set $i (mem.cmp (local.get $buf) (i32.const 0) (local.get $copy) (i32.const 0) (i32.const 12)))

    ;; Free both blocks (manual no-GC lifecycle)
    (mem.free (local.get $buf))
    (mem.free (local.get $copy))
    (local.get $i))
)
