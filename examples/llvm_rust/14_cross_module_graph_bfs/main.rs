#![no_std]

extern crate alloc;
extern crate bfs;
extern crate graph;
extern crate optrich_host;

use optrich_host::{trace_i32, trace_mem};

#[no_mangle]
pub extern "C" fn main() -> i32 {
    trace_mem("before");

    let total = {
        let gv = graph::sample_graph();
        let dist = bfs::run_bfs(&gv, 0);
        let (d0, d3, d4) = (dist[0], dist[3], dist[4]);
        trace_i32("dist_0", d0);
        trace_i32("dist_3", d3);
        trace_i32("dist_4", d4);
        d0 + d3 + d4
    }; // Vec<i32> allocated by `bfs` is automatically dropped & freed by `main`!

    trace_mem("after_free");
    total
}
