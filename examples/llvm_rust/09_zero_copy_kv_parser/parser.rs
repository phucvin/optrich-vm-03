#![no_std]

#[derive(Copy, Clone)]
pub struct KvEntry<'a> {
    pub key: &'a [u8],
    pub val: &'a [u8],
}

#[inline(never)]
pub fn parse_kv<'a>(input: &'a [u8], out: &mut [KvEntry<'a>]) -> usize {
    let mut pos = 0;
    let mut count = 0;
    while pos < input.len() && count < out.len() {
        let key_start = pos;
        while pos < input.len() && input[pos] != b'=' {
            pos += 1;
        }
        let key = &input[key_start..pos];
        if pos < input.len() { pos += 1; }
        let val_start = pos;
        while pos < input.len() && input[pos] != b';' {
            pos += 1;
        }
        let val = &input[val_start..pos];
        if pos < input.len() { pos += 1; }

        out[count] = KvEntry { key, val };
        count += 1;
    }
    count
}
