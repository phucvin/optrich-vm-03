#![no_std]

#[panic_handler]
fn panic(_info: &core::panic::PanicInfo) -> ! {
    loop {}
}

#[repr(C)]
pub struct LinearCtx {
    pub a: i32,
    pub b: i32,
}

static mut CTX: LinearCtx = LinearCtx { a: 0, b: 0 };

pub extern "C" fn linear_transform(ctx_ptr: i32, x: i32) -> i32 {
    let ctx = unsafe { &*(ctx_ptr as *const LinearCtx) };
    ctx.a.wrapping_mul(x).wrapping_add(ctx.b)
}

pub extern "C" fn square_plus_bias(ctx_ptr: i32, x: i32) -> i32 {
    let ctx = unsafe { &*(ctx_ptr as *const LinearCtx) };
    x.wrapping_mul(x).wrapping_add(ctx.b)
}

#[no_mangle]
pub extern "C" fn set_ctx(a: i32, b: i32) -> i32 {
    unsafe {
        let p = core::ptr::addr_of_mut!(CTX);
        (*p).a = a;
        (*p).b = b;
        p as i32
    }
}

#[no_mangle]
pub extern "C" fn get_linear_fn_idx() -> i32 {
    let f: extern "C" fn(i32, i32) -> i32 = linear_transform;
    f as usize as i32
}

#[no_mangle]
pub extern "C" fn get_square_fn_idx() -> i32 {
    let f: extern "C" fn(i32, i32) -> i32 = square_plus_bias;
    f as usize as i32
}
