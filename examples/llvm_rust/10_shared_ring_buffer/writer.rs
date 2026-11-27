#![no_std]

extern crate ringbuf;
use ringbuf::RingBuf;

#[inline(never)]
pub fn write_msg(rb: &mut RingBuf, msg: &[u8]) -> usize {
    let mut written = 0;
    for &b in msg {
        if !rb.push_byte(b) {
            break;
        }
        written += 1;
    }
    written
}
