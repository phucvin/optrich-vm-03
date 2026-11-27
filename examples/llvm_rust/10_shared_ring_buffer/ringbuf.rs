#![no_std]
#![crate_type = "lib"]

#[repr(C)]
pub struct RingBuf {
    pub data: *mut u8,
    pub cap: u32,
    pub head: u32,
    pub tail: u32,
    pub len: u32,
}

#[no_mangle]
pub extern "C" fn ring_push_byte(rb: *mut RingBuf, b: u8) -> i32 {
    unsafe {
        if (*rb).len == (*rb).cap {
            return 0;
        }
        let tail = (*rb).tail;
        *(*rb).data.add(tail as usize) = b;
        (*rb).tail = (tail + 1) % (*rb).cap;
        (*rb).len += 1;
        1
    }
}

#[no_mangle]
pub extern "C" fn ring_pop_byte(rb: *mut RingBuf) -> i32 {
    unsafe {
        if (*rb).len == 0 {
            return -1;
        }
        let head = (*rb).head;
        let b = *(*rb).data.add(head as usize);
        (*rb).head = (head + 1) % (*rb).cap;
        (*rb).len -= 1;
        b as i32
    }
}
