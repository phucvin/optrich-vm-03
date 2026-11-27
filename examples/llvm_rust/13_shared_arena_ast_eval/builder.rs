#![no_std]

extern crate arena;
use arena::Arena;

pub enum ExprKind {
    Lit(i32),
    Add(*const Expr, *const Expr),
    Mul(*const Expr, *const Expr),
}

pub struct Expr {
    pub kind: ExprKind,
}

impl Expr {
    #[inline(never)]
    pub fn alloc_in(a: &mut Arena, kind: ExprKind) -> *const Expr {
        let ptr = a.alloc_raw(core::mem::size_of::<Expr>()) as *mut Expr;
        unsafe {
            ptr.write(Expr { kind });
        }
        ptr
    }
}

/// Builds AST for (3 + 4) * (10 + 2) = 84 inside the shared arena.
#[inline(never)]
pub fn build_sample_ast(a: &mut Arena) -> *const Expr {
    let n3 = Expr::alloc_in(a, ExprKind::Lit(3));
    let n4 = Expr::alloc_in(a, ExprKind::Lit(4));
    let n10 = Expr::alloc_in(a, ExprKind::Lit(10));
    let n2 = Expr::alloc_in(a, ExprKind::Lit(2));
    let left = Expr::alloc_in(a, ExprKind::Add(n3, n4));
    let right = Expr::alloc_in(a, ExprKind::Add(n10, n2));
    Expr::alloc_in(a, ExprKind::Mul(left, right))
}
