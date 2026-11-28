#![no_std]

extern crate signals;

use signals::{create_memo, Memo, Signal};

pub struct PricingModel {
    pub subtotal: Memo<i32>,
    pub discount: Memo<i32>,
    pub tier_bonus: Memo<i32>,
    pub total: Memo<i32>,
}

impl PricingModel {
    #[inline(never)]
    pub fn new(price: Signal<i32>, qty: Signal<i32>) -> Self {
        let subtotal = create_memo(move || price.get() * qty.get());
        let discount = create_memo(move || if subtotal.get() >= 100 { 20 } else { 0 });
        // Depends ONLY on discount: verifies push-pull Check cutoff when discount stays 0.
        let tier_bonus = create_memo(move || discount.get() * 3);
        // Diamond dependency: subtotal -> discount -> total AND subtotal -> total.
        let total = create_memo(move || subtotal.get() - discount.get());
        Self {
            subtotal,
            discount,
            tier_bonus,
            total,
        }
    }
}
