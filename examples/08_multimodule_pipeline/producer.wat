;; Example 08 — Multi-Module Zero-Copy Pipeline (producer.wat)
;; Exposes a static (data ...) buffer as a zero-copy (ptr, len) slice.
(module
  (data $records "alice:10,bob:25,carol:40,dave:15")

  (func (export "get_records") (result i64 i32)
    (ptr.data $records)
    (ptr.len (ptr.data $records)))
)
