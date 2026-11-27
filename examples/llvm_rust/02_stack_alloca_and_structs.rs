#![no_std]
#![crate_type = "lib"]

extern "C" {
    fn trace_i32(lbl_ptr: *const u8, lbl_len: usize, val: i32);
    fn trace_mem_stats(lbl_ptr: *const u8, lbl_len: usize);
}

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
#[no_mangle]
pub extern "C" fn translate_point(p: &mut Point, dx: i32, dy: i32) {
    p.x += dx;
    p.y += dy;
}

#[inline(never)]
#[no_mangle]
pub extern "C" fn rect_area(r: &Rect) -> i32 {
    r.width * r.height
}

#[inline(never)]
#[no_mangle]
pub extern "C" fn sum_array(arr: &[i32; 8]) -> i32 {
    let mut s = 0;
    let mut i = 0;
    while i < 8 {
        s += arr[i];
        i += 1;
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

    let mut arr = [1, 2, 3, 4, 5, 6, 7, 8];
    arr[0] = r.origin.x;
    arr[7] = r.origin.y;
    let total = sum_array(&arr);

    unsafe {
        trace_i32(b"origin_x".as_ptr(), 8, r.origin.x);
        trace_i32(b"origin_y".as_ptr(), 8, r.origin.y);
        trace_i32(b"area".as_ptr(), 4, area);
        trace_i32(b"arr_sum".as_ptr(), 7, total);
        trace_mem_stats(b"in_frame".as_ptr(), 8);
    }

    area + total
}
