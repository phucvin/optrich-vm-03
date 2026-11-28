#![no_std]
#![crate_type = "lib"]

extern crate optrich_host;
use optrich_host::{trace_f64, trace_i32, trace_i64};

#[inline(never)]
#[no_mangle]
pub extern "C" fn fib(n: i32) -> i32 {
    if n <= 1 {
        return n;
    }
    let mut a: i32 = 0;
    let mut b: i32 = 1;
    let mut i: i32 = 2;
    while i <= n {
        let next = a.wrapping_add(b);
        a = b;
        b = next;
        i += 1;
    }
    b
}

#[inline(never)]
#[no_mangle]
pub extern "C" fn classify_op(op: u8, x: i32, y: i32) -> i32 {
    match op {
        0 => x.wrapping_add(y),
        1 => x.wrapping_sub(y),
        2 => x.wrapping_mul(y),
        3 => if y != 0 { x / y } else { -1 },
        _ => (x ^ y) & 0xff,
    }
}

#[inline(never)]
#[no_mangle]
pub extern "C" fn sat_casts(a: f64, b: f64) -> i64 {
    let hi: i32 = a as i32; // saturating f64 -> i32
    let lo: u32 = b as u32; // saturating f64 -> u32 (negative -> 0)
    (hi as i64) + (lo as i64)
}

#[no_mangle]
pub extern "C" fn main() -> i32 {
    let f10 = fib(10);
    let c0 = classify_op(0, 17, 25);
    let c2 = classify_op(2, 6, 7);
    let c9 = classify_op(9, 0x35, 0x0f);
    let sat = sat_casts(1.0e20, -12.5);
    let ratio: f64 = (f10 as f64) / 2.0;

    trace_i32("fib10", f10);
    trace_i32("op_add", c0);
    trace_i32("op_mul", c2);
    trace_i32("op_xor", c9);
    trace_i64("sat_sum", sat);
    trace_f64("ratio", ratio);

    f10 + c0 + c2 + c9
}
