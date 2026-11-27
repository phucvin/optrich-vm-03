#![no_std]
#![crate_type = "lib"]

#[repr(C)]
pub struct Expr {
    pub kind: i32,
    pub val: i32,
    pub lhs: *const Expr,
    pub rhs: *const Expr,
}

#[no_mangle]
pub extern "C" fn eval_ast(node: *const Expr) -> i32 {
    unsafe {
        match (*node).kind {
            0 => (*node).val,
            1 => eval_ast((*node).lhs) + eval_ast((*node).rhs),
            _ => eval_ast((*node).lhs) * eval_ast((*node).rhs),
        }
    }
}
