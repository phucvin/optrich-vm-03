;; Example 08 — Multi-Module Zero-Copy Pipeline (main.wat)
;; Wires producer -> parser over a shared MemoryStore with zero copying.
;;
;; Run:
;;   ./build/optrich \
;;     --link producer=examples/08_multimodule_pipeline/producer.wat \
;;     --link parser=examples/08_multimodule_pipeline/parser.wat \
;;     examples/08_multimodule_pipeline/main.wat main
(module
  (import "producer" "get_records" (func $get_records (result i64 i32)))
  (import "parser"   "sum_records" (func $sum_records (param i64 i32) (result i32)))

  (func (export "main") (result i32)
    (local $p i64)
    (local $len i32)
    (call $get_records)
    (local.set $len) (local.set $p)
    (call $sum_records (local.get $p) (local.get $len)))
)
