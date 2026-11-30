;; Example 04 — Static (data ...) Segments & Zero-Copy Slices (Phase 2)
;; Showcases: (data $name "..."), ptr.data, zero-copy (ptr, len)
;;            CSV tokenizer with zero heap allocations, and ptr.cmp.
;;
;; Run: ./build/optrich examples/04_data_segments_and_slices.wat main
(module
  (import "host" "print_str" (func $print_str (param i64 i32)))

  (data $csv "alpha,beta,gamma,delta")
  (data $target "gamma")

  ;; Split $csv on ',' without copying any bytes, printing each slice and
  ;; returning the 0-based index of the token matching $target ("gamma" -> 2).
  (func (export "main") (result i32)
    (local $p i64)
    (local $len i32)
    (local $i i32)
    (local $start i32)
    (local $tok_len i32)
    (local $tok_idx i32)
    (local $found i32)

    (local.set $p (ptr.data $csv))
    (local.set $len (ptr.len (local.get $p)))
    (local.set $found (i32.const -1))

    (loop $scan
      (if (i32.le_s (local.get $i) (local.get $len))
        (then
          ;; Trigger token end at end-of-string or ',' (44) (short-circuit before reading!)
          (if (if (result i32) (i32.eq (local.get $i) (local.get $len))
                (then (i32.const 1))
                (else (i32.eq (ptr.read_u8 (local.get $p) (local.get $i)) (i32.const 44))))
            (then
              (local.set $tok_len (i32.sub (local.get $i) (local.get $start)))
              (call $print_str (ptr.add (local.get $p) (local.get $start)) (local.get $tok_len))
              (if (i32.eq (local.get $tok_len) (ptr.len (ptr.data $target)))
                (then
                  (if (i32.eqz (ptr.cmp (ptr.add (local.get $p) (local.get $start))
                                        (ptr.data $target)
                                        (local.get $tok_len)))
                    (then (local.set $found (local.get $tok_idx))))))
              (local.set $tok_idx (i32.add (local.get $tok_idx) (i32.const 1)))
              (local.set $start (i32.add (local.get $i) (i32.const 1)))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $scan))))

    (local.get $found))
)
