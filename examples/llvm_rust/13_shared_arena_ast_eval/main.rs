#![no_std]

extern crate alloc;
extern crate arena;
extern crate builder;
extern crate evaluator;
extern crate optrich_host;

use arena::Arena;
use optrich_host::{trace_i32, trace_mem};

#[no_mangle]
pub extern "C" fn main() -> i32 {
    trace_mem("before");

    let res = {
        let mut a = Arena::new(256);
        let root = builder::build_sample_ast(&mut a);
        let r = evaluator::eval_ast(root);
        trace_i32("eval", r);
        r
    }; // Arena::drop frees the backing Vec<u8> handle automatically

    trace_mem("after_free");
    res
}
