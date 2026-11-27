#![no_std]

extern "C" {
    fn trace_handle(lbl_ptr: *const u8, lbl_len: usize, ptr: *const u8);
}

#[inline(never)]
pub fn hash_slice(buf: &[i32]) -> i32 {
    unsafe { trace_handle(b"checksum_buf".as_ptr(), 12, buf.as_ptr() as *const u8); }
    let mut h: i32 = 17;
    for &x in buf {
        h = h.wrapping_mul(31).wrapping_add(x);
    }
    h
}
