#![no_std]

#[panic_handler]
fn panic(_info: &core::panic::PanicInfo) -> ! {
    loop {}
}

static mut HEADER: i32 = 0x11223344;

#[no_mangle]
pub extern "C" fn header_ptr() -> i32 {
    core::ptr::addr_of!(HEADER) as i32
}

#[no_mangle]
pub extern "C" fn grow_and_write() -> i32 {
    let old_pages = core::arch::wasm32::memory_grow(0, 2);
    if old_pages == usize::MAX {
        return -1;
    }
    let new_off = (old_pages * 65536) as i32;
    unsafe {
        *(new_off as *mut i32) = 0x55667788;
    }
    new_off
}

#[no_mangle]
pub extern "C" fn page_count() -> i32 {
    core::arch::wasm32::memory_size(0) as i32
}
