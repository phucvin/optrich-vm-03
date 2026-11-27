;; Hand-lowered Optrich WAT from real idiomatic rustc LLVM IR: 07_disjoint_set_library/dsu.ll
;; Rust struct `Dsu` (56 bytes, exact LLVM layout):
;;   +0:  parent.cap (i64)
;;   +8:  parent.ptr [off:u32 @ +8, handle @ +12]
;;   +16: parent.len (i64)
;;   +24: rank.cap   (i64)
;;   +32: rank.ptr   [off:u32 @ +32, handle @ +36]
;;   +40: rank.len   (i64)
;;   +48: components (u32)
(module
  ;; <dsu::Dsu>::new(sret %_0: ptr, n: i64)
  (func $Dsu_new (export "_RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu3new")
    (param $sret_h handle) (param $sret_off i32) (param $n i64)
    (local $bytes i32)
    (local $par_h handle)
    (local $rnk_h handle)
    (local $i i32)
    (local $n32 i32)
    (local.set $n32 (i32.wrap_i64 (local.get $n)))
    (local.set $bytes (i32.shl (local.get $n32) (i32.const 2)))
    (if (i64.eqz (local.get $n))
      (then
        (local.set $par_h (handle.null))
        (local.set $rnk_h (handle.null)))
      (else
        ;; __rust_alloc / __rust_alloc_zeroed -> mem.alloc (already zero-initialized)
        (local.set $par_h (mem.alloc (local.get $bytes)))
        (local.set $rnk_h (mem.alloc (local.get $bytes)))
        (block $init_done
          (loop $init_lp
            (br_if $init_done (i32.ge_u (local.get $i) (local.get $n32)))
            (mem.write_i32 (local.get $par_h) (i32.shl (local.get $i) (i32.const 2)) (local.get $i))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $init_lp)
          )
        )))
    ;; Write Dsu into caller's sret slot
    (mem.write_i64    (local.get $sret_h) (local.get $sret_off)                         (local.get $n))
    (mem.write_i32    (local.get $sret_h) (i32.add (local.get $sret_off) (i32.const 8))  (i32.const 0))
    (mem.write_handle (local.get $sret_h) (i32.add (local.get $sret_off) (i32.const 12)) (local.get $par_h))
    (mem.write_i64    (local.get $sret_h) (i32.add (local.get $sret_off) (i32.const 16)) (local.get $n))
    (mem.write_i64    (local.get $sret_h) (i32.add (local.get $sret_off) (i32.const 24)) (local.get $n))
    (mem.write_i32    (local.get $sret_h) (i32.add (local.get $sret_off) (i32.const 32)) (i32.const 0))
    (mem.write_handle (local.get $sret_h) (i32.add (local.get $sret_off) (i32.const 36)) (local.get $rnk_h))
    (mem.write_i64    (local.get $sret_h) (i32.add (local.get $sret_off) (i32.const 40)) (local.get $n))
    (mem.write_i32    (local.get $sret_h) (i32.add (local.get $sret_off) (i32.const 48)) (local.get $n32))
  )

  ;; <dsu::Dsu>::find(&mut self, x: usize) -> usize
  (func $Dsu_find (export "_RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu4find")
    (param $self_h handle) (param $self_off i32) (param $x i64) (result i64)
    (local $par_off i32) (local $par_h handle) (local $par_len i64)
    (local $root i64) (local $p i64) (local $next i64)
    (local.set $par_off (mem.read_i32    (local.get $self_h) (i32.add (local.get $self_off) (i32.const 8))))
    (local.set $par_h   (mem.read_handle (local.get $self_h) (i32.add (local.get $self_off) (i32.const 12))))
    (local.set $par_len (mem.read_i64    (local.get $self_h) (i32.add (local.get $self_off) (i32.const 16))))
    (local.set $root (local.get $x))
    (block $found
      (loop $up
        ;; Rust slice bounds check -> core::panicking::panic_bounds_check lowered to unreachable
        (if (i64.ge_u (local.get $root) (local.get $par_len)) (then (unreachable)))
        (local.set $p
          (i64.extend_i32_u
            (mem.read_i32 (local.get $par_h)
              (i32.add (local.get $par_off) (i32.shl (i32.wrap_i64 (local.get $root)) (i32.const 2))))))
        (br_if $found (i64.eq (local.get $p) (local.get $root)))
        (local.set $root (local.get $p))
        (br $up)
      )
    )
    ;; Path compression
    (block $compressed
      (loop $cp
        (if (i64.ge_u (local.get $x) (local.get $par_len)) (then (unreachable)))
        (local.set $next
          (i64.extend_i32_u
            (mem.read_i32 (local.get $par_h)
              (i32.add (local.get $par_off) (i32.shl (i32.wrap_i64 (local.get $x)) (i32.const 2))))))
        (br_if $compressed (i64.eq (local.get $next) (local.get $root)))
        (mem.write_i32 (local.get $par_h)
          (i32.add (local.get $par_off) (i32.shl (i32.wrap_i64 (local.get $x)) (i32.const 2)))
          (i32.wrap_i64 (local.get $root)))
        (local.set $x (local.get $next))
        (br $cp)
      )
    )
    (local.get $root)
  )

  ;; <dsu::Dsu>::union(&mut self, a: usize, b: usize) -> bool (i1 -> i32)
  (func $Dsu_union (export "_RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu5union")
    (param $self_h handle) (param $self_off i32) (param $a i64) (param $b i64) (result i32)
    (local $ra i64) (local $rb i64)
    (local $par_off i32) (local $par_h handle) (local $par_len i64)
    (local $rnk_off i32) (local $rnk_h handle) (local $rnk_len i64)
    (local $rka i32) (local $rkb i32)
    (local.set $ra (call $Dsu_find (local.get $self_h) (local.get $self_off) (local.get $a)))
    (local.set $rb (call $Dsu_find (local.get $self_h) (local.get $self_off) (local.get $b)))
    (if (i64.eq (local.get $ra) (local.get $rb))
      (then (return (i32.const 0))))
    (local.set $par_off (mem.read_i32    (local.get $self_h) (i32.add (local.get $self_off) (i32.const 8))))
    (local.set $par_h   (mem.read_handle (local.get $self_h) (i32.add (local.get $self_off) (i32.const 12))))
    (local.set $par_len (mem.read_i64    (local.get $self_h) (i32.add (local.get $self_off) (i32.const 16))))
    (local.set $rnk_off (mem.read_i32    (local.get $self_h) (i32.add (local.get $self_off) (i32.const 32))))
    (local.set $rnk_h   (mem.read_handle (local.get $self_h) (i32.add (local.get $self_off) (i32.const 36))))
    (local.set $rnk_len (mem.read_i64    (local.get $self_h) (i32.add (local.get $self_off) (i32.const 40))))
    (if (i64.ge_u (local.get $ra) (local.get $rnk_len)) (then (unreachable)))
    (if (i64.ge_u (local.get $rb) (local.get $rnk_len)) (then (unreachable)))
    (local.set $rka (mem.read_i32 (local.get $rnk_h) (i32.add (local.get $rnk_off) (i32.shl (i32.wrap_i64 (local.get $ra)) (i32.const 2)))))
    (local.set $rkb (mem.read_i32 (local.get $rnk_h) (i32.add (local.get $rnk_off) (i32.shl (i32.wrap_i64 (local.get $rb)) (i32.const 2)))))
    (if (i32.lt_u (local.get $rka) (local.get $rkb))
      (then
        (if (i64.ge_u (local.get $ra) (local.get $par_len)) (then (unreachable)))
        (mem.write_i32 (local.get $par_h)
          (i32.add (local.get $par_off) (i32.shl (i32.wrap_i64 (local.get $ra)) (i32.const 2)))
          (i32.wrap_i64 (local.get $rb))))
      (else
        (if (i64.ge_u (local.get $rb) (local.get $par_len)) (then (unreachable)))
        (mem.write_i32 (local.get $par_h)
          (i32.add (local.get $par_off) (i32.shl (i32.wrap_i64 (local.get $rb)) (i32.const 2)))
          (i32.wrap_i64 (local.get $ra)))
        (if (i32.eq (local.get $rka) (local.get $rkb))
          (then
            (mem.write_i32 (local.get $rnk_h)
              (i32.add (local.get $rnk_off) (i32.shl (i32.wrap_i64 (local.get $ra)) (i32.const 2)))
              (i32.add (local.get $rka) (i32.const 1)))))))
    (mem.write_i32 (local.get $self_h) (i32.add (local.get $self_off) (i32.const 48))
      (i32.sub (mem.read_i32 (local.get $self_h) (i32.add (local.get $self_off) (i32.const 48))) (i32.const 1)))
    (i32.const 1)
  )

  ;; <dsu::Dsu>::union_batch(&mut self, edges: &[(usize, usize)]) -> usize
  ;; Native Rust slice &[(usize, usize)] lowered directly to (edges_h, edges_off, edges_len)
  (func (export "_RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu11union_batch")
    (param $self_h handle) (param $self_off i32)
    (param $edges_h handle) (param $edges_off i32) (param $edges_len i64) (result i64)
    (local $merged i64)
    (local $cur_off i32)
    (local $end_off i32)
    (local.set $cur_off (local.get $edges_off))
    (local.set $end_off (i32.add (local.get $edges_off) (i32.shl (i32.wrap_i64 (local.get $edges_len)) (i32.const 4))))
    (block $bb5
      (br_if $bb5 (i64.eqz (local.get $edges_len)))
      (loop $bb6
        (if (call $Dsu_union (local.get $self_h) (local.get $self_off)
              (mem.read_i64 (local.get $edges_h) (local.get $cur_off))
              (mem.read_i64 (local.get $edges_h) (i32.add (local.get $cur_off) (i32.const 8))))
          (then (local.set $merged (i64.add (local.get $merged) (i64.const 1)))))
        (local.set $cur_off (i32.add (local.get $cur_off) (i32.const 16)))
        (br_if $bb5 (i32.eq (local.get $cur_off) (local.get $end_off)))
        (br $bb6)
      )
    )
    (local.get $merged)
  )

  ;; <dsu::Dsu>::components(&self) -> u32
  (func (export "_RNvMCslfuzh8brAd4_3dsuNtB2_3Dsu10components")
    (param $self_h handle) (param $self_off i32) (result i32)
    (mem.read_i32 (local.get $self_h) (i32.add (local.get $self_off) (i32.const 48)))
  )
)
