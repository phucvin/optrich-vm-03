#![no_std]

extern crate optrich_host;
extern crate parser;

use optrich_host::{trace_bytes, trace_i32, trace_slice_handle};
use parser::{parse_kv, KvEntry};

#[no_mangle]
pub extern "C" fn main() -> i32 {
    let raw: &[u8] = b"host=localhost;port=8080;mode=fast";
    let mut entries = [KvEntry { key: &[], val: &[] }; 3];
    trace_slice_handle("input_buf", raw);

    let n = parse_kv(raw, &mut entries);
    trace_i32("count", n as i32);
    trace_bytes("k0", entries[0].key);
    trace_bytes("v0", entries[0].val);
    trace_bytes("k1", entries[1].key);
    trace_bytes("v1", entries[1].val);
    trace_bytes("k2", entries[2].key);
    trace_bytes("v2", entries[2].val);
    trace_slice_handle("v2_ptr", entries[2].val);
    n as i32
}
