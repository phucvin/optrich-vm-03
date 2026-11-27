#![no_std]
#![crate_type = "lib"]

extern "C" {
    fn trace_i32(lbl_ptr: *const u8, lbl_len: usize, val: i32);
}

pub trait Op {
    fn apply(&self, x: i32) -> i32;
}

pub struct Adder {
    pub k: i32,
}

impl Op for Adder {
    fn apply(&self, x: i32) -> i32 {
        x + self.k
    }
}

pub struct Multiplier {
    pub factor: i32,
}

impl Op for Multiplier {
    fn apply(&self, x: i32) -> i32 {
        x * self.factor
    }
}

#[inline(never)]
fn double(x: i32) -> i32 {
    x * 2
}

#[inline(never)]
fn apply_opt_fn(f: Option<fn(i32) -> i32>, x: i32) -> i32 {
    match f {
        Some(func) => func(x),
        None => x,
    }
}

#[inline(never)]
fn run_dyn(op: &dyn Op, x: i32) -> i32 {
    op.apply(x)
}

#[no_mangle]
pub extern "C" fn main() -> i32 {
    let f1 = apply_opt_fn(Some(double), 15);
    let f2 = apply_opt_fn(None, 15);

    let add = Adder { k: 10 };
    let mul = Multiplier { factor: 4 };
    let d1 = run_dyn(&add, f1);
    let d2 = run_dyn(&mul, d1);

    unsafe {
        trace_i32(b"fn_some".as_ptr(), 7, f1);
        trace_i32(b"fn_none".as_ptr(), 7, f2);
        trace_i32(b"dyn_add".as_ptr(), 7, d1);
        trace_i32(b"dyn_mul".as_ptr(), 7, d2);
    }

    d2 + f2
}
