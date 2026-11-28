#![no_std]
#![crate_type = "lib"]

extern crate optrich_host;
use optrich_host::{trace_i32, trace_str};

static WEIGHTS: [i32; 4] = [3, 5, 7, 11];
static NAMES: [&str; 3] = ["alpha", "beta", "gamma"];
static mut COUNTER: i32 = 100;

#[inline(never)]
pub fn slice_sum(s: &[i32]) -> i32 {
    let mut acc = 0;
    for &x in s {
        acc += x;
    }
    acc
}

#[no_mangle]
pub extern "C" fn main() -> i32 {
    let sub = &WEIGHTS[1..4]; // [5, 7, 11]
    let sum = slice_sum(sub);
    let chosen = NAMES[2]; // "gamma"
    let cnt = unsafe {
        COUNTER += sum;
        COUNTER
    };

    trace_i32("sub_sum", sum);
    trace_str("name2", chosen);
    trace_i32("counter", cnt);

    cnt
}
