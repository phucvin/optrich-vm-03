#![no_std]

extern crate alloc;
extern crate signals;

use alloc::boxed::Box;
use signals::{Memo, Runtime, Signal};

#[repr(C)]
pub struct PricingCtx {
    pub price: Signal<i32>,
    pub qty: Signal<i32>,
    pub subtotal: Memo<i32>,
    pub discount: Memo<i32>,
    pub total: Memo<i32>,
    pub tier_bonus: Memo<i32>,
}

fn compute_subtotal(rt: &mut Runtime, ctx_ptr: usize) -> i32 {
    let ctx = unsafe { &*(ctx_ptr as *const PricingCtx) };
    let p = rt.signal_get(ctx.price);
    let q = rt.signal_get(ctx.qty);
    p * q
}

fn compute_discount(rt: &mut Runtime, ctx_ptr: usize) -> i32 {
    let ctx = unsafe { &*(ctx_ptr as *const PricingCtx) };
    let sub = rt.memo_get(ctx.subtotal);
    if sub >= 100 { 20 } else { 0 }
}

// Depends ONLY on discount: verifies push-pull Check cutoff when discount stays 0.
fn compute_tier_bonus(rt: &mut Runtime, ctx_ptr: usize) -> i32 {
    let ctx = unsafe { &*(ctx_ptr as *const PricingCtx) };
    let disc = rt.memo_get(ctx.discount);
    disc * 3
}

// Diamond dependency: subtotal -> discount -> total AND subtotal -> total.
fn compute_total(rt: &mut Runtime, ctx_ptr: usize) -> i32 {
    let ctx = unsafe { &*(ctx_ptr as *const PricingCtx) };
    let sub = rt.memo_get(ctx.subtotal);
    let disc = rt.memo_get(ctx.discount);
    sub - disc
}

pub struct PricingModel {
    ctx: Box<PricingCtx>,
}

impl PricingModel {
    #[inline(never)]
    pub fn new(rt: &mut Runtime, price: Signal<i32>, qty: Signal<i32>) -> Self {
        let placeholder_memo = rt.create_memo(0, compute_subtotal);
        let mut ctx = Box::new(PricingCtx {
            price,
            qty,
            subtotal: placeholder_memo,
            discount: placeholder_memo,
            total: placeholder_memo,
            tier_bonus: placeholder_memo,
        });
        let raw = (&*ctx as *const PricingCtx) as usize;
        ctx.subtotal = rt.create_memo(raw, compute_subtotal);
        ctx.discount = rt.create_memo(raw, compute_discount);
        ctx.tier_bonus = rt.create_memo(raw, compute_tier_bonus);
        ctx.total = rt.create_memo(raw, compute_total);
        Self { ctx }
    }

    #[inline(never)]
    pub fn subtotal(&self) -> Memo<i32> {
        self.ctx.subtotal
    }

    #[inline(never)]
    pub fn discount(&self) -> Memo<i32> {
        self.ctx.discount
    }

    #[inline(never)]
    pub fn tier_bonus(&self) -> Memo<i32> {
        self.ctx.tier_bonus
    }

    #[inline(never)]
    pub fn total(&self) -> Memo<i32> {
        self.ctx.total
    }
}
