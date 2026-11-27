#![no_std]

pub struct GraphView<'a> {
    pub num_nodes: usize,
    pub offsets: &'a [u32],
    pub edges: &'a [u32],
}

// 5-node directed graph: 0->{1,2}, 1->{3}, 2->{3,4}, 3->{4}, 4->{}
static OFFSETS: [u32; 6] = [0, 2, 3, 5, 6, 6];
static EDGES: [u32; 6] = [1, 2, 3, 3, 4, 4];

#[inline(never)]
pub fn sample_graph() -> GraphView<'static> {
    GraphView {
        num_nodes: 5,
        offsets: &OFFSETS,
        edges: &EDGES,
    }
}
