#![no_std]
extern crate alloc;
use alloc::vec;

#[link(wasm_import_module = "host")]
extern "C" {
    fn trace_i32(label_ptr: *const u8, label_len: u32, val: i32);
    fn trace_handle(label_ptr: *const u8, label_len: u32, ptr: *const u8);
    fn trace_mem_stats(label_ptr: *const u8, label_len: u32);
}

#[link(wasm_import_module = "scale")]
extern "C" {
    fn scale_slice(ptr: *mut i32, len: usize, factor: i32);
    fn dot_product(a: *const i32, b: *const i32, len: usize) -> i32;
}

fn tr_i32(lbl: &str, v: i32) {
    unsafe { trace_i32(lbl.as_ptr(), lbl.len() as u32, v); }
}

fn tr_handle<T>(lbl: &str, p: *const T) {
    unsafe { trace_handle(lbl.as_ptr(), lbl.len() as u32, p as *const u8); }
}

fn tr_mem(lbl: &str) {
    unsafe { trace_mem_stats(lbl.as_ptr(), lbl.len() as u32); }
}

#[no_mangle]
pub extern "C" fn main() -> i32 {
    tr_mem("mem.before");
    let dot = {
        let mut v = vec![10i32, 20, 30, 40, 50];
        let weights = vec![1i32, 2, 3, 4, 5];
        tr_handle("rust.vec.ptr", v.as_ptr());

        // Zero-copy cross-language call: Rust Vec backing handle -> C scale_slice
        unsafe { scale_slice(v.as_mut_ptr(), v.len(), 3); }

        let sum: i32 = v.iter().copied().sum();
        tr_i32("rust.scaled_sum", sum);

        // Zero-copy cross-language call: two Rust Vec slices -> C dot_product
        unsafe { dot_product(v.as_ptr(), weights.as_ptr(), v.len()) }
    };
    tr_mem("mem.after");
    dot
}
