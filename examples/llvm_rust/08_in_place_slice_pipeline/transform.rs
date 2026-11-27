#![no_std]
#![crate_type = "lib"]

extern "C" {
    fn trace_handle(lbl_ptr: *const u8, lbl_len: usize, ptr: *const u8);
}

#[no_mangle]
pub extern "C" fn normalize_and_scale(ptr: *mut i32, len: usize, bias: i32, scale: i32) {
    unsafe {
        trace_handle(b"transform_buf".as_ptr(), 13, ptr as *const u8);
        let mut i = 0;
        while i < len {
            let p = ptr.add(i);
            *p = (*p + bias) * scale;
            i += 1;
        }
    }
}
