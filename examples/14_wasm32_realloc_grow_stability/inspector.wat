;; Holds grower's $mem handle across memory.grow (mem.realloc) and verifies zero-copy stability
(module
  (import "env" "print_i32" (func $print_i32 (param i32)))
  (import "grower" "memory" (global $g_mem (mut handle)))
  (import "grower" "header_ptr" (func $header_ptr (result i32)))
  (import "grower" "grow_and_write" (func $grow_and_write (result i32)))
  (import "grower" "page_count" (func $page_count (result i32)))

  (func (export "verify_grow_stability") (result i32)
    (local $cached_h handle)
    (local $hdr i32)
    (local $before_pages i32)
    (local $after_pages i32)
    (local $new_off i32)
    (local $v1 i32)
    (local $v2 i32)

    ;; Capture the handle BEFORE memory.grow triggers mem.realloc
    (local.set $cached_h (global.get $g_mem))
    (local.set $hdr (call $header_ptr))
    (local.set $before_pages (call $page_count))
    (call $print_i32 (local.get $before_pages))

    ;; Grow grower's linear memory by 2 pages
    (local.set $new_off (call $grow_and_write))
    (local.set $after_pages (call $page_count))
    (call $print_i32 (i32.sub (local.get $after_pages) (local.get $before_pages)))

    ;; Read BOTH old page and newly grown page through the SAME cached handle!
    (local.set $v1 (mem.read_i32 (local.get $cached_h) (local.get $hdr)))
    (local.set $v2 (mem.read_i32 (local.get $cached_h) (local.get $new_off)))
    (call $print_i32 (local.get $v1))
    (call $print_i32 (local.get $v2))

    ;; Return 1 if both sentinels match and mem.len matches page_count * 65536
    (i32.and
      (i32.and
        (i32.eq (local.get $v1) (i32.const 0x11223344))
        (i32.eq (local.get $v2) (i32.const 0x55667788)))
      (i32.eq (mem.len (local.get $cached_h)) (i32.shl (local.get $after_pages) (i32.const 16))))
  )
)
