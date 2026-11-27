#![no_std]
#![crate_type = "lib"]

#[repr(C)]
pub struct KvEntry {
    pub key_ptr: *const u8,
    pub key_len: u32,
    pub val_ptr: *const u8,
    pub val_len: u32,
}

extern "C" {
    fn parse_kv(input: *const u8, len: u32, out: *mut KvEntry, max_entries: u32) -> u32;
    fn trace_i32(lbl_ptr: *const u8, lbl_len: usize, val: i32);
    fn trace_str(lbl_ptr: *const u8, lbl_len: usize, val_ptr: *const u8, val_len: usize);
    fn trace_handle(lbl_ptr: *const u8, lbl_len: usize, ptr: *const u8);
}

#[no_mangle]
pub extern "C" fn main() -> i32 {
    let raw = b"host=localhost;port=8080;mode=fast";
    let mut entries = [
        KvEntry { key_ptr: core::ptr::null(), key_len: 0, val_ptr: core::ptr::null(), val_len: 0 },
        KvEntry { key_ptr: core::ptr::null(), key_len: 0, val_ptr: core::ptr::null(), val_len: 0 },
        KvEntry { key_ptr: core::ptr::null(), key_len: 0, val_ptr: core::ptr::null(), val_len: 0 },
    ];
    unsafe {
        trace_handle(b"input_buf".as_ptr(), 9, raw.as_ptr());
        let n = parse_kv(raw.as_ptr(), raw.len() as u32, entries.as_mut_ptr(), 3);
        trace_i32(b"count".as_ptr(), 5, n as i32);
        trace_str(b"k0".as_ptr(), 2, entries[0].key_ptr, entries[0].key_len as usize);
        trace_str(b"v0".as_ptr(), 2, entries[0].val_ptr, entries[0].val_len as usize);
        trace_str(b"k1".as_ptr(), 2, entries[1].key_ptr, entries[1].key_len as usize);
        trace_str(b"v1".as_ptr(), 2, entries[1].val_ptr, entries[1].val_len as usize);
        trace_str(b"k2".as_ptr(), 2, entries[2].key_ptr, entries[2].key_len as usize);
        trace_str(b"v2".as_ptr(), 2, entries[2].val_ptr, entries[2].val_len as usize);
        // Proves v2 points directly into raw's handle at offset 30 (zero copy)
        trace_handle(b"v2_ptr".as_ptr(), 6, entries[2].val_ptr);
        n as i32
    }
}
