#![no_std]

extern crate parser;
use parser::{parse_kv, KvEntry};

extern "C" {
    fn trace_i32(lbl_ptr: *const u8, lbl_len: usize, val: i32);
    fn trace_str(lbl_ptr: *const u8, lbl_len: usize, val_ptr: *const u8, val_len: usize);
    fn trace_handle(lbl_ptr: *const u8, lbl_len: usize, ptr: *const u8);
}

#[no_mangle]
pub extern "C" fn main() -> i32 {
    let raw: &[u8] = b"host=localhost;port=8080;mode=fast";
    let mut entries = [KvEntry { key: &[], val: &[] }; 3];
    unsafe { trace_handle(b"input_buf".as_ptr(), 9, raw.as_ptr()); }

    let n = parse_kv(raw, &mut entries);
    unsafe {
        trace_i32(b"count".as_ptr(), 5, n as i32);
        trace_str(b"k0".as_ptr(), 2, entries[0].key.as_ptr(), entries[0].key.len());
        trace_str(b"v0".as_ptr(), 2, entries[0].val.as_ptr(), entries[0].val.len());
        trace_str(b"k1".as_ptr(), 2, entries[1].key.as_ptr(), entries[1].key.len());
        trace_str(b"v1".as_ptr(), 2, entries[1].val.as_ptr(), entries[1].val.len());
        trace_str(b"k2".as_ptr(), 2, entries[2].key.as_ptr(), entries[2].key.len());
        trace_str(b"v2".as_ptr(), 2, entries[2].val.as_ptr(), entries[2].val.len());
        trace_handle(b"v2_ptr".as_ptr(), 6, entries[2].val.as_ptr());
    }
    n as i32
}
