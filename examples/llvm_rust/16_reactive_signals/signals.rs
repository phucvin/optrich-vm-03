#![no_std]

extern crate alloc;

use alloc::vec::Vec;
use core::marker::PhantomData;

#[derive(Copy, Clone, PartialEq, Eq)]
pub enum State {
    Clean = 0,
    Check = 1,
    Dirty = 2,
}

#[derive(Copy, Clone, PartialEq, Eq)]
pub enum NodeKind {
    Signal = 0,
    Memo = 1,
    Effect = 2,
}

pub type ComputeFn = fn(&mut Runtime, usize) -> i32;
pub type EffectFn = fn(&mut Runtime, usize);

struct DepEdge {
    node: usize,
    seen_version: u32,
}

struct Node {
    kind: NodeKind,
    state: State,
    value: i32,
    version: u32,
    compute_count: u32,
    user_ctx: usize,
    compute_fn: Option<ComputeFn>,
    effect_fn: Option<EffectFn>,
    deps: Vec<DepEdge>,
    subs: Vec<usize>,
}

pub struct Runtime {
    nodes: Vec<Node>,
    observer_stack: Vec<usize>,
    effect_ids: Vec<usize>,
}

#[derive(Copy, Clone)]
pub struct Signal<T> {
    id: usize,
    _marker: PhantomData<T>,
}

#[derive(Copy, Clone)]
pub struct Memo<T> {
    id: usize,
    _marker: PhantomData<T>,
}

#[derive(Copy, Clone)]
pub struct Effect {
    id: usize,
}

impl Runtime {
    #[inline(never)]
    pub fn new(capacity: usize) -> Self {
        Self {
            nodes: Vec::with_capacity(capacity),
            observer_stack: Vec::with_capacity(16),
            effect_ids: Vec::with_capacity(16),
        }
    }

    #[inline(never)]
    pub fn create_signal(&mut self, initial: i32) -> Signal<i32> {
        let id = self.nodes.len();
        self.nodes.push(Node {
            kind: NodeKind::Signal,
            state: State::Clean,
            value: initial,
            version: 1,
            compute_count: 0,
            user_ctx: 0,
            compute_fn: None,
            effect_fn: None,
            deps: Vec::with_capacity(0),
            subs: Vec::with_capacity(8),
        });
        Signal {
            id,
            _marker: PhantomData,
        }
    }

    #[inline(never)]
    pub fn create_memo(&mut self, user_ctx: usize, compute_fn: ComputeFn) -> Memo<i32> {
        let id = self.nodes.len();
        self.nodes.push(Node {
            kind: NodeKind::Memo,
            state: State::Dirty,
            value: 0,
            version: 0,
            compute_count: 0,
            user_ctx,
            compute_fn: Some(compute_fn),
            effect_fn: None,
            deps: Vec::with_capacity(8),
            subs: Vec::with_capacity(8),
        });
        Memo {
            id,
            _marker: PhantomData,
        }
    }

    #[inline(never)]
    pub fn create_effect(&mut self, user_ctx: usize, effect_fn: EffectFn) -> Effect {
        let id = self.nodes.len();
        self.nodes.push(Node {
            kind: NodeKind::Effect,
            state: State::Dirty,
            value: 0,
            version: 0,
            compute_count: 0,
            user_ctx,
            compute_fn: None,
            effect_fn: Some(effect_fn),
            deps: Vec::with_capacity(8),
            subs: Vec::with_capacity(0),
        });
        self.effect_ids.push(id);
        self.update_node(id);
        Effect { id }
    }

    fn record_dependency(&mut self, dep_id: usize) {
        let obs_id = match self.observer_stack.last().copied() {
            Some(o) => o,
            None => return,
        };
        let dep_ver = self.nodes[dep_id].version;
        let deps = &mut self.nodes[obs_id].deps;
        let mut found = false;
        let mut i = 0;
        while i < deps.len() {
            if deps[i].node == dep_id {
                deps[i].seen_version = dep_ver;
                found = true;
                break;
            }
            i += 1;
        }
        if !found {
            deps.push(DepEdge {
                node: dep_id,
                seen_version: dep_ver,
            });
        }
        let subs = &mut self.nodes[dep_id].subs;
        let mut sub_found = false;
        let mut j = 0;
        while j < subs.len() {
            if subs[j] == obs_id {
                sub_found = true;
                break;
            }
            j += 1;
        }
        if !sub_found {
            subs.push(obs_id);
        }
    }

