#![no_std]
#![crate_type = "lib"]

extern crate alloc;
extern crate optrich_host;

use alloc::boxed::Box;
use alloc::vec::Vec;
use optrich_host::{trace_i32, trace_mem};

struct Node {
    val: i32,
    next: Option<Box<Node>>,
}

#[inline(never)]
fn sum_list(mut cur: Option<&Node>) -> i32 {
    let mut total = 0;
    while let Some(n) = cur {
        total += n.val;
        cur = n.next.as_deref();
    }
    total
}

#[no_mangle]
pub extern "C" fn main() -> i32 {
    trace_mem("before");

    let (list_sum, vec_sum) = {
        let mut head: Option<Box<Node>> = None;
        for v in [10, 20, 30, 40] {
            head = Some(Box::new(Node { val: v, next: head }));
        }
        let ls = sum_list(head.as_deref());

        let mut vec = Vec::with_capacity(2);
        for i in 1..=6 {
            vec.push(i * 5); // triggers __rust_realloc growth
        }
        let vs: i32 = vec.iter().sum();

        trace_i32("list_sum", ls);
        trace_i32("vec_len", vec.len() as i32);
        trace_i32("vec_sum", vs);
        (ls, vs)
    }; // Drop frees Box nodes + Vec backing handle via __rust_dealloc

    trace_mem("after");
    list_sum + vec_sum
}
