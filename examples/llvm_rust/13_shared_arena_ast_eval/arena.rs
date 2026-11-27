#![no_std]

extern crate alloc;
use alloc::vec;
use alloc::vec::Vec;

pub struct Arena {
    buf: Vec<u8>,
    used: usize,
}

impl Arena {
    #[inline(never)]
    pub fn new(cap: usize) -> Self {
        Self { buf: vec![0u8; cap], used: 0 }
    }

    #[inline(never)]
    pub fn alloc_raw(&mut self, size: usize) -> *mut u8 {
        let off = (self.used + 7) & !7;
        let next = off + size;
        if next > self.buf.len() {
            return core::ptr::null_mut();
        }
        self.used = next;
        unsafe { self.buf.as_mut_ptr().add(off) }
    }
}
