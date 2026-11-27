#![no_std]

extern crate filter_api;
extern crate plugin_add;
extern crate plugin_mul;

use filter_api::Filter;

extern "C" {
    fn trace_i32(lbl_ptr: *const u8, lbl_len: usize, val: i32);
}

#[inline(never)]
fn apply_all(plugins: [&dyn Filter; 2], buf: &mut [i32]) {
    for x in buf.iter_mut() {
        let mut v = *x;
        v = plugins[0].apply(v);
        v = plugins[1].apply(v);
        *x = v;
    }
}

#[no_mangle]
pub extern "C" fn main() -> i32 {
    let p0 = plugin_add::get_add_plugin();
    let p1 = plugin_mul::get_mul_plugin();
    let mut buf = [1, 2, 3, 4];
    apply_all([p0, p1], &mut buf); // (x + 7) * 3 -> [24, 27, 30, 33]
    let sum = buf[0] + buf[1] + buf[2] + buf[3];
    unsafe {
        trace_i32(b"b0".as_ptr(), 2, buf[0]);
        trace_i32(b"b3".as_ptr(), 2, buf[3]);
        trace_i32(b"sum".as_ptr(), 3, sum);
    }
    sum
}
