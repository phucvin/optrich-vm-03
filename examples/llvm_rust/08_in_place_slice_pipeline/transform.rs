#![no_std]

extern crate optrich_host;
use optrich_host::trace_slice_handle;

#[inline(never)]
pub fn normalize_and_scale(buf: &mut [i32], bias: i32, scale: i32) {
    trace_slice_handle("transform_buf", buf);
    for x in buf.iter_mut() {
        *x = (*x + bias) * scale;
    }
}
