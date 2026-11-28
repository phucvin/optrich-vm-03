#![no_std]

extern crate alloc;
extern crate optrich_host;
extern crate pricing;
extern crate signals;

use alloc::rc::Rc;
use alloc::string::String;
use core::cell::Cell;
use optrich_host::{trace_i32, trace_i64, trace_mem, trace_str};
use pricing::PricingModel;
use signals::{
    arena_free_count, arena_slot_count, create_effect, create_memo, create_signal, with_runtime,
    with_scope,
};

#[no_mangle]
pub extern "C" fn main() -> i32 {
    trace_mem("before");

    let final_total = with_runtime(|| {
        let price = create_signal(10);
        let qty = create_signal(5);
        let model = PricingModel::new(price, qty);

        let last_total = Rc::new(Cell::new(0));
        let last_total_eff = Rc::clone(&last_total);
        let total = model.total;
        let eff = create_effect(move || {
            let t = total.get();
            last_total_eff.set(t);
            trace_i32("effect.total", t);
        });

        // Initial pull of tier_bonus (discount == 0 -> bonus == 0)
        let b0 = model.tier_bonus.get();
        trace_i32("init.total", model.total.get());
        trace_i32("init.bonus", b0);
        trace_i32("init.bonus_computes", model.tier_bonus.computes() as i32);

        // Update price 10 -> 12 (qty=5 => subtotal 50 -> 60, discount stays 0).
        // Push-pull Check skips recomputing tier_bonus because discount version is unchanged!
        price.set(12);
        let b1 = model.tier_bonus.get();
        trace_i32("step1.subtotal", model.subtotal.get());
        trace_i32("step1.bonus", b1);
        trace_i32("step1.bonus_computes", model.tier_bonus.computes() as i32);

        // No-op set (12 -> 12): must not trigger any recompute or effect
        price.set(12);

        // Update qty 5 -> 10 (subtotal 60 -> 120, discount 0 -> 20, total 60 -> 100).
        // Diamond DAG: effect runs exactly once with glitch-free total=100.
        qty.set(10);
        let b2 = model.tier_bonus.get();
        trace_i32("step2.subtotal", model.subtotal.get());
        trace_i32("step2.discount", model.discount.get());
        trace_i32("step2.bonus", b2);
        trace_i32("step2.bonus_computes", model.tier_bonus.computes() as i32);
        trace_i32("effect_runs", eff.runs() as i32);

        // Nested scope with generic Signal<i64> + Signal<String> + Memo<i64> + Memo<String>.
        // Disposed automatically when `with_scope` exits, returning slots to free_list!
        with_scope(|| {
            let label = create_signal(String::from("order"));
            let factor = create_signal(1_000_000_000i64);
            let scaled = create_memo(move || factor.get() * (total.get() as i64));
            let banner = create_memo(move || {
                label.with(|s| {
                    let mut out = String::with_capacity(s.len() + 3);
                    out.push_str(s);
                    out.push_str(":ok");
                    out
                })
            });
            trace_i64("generic.scaled", scaled.get());
            banner.with(|s| trace_str("generic.banner", s));
            label.set(String::from("vip"));
            factor.set(2_000_000_000i64);
            trace_i64("generic.scaled2", scaled.get());
            banner.with(|s| trace_str("generic.banner2", s));
        });

        // Verify slot reclamation & reuse: 4 slots freed by with_scope; creating a new signal reuses one!
        trace_i32("arena.slots_after_scope", arena_slot_count() as i32);
        trace_i32("arena.free_after_scope", arena_free_count() as i32);
        let reused = create_signal(999);
        trace_i32("arena.slots_after_reuse", arena_slot_count() as i32);
        trace_i32("arena.free_after_reuse", arena_free_count() as i32);
        reused.dispose();

        last_total.get()
    });

    trace_mem("after_drop");
    final_total
}
