#![no_std]
#![no_main]

#[panic_handler]
fn panic(_info: &core::panic::PanicInfo) -> ! {
    loop {}
}

#[link(wasm_import_module = "env")]
extern "C" {
    fn print_i32(x: i32);
}

#[link(wasm_import_module = "dsu")]
extern "C" {
    fn dsu_create(n: i32) -> i32;
    fn dsu_find(dsu: i32, x: i32) -> i32;
    fn dsu_union(dsu: i32, a: i32, b: i32) -> i32;
    fn dsu_connected(dsu: i32, a: i32, b: i32) -> i32;
    fn dsu_set_size(dsu: i32, x: i32) -> i32;
    fn dsu_components(dsu: i32) -> i32;
}

#[no_mangle]
pub extern "C" fn run() -> i32 {
    unsafe {
        // Create two completely independent Disjoint Set instances
        let g1 = dsu_create(6); // nodes 0..5
        let g2 = dsu_create(8); // nodes 0..7

        // Mutate g1: {0,1,2}, {3,4}, {5} -> 3 components
        dsu_union(g1, 0, 1);
        dsu_union(g1, 1, 2);
        dsu_union(g1, 3, 4);

        // Mutate g2 independently: {0,4,7}, {1,2,3,5}, {6} -> 3 components
        dsu_union(g2, 0, 4);
        dsu_union(g2, 4, 7);
        dsu_union(g2, 1, 2);
        dsu_union(g2, 2, 3);
        dsu_union(g2, 3, 5);

        // Verify g1 and g2 have independent connectivity for the same node indices!
        print_i32(dsu_connected(g1, 0, 2)); // 1 (connected in g1)
        print_i32(dsu_connected(g2, 0, 2)); // 0 (NOT connected in g2)
        print_i32(dsu_connected(g1, 0, 4)); // 0 (NOT connected in g1)
        print_i32(dsu_connected(g2, 0, 4)); // 1 (connected in g2)

        // Merge {0,1,2} and {3,4} in g1 -> g1 has 2 components (size 5); g2 stays at 3 components (size 3)
        print_i32(dsu_union(g1, 2, 3));     // 1
        print_i32(dsu_union(g1, 0, 4));     // 0 (already connected)
        print_i32(dsu_components(g1));      // 2
        print_i32(dsu_components(g2));      // 3 (untouched!)

        // Merge {0,4,7} and {1,2,3,5} in g2 -> g2 has 2 components (size 7); g1 stays untouched (size 5)
        print_i32(dsu_union(g2, 0, 1));     // 1
        let g1_sz = dsu_set_size(g1, 0);    // 5
        let g2_sz = dsu_set_size(g2, 0);    // 7
        let g1_c = dsu_components(g1);      // 2
        let g2_c = dsu_components(g2);      // 2
        print_i32(g1_sz);
        print_i32(g2_sz);
        print_i32(if dsu_find(g2, 0) == dsu_find(g2, 5) { 1 } else { 0 }); // 1

        g1_sz * 100 + g2_sz * 10 + g1_c + g2_c // 574
    }
}
