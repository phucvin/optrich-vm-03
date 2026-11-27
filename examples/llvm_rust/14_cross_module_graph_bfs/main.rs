#![no_std]

extern crate alloc;
extern crate bfs;
extern crate graph;

extern "C" {
    fn trace_i32(lbl_ptr: *const u8, lbl_len: usize, val: i32);
    fn trace_mem_stats(lbl_ptr: *const u8, lbl_len: usize);
}

#[no_mangle]
pub extern "C" fn main() -> i32 {
    unsafe { trace_mem_stats(b"before".as_ptr(), 6); }

    let total = {
        let gv = graph::sample_graph();
        let dist = bfs::run_bfs(&gv, 0);
        let (d0, d3, d4) = (dist[0], dist[3], dist[4]);
        unsafe {
            trace_i32(b"dist_0".as_ptr(), 6, d0);
            trace_i32(b"dist_3".as_ptr(), 6, d3);
            trace_i32(b"dist_4".as_ptr(), 6, d4);
        }
        d0 + d3 + d4
    }; // Vec<i32> allocated by `bfs` is automatically dropped & freed by `main`!

    unsafe { trace_mem_stats(b"after_free".as_ptr(), 10); }
    total
}
