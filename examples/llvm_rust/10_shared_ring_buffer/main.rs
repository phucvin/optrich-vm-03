#![no_std]

extern crate alloc;
extern crate reader;
extern crate ringbuf;
extern crate writer;

use ringbuf::RingBuf;

extern "C" {
    fn trace_i32(lbl_ptr: *const u8, lbl_len: usize, val: i32);
    fn trace_str(lbl_ptr: *const u8, lbl_len: usize, val_ptr: *const u8, val_len: usize);
}

#[no_mangle]
pub extern "C" fn main() -> i32 {
    let mut rb = RingBuf::new(8);
    let mut out = [0u8; 8];

    let w1 = writer::write_msg(&mut rb, b"hello");
    let r1 = reader::read_msg(&mut rb, &mut out[..3]); // "hel"
    unsafe { trace_str(b"msg1".as_ptr(), 4, out.as_ptr(), r1); }

    let w2 = writer::write_msg(&mut rb, b"world!");
    let r2 = reader::read_msg(&mut rb, &mut out); // "loworld!"
    unsafe {
        trace_str(b"msg2".as_ptr(), 4, out.as_ptr(), r2);
        trace_i32(b"total_written".as_ptr(), 13, (w1 + w2) as i32);
        trace_i32(b"remaining".as_ptr(), 9, rb.len() as i32);
    }
    (r1 + r2) as i32
}
