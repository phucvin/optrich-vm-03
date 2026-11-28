;; Example 08 — Multi-Module Zero-Copy Pipeline (parser.wat)
;; Parses "name:score,..." directly from a caller-owned (handle, off, len) slice
;; with zero heap allocations and zero copying.
(module
  (import "host" "print_str" (func $print_str (param handle i32 i32)))

  (func $parse_u32 (param $h handle) (param $off i32) (param $len i32) (result i32)
    (local $i i32)
    (local $acc i32)
    (loop $lp
      (if (i32.lt_s (local.get $i) (local.get $len))
        (then
          (local.set $acc
            (i32.add
              (i32.mul (local.get $acc) (i32.const 10))
              (i32.sub (mem.read_u8 (local.get $h) (i32.add (local.get $off) (local.get $i)))
                       (i32.const 48))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $lp))))
    (local.get $acc))

  (func (export "sum_records") (param $h handle) (param $off i32) (param $len i32) (result i32)
    (local $end i32)
    (local $i i32)
    (local $tok_start i32)
    (local $colon i32)
    (local $total i32)

    (local.set $end (i32.add (local.get $off) (local.get $len)))
    (local.set $i (local.get $off))
    (local.set $tok_start (local.get $off))
    (local.set $colon (i32.const -1))

    (loop $scan
      (if (i32.le_s (local.get $i) (local.get $end))
        (then
          (if (if (result i32) (i32.eq (local.get $i) (local.get $end))
                (then (i32.const 1))
                (else (i32.eq (mem.read_u8 (local.get $h) (local.get $i)) (i32.const 44)))) ;; ','
            (then
              ;; Print name slice [tok_start .. colon) with zero copy
              (call $print_str (local.get $h) (local.get $tok_start)
                               (i32.sub (local.get $colon) (local.get $tok_start)))
              ;; Parse score slice [colon+1 .. i)
              (local.set $total
                (i32.add (local.get $total)
                  (call $parse_u32
                    (local.get $h)
                    (i32.add (local.get $colon) (i32.const 1))
                    (i32.sub (local.get $i) (i32.add (local.get $colon) (i32.const 1))))))
              (local.set $tok_start (i32.add (local.get $i) (i32.const 1)))
              (local.set $colon (i32.const -1)))
            (else
              (if (i32.eq (mem.read_u8 (local.get $h) (local.get $i)) (i32.const 58)) ;; ':'
                (then (local.set $colon (local.get $i))))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $scan))))

    (local.get $total))
)
