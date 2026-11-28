#![no_std]

extern crate alloc;

use alloc::boxed::Box;
use alloc::vec::Vec;
use core::cell::Cell;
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
    compute_fn: Option<Box<dyn FnMut() -> i32>>,
    effect_fn: Option<Box<dyn FnMut()>>,
    deps: Vec<DepEdge>,
    subs: Vec<usize>,
}

struct Runtime {
    nodes: Vec<Node>,
    observer_stack: Vec<usize>,
    effect_ids: Vec<usize>,
}

struct RtCell(Cell<*mut Runtime>);
// Single-threaded Wasm runtime.
unsafe impl Sync for RtCell {}

static ACTIVE_RT: RtCell = RtCell(Cell::new(core::ptr::null_mut()));

#[inline(always)]
fn with_rt<R>(f: impl FnOnce(&mut Runtime) -> R) -> R {
    let ptr = ACTIVE_RT.0.get();
    unsafe { f(&mut *ptr) }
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
    fn new(capacity: usize) -> Self {
        Self {
            nodes: Vec::with_capacity(capacity),
            observer_stack: Vec::with_capacity(16),
            effect_ids: Vec::with_capacity(16),
        }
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
}

// Pull phase: verify Check nodes against upstream versions before recomputing.
// Releases &mut Runtime before invoking user closures so re-entrant get/set calls are sound.
fn update_node(id: usize) {
    let state = with_rt(|rt| rt.nodes[id].state);
    if state == State::Clean {
        return;
    }
    if state == State::Check {
        let dep_count = with_rt(|rt| rt.nodes[id].deps.len());
        let mut changed = false;
        let mut i = 0;
        while i < dep_count {
            let (dep_id, seen_ver) = with_rt(|rt| {
                let edge = &rt.nodes[id].deps[i];
                (edge.node, edge.seen_version)
            });
            update_node(dep_id);
            let cur_ver = with_rt(|rt| rt.nodes[dep_id].version);
            if cur_ver != seen_ver {
                changed = true;
                break;
            }
            i += 1;
        }
        if !changed {
            with_rt(|rt| rt.nodes[id].state = State::Clean);
            return;
        }
        with_rt(|rt| rt.nodes[id].state = State::Dirty);
    }

    // State::Dirty -> recompute
    let kind = with_rt(|rt| rt.nodes[id].kind);
    match kind {
        NodeKind::Signal => {
            with_rt(|rt| rt.nodes[id].state = State::Clean);
        }
        NodeKind::Memo => {
            let maybe_fn = with_rt(|rt| {
                let f = rt.nodes[id].compute_fn.take();
                if f.is_some() {
                    rt.nodes[id].deps.clear();
                    rt.observer_stack.push(id);
                }
                f
            });
            if let Some(mut f) = maybe_fn {
                let next_val = f();
                with_rt(|rt| {
                    rt.observer_stack.pop();
                    rt.nodes[id].compute_fn = Some(f);
                    rt.nodes[id].compute_count += 1;
                    if rt.nodes[id].version == 0 || rt.nodes[id].value != next_val {
                        rt.nodes[id].value = next_val;
                        rt.nodes[id].version += 1;
                    }
                });
            }
            with_rt(|rt| rt.nodes[id].state = State::Clean);
        }
        NodeKind::Effect => {
            let maybe_fn = with_rt(|rt| {
                let f = rt.nodes[id].effect_fn.take();
                if f.is_some() {
                    rt.nodes[id].deps.clear();
                    rt.observer_stack.push(id);
                }
                f
            });
            if let Some(mut f) = maybe_fn {
                f();
                with_rt(|rt| {
                    rt.observer_stack.pop();
                    rt.nodes[id].effect_fn = Some(f);
                    rt.nodes[id].compute_count += 1;
                });
            }
            with_rt(|rt| rt.nodes[id].state = State::Clean);
        }
    }
}

fn flush_effects() {
    let n = with_rt(|rt| rt.effect_ids.len());
    let mut i = 0;
    while i < n {
        let (eff_id, is_dirty) = with_rt(|rt| {
            let id = rt.effect_ids[i];
            (id, rt.nodes[id].state != State::Clean)
        });
        if is_dirty {
            update_node(eff_id);
        }
        i += 1;
    }
}

#[inline(never)]
pub fn enter_runtime(capacity: usize) -> usize {
    let rt = Box::into_raw(Box::new(Runtime::new(capacity)));
    ACTIVE_RT.0.replace(rt) as usize
}

#[inline(never)]
pub fn exit_runtime(prev: usize) {
    let cur = ACTIVE_RT.0.replace(prev as *mut Runtime);
    if !cur.is_null() {
        unsafe {
            drop(Box::from_raw(cur));
        }
    }
}

pub fn with_runtime<R>(f: impl FnOnce() -> R) -> R {
    let prev = enter_runtime(16);
    struct Guard(usize);
    impl Drop for Guard {
        fn drop(&mut self) {
            exit_runtime(self.0);
        }
    }
    let _guard = Guard(prev);
    f()
}

#[inline(never)]
pub fn create_signal(initial: i32) -> Signal<i32> {
    with_rt(|rt| {
        let id = rt.nodes.len();
        rt.nodes.push(Node {
            kind: NodeKind::Signal,
            state: State::Clean,
            value: initial,
            version: 1,
            compute_count: 0,
            compute_fn: None,
            effect_fn: None,
            deps: Vec::with_capacity(0),
            subs: Vec::with_capacity(8),
        });
        Signal {
            id,
            _marker: PhantomData,
        }
    })
}

#[inline(never)]
pub fn create_memo_boxed(f: Box<dyn FnMut() -> i32>) -> Memo<i32> {
    with_rt(|rt| {
        let id = rt.nodes.len();
        rt.nodes.push(Node {
            kind: NodeKind::Memo,
            state: State::Dirty,
            value: 0,
            version: 0,
            compute_count: 0,
            compute_fn: Some(f),
            effect_fn: None,
            deps: Vec::with_capacity(8),
            subs: Vec::with_capacity(8),
        });
        Memo {
            id,
            _marker: PhantomData,
        }
    })
}

pub fn create_memo(f: impl FnMut() -> i32 + 'static) -> Memo<i32> {
    create_memo_boxed(Box::new(f))
}

#[inline(never)]
pub fn create_effect_boxed(f: Box<dyn FnMut()>) -> Effect {
    let id = with_rt(|rt| {
        let id = rt.nodes.len();
        rt.nodes.push(Node {
            kind: NodeKind::Effect,
            state: State::Dirty,
            value: 0,
            version: 0,
            compute_count: 0,
            compute_fn: None,
            effect_fn: Some(f),
            deps: Vec::with_capacity(8),
            subs: Vec::with_capacity(0),
        });
        rt.effect_ids.push(id);
        id
    });
    update_node(id);
    Effect { id }
}

pub fn create_effect(f: impl FnMut() + 'static) -> Effect {
    create_effect_boxed(Box::new(f))
}

impl Signal<i32> {
    #[inline(never)]
    pub fn get(self) -> i32 {
        with_rt(|rt| {
            rt.record_dependency(self.id);
            rt.nodes[self.id].value
        })
    }

    #[inline(never)]
    pub fn set(self, val: i32) {
        let changed = with_rt(|rt| {
            if rt.nodes[self.id].value == val {
                return false;
            }
            rt.nodes[self.id].value = val;
            rt.nodes[self.id].version += 1;
            rt.propagate_dirty(self.id, true);
            true
        });
        if changed {
            flush_effects();
        }
    }
}

impl Memo<i32> {
    #[inline(never)]
    pub fn get(self) -> i32 {
        update_node(self.id);
        with_rt(|rt| {
            rt.record_dependency(self.id);
            rt.nodes[self.id].value
        })
    }

    #[inline(never)]
    pub fn computes(self) -> u32 {
        with_rt(|rt| rt.nodes[self.id].compute_count)
    }
}

impl Effect {
    #[inline(never)]
    pub fn runs(self) -> u32 {
        with_rt(|rt| rt.nodes[self.id].compute_count)
    }
}
