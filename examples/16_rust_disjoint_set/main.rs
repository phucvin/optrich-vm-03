#![no_std]
#![no_main]

#[panic_handler]
fn panic(_info: &core::panic::PanicInfo) -> ! {
    core::arch::wasm32::unreachable()
}

// ============================================================================
// Safe RAII Client Binding for the Remote `dsu` Wasm Module
// ============================================================================
mod dsu_ffi {
    #[link(wasm_import_module = "env")]
    extern "C" {
        pub fn print_i32(x: i32);
    }

    #[link(wasm_import_module = "dsu")]
    extern "C" {
        pub fn dsu_create(n: i32) -> i32;
        pub fn dsu_drop(ptr: i32);
        pub fn dsu_find(ptr: i32, x: i32) -> i32;
        pub fn dsu_union(ptr: i32, a: i32, b: i32) -> i32;
        pub fn dsu_connected(ptr: i32, a: i32, b: i32) -> i32;
        pub fn dsu_set_size(ptr: i32, x: i32) -> i32;
        pub fn dsu_components(ptr: i32) -> i32;
    }
}

pub struct DisjointSet(i32);

impl DisjointSet {
    pub fn new(n: usize) -> Self {
        Self(unsafe { dsu_ffi::dsu_create(n as i32) })
    }
    pub fn find(&mut self, x: usize) -> i32 {
        unsafe { dsu_ffi::dsu_find(self.0, x as i32) }
    }
    pub fn union(&mut self, a: usize, b: usize) -> bool {
        unsafe { dsu_ffi::dsu_union(self.0, a as i32, b as i32) != 0 }
    }
    pub fn connected(&mut self, a: usize, b: usize) -> bool {
        unsafe { dsu_ffi::dsu_connected(self.0, a as i32, b as i32) != 0 }
    }
    pub fn set_size(&mut self, x: usize) -> i32 {
        unsafe { dsu_ffi::dsu_set_size(self.0, x as i32) }
    }
    pub fn components(&self) -> i32 {
        unsafe { dsu_ffi::dsu_components(self.0) }
    }
}

impl Drop for DisjointSet {
    fn drop(&mut self) {
        unsafe { dsu_ffi::dsu_drop(self.0); }
    }
}

fn print(v: i32) {
    unsafe { dsu_ffi::print_i32(v); }
}

// ============================================================================
// Idiomatic Rust Main Using Two Independent DisjointSet Instances
// ============================================================================
#[no_mangle]
pub extern "C" fn run() -> i32 {
    let mut g1 = DisjointSet::new(6); // nodes 0..5
    let mut g2 = DisjointSet::new(8); // nodes 0..7

    // Mutate g1: {0,1,2}, {3,4}, {5} -> 3 components
    g1.union(0, 1);
    g1.union(1, 2);
    g1.union(3, 4);

    // Mutate g2 independently: {0,4,7}, {1,2,3,5}, {6} -> 3 components
    g2.union(0, 4);
    g2.union(4, 7);
    g2.union(1, 2);
    g2.union(2, 3);
    g2.union(3, 5);

    // Verify independent connectivity for the same node indices
    print(g1.connected(0, 2) as i32); // 1
    print(g2.connected(0, 2) as i32); // 0
    print(g1.connected(0, 4) as i32); // 0
    print(g2.connected(0, 4) as i32); // 1

    // Merge {0,1,2} and {3,4} in g1 -> 2 components (size 5); g2 stays at 3
    print(g1.union(2, 3) as i32);     // 1
    print(g1.union(0, 4) as i32);     // 0 (already connected)
    print(g1.components());           // 2
    print(g2.components());           // 3

    // Merge {0,4,7} and {1,2,3,5} in g2 -> 2 components (size 7); g1 stays untouched
    print(g2.union(0, 1) as i32);     // 1
    let g1_sz = g1.set_size(0);       // 5
    let g2_sz = g2.set_size(0);       // 7
    let g1_c = g1.components();       // 2
    let g2_c = g2.components();       // 2
    print(g1_sz);
    print(g2_sz);
    print((g2.find(0) == g2.find(5)) as i32); // 1

    // g1 and g2 automatically invoke dsu_drop via Drop on exit
    g1_sz * 100 + g2_sz * 10 + g1_c + g2_c // 574
}
