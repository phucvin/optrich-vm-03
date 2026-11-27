#![no_std]
#![crate_type = "lib"]

extern crate alloc;
use alloc::alloc::{GlobalAlloc, Layout};
use alloc::boxed::Box;
use alloc::vec::Vec;

extern "C" {
    fn optrich_alloc(size: usize) -> *mut u8;
    fn optrich_realloc(ptr: *mut u8, new_size: usize) -> *mut u8;
    fn optrich_free(ptr: *mut u8);
    fn trace_i32(lbl_ptr: *const u8, lbl_len: usize, val: i32);
    fn trace_mem_stats(lbl_ptr: *const u8, lbl_len: usize);
}

struct OptrichAlloc;

unsafe impl GlobalAlloc for OptrichAlloc {
    unsafe fn alloc(&self, layout: Layout) -> *mut u8 {
        optrich_alloc(layout.size())
    }
    unsafe fn realloc(&self, ptr: *mut u8, _layout: Layout, new_size: usize) -> *mut u8 {
        optrich_realloc(ptr, new_size)
    }
    unsafe fn dealloc(&self, ptr: *mut u8, _layout: Layout) {
        optrich_free(ptr);
    }
}

#[global_allocator]
static ALLOC: OptrichAlloc = OptrichAlloc;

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
    unsafe { trace_mem_stats(b"before".as_ptr(), 6); }

    let (list_sum, vec_sum) = {
        let mut head: Option<Box<Node>> = None;
        for v in [10, 20, 30, 40] {
            head = Some(Box::new(Node { val: v, next: head }));
        }
        let ls = sum_list(head.as_deref());

        let mut vec = Vec::with_capacity(2);
        for i in 1..=6 {
            vec.push(i * 5); // triggers realloc growth
        }
        let mut vs = 0;
        for &x in &vec {
            vs += x;
        }
        unsafe {
            trace_i32(b"list_sum".as_ptr(), 8, ls);
            trace_i32(b"vec_len".as_ptr(), 7, vec.len() as i32);
            trace_i32(b"vec_sum".as_ptr(), 7, vs);
        }
        (ls, vs)
    }; // Drop frees Box nodes + Vec backing handle

    unsafe { trace_mem_stats(b"after".as_ptr(), 5); }
    list_sum + vec_sum
}
