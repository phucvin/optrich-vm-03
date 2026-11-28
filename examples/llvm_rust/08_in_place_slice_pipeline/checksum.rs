#![no_std]

extern crate optrich_host;
use optrich_host::trace_slice_handle;

#[inline(never)]
pub fn hash_slice(buf: &[i32]) -> i32 {
    trace_slice_handle("checksum_buf", buf);
    let mut h: i32 = 17;
    for &x in buf {
        h = h.wrapping_mul(31).wrapping_add(x);
    }
    h
}
