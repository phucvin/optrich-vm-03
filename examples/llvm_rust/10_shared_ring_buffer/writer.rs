#![no_std]
#![crate_type = "lib"]

#[repr(C)]
pub struct RingBuf {
    _opaque: [u8; 0],
}

extern "C" {
    fn ring_push_byte(rb: *mut RingBuf, b: u8) -> i32;
}

#[no_mangle]
pub extern "C" fn write_msg(rb: *mut RingBuf, msg: *const u8, len: u32) -> u32 {
    let mut written: u32 = 0;
    unsafe {
        while written < len {
            if ring_push_byte(rb, *msg.add(written as usize)) == 0 {
                break;
            }
            written += 1;
        }
    }
    written
}
