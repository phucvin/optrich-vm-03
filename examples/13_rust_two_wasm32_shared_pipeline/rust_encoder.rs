#![no_std]

#[panic_handler]
fn panic(_info: &core::panic::PanicInfo) -> ! {
    loop {}
}

static mut TELEMETRY: [i32; 64] = [0; 64];

#[no_mangle]
pub extern "C" fn generate(count: i32) -> i32 {
    let n = if count < 0 { 0 } else if count > 64 { 64 } else { count } as usize;
    let ptr = core::ptr::addr_of_mut!(TELEMETRY) as *mut i32;
    let mut i = 0;
    while i < n {
        unsafe { *ptr.add(i) = (i as i32) * 10 + 5; }
        i += 1;
    }
    ptr as i32
}
