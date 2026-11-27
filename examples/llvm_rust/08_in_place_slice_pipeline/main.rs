#![no_std]
#![crate_type = "lib"]

extern "C" {
    fn optrich_alloc(size: usize) -> *mut u8;
    fn optrich_free(ptr: *mut u8);
    fn normalize_and_scale(ptr: *mut i32, len: usize, bias: i32, scale: i32);
    fn hash_slice(ptr: *const i32, len: usize) -> i32;
    fn trace_handle(lbl_ptr: *const u8, lbl_len: usize, ptr: *const u8);
    fn trace_i32(lbl_ptr: *const u8, lbl_len: usize, val: i32);
}

#[no_mangle]
pub extern "C" fn main() -> i32 {
    unsafe {
        let buf = optrich_alloc(16) as *mut i32;
        *buf.add(0) = 1;
        *buf.add(1) = 2;
        *buf.add(2) = 3;
        *buf.add(3) = 4;

        trace_handle(b"producer_buf".as_ptr(), 12, buf as *const u8);
        normalize_and_scale(buf, 4, 10, 2); // -> [22, 24, 26, 28]
        let digest = hash_slice(buf, 4);
        let sum = *buf.add(0) + *buf.add(1) + *buf.add(2) + *buf.add(3);

        trace_i32(b"sum".as_ptr(), 3, sum);
        trace_i32(b"digest".as_ptr(), 6, digest);
        optrich_free(buf as *mut u8);
        sum
    }
}
