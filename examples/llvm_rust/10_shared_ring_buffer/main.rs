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

extern "C" {
    fn optrich_alloc(size: usize) -> *mut u8;
    fn optrich_free(ptr: *mut u8);
    fn write_msg(rb: *mut RingBuf, msg: *const u8, len: u32) -> u32;
    fn read_msg(rb: *mut RingBuf, dst: *mut u8, max_len: u32) -> u32;
    fn trace_i32(lbl_ptr: *const u8, lbl_len: usize, val: i32);
    fn trace_str(lbl_ptr: *const u8, lbl_len: usize, val_ptr: *const u8, val_len: usize);
}

#[no_mangle]
pub extern "C" fn main() -> i32 {
    unsafe {
        let storage = optrich_alloc(8);
        let mut rb = RingBuf { data: storage, cap: 8, head: 0, tail: 0, len: 0 };
        let mut out = [0u8; 8];

        let w1 = write_msg(&mut rb, b"hello".as_ptr(), 5);
        let r1 = read_msg(&mut rb, out.as_mut_ptr(), 3); // "hel"
        trace_str(b"msg1".as_ptr(), 4, out.as_ptr(), r1 as usize);

        // Wrap around ring buffer capacity 8
        let w2 = write_msg(&mut rb, b"world!".as_ptr(), 6);
        let r2 = read_msg(&mut rb, out.as_mut_ptr(), 8); // "loworld!"
        trace_str(b"msg2".as_ptr(), 4, out.as_ptr(), r2 as usize);
        trace_i32(b"total_written".as_ptr(), 13, (w1 + w2) as i32);
        trace_i32(b"remaining".as_ptr(), 9, rb.len as i32);

        optrich_free(storage);
        (r1 + r2) as i32
    }
}
