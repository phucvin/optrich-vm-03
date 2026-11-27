#![no_std]
#![crate_type = "lib"]

#[repr(C)]
#[derive(Copy, Clone)]
pub struct Record {
    pub key: i32,
    pub val: i32,
}

pub type CmpFn = extern "C" fn(ctx: *mut u8, a: *const Record, b: *const Record) -> i32;

#[no_mangle]
pub extern "C" fn insertion_sort_by(
    arr: *mut Record,
    len: usize,
    cmp: CmpFn,
    ctx: *mut u8,
) {
    let mut i: usize = 1;
    unsafe {
        while i < len {
            let key_rec = *arr.add(i);
            let mut j = i;
            while j > 0 && cmp(ctx, arr.add(j - 1), &key_rec) > 0 {
                *arr.add(j) = *arr.add(j - 1);
                j -= 1;
            }
            *arr.add(j) = key_rec;
            i += 1;
        }
    }
}
