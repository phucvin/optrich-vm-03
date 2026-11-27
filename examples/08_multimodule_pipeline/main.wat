;; Example 08 — Multi-Module Zero-Copy Pipeline (main.wat)
;; Wires producer -> parser over a shared MemoryStore with zero copying.
;;
;; Run:
;;   ./build/optrich \
;;     --link producer=examples/08_multimodule_pipeline/producer.wat \
;;     --link parser=examples/08_multimodule_pipeline/parser.wat \
;;     examples/08_multimodule_pipeline/main.wat main
(module
  (import "producer" "get_records" (func $get_records (result handle i32 i32)))
  (import "parser"   "sum_records" (func $sum_records (param handle i32 i32) (result i32)))

  (func (export "main") (result i32)
    (local $h handle)
    (local $off i32)
    (local $len i32)
    (call $get_records)
    (local.set $len) (local.set $off) (local.set $h)
    (call $sum_records (local.get $h) (local.get $off) (local.get $len)))
)
