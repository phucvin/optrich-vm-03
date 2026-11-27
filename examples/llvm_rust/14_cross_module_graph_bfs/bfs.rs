#![no_std]
#![crate_type = "lib"]

#[repr(C)]
pub struct GraphView {
    pub num_nodes: u32,
    pub offsets: *const u32,
    pub edges: *const u32,
}

extern "C" {
    fn optrich_alloc(size: usize) -> *mut u8;
    fn optrich_free(ptr: *mut u8);
}

/// Allocates dist[num_nodes] (ownership transferred to caller!), runs BFS from `src`.
#[no_mangle]
pub extern "C" fn run_bfs(g: *const GraphView, src: u32) -> *mut i32 {
    unsafe {
        let n = (*g).num_nodes as usize;
        let dist = optrich_alloc(n * 4) as *mut i32;
        let queue = optrich_alloc(n * 4) as *mut u32;
        let mut i = 0;
        while i < n {
            *dist.add(i) = -1;
            i += 1;
        }
        *dist.add(src as usize) = 0;
        *queue.add(0) = src;
        let mut qh: usize = 0;
        let mut qt: usize = 1;
        while qh < qt {
            let u = *queue.add(qh);
            qh += 1;
            let du = *dist.add(u as usize);
            let start = *(*g).offsets.add(u as usize) as usize;
            let end = *(*g).offsets.add(u as usize + 1) as usize;
            let mut e = start;
            while e < end {
                let v = *(*g).edges.add(e) as usize;
                if *dist.add(v) == -1 {
                    *dist.add(v) = du + 1;
                    *queue.add(qt) = v as u32;
                    qt += 1;
                }
                e += 1;
            }
        }
        optrich_free(queue as *mut u8);
        dist
    }
}
