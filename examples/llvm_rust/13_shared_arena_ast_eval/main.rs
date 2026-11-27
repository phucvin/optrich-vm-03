#![no_std]

extern crate alloc;
extern crate arena;
extern crate builder;
extern crate evaluator;

use arena::Arena;

extern "C" {
    fn trace_i32(lbl_ptr: *const u8, lbl_len: usize, val: i32);
    fn trace_mem_stats(lbl_ptr: *const u8, lbl_len: usize);
}

#[no_mangle]
pub extern "C" fn main() -> i32 {
    unsafe { trace_mem_stats(b"before".as_ptr(), 6); }

    let res = {
        let mut a = Arena::new(256);
        let root = builder::build_sample_ast(&mut a);
        let r = evaluator::eval_ast(root);
        unsafe { trace_i32(b"eval".as_ptr(), 4, r); }
        r
    }; // Arena::drop frees the backing Vec<u8> handle automatically

    unsafe { trace_mem_stats(b"after_free".as_ptr(), 10); }
    res
}
