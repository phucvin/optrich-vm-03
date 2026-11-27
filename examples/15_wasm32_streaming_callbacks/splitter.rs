#![no_std]

#[panic_handler]
fn panic(_info: &core::panic::PanicInfo) -> ! {
    loop {}
}

#[link(wasm_import_module = "collector")]
extern "C" {
    fn on_token(ptr: i32, len: i32) -> i32;
}

static CSV: &[u8] = b"alpha,beta,gamma,delta";

#[no_mangle]
pub extern "C" fn split_csv() -> i32 {
    let base = CSV.as_ptr() as i32;
    let total = CSV.len();
    let mut start: usize = 0;
    let mut i: usize = 0;
    let mut acc: i32 = 0;

    while i <= total {
        if i == total || CSV[i] == b',' {
            let len = (i - start) as i32;
            acc += unsafe { on_token(base + start as i32, len) };
            start = i + 1;
        }
        i += 1;
    }
    acc
}
