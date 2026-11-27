#![no_std]

extern crate alloc;
extern crate dsu;

use dsu::Dsu;

extern "C" {
    fn trace_i32(lbl_ptr: *const u8, lbl_len: usize, val: i32);
    fn trace_mem_stats(lbl_ptr: *const u8, lbl_len: usize);
}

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
    }; // Dsu::drop automatically frees both Vec<u32> handles via __rust_dealloc

    log_mem("after_drop");
    merged * 10 + comps
}
