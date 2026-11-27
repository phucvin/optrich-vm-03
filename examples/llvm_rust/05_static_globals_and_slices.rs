#![no_std]
#![crate_type = "lib"]

extern "C" {
    fn trace_i32(lbl_ptr: *const u8, lbl_len: usize, val: i32);
    fn trace_str(
        lbl_ptr: *const u8, lbl_len: usize,
        val_ptr: *const u8, val_len: usize,
    );
}

static WEIGHTS: [i32; 4] = [3, 5, 7, 11];
static NAMES: [&str; 3] = ["alpha", "beta", "gamma"];
static mut COUNTER: i32 = 100;

#[inline(never)]
#[no_mangle]
pub extern "C" fn slice_sum(s: &[i32]) -> i32 {
    let mut acc = 0;
    let mut i = 0;
    while i < s.len() {
        acc += s[i];
        i += 1;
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

    unsafe {
        trace_i32(b"sub_sum".as_ptr(), 7, sum);
        trace_str(b"name2".as_ptr(), 5, chosen.as_ptr(), chosen.len());
        trace_i32(b"counter".as_ptr(), 7, cnt);
    }

    cnt
}
