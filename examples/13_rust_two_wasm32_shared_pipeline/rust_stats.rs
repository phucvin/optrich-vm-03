#![no_std]

#[panic_handler]
fn panic(_info: &core::panic::PanicInfo) -> ! {
    loop {}
}

static mut INBOX: [i32; 64] = [0; 64];

#[no_mangle]
pub extern "C" fn inbox_ptr() -> i32 {
    core::ptr::addr_of!(INBOX) as i32
}

#[no_mangle]
pub extern "C" fn sum(count: i32) -> i32 {
    let n = if count < 0 { 0 } else if count > 64 { 64 } else { count } as usize;
    let ptr = core::ptr::addr_of!(INBOX) as *const i32;
    let mut acc: i32 = 0;
    let mut i = 0;
    while i < n {
        acc = acc.wrapping_add(unsafe { *ptr.add(i) });
        i += 1;
    }
    acc
}

#[no_mangle]
pub extern "C" fn avg_trunc_sat(count: i32) -> i32 {
    if count <= 0 { return 0; }
    let total = sum(count) as f64;
    let avg = total / (count as f64);
    avg as i32 // Rust emits i32.trunc_sat_f64_s
}
