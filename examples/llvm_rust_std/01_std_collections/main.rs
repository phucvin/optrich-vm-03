// Full standard Rust (NO `#![no_std]`!) using `std::collections::{BTreeMap, HashMap}`,
// `Vec`, `String`, and the SegMem `std_pal` host PAL.
use std::collections::{BTreeMap, HashMap};

#[link(wasm_import_module = "std_pal")]
extern "C" {
    fn write_stdout(ptr: *const u8, len: u32) -> i32;
    fn monotonic_time_ns() -> i64;
}

fn println_str(s: &str) {
    unsafe {
        write_stdout(s.as_ptr(), s.len() as u32);
        write_stdout(b"\n".as_ptr(), 1);
    }
}

#[no_mangle]
pub extern "C" fn main() -> i32 {
    let t0 = unsafe { monotonic_time_ns() };

    let mut v = Vec::new();
    for i in 1..=5 {
        v.push(i * 10);
    }

    let mut btree = BTreeMap::new();
    btree.insert("alpha", 10);
    btree.insert("beta", 20);
    btree.insert("gamma", 30);

    let mut hmap = HashMap::new();
    hmap.insert(1u32, String::from("hello from Rust std!"));
    hmap.insert(2u32, String::from("segmem zero-copy"));

    if let Some(msg) = hmap.get(&1) {
        println_str(msg);
    }
    if let Some(msg) = hmap.get(&2) {
        println_str(msg);
    }

    let t1 = unsafe { monotonic_time_ns() };
    let time_ok = if t1 >= t0 { 1 } else { 0 };

    let vsum: i32 = v.iter().sum();
    let bsum: i32 = btree.values().sum();
    vsum + bsum + (hmap.len() as i32) + time_ok
}
