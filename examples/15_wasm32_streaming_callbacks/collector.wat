;; Native Optrich streaming collector: receives (ptr, len) callbacks from Rust wasm32,
;; pairs them with the dynamically configured $src_mem handle, and forwards zero-copy
;; (handle, off, len) slices to a caller-supplied funcref sink!
(module
  (type $sink_sig (func (param handle i32 i32) (result i32)))

  (global $src_mem (mut handle)  (handle.null))
  (global $sink    (mut funcref) (ref.null func))

  (func (export "configure") (param $h handle) (param $cb funcref)
    (global.set $src_mem (local.get $h))
    (global.set $sink    (local.get $cb))
  )

  (func (export "on_token") (param $ptr i32) (param $len i32) (result i32)
    (call_ref (type $sink_sig)
      (global.get $src_mem)
      (local.get $ptr)
      (local.get $len)
      (global.get $sink))
  )
)
