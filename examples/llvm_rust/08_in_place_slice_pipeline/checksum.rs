#![no_std]
#![crate_type = "lib"]

extern "C" {
    fn trace_handle(lbl_ptr: *const u8, lbl_len: usize, ptr: *const u8);
}

#[no_mangle]
pub extern "C" fn hash_slice(ptr: *const i32, len: usize) -> i32 {
    unsafe {
        trace_handle(b"checksum_buf".as_ptr(), 12, ptr as *const u8);
        let mut h: i32 = 17;
        let mut i = 0;
        while i < len {
            h = h.wrapping_mul(31).wrapping_add(*ptr.add(i));
            i += 1;
        }
        h
    }
}
