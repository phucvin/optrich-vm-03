#![no_std]
#![crate_type = "lib"]

extern "C" {
    fn optrich_alloc(size: usize) -> *mut u8;
    fn optrich_free(ptr: *mut u8);
}

#[repr(C)]
pub struct Dsu {
    pub parent: *mut u32,
    pub rank: *mut u32,
    pub n: u32,
    pub components: u32,
}

#[repr(C)]
pub struct Edge {
    pub u: u32,
    pub v: u32,
}

#[no_mangle]
pub extern "C" fn dsu_new(n: u32) -> *mut Dsu {
    unsafe {
        let dsu = optrich_alloc(core::mem::size_of::<Dsu>()) as *mut Dsu;
        let bytes = (n as usize) * 4;
        let parent = optrich_alloc(bytes) as *mut u32;
        let rank = optrich_alloc(bytes) as *mut u32;
        let mut i: u32 = 0;
        while i < n {
            *parent.add(i as usize) = i;
            *rank.add(i as usize) = 0;
            i += 1;
        }
        (*dsu).parent = parent;
        (*dsu).rank = rank;
        (*dsu).n = n;
        (*dsu).components = n;
        dsu
    }
}

#[no_mangle]
pub extern "C" fn dsu_find(dsu: *mut Dsu, mut x: u32) -> u32 {
    unsafe {
        let parent = (*dsu).parent;
        let mut root = x;
        while *parent.add(root as usize) != root {
            root = *parent.add(root as usize);
        }
        // Path compression
        while *parent.add(x as usize) != root {
            let next = *parent.add(x as usize);
            *parent.add(x as usize) = root;
            x = next;
        }
        root
    }
}

#[no_mangle]
pub extern "C" fn dsu_union(dsu: *mut Dsu, a: u32, b: u32) -> i32 {
    let ra = dsu_find(dsu, a);
    let rb = dsu_find(dsu, b);
    if ra == rb {
        return 0;
    }
    unsafe {
        let parent = (*dsu).parent;
        let rank = (*dsu).rank;
        let rka = *rank.add(ra as usize);
        let rkb = *rank.add(rb as usize);
        if rka < rkb {
            *parent.add(ra as usize) = rb;
        } else if rka > rkb {
            *parent.add(rb as usize) = ra;
        } else {
            *parent.add(rb as usize) = ra;
            *rank.add(ra as usize) = rka + 1;
        }
        (*dsu).components -= 1;
    }
    1
}

/// Zero-copy batch union over a caller-owned Edge slice (&[Edge]).
#[no_mangle]
pub extern "C" fn dsu_union_batch(dsu: *mut Dsu, edges_ptr: *const Edge, len: u32) -> u32 {
    let mut merged: u32 = 0;
    let mut i: u32 = 0;
    while i < len {
        unsafe {
            let e = &*edges_ptr.add(i as usize);
            if dsu_union(dsu, e.u, e.v) != 0 {
                merged += 1;
            }
        }
        i += 1;
    }
    merged
}

#[no_mangle]
pub extern "C" fn dsu_components(dsu: *const Dsu) -> u32 {
    unsafe { (*dsu).components }
}

#[no_mangle]
pub extern "C" fn dsu_free(dsu: *mut Dsu) {
    unsafe {
        optrich_free((*dsu).parent as *mut u8);
        optrich_free((*dsu).rank as *mut u8);
        optrich_free(dsu as *mut u8);
    }
}
