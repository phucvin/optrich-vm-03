#![no_std]

extern crate alloc;
extern crate checksum;
extern crate optrich_host;
extern crate transform;

use alloc::vec;
use optrich_host::{trace_i32, trace_slice_handle};

#[no_mangle]
pub extern "C" fn main() -> i32 {
    let mut buf = vec![1, 2, 3, 4];
    trace_slice_handle("producer_buf", &buf);

    transform::normalize_and_scale(&mut buf, 10, 2); // -> [22, 24, 26, 28]
    let digest = checksum::hash_slice(&buf);
    let sum: i32 = buf.iter().sum();

    trace_i32("sum", sum);
    trace_i32("digest", digest);
    sum
}
