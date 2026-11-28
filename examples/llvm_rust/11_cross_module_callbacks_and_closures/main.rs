#![no_std]

extern crate optrich_host;
extern crate sorter;

use optrich_host::trace_i32;
use sorter::{insertion_sort_dyn, Record};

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

    trace_i32("first_val", recs[0].val);
    trace_i32("last_key", recs[3].key);
    trace_i32("comparisons", comparisons);
    recs[0].val * 100 + recs[3].key * 10 + comparisons
}
