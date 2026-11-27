#![no_std]

extern crate alloc;
extern crate checksum;
extern crate transform;

use alloc::vec;

extern "C" {
    fn trace_handle(lbl_ptr: *const u8, lbl_len: usize, ptr: *const u8);
    fn trace_i32(lbl_ptr: *const u8, lbl_len: usize, val: i32);
}

#[no_mangle]
pub extern "C" fn main() -> i32 {
    let mut buf = vec![1, 2, 3, 4];
    unsafe { trace_handle(b"producer_buf".as_ptr(), 12, buf.as_ptr() as *const u8); }

    transform::normalize_and_scale(&mut buf, 10, 2); // -> [22, 24, 26, 28]
    let digest = checksum::hash_slice(&buf);
    let sum: i32 = buf.iter().sum();

    unsafe {
        trace_i32(b"sum".as_ptr(), 3, sum);
        trace_i32(b"digest".as_ptr(), 6, digest);
    }
    sum
}
