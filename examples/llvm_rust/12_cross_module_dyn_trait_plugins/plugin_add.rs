#![no_std]

extern crate filter_api;
use filter_api::Filter;

pub struct AddPlugin {
    pub delta: i32,
}

impl Filter for AddPlugin {
    fn apply(&self, x: i32) -> i32 {
        x + self.delta
    }
}

static ADD_INSTANCE: AddPlugin = AddPlugin { delta: 7 };

#[inline(never)]
pub fn get_add_plugin() -> &'static dyn Filter {
    &ADD_INSTANCE
}
