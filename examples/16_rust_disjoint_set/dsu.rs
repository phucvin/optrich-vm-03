#![no_std]

extern crate alloc;

use alloc::boxed::Box;
use alloc::vec;
use alloc::vec::Vec;
use core::alloc::{GlobalAlloc, Layout};
use core::cell::UnsafeCell;
use core::sync::atomic::{AtomicUsize, Ordering};

#[panic_handler]
fn panic(_info: &core::panic::PanicInfo) -> ! {
    core::arch::wasm32::unreachable()
}

// Minimal no_std bump global allocator (avoids pulling in dlmalloc)
struct BumpAlloc<const N: usize> {
    buf: UnsafeCell<[u8; N]>,
    pos: AtomicUsize,
}

unsafe impl<const N: usize> Sync for BumpAlloc<N> {}

unsafe impl<const N: usize> GlobalAlloc for BumpAlloc<N> {
    unsafe fn alloc(&self, layout: Layout) -> *mut u8 {
        let align = layout.align();
        let size = layout.size();
        let base = self.buf.get() as usize;
        let mut cur = self.pos.load(Ordering::Relaxed);
        loop {
            let aligned = ((base + cur) + (align - 1)) & !(align - 1);
            let next = (aligned - base).saturating_add(size);
            if next > N {
                return core::ptr::null_mut();
            }
            if self.pos.compare_exchange_weak(cur, next, Ordering::Relaxed, Ordering::Relaxed).is_ok() {
                return aligned as *mut u8;
            }
            cur = self.pos.load(Ordering::Relaxed);
        }
    }

    unsafe fn dealloc(&self, _ptr: *mut u8, _layout: Layout) {}
}

#[global_allocator]
static ALLOC: BumpAlloc<65536> = BumpAlloc {
    buf: UnsafeCell::new([0; 65536]),
    pos: AtomicUsize::new(0),
};

// ============================================================================
// Idiomatic Rust Disjoint Set Union (Union-Find) Library
// ============================================================================
pub struct DisjointSet {
    parent: Vec<usize>,
    rank: Vec<usize>,
    size: Vec<usize>,
    components: usize,
}

impl DisjointSet {
    pub fn new(n: usize) -> Self {
        Self {
            parent: (0..n).collect(),
            rank: vec![0; n],
            size: vec![1; n],
            components: n,
        }
    }

    pub fn find(&mut self, mut x: usize) -> Option<usize> {
        if x >= self.parent.len() {
            return None;
        }
        let mut root = x;
        while self.parent[root] != root {
            root = self.parent[root];
        }
        // Path compression
        while self.parent[x] != root {
            let next = self.parent[x];
            self.parent[x] = root;
            x = next;
        }
        Some(root)
    }

    pub fn union(&mut self, a: usize, b: usize) -> bool {
        let (Some(ra), Some(rb)) = (self.find(a), self.find(b)) else {
            return false;
        };
        if ra == rb {
            return false;
        }
        if self.rank[ra] < self.rank[rb] {
            self.parent[ra] = rb;
            self.size[rb] += self.size[ra];
        } else if self.rank[ra] > self.rank[rb] {
            self.parent[rb] = ra;
            self.size[ra] += self.size[rb];
        } else {
            self.parent[rb] = ra;
            self.rank[ra] += 1;
            self.size[ra] += self.size[rb];
        }
        self.components -= 1;
        true
    }

    pub fn connected(&mut self, a: usize, b: usize) -> bool {
        matches!((self.find(a), self.find(b)), (Some(ra), Some(rb)) if ra == rb)
    }

    pub fn set_size(&mut self, x: usize) -> usize {
        match self.find(x) {
            Some(root) => self.size[root],
            None => 0,
        }
    }

    pub fn components(&self) -> usize {
        self.components
    }
}

// ============================================================================
// Thin C-ABI FFI Boundary (Box::into_raw / Box::from_raw)
// ============================================================================
#[no_mangle]
pub extern "C" fn dsu_create(n: i32) -> i32 {
    if n <= 0 {
        return 0;
    }
    Box::into_raw(Box::new(DisjointSet::new(n as usize))) as i32
}

#[no_mangle]
pub extern "C" fn dsu_drop(ptr: i32) {
    if ptr != 0 {
        unsafe { drop(Box::from_raw(ptr as *mut DisjointSet)); }
    }
}

#[no_mangle]
pub extern "C" fn dsu_find(ptr: i32, x: i32) -> i32 {
    if ptr == 0 || x < 0 {
        return -1;
    }
    let dsu = unsafe { &mut *(ptr as *mut DisjointSet) };
    dsu.find(x as usize).map(|r| r as i32).unwrap_or(-1)
}

#[no_mangle]
pub extern "C" fn dsu_union(ptr: i32, a: i32, b: i32) -> i32 {
    if ptr == 0 || a < 0 || b < 0 {
        return 0;
    }
    let dsu = unsafe { &mut *(ptr as *mut DisjointSet) };
    if dsu.union(a as usize, b as usize) { 1 } else { 0 }
}

#[no_mangle]
pub extern "C" fn dsu_connected(ptr: i32, a: i32, b: i32) -> i32 {
    if ptr == 0 || a < 0 || b < 0 {
        return 0;
    }
    let dsu = unsafe { &mut *(ptr as *mut DisjointSet) };
    if dsu.connected(a as usize, b as usize) { 1 } else { 0 }
}

#[no_mangle]
pub extern "C" fn dsu_set_size(ptr: i32, x: i32) -> i32 {
    if ptr == 0 || x < 0 {
        return 0;
    }
    let dsu = unsafe { &mut *(ptr as *mut DisjointSet) };
    dsu.set_size(x as usize) as i32
}

#[no_mangle]
pub extern "C" fn dsu_components(ptr: i32) -> i32 {
    if ptr == 0 {
        return 0;
    }
    let dsu = unsafe { &*(ptr as *const DisjointSet) };
    dsu.components() as i32
}
