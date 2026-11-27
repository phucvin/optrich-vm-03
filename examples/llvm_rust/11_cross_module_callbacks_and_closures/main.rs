#![no_std]
#![crate_type = "lib"]

#[repr(C)]
#[derive(Copy, Clone)]
pub struct Record {
    pub key: i32,
    pub val: i32,
}

#[repr(C)]
pub struct SortCtx {
    pub weight: i32,
    pub comparisons: i32,
}

pub type CmpFn = extern "C" fn(ctx: *mut u8, a: *const Record, b: *const Record) -> i32;

extern "C" {
    fn insertion_sort_by(arr: *mut Record, len: usize, cmp: CmpFn, ctx: *mut u8);
    fn trace_i32(lbl_ptr: *const u8, lbl_len: usize, val: i32);
}

#[no_mangle]
pub extern "C" fn weighted_cmp(raw_ctx: *mut u8, a: *const Record, b: *const Record) -> i32 {
    unsafe {
        let ctx = &mut *(raw_ctx as *mut SortCtx);
        ctx.comparisons += 1;
        let sa = (*a).key * ctx.weight + (*a).val;
        let sb = (*b).key * ctx.weight + (*b).val;
        sa - sb
    }
}

#[no_mangle]
pub extern "C" fn main() -> i32 {
    let mut recs = [
        Record { key: 3, val: 1 }, // score 31
        Record { key: 1, val: 9 }, // score 19
        Record { key: 2, val: 5 }, // score 25
        Record { key: 1, val: 2 }, // score 12
    ];
    let mut ctx = SortCtx { weight: 10, comparisons: 0 };
    unsafe {
        insertion_sort_by(recs.as_mut_ptr(), 4, weighted_cmp, (&mut ctx as *mut SortCtx) as *mut u8);
        trace_i32(b"first_val".as_ptr(), 9, recs[0].val);
        trace_i32(b"last_key".as_ptr(), 8, recs[3].key);
        trace_i32(b"comparisons".as_ptr(), 11, ctx.comparisons);
    }
    recs[0].val * 100 + recs[3].key * 10 + ctx.comparisons
}
