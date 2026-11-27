#![no_std]

pub trait Filter {
    fn apply(&self, x: i32) -> i32;
}
