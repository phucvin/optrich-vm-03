#![no_std]
#![crate_type = "lib"]

pub trait Filter {
    fn apply(&self, x: i32) -> i32;
}

extern "C" {
    fn get_add_plugin(out_data: *mut *const u8, out_vtable: *mut *const u8);
    fn get_mul_plugin(out_data: *mut *const u8, out_vtable: *mut *const u8);
    fn trace_i32(lbl_ptr: *const u8, lbl_len: usize, val: i32);
}

#[inline(never)]
fn apply_all(plugins: [&dyn Filter; 2], buf: &mut [i32]) {
    let mut i = 0;
    while i < buf.len() {
        let mut v = buf[i];
        v = plugins[0].apply(v);
        v = plugins[1].apply(v);
        buf[i] = v;
        i += 1;
    }
}

#[no_mangle]
pub extern "C" fn main() -> i32 {
    let mut d0: *const u8 = core::ptr::null();
    let mut v0: *const u8 = core::ptr::null();
    let mut d1: *const u8 = core::ptr::null();
    let mut v1: *const u8 = core::ptr::null();
    let mut buf = [1, 2, 3, 4];
    unsafe {
        get_add_plugin(&mut d0, &mut v0);
        get_mul_plugin(&mut d1, &mut v1);
        let p0: &dyn Filter = core::mem::transmute([d0, v0]);
        let p1: &dyn Filter = core::mem::transmute([d1, v1]);
        apply_all([p0, p1], &mut buf); // (x + 7) * 3 -> [24, 27, 30, 33]
        let sum = buf[0] + buf[1] + buf[2] + buf[3];
        trace_i32(b"b0".as_ptr(), 2, buf[0]);
        trace_i32(b"b3".as_ptr(), 2, buf[3]);
        trace_i32(b"sum".as_ptr(), 3, sum);
        sum
    }
}
