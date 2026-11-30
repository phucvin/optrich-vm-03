;; Example 02 — Flat Memory, Realloc & Bulk Operations (Phase 1 & 2)
;; Showcases: ptr.alloc, ptr.realloc (growth preserves bytes & zero-fills tail),
;;            ptr.fill, overlapping ptr.copy (memmove), ptr.cmp, ptr.len, ptr.free.
;;
;; Run: ./build/optrich examples/02_flat_memory_and_realloc.wat main
(module
  (import "host" "print_i32" (func $print_i32 (param i32)))
  (import "host" "print_str" (func $print_str (param i64 i32)))

  (func (export "main") (result i32)
    (local $buf i64)
    (local $copy i64)
    (local $i i32)

    ;; Allocate 8-byte buffer and fill with "ABCDEFGH"
    (local.set $buf (ptr.alloc (i32.const 8)))
    (loop $init
      (if (i32.lt_s (local.get $i) (i32.const 8))
        (then
          (ptr.write_u8 (local.get $buf) (local.get $i) (i32.add (i32.const 65) (local.get $i)))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $init))))
    (call $print_str (local.get $buf) (i32.const 8))

    ;; Overlapping ptr.copy (shift right by 2): "ABABCDEF"
    (ptr.copy (ptr.add (local.get $buf) (i32.const 2)) (local.get $buf) (i32.const 6))
    (call $print_str (local.get $buf) (i32.const 8))

    ;; Grow via ptr.realloc to 12 bytes (tail is zero-filled), then fill tail with '!'
    (local.set $buf (ptr.realloc (local.get $buf) (i32.const 12)))
    (call $print_i32 (ptr.len (local.get $buf)))
    (ptr.fill (ptr.add (local.get $buf) (i32.const 8)) (i32.const 33) (i32.const 4))
    (call $print_str (local.get $buf) (i32.const 12))

    ;; Clone into a second block and compare (0 == equal)
    (local.set $copy (ptr.alloc (i32.const 12)))
    (ptr.copy (local.get $copy) (local.get $buf) (i32.const 12))
    (local.set $i (ptr.cmp (local.get $buf) (local.get $copy) (i32.const 12)))

    ;; Free both blocks (manual no-GC lifecycle)
    (ptr.free (local.get $buf))
    (ptr.free (local.get $copy))
    (local.get $i))
)
