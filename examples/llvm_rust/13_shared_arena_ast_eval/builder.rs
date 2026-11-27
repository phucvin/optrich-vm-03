#![no_std]
#![crate_type = "lib"]

#[repr(C)]
pub struct Arena { _opaque: [u8; 0] }

#[repr(C)]
pub struct Expr {
    pub kind: i32, // 0 = Lit, 1 = Add, 2 = Mul
    pub val: i32,
    pub lhs: *const Expr,
    pub rhs: *const Expr,
}

extern "C" {
    fn arena_alloc(a: *mut Arena, size: u32) -> *mut u8;
}

#[inline(never)]
fn make_node(a: *mut Arena, kind: i32, val: i32, lhs: *const Expr, rhs: *const Expr) -> *const Expr {
    unsafe {
        let p = arena_alloc(a, core::mem::size_of::<Expr>() as u32) as *mut Expr;
        (*p).kind = kind;
        (*p).val = val;
        (*p).lhs = lhs;
        (*p).rhs = rhs;
        p
    }
}

/// Builds AST for (3 + 4) * (10 + 2) = 84 inside the shared arena.
#[no_mangle]
pub extern "C" fn build_sample_ast(a: *mut Arena) -> *const Expr {
    let n3 = make_node(a, 0, 3, core::ptr::null(), core::ptr::null());
    let n4 = make_node(a, 0, 4, core::ptr::null(), core::ptr::null());
    let n10 = make_node(a, 0, 10, core::ptr::null(), core::ptr::null());
    let n2 = make_node(a, 0, 2, core::ptr::null(), core::ptr::null());
    let left = make_node(a, 1, 0, n3, n4);
    let right = make_node(a, 1, 0, n10, n2);
    make_node(a, 2, 0, left, right)
}
