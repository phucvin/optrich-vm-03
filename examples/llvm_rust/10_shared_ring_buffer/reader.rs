#![no_std]

extern crate ringbuf;
use ringbuf::RingBuf;

#[inline(never)]
pub fn read_msg(rb: &mut RingBuf, dst: &mut [u8]) -> usize {
    let mut read = 0;
    while read < dst.len() {
        match rb.pop_byte() {
            Some(b) => {
                dst[read] = b;
                read += 1;
            }
            None => break,
        }
    }
    read
}
