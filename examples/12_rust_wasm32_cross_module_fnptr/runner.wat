;; Native Optrich runner: extracts portable FuncRefs from Rust's __indirect_function_table
;; and invokes Rust stateful closures via cross-module call_ref.
(module
  (type $cb_sig (func (param i32 i32) (result i32)))
  (import "rust_ops" "__indirect_function_table" (global $rust_tbl (mut handle)))

  (func (export "resolve_rust_fn") (param $idx i32) (result funcref)
    (mem.read_func (global.get $rust_tbl) (i32.shl (local.get $idx) (i32.const 2)))
  )

  (func (export "apply_twice") (param $cb funcref) (param $ctx i32) (param $x i32) (result i32)
    (local $tmp i32)
    (local.set $tmp (call_ref (type $cb_sig) (local.get $ctx) (local.get $x) (local.get $cb)))
    (call_ref (type $cb_sig) (local.get $ctx) (local.get $tmp) (local.get $cb))
  )
)
