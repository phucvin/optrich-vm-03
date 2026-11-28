#![no_std]
#![crate_type = "lib"]

extern crate alloc;
extern crate optrich_host;

use alloc::boxed::Box;
use optrich_host::{trace_i32, trace_mem};

#[repr(C, align(8))]
pub struct Cell {
    pub value: i32,
    pub flags: i32,
}

#[inline(never)]
pub fn tag_ptr(p: *mut Cell, tag: usize) -> usize {
    (p as usize) | (tag & 0x3)
}

#[inline(never)]
pub fn untag_ptr(tagged: usize) -> *mut Cell {
    (tagged & !0x3usize) as *mut Cell
}

#[inline(never)]
pub fn read_opt_ref(opt: Option<&Cell>) -> i32 {
    match opt {
        Some(c) => c.value,
        None => -1,
    }
}

#[inline(never)]
pub fn checked_div(a: i32, b: i32) -> Result<i32, i32> {
    if b == 0 { Err(-99) } else { Ok(a / b) }
}

#[no_mangle]
pub extern "C" fn main() -> i32 {
    let raw = Box::into_raw(Box::new(Cell { value: 77, flags: 3 }));
    let tagged = tag_ptr(raw, 2);
    let recovered_tag = (tagged & 0x3) as i32;
    let ptr2 = untag_ptr(tagged);
    let same = (ptr2 == raw) as i32;

    let some_v = read_opt_ref(unsafe { ptr2.as_ref() });
    let none_v = read_opt_ref(None);
    let ok_v = match checked_div(84, 2) { Ok(v) => v, Err(e) => e };
    let err_v = match checked_div(10, 0) { Ok(v) => v, Err(e) => e };

    trace_i32("tag", recovered_tag);
    trace_i32("ptr_eq", same);
    trace_i32("some", some_v);
    trace_i32("none", none_v);
    trace_i32("ok", ok_v);
    trace_i32("err", err_v);

    drop(unsafe { Box::from_raw(raw) });
    trace_mem("after_free");

    some_v + ok_v + recovered_tag
}
