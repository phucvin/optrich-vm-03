#![no_std]
#![crate_type = "lib"]

pub trait Filter {
    fn apply(&self, x: i32) -> i32;
}

pub struct AddPlugin {
    pub delta: i32,
}

impl Filter for AddPlugin {
    fn apply(&self, x: i32) -> i32 {
        x + self.delta
    }
}

static ADD_INSTANCE: AddPlugin = AddPlugin { delta: 7 };

#[no_mangle]
pub extern "C" fn get_add_plugin(out_data: *mut *const u8, out_vtable: *mut *const u8) {
    let dyn_ref: &dyn Filter = &ADD_INSTANCE;
    unsafe {
        let pair: [*const u8; 2] = core::mem::transmute(dyn_ref);
        *out_data = pair[0];
        *out_vtable = pair[1];
    }
}
