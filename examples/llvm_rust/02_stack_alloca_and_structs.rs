#![no_std]
#![crate_type = "lib"]

extern crate optrich_host;
use optrich_host::{trace_i32, trace_mem};

#[repr(C)]
pub struct Point {
    pub x: i32,
    pub y: i32,
}

#[repr(C)]
pub struct Rect {
    pub origin: Point,
    pub width: i32,
    pub height: i32,
}

#[inline(never)]
pub fn translate_point(p: &mut Point, dx: i32, dy: i32) {
    p.x += dx;
    p.y += dy;
}

#[inline(never)]
pub fn add_in_place(dst: &mut i32, delta: i32) {
    *dst += delta;
}

#[inline(never)]
pub fn rect_area(r: &Rect) -> i32 {
    r.width * r.height
}

#[inline(never)]
pub fn sum_array(arr: &[i32; 8]) -> i32 {
    let mut s = 0;
    for &x in arr {
        s += x;
    }
    s
}

#[no_mangle]
pub extern "C" fn main() -> i32 {
    let mut r = Rect {
        origin: Point { x: 10, y: 20 },
        width: 7,
        height: 6,
    };
    translate_point(&mut r.origin, 5, -3);
    let area = rect_area(&r);

    // Address-taken scalar local variable passed by &mut to another function
    let mut bonus: i32 = 10;
    add_in_place(&mut bonus, 15);

    let mut arr = [1, 2, 3, 4, 5, 6, 7, 8];
    arr[0] = r.origin.x;
    arr[7] = r.origin.y;
    let total = sum_array(&arr);

    trace_i32("origin_x", r.origin.x);
    trace_i32("origin_y", r.origin.y);
    trace_i32("area", area);
    trace_i32("bonus", bonus);
    trace_i32("arr_sum", total);
    trace_mem("in_frame");

    area + total + bonus
}
