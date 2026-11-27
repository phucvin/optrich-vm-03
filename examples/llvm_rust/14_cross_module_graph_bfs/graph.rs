#![no_std]
#![crate_type = "lib"]

#[repr(C)]
pub struct GraphView {
    pub num_nodes: u32,
    pub offsets: *const u32,
    pub edges: *const u32,
}

// 5-node directed graph: 0->{1,2}, 1->{3}, 2->{3,4}, 3->{4}, 4->{}
static OFFSETS: [u32; 6] = [0, 2, 3, 5, 6, 6];
static EDGES: [u32; 6] = [1, 2, 3, 3, 4, 4];

#[no_mangle]
pub extern "C" fn get_sample_graph(out: *mut GraphView) {
    unsafe {
        (*out).num_nodes = 5;
        (*out).offsets = OFFSETS.as_ptr();
        (*out).edges = EDGES.as_ptr();
    }
}
