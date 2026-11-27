#![no_std]
#![crate_type = "lib"]

extern "C" {
    fn optrich_alloc(size: usize) -> *mut u8;
    fn optrich_free(ptr: *mut u8);
    fn trace_i32(lbl_ptr: *const u8, lbl_len: usize, val: i32);
    fn trace_mem_stats(lbl_ptr: *const u8, lbl_len: usize);
}

#[repr(C, align(8))]
pub struct Cell {
    pub value: i32,
    pub flags: i32,
}

#[inline(never)]
#[no_mangle]
pub extern "C" fn tag_ptr(p: *mut Cell, tag: usize) -> usize {
    (p as usize) | (tag & 0x3)
}

#[inline(never)]
#[no_mangle]
pub extern "C" fn untag_ptr(tagged: usize) -> *mut Cell {
    (tagged & !0x3usize) as *mut Cell
}

#[inline(never)]
#[no_mangle]
pub extern "C" fn read_opt_ref(opt: Option<&Cell>) -> i32 {
    match opt {
        Some(c) => c.value,
        None => -1,
    }
}

#[inline(never)]
#[no_mangle]
pub extern "C" fn checked_div(a: i32, b: i32) -> Result<i32, i32> {
    if b == 0 { Err(-99) } else { Ok(a / b) }
}

#[no_mangle]
pub extern "C" fn main() -> i32 {
    unsafe {
        let raw = optrich_alloc(core::mem::size_of::<Cell>()) as *mut Cell;
        (*raw).value = 77;
        (*raw).flags = 3;

        let tagged = tag_ptr(raw, 2);
        let recovered_tag = (tagged & 0x3) as i32;
        let ptr2 = untag_ptr(tagged);
        let same = (ptr2 == raw) as i32;

        let some_v = read_opt_ref(Some(&*ptr2));
        let none_v = read_opt_ref(None);
        let ok_v = match checked_div(84, 2) { Ok(v) => v, Err(e) => e };
        let err_v = match checked_div(10, 0) { Ok(v) => v, Err(e) => e };

        trace_i32(b"tag".as_ptr(), 3, recovered_tag);
        trace_i32(b"ptr_eq".as_ptr(), 6, same);
        trace_i32(b"some".as_ptr(), 4, some_v);
        trace_i32(b"none".as_ptr(), 4, none_v);
        trace_i32(b"ok".as_ptr(), 2, ok_v);
        trace_i32(b"err".as_ptr(), 3, err_v);

        optrich_free(raw as *mut u8);
        trace_mem_stats(b"after_free".as_ptr(), 10);

        some_v + ok_v + recovered_tag
    }
}
