;; Example 11 — Host-Owned Zero-Copy Shared Buffers (processor.wat)
;; Reads a host-owned read-only input buffer and writes transformed bytes
;; directly into a host-owned read-write output buffer with zero copying.
(module
  (import "host" "print_str" (func $print_str (param handle i32 i32)))

  ;; Uppercase ASCII bytes from $in into $out and return the sum of output bytes.
  (func (export "to_upper_and_sum") (param $in handle) (param $out handle) (result i32)
    (local $n i32)
    (local $i i32)
    (local $b i32)
    (local $sum i32)
    (local.set $n (mem.len (local.get $in)))
    (loop $lp
      (if (i32.lt_s (local.get $i) (local.get $n))
        (then
          (local.set $b (mem.read_u8 (local.get $in) (local.get $i)))
          (if (i32.and (i32.ge_u (local.get $b) (i32.const 97))
                       (i32.le_u (local.get $b) (i32.const 122)))
            (then (local.set $b (i32.sub (local.get $b) (i32.const 32)))))
          (mem.write_u8 (local.get $out) (local.get $i) (local.get $b))
          (local.set $sum (i32.add (local.get $sum) (local.get $b)))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $lp))))
    (call $print_str (local.get $out) (i32.const 0) (local.get $n))
    (local.get $sum))

  ;; Helper to test read-only write trap
  (func (export "try_write") (param $h handle)
    (mem.write_u8 (local.get $h) (i32.const 0) (i32.const 65)))

  ;; Helper to test guest free trap on host-owned buffer
  (func (export "try_free") (param $h handle)
    (mem.free (local.get $h)))

  ;; Helper to test read after host detach
  (func (export "try_read") (param $h handle) (result i32)
    (mem.read_u8 (local.get $h) (i32.const 0)))
)
