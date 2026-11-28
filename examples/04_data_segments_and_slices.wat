;; Example 04 — Static (data ...) Segments & Zero-Copy Slices (Phase 2)
;; Showcases: (data $name "..."), mem.data, zero-copy (handle, off, len)
;;            CSV tokenizer with zero heap allocations, and mem.cmp.
;;
;; Run: ./build/optrich examples/04_data_segments_and_slices.wat main
(module
  (import "host" "print_str" (func $print_str (param handle i32 i32)))

  (data $csv "alpha,beta,gamma,delta")
  (data $target "gamma")

  ;; Split $csv on ',' without copying any bytes, printing each slice and
  ;; returning the 0-based index of the token matching $target ("gamma" -> 2).
  (func (export "main") (result i32)
    (local $h handle)
    (local $len i32)
    (local $i i32)
    (local $start i32)
    (local $tok_len i32)
    (local $tok_idx i32)
    (local $found i32)

    (local.set $h (mem.data $csv))
    (local.set $len (mem.len (local.get $h)))
    (local.set $found (i32.const -1))

    (loop $scan
      (if (i32.le_s (local.get $i) (local.get $len))
        (then
          ;; Trigger token end at end-of-string or ',' (44) (short-circuit before reading!)
          (if (if (result i32) (i32.eq (local.get $i) (local.get $len))
                (then (i32.const 1))
                (else (i32.eq (mem.read_u8 (local.get $h) (local.get $i)) (i32.const 44))))
            (then
              (local.set $tok_len (i32.sub (local.get $i) (local.get $start)))
              (call $print_str (local.get $h) (local.get $start) (local.get $tok_len))
              (if (i32.eq (local.get $tok_len) (mem.len (mem.data $target)))
                (then
                  (if (i32.eqz (mem.cmp (local.get $h) (local.get $start)
                                        (mem.data $target) (i32.const 0)
                                        (local.get $tok_len)))
                    (then (local.set $found (local.get $tok_idx))))))
              (local.set $tok_idx (i32.add (local.get $tok_idx) (i32.const 1)))
              (local.set $start (i32.add (local.get $i) (i32.const 1)))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $scan))))

    (local.get $found))
)
