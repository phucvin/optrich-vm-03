#![no_std]

extern crate filter_api;
use filter_api::Filter;

pub struct MulPlugin {
    pub factor: i32,
}

impl Filter for MulPlugin {
    fn apply(&self, x: i32) -> i32 {
        x * self.factor
    }
}

static MUL_INSTANCE: MulPlugin = MulPlugin { factor: 3 };

#[inline(never)]
pub fn get_mul_plugin() -> &'static dyn Filter {
    &MUL_INSTANCE
}
