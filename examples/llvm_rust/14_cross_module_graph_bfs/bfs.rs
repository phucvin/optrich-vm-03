#![no_std]

extern crate alloc;
extern crate graph;

use alloc::vec;
use alloc::vec::Vec;
use graph::GraphView;

/// Runs BFS over a borrowed GraphView and returns an owned Vec<i32> across module boundary!
#[inline(never)]
pub fn run_bfs(g: &GraphView<'_>, src: usize) -> Vec<i32> {
    let n = g.num_nodes;
    let mut dist = vec![-1i32; n];
    let mut queue = Vec::with_capacity(n);
    dist[src] = 0;
    queue.push(src);
    let mut qh = 0;
    while qh < queue.len() {
        let u = queue[qh];
        qh += 1;
        let du = dist[u];
        let start = g.offsets[u] as usize;
        let end = g.offsets[u + 1] as usize;
        for &v_u32 in &g.edges[start..end] {
            let v = v_u32 as usize;
            if dist[v] == -1 {
                dist[v] = du + 1;
                queue.push(v);
            }
        }
    }
    dist
}
