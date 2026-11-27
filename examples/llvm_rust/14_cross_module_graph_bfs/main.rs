#![no_std]
#![crate_type = "lib"]

#[repr(C)]
pub struct GraphView {
    pub num_nodes: u32,
    pub offsets: *const u32,
    pub edges: *const u32,
}

extern "C" {
    fn get_sample_graph(out: *mut GraphView);
    fn run_bfs(g: *const GraphView, src: u32) -> *mut i32;
    fn optrich_free(ptr: *mut u8);
    fn trace_i32(lbl_ptr: *const u8, lbl_len: usize, val: i32);
    fn trace_mem_stats(lbl_ptr: *const u8, lbl_len: usize);
}

#[no_mangle]
pub extern "C" fn main() -> i32 {
    let mut gv = GraphView { num_nodes: 0, offsets: core::ptr::null(), edges: core::ptr::null() };
    unsafe {
        trace_mem_stats(b"before".as_ptr(), 6);
        get_sample_graph(&mut gv);
        let dist = run_bfs(&gv, 0);
        let d0 = *dist.add(0);
        let d3 = *dist.add(3);
        let d4 = *dist.add(4);
        trace_i32(b"dist_0".as_ptr(), 6, d0);
        trace_i32(b"dist_3".as_ptr(), 6, d3);
        trace_i32(b"dist_4".as_ptr(), 6, d4);
        // Main frees the heap handle allocated by bfs (cross-module ownership transfer)
        optrich_free(dist as *mut u8);
        trace_mem_stats(b"after_free".as_ptr(), 10);
        d0 + d3 + d4
    }
}
