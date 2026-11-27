#![no_std]
#![crate_type = "lib"]

extern "C" {
    fn optrich_alloc(size: usize) -> *mut u8;
    fn optrich_free(ptr: *mut u8);
}

#[no_mangle]
pub extern "C" fn trap_oob() -> i32 {
    unsafe {
        let p = optrich_alloc(8) as *mut i32;
        *p.add(4) // offset 16 in 8-byte block -> OOB trap
    }
}

#[no_mangle]
pub extern "C" fn trap_forged_handle() -> i32 {
    let forged = ((999usize) << 32) as *const i32;
    unsafe { *forged } // invalid handle ID 999 -> trap
}

#[no_mangle]
pub extern "C" fn trap_forged_funcref() -> i32 {
    let f: extern "C" fn(i32) -> i32 = unsafe { core::mem::transmute(777usize) };
    f(10) // invalid funcref ID 777 -> trap
}

#[no_mangle]
pub extern "C" fn trap_double_free() {
    unsafe {
        let p = optrich_alloc(8);
        optrich_free(p);
        optrich_free(p); // double free -> trap
    }
}
