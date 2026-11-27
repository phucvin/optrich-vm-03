#![no_std]

extern crate alloc;
use alloc::vec;
use alloc::vec::Vec;

pub struct RingBuf {
    data: Vec<u8>,
    head: usize,
    tail: usize,
    len: usize,
}

impl RingBuf {
    #[inline(never)]
    pub fn new(cap: usize) -> Self {
        Self { data: vec![0u8; cap], head: 0, tail: 0, len: 0 }
    }

    #[inline(never)]
    pub fn push_byte(&mut self, b: u8) -> bool {
        if self.len == self.data.len() {
            return false;
        }
        self.data[self.tail] = b;
        self.tail = (self.tail + 1) % self.data.len();
        self.len += 1;
        true
    }

    #[inline(never)]
    pub fn pop_byte(&mut self) -> Option<u8> {
        if self.len == 0 {
            return None;
        }
        let b = self.data[self.head];
        self.head = (self.head + 1) % self.data.len();
        self.len -= 1;
        Some(b)
    }

    #[inline(never)]
    pub fn len(&self) -> usize {
        self.len
    }
}
