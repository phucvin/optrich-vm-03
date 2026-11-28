#![no_std]

//! Safe, zero-overhead (`#[inline(always)]`) wrappers around Optrich VM's
//! `"host"` golden-test trace imports (`trace_i32`, `trace_i64`, `trace_f64`,
//! `trace_str`, `trace_handle`, `trace_mem_stats`).

mod ffi {
    #[link(wasm_import_module = "host")]
    extern "C" {
        pub fn trace_i32(lbl_ptr: *const u8, lbl_len: u32, val: i32);
        pub fn trace_i64(lbl_ptr: *const u8, lbl_len: u32, val: i64);
        pub fn trace_f64(lbl_ptr: *const u8, lbl_len: u32, val: f64);
        pub fn trace_str(lbl_ptr: *const u8, lbl_len: u32, val_ptr: *const u8, val_len: u32);
        pub fn trace_handle(lbl_ptr: *const u8, lbl_len: u32, ptr: *const u8);
        pub fn trace_mem_stats(lbl_ptr: *const u8, lbl_len: u32);
    }
}

#[inline(always)]
pub fn trace_i32(label: &str, val: i32) {
    unsafe { ffi::trace_i32(label.as_ptr(), label.len() as u32, val); }
}

#[inline(always)]
pub fn trace_i64(label: &str, val: i64) {
    unsafe { ffi::trace_i64(label.as_ptr(), label.len() as u32, val); }
}

#[inline(always)]
pub fn trace_f64(label: &str, val: f64) {
    unsafe { ffi::trace_f64(label.as_ptr(), label.len() as u32, val); }
}

#[inline(always)]
pub fn trace_str(label: &str, val: &str) {
    unsafe { ffi::trace_str(label.as_ptr(), label.len() as u32, val.as_ptr(), val.len() as u32); }
}

#[inline(always)]
pub fn trace_bytes(label: &str, val: &[u8]) {
    unsafe { ffi::trace_str(label.as_ptr(), label.len() as u32, val.as_ptr(), val.len() as u32); }
}

#[inline(always)]
pub fn trace_ptr<T>(label: &str, ptr: *const T) {
    unsafe { ffi::trace_handle(label.as_ptr(), label.len() as u32, ptr as *const u8); }
}

#[inline(always)]
pub fn trace_slice_handle<T>(label: &str, slice: &[T]) {
    unsafe { ffi::trace_handle(label.as_ptr(), label.len() as u32, slice.as_ptr() as *const u8); }
}

#[inline(always)]
pub fn trace_mem(label: &str) {
    unsafe { ffi::trace_mem_stats(label.as_ptr(), label.len() as u32); }
}
