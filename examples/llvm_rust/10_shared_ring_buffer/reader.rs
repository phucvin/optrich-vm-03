#![no_std]
#![crate_type = "lib"]

#[repr(C)]
pub struct RingBuf {
    _opaque: [u8; 0],
}

extern "C" {
    fn ring_pop_byte(rb: *mut RingBuf) -> i32;
}

#[no_mangle]
pub extern "C" fn read_msg(rb: *mut RingBuf, dst: *mut u8, max_len: u32) -> u32 {
    let mut read: u32 = 0;
    unsafe {
        while read < max_len {
            let b = ring_pop_byte(rb);
            if b < 0 {
                break;
            }
            *dst.add(read as usize) = b as u8;
            read += 1;
        }
    }
    read
}
