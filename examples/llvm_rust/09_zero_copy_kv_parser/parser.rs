#![no_std]
#![crate_type = "lib"]

#[repr(C)]
pub struct KvEntry {
    pub key_ptr: *const u8,
    pub key_len: u32,
    pub val_ptr: *const u8,
    pub val_len: u32,
}

#[no_mangle]
pub extern "C" fn parse_kv(
    input: *const u8,
    len: u32,
    out: *mut KvEntry,
    max_entries: u32,
) -> u32 {
    let mut pos: u32 = 0;
    let mut count: u32 = 0;
    unsafe {
        while pos < len && count < max_entries {
            let key_start = pos;
            while pos < len && *input.add(pos as usize) != b'=' {
                pos += 1;
            }
            let key_len = pos - key_start;
            if pos < len { pos += 1; } // skip '='
            let val_start = pos;
            while pos < len && *input.add(pos as usize) != b';' {
                pos += 1;
            }
            let val_len = pos - val_start;
            if pos < len { pos += 1; } // skip ';'

            let entry = out.add(count as usize);
            (*entry).key_ptr = input.add(key_start as usize);
            (*entry).key_len = key_len;
            (*entry).val_ptr = input.add(val_start as usize);
            (*entry).val_len = val_len;
            count += 1;
        }
    }
    count
}
