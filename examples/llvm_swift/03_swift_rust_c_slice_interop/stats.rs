#![no_std]

#[link(wasm_import_module = "host")]
extern "C" {
    fn trace_handle(label_ptr: *const u8, label_len: u32, ptr: *const u8);
}

#[no_mangle]
pub extern "C" fn rust_sum_and_bias(ptr: *mut i32, len: usize, bias: i32) -> i32 {
    unsafe {
        let lbl = b"rust.slice.ptr";
        trace_handle(lbl.as_ptr(), lbl.len() as u32, ptr as *const u8);
        let slice = core::slice::from_raw_parts_mut(ptr, len);
        let mut sum: i32 = 0;
        for x in slice.iter_mut() {
            *x += bias;
            sum += *x;
        }
        sum
    }
}
