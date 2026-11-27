#![no_std]

extern crate alloc;
extern crate dsu;

use alloc::alloc::{GlobalAlloc, Layout};
use dsu::Dsu;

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

fn log_i32(label: &str, val: i32) {
    unsafe { trace_i32(label.as_ptr(), label.len(), val); }
}

fn log_mem(label: &str) {
    unsafe { trace_mem_stats(label.as_ptr(), label.len()); }
}

#[no_mangle]
pub extern "C" fn main() -> i32 {
    log_mem("before");

    let (merged, comps) = {
        let mut d = Dsu::new(8);
        let edges = [
            (0, 1),
            (1, 2),
            (2, 0), // redundant cycle edge
            (3, 4),
            (5, 6),
            (6, 7),
            (4, 5), // merges {3,4} with {5,6,7}
        ];
        let merged = d.union_batch(&edges);
        let comps = d.components();
        let same_0_2 = (d.find(0) == d.find(2)) as i32;
        let same_3_7 = (d.find(3) == d.find(7)) as i32;
        let same_0_7 = (d.find(0) == d.find(7)) as i32;

        log_i32("merged", merged as i32);
        log_i32("components", comps as i32);
        log_i32("same_0_2", same_0_2);
        log_i32("same_3_7", same_3_7);
        log_i32("same_0_7", same_0_7);
        (merged as i32, comps as i32)
    }; // Dsu::drop automatically frees both Vec<u32> handles allocated by `dsu`

    log_mem("after_drop");
    merged * 10 + comps
}
