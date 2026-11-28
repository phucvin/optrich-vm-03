#![no_std]

extern crate alloc;
extern crate optrich_host;
extern crate reader;
extern crate ringbuf;
extern crate writer;

use optrich_host::{trace_bytes, trace_i32};
use ringbuf::RingBuf;

#[no_mangle]
pub extern "C" fn main() -> i32 {
    let mut rb = RingBuf::new(8);
    let mut out = [0u8; 8];

    let w1 = writer::write_msg(&mut rb, b"hello");
    let r1 = reader::read_msg(&mut rb, &mut out[..3]); // "hel"
    trace_bytes("msg1", &out[..r1]);

    let w2 = writer::write_msg(&mut rb, b"world!");
    let r2 = reader::read_msg(&mut rb, &mut out); // "loworld!"
    trace_bytes("msg2", &out[..r2]);
    trace_i32("total_written", (w1 + w2) as i32);
    trace_i32("remaining", rb.len() as i32);
    (r1 + r2) as i32
}
