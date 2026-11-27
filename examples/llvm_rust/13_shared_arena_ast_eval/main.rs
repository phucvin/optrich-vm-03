#![no_std]
#![crate_type = "lib"]

#[repr(C)]
pub struct Arena { _opaque: [u8; 0] }
#[repr(C)]
pub struct Expr { _opaque: [u8; 0] }

extern "C" {
    fn arena_new(cap: u32) -> *mut Arena;
    fn arena_free(a: *mut Arena);
    fn build_sample_ast(a: *mut Arena) -> *const Expr;
    fn eval_ast(node: *const Expr) -> i32;
    fn trace_i32(lbl_ptr: *const u8, lbl_len: usize, val: i32);
    fn trace_mem_stats(lbl_ptr: *const u8, lbl_len: usize);
}

#[no_mangle]
pub extern "C" fn main() -> i32 {
    unsafe {
        trace_mem_stats(b"before".as_ptr(), 6);
        let a = arena_new(256);
        let root = build_sample_ast(a);
        let res = eval_ast(root);
        trace_i32(b"eval".as_ptr(), 4, res);
        arena_free(a);
        trace_mem_stats(b"after_free".as_ptr(), 10);
        res
    }
}
