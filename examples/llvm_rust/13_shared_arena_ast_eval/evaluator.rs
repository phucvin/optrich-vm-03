#![no_std]

extern crate builder;
use builder::{Expr, ExprKind};

#[inline(never)]
pub fn eval_ast(node: *const Expr) -> i32 {
    unsafe {
        match (*node).kind {
            ExprKind::Lit(v) => v,
            ExprKind::Add(l, r) => eval_ast(l) + eval_ast(r),
            ExprKind::Mul(l, r) => eval_ast(l) * eval_ast(r),
        }
    }
}
