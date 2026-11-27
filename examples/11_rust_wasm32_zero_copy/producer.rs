#![no_std]

#[panic_handler]
fn panic(_info: &core::panic::PanicInfo) -> ! {
    loop {}
}

static mut MSG: [u8; 32] = *b"hello optrich from rust wasm32!!";

#[no_mangle]
pub extern "C" fn get_buf_ptr() -> i32 {
    core::ptr::addr_of!(MSG) as i32
}

#[no_mangle]
pub extern "C" fn get_buf_len() -> i32 {
    32
}

#[no_mangle]
pub extern "C" fn checksum() -> i32 {
    let mut sum: i32 = 0;
    let mut i: usize = 0;
    while i < 32 {
        let b = unsafe { *core::ptr::addr_of!(MSG).cast::<u8>().add(i) };
        sum = sum.wrapping_add(b as i32);
        i += 1;
    }
    sum
}
