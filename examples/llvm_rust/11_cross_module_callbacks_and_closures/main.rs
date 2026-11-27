#![no_std]

extern crate sorter;
use sorter::{insertion_sort_dyn, Record};

extern "C" {
    fn trace_i32(lbl_ptr: *const u8, lbl_len: usize, val: i32);
}

#[no_mangle]
pub extern "C" fn main() -> i32 {
    let mut recs = [
        Record { key: 3, val: 1 }, // score 31
        Record { key: 1, val: 9 }, // score 19
        Record { key: 2, val: 5 }, // score 25
        Record { key: 1, val: 2 }, // score 12
    ];
    let weight = 10;
    let mut comparisons = 0;

    // Idiomatic Rust capturing FnMut closure passed across module boundary via &mut dyn FnMut!
    insertion_sort_dyn(&mut recs, &mut |a, b| {
        comparisons += 1;
        (a.key * weight + a.val) - (b.key * weight + b.val)
    });

    unsafe {
        trace_i32(b"first_val".as_ptr(), 9, recs[0].val);
        trace_i32(b"last_key".as_ptr(), 8, recs[3].key);
        trace_i32(b"comparisons".as_ptr(), 11, comparisons);
    }
    recs[0].val * 100 + recs[3].key * 10 + comparisons
}
