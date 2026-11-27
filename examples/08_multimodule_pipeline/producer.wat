;; Example 08 — Multi-Module Zero-Copy Pipeline (producer.wat)
;; Exposes a static (data ...) buffer as a zero-copy (handle, off, len) slice.
(module
  (data $records "alice:10,bob:25,carol:40,dave:15")

  (func (export "get_records") (result handle i32 i32)
    (mem.data $records)
    (i32.const 0)
    (mem.len (mem.data $records)))
)
