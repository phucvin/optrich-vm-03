#![no_std]

extern "C" {
    fn trace_handle(lbl_ptr: *const u8, lbl_len: usize, ptr: *const u8);
}

#[inline(never)]
pub fn normalize_and_scale(buf: &mut [i32], bias: i32, scale: i32) {
    unsafe { trace_handle(b"transform_buf".as_ptr(), 13, buf.as_ptr() as *const u8); }
    for x in buf.iter_mut() {
        *x = (*x + bias) * scale;
    }
}
