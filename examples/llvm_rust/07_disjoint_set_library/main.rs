#![no_std]
#![crate_type = "lib"]

#[repr(C)]
pub struct Dsu {
    _opaque: [u8; 0],
}

#[repr(C)]
pub struct Edge {
    pub u: u32,
    pub v: u32,
}

extern "C" {
    fn dsu_new(n: u32) -> *mut Dsu;
    fn dsu_find(dsu: *mut Dsu, x: u32) -> u32;
    fn dsu_union_batch(dsu: *mut Dsu, edges_ptr: *const Edge, len: u32) -> u32;
    fn dsu_components(dsu: *const Dsu) -> u32;
    fn dsu_free(dsu: *mut Dsu);

    fn trace_i32(lbl_ptr: *const u8, lbl_len: usize, val: i32);
    fn trace_mem_stats(lbl_ptr: *const u8, lbl_len: usize);
}

#[no_mangle]
pub extern "C" fn main() -> i32 {
    unsafe {
        trace_mem_stats(b"before".as_ptr(), 6);

        let dsu = dsu_new(8);
        // Zero-copy stack-allocated edge list passed directly into dsu::dsu_union_batch
        let edges = [
            Edge { u: 0, v: 1 },
            Edge { u: 1, v: 2 },
            Edge { u: 2, v: 0 }, // redundant cycle edge
            Edge { u: 3, v: 4 },
            Edge { u: 5, v: 6 },
            Edge { u: 6, v: 7 },
            Edge { u: 4, v: 5 }, // merges {3,4} with {5,6,7}
        ];
        let merged = dsu_union_batch(dsu, edges.as_ptr(), 7);
        let comps = dsu_components(dsu);
        let same_0_2 = (dsu_find(dsu, 0) == dsu_find(dsu, 2)) as i32;
        let same_3_7 = (dsu_find(dsu, 3) == dsu_find(dsu, 7)) as i32;
        let same_0_7 = (dsu_find(dsu, 0) == dsu_find(dsu, 7)) as i32;

        trace_i32(b"merged".as_ptr(), 6, merged as i32);
        trace_i32(b"components".as_ptr(), 10, comps as i32);
        trace_i32(b"same_0_2".as_ptr(), 8, same_0_2);
        trace_i32(b"same_3_7".as_ptr(), 8, same_3_7);
        trace_i32(b"same_0_7".as_ptr(), 8, same_0_7);

        dsu_free(dsu);
        trace_mem_stats(b"after_free".as_ptr(), 10);

        (merged as i32) * 10 + (comps as i32)
    }
}