    // Push phase: mark direct subscribers Dirty and transitive subscribers Check.
    fn propagate_dirty(&mut self, id: usize, direct: bool) {
        let sub_count = self.nodes[id].subs.len();
        let mut i = 0;
        while i < sub_count {
            let sub_id = self.nodes[id].subs[i];
            let target = if direct { State::Dirty } else { State::Check };
            let cur = self.nodes[sub_id].state;
            let should_upgrade = match (cur, target) {
                (State::Clean, _) => true,
                (State::Check, State::Dirty) => true,
                _ => false,
            };
            if should_upgrade {
                self.nodes[sub_id].state = target;
                self.propagate_dirty(sub_id, false);
            }
            i += 1;
        }
    }

    // Pull phase: verify Check nodes against upstream versions before recomputing.
    fn update_node(&mut self, id: usize) {
        let state = self.nodes[id].state;
        if state == State::Clean {
            return;
        }
        if state == State::Check {
            let dep_count = self.nodes[id].deps.len();
            let mut changed = false;
            let mut i = 0;
            while i < dep_count {
                let dep_id = self.nodes[id].deps[i].node;
                let seen_ver = self.nodes[id].deps[i].seen_version;
                self.update_node(dep_id);
                if self.nodes[dep_id].version != seen_ver {
                    changed = true;
                    break;
                }
                i += 1;
            }
            if !changed {
                self.nodes[id].state = State::Clean;
                return;
            }
            self.nodes[id].state = State::Dirty;
        }

        // State::Dirty -> recompute
        let kind = self.nodes[id].kind;
        let ctx = self.nodes[id].user_ctx;
        match kind {
            NodeKind::Signal => {
                self.nodes[id].state = State::Clean;
            }
            NodeKind::Memo => {
                if let Some(f) = self.nodes[id].compute_fn {
                    self.nodes[id].deps.clear();
                    self.observer_stack.push(id);
                    let next_val = f(self, ctx);
                    self.observer_stack.pop();
                    self.nodes[id].compute_count += 1;
                    if self.nodes[id].version == 0 || self.nodes[id].value != next_val {
                        self.nodes[id].value = next_val;
                        self.nodes[id].version += 1;
                    }
                }
                self.nodes[id].state = State::Clean;
            }
            NodeKind::Effect => {
                if let Some(f) = self.nodes[id].effect_fn {
                    self.nodes[id].deps.clear();
                    self.observer_stack.push(id);
                    f(self, ctx);
                    self.observer_stack.pop();
                    self.nodes[id].compute_count += 1;
                }
                self.nodes[id].state = State::Clean;
            }
        }
    }

    #[inline(never)]
    pub fn flush_effects(&mut self) {
        let n = self.effect_ids.len();
        let mut i = 0;
        while i < n {
            let eff_id = self.effect_ids[i];
            if self.nodes[eff_id].state != State::Clean {
                self.update_node(eff_id);
            }
            i += 1;
        }
    }

    #[inline(never)]
    pub fn signal_get(&mut self, sig: Signal<i32>) -> i32 {
        self.record_dependency(sig.id);
        self.nodes[sig.id].value
    }

    #[inline(never)]
    pub fn signal_set(&mut self, sig: Signal<i32>, val: i32) {
        if self.nodes[sig.id].value == val {
            return;
        }
        self.nodes[sig.id].value = val;
        self.nodes[sig.id].version += 1;
        self.propagate_dirty(sig.id, true);
        self.flush_effects();
    }

    #[inline(never)]
    pub fn memo_get(&mut self, memo: Memo<i32>) -> i32 {
        self.update_node(memo.id);
        self.record_dependency(memo.id);
        self.nodes[memo.id].value
    }

    #[inline(never)]
    pub fn memo_computes(&self, memo: Memo<i32>) -> u32 {
        self.nodes[memo.id].compute_count
    }

    #[inline(never)]
    pub fn effect_runs(&self, eff: Effect) -> u32 {
        self.nodes[eff.id].compute_count
    }
}
