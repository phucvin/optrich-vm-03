#![no_std]
#![crate_type = "lib"]

pub trait Filter {
    fn apply(&self, x: i32) -> i32;
}

pub struct MulPlugin {
    pub factor: i32,
}

impl Filter for MulPlugin {
    fn apply(&self, x: i32) -> i32 {
        x * self.factor
    }
}

static MUL_INSTANCE: MulPlugin = MulPlugin { factor: 3 };

#[no_mangle]
pub extern "C" fn get_mul_plugin(out_data: *mut *const u8, out_vtable: *mut *const u8) {
    let dyn_ref: &dyn Filter = &MUL_INSTANCE;
    unsafe {
        let pair: [*const u8; 2] = core::mem::transmute(dyn_ref);
        *out_data = pair[0];
        *out_vtable = pair[1];
    }
}
