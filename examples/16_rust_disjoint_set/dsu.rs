#![no_std]

#[panic_handler]
fn panic(_info: &core::panic::PanicInfo) -> ! {
    loop {}
}

#[repr(C)]
struct DsuHeader {
    count: i32,
    components: i32,
    parent: *mut i32,
    rank: *mut i32,
    size: *mut i32,
}

// Simple bump arena inside dsu's linear memory for allocating multiple independent DSU instances.
const ARENA_BYTES: usize = 65536;
static mut ARENA: [u8; ARENA_BYTES] = [0; ARENA_BYTES];
static mut ARENA_POS: usize = 0;

unsafe fn arena_alloc(bytes: usize, align: usize) -> *mut u8 {
    let base = core::ptr::addr_of_mut!(ARENA) as usize;
    let cur = base + ARENA_POS;
    let aligned = (cur + (align - 1)) & !(align - 1);
    let next_pos = (aligned - base) + bytes;
    if next_pos > ARENA_BYTES {
        return core::ptr::null_mut();
    }
    ARENA_POS = next_pos;
    aligned as *mut u8
}

/// Create a new independent Disjoint Set instance with `n` elements [0..n).
/// Returns a non-zero opaque handle (pointer in dsu's linear memory), or 0 on error.
#[no_mangle]
pub extern "C" fn dsu_create(n: i32) -> i32 {
    if n <= 0 {
        return 0;
    }
    let len = n as usize;
    let arr_bytes = match len.checked_mul(4) {
        Some(b) => b,
        None => return 0,
    };
    unsafe {
        let hdr = arena_alloc(core::mem::size_of::<DsuHeader>(), 4) as *mut DsuHeader;
        let parent = arena_alloc(arr_bytes, 4) as *mut i32;
        let rank = arena_alloc(arr_bytes, 4) as *mut i32;
        let size = arena_alloc(arr_bytes, 4) as *mut i32;
        if hdr.is_null() || parent.is_null() || rank.is_null() || size.is_null() {
            return 0;
        }
        let mut i = 0;
        while i < len {
            *parent.add(i) = i as i32;
            *rank.add(i) = 0;
            *size.add(i) = 1;
            i += 1;
        }
        (*hdr).count = n;
        (*hdr).components = n;
        (*hdr).parent = parent;
        (*hdr).rank = rank;
        (*hdr).size = size;
        hdr as i32
    }
}

#[no_mangle]
pub extern "C" fn dsu_find(dsu: i32, mut x: i32) -> i32 {
    if dsu == 0 {
        return -1;
    }
    unsafe {
        let hdr = &*(dsu as *const DsuHeader);
        if x < 0 || x >= hdr.count {
            return -1;
        }
        let p = hdr.parent;
        let mut root = x;
        while *p.add(root as usize) != root {
            root = *p.add(root as usize);
        }
        // Path compression
        while *p.add(x as usize) != root {
            let next = *p.add(x as usize);
            *p.add(x as usize) = root;
            x = next;
        }
        root
    }
}

#[no_mangle]
pub extern "C" fn dsu_union(dsu: i32, a: i32, b: i32) -> i32 {
    let ra = dsu_find(dsu, a);
    let rb = dsu_find(dsu, b);
    if ra < 0 || rb < 0 || ra == rb {
        return 0;
    }
    unsafe {
        let hdr = &mut *(dsu as *mut DsuHeader);
        let p = hdr.parent;
        let r = hdr.rank;
        let s = hdr.size;
        let rank_a = *r.add(ra as usize);
        let rank_b = *r.add(rb as usize);
        if rank_a < rank_b {
            *p.add(ra as usize) = rb;
            *s.add(rb as usize) += *s.add(ra as usize);
        } else if rank_a > rank_b {
            *p.add(rb as usize) = ra;
            *s.add(ra as usize) += *s.add(rb as usize);
        } else {
            *p.add(rb as usize) = ra;
            *r.add(ra as usize) = rank_a + 1;
            *s.add(ra as usize) += *s.add(rb as usize);
        }
        hdr.components -= 1;
    }
    1
}

#[no_mangle]
pub extern "C" fn dsu_connected(dsu: i32, a: i32, b: i32) -> i32 {
    let ra = dsu_find(dsu, a);
    let rb = dsu_find(dsu, b);
    if ra >= 0 && ra == rb { 1 } else { 0 }
}

#[no_mangle]
pub extern "C" fn dsu_set_size(dsu: i32, x: i32) -> i32 {
    let root = dsu_find(dsu, x);
    if root < 0 {
        return 0;
    }
    unsafe {
        let hdr = &*(dsu as *const DsuHeader);
        *hdr.size.add(root as usize)
    }
}

#[no_mangle]
pub extern "C" fn dsu_components(dsu: i32) -> i32 {
    if dsu == 0 {
        return 0;
    }
    unsafe { (*(dsu as *const DsuHeader)).components }
}
