#![no_std]
#![crate_type = "lib"]

extern "C" {
    fn optrich_alloc(size: usize) -> *mut u8;
    fn optrich_free(ptr: *mut u8);
}

#[repr(C)]
pub struct Arena {
    pub base: *mut u8,
    pub cap: u32,
    pub used: u32,
}

#[no_mangle]
pub extern "C" fn arena_new(cap: u32) -> *mut Arena {
    unsafe {
        let a = optrich_alloc(core::mem::size_of::<Arena>()) as *mut Arena;
        (*a).base = optrich_alloc(cap as usize);
        (*a).cap = cap;
        (*a).used = 0;
        a
    }
}

#[no_mangle]
pub extern "C" fn arena_alloc(a: *mut Arena, size: u32) -> *mut u8 {
    unsafe {
        let off = ((*a).used + 7) & !7;
        let next = off + size;
        if next > (*a).cap {
            return core::ptr::null_mut();
        }
        (*a).used = next;
        (*a).base.add(off as usize)
    }
}

#[no_mangle]
pub extern "C" fn arena_free(a: *mut Arena) {
    unsafe {
        optrich_free((*a).base);
        optrich_free(a as *mut u8);
    }
}
