#![no_std]

extern crate alloc;
extern crate optrich_host;
extern crate pricing;
extern crate signals;

use alloc::boxed::Box;
use optrich_host::{trace_i32, trace_mem};
use pricing::PricingModel;
use signals::{Memo, Runtime};

struct EffectCtx {
    total: Memo<i32>,
    last_total: i32,
}

fn on_total_changed(rt: &mut Runtime, ctx_ptr: usize) {
    let ctx = unsafe { &mut *(ctx_ptr as *mut EffectCtx) };
    let t = rt.memo_get(ctx.total);
    ctx.last_total = t;
    trace_i32("effect.total", t);
}

#[no_mangle]
pub extern "C" fn main() -> i32 {
    trace_mem("before");

    let final_total = {
        let mut rt = Runtime::new(16);
        let price = rt.create_signal(10);
        let qty = rt.create_signal(5);
        let model = PricingModel::new(&mut rt, price, qty);

        let eff_ctx = Box::new(EffectCtx {
            total: model.total(),
            last_total: 0,
        });
        let eff_raw = (&*eff_ctx as *const EffectCtx) as usize;
        let eff = rt.create_effect(eff_raw, on_total_changed);

        // Initial pull of tier_bonus (discount == 0 -> bonus == 0)
        let b0 = rt.memo_get(model.tier_bonus());
        trace_i32("init.total", rt.memo_get(model.total()));
        trace_i32("init.bonus", b0);
        trace_i32("init.bonus_computes", rt.memo_computes(model.tier_bonus()) as i32);

        // Update price 10 -> 12 (qty=5 => subtotal 50 -> 60, discount stays 0).
        // Push-pull Check skips recomputing tier_bonus because discount version is unchanged!
        rt.signal_set(price, 12);
        let b1 = rt.memo_get(model.tier_bonus());
        trace_i32("step1.subtotal", rt.memo_get(model.subtotal()));
        trace_i32("step1.bonus", b1);
        trace_i32("step1.bonus_computes", rt.memo_computes(model.tier_bonus()) as i32);

        // No-op set (12 -> 12): must not trigger any recompute or effect
        rt.signal_set(price, 12);

        // Update qty 5 -> 10 (subtotal 60 -> 120, discount 0 -> 20, total 60 -> 100).
        // Diamond DAG: effect runs exactly once with glitch-free total=100.
        rt.signal_set(qty, 10);
        let b2 = rt.memo_get(model.tier_bonus());
        trace_i32("step2.subtotal", rt.memo_get(model.subtotal()));
        trace_i32("step2.discount", rt.memo_get(model.discount()));
        trace_i32("step2.bonus", b2);
        trace_i32("step2.bonus_computes", rt.memo_computes(model.tier_bonus()) as i32);
        trace_i32("effect_runs", rt.effect_runs(eff) as i32);

        eff_ctx.last_total
    };

    trace_mem("after_drop");
    final_total
}
