#![no_std]

extern crate alloc;
use alloc::vec;
use alloc::vec::Vec;

pub struct Dsu {
    parent: Vec<u32>,
    rank: Vec<u32>,
    components: u32,
}

impl Dsu {
    #[inline(never)]
    pub fn new(n: usize) -> Self {
        let mut parent = Vec::with_capacity(n);
        let mut i = 0;
        while i < n {
            parent.push(i as u32);
            i += 1;
        }
        Self {
            parent,
            rank: vec![0; n],
            components: n as u32,
        }
    }

    #[inline(never)]
    pub fn find(&mut self, mut x: usize) -> usize {
        let mut root = x;
        while self.parent[root] as usize != root {
            root = self.parent[root] as usize;
        }
        // Path compression
        while self.parent[x] as usize != root {
            let next = self.parent[x] as usize;
            self.parent[x] = root as u32;
            x = next;
        }
        root
    }

    #[inline(never)]
    pub fn union(&mut self, a: usize, b: usize) -> bool {
        let ra = self.find(a);
        let rb = self.find(b);
        if ra == rb {
            return false;
        }
        if self.rank[ra] < self.rank[rb] {
            self.parent[ra] = rb as u32;
        } else if self.rank[ra] > self.rank[rb] {
            self.parent[rb] = ra as u32;
        } else {
            self.parent[rb] = ra as u32;
            self.rank[ra] += 1;
        }
        self.components -= 1;
        true
    }

    #[inline(never)]
    pub fn union_batch(&mut self, edges: &[(usize, usize)]) -> usize {
        let mut merged = 0;
        for &(u, v) in edges {
            if self.union(u, v) {
                merged += 1;
            }
        }
        merged
    }

    #[inline(never)]
    pub fn components(&self) -> u32 {
        self.components
    }
}
