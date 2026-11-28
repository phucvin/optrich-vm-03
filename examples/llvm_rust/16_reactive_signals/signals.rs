#![no_std]

extern crate alloc;

use alloc::boxed::Box;
use alloc::rc::{Rc, Weak};
use alloc::vec::Vec;
use core::cell::{Cell, RefCell};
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
    node: Rc<Node>,
    seen_version: u32,
}

struct NodeInner {
    kind: NodeKind,
    state: State,
    value: i32,
    version: u32,
    compute_count: u32,
    compute_fn: Option<Box<dyn FnMut() -> i32>>,
    effect_fn: Option<Box<dyn FnMut()>>,
    deps: Vec<DepEdge>,
    subs: Vec<Weak<Node>>,
}

struct Node {
    inner: RefCell<NodeInner>,
}

// Intrusive stack frame stored on the Rust call stack while evaluating a Memo or Effect.
// Requires zero heap allocation and no global Runtime arena.
struct ObserverFrame {
    observer: *const Rc<Node>,
    prev: *const ObserverFrame,
}

struct ObsCell(Cell<*const ObserverFrame>);
// Single-threaded Wasm runtime.
unsafe impl Sync for ObsCell {}

static CURRENT_OBSERVER: ObsCell = ObsCell(Cell::new(core::ptr::null()));

struct ObserverGuard {
    prev: *const ObserverFrame,
}

impl Drop for ObserverGuard {
    fn drop(&mut self) {
        CURRENT_OBSERVER.0.set(self.prev);
    }
}

#[derive(Clone)]
pub struct Signal<T> {
    node: Rc<Node>,
    _marker: PhantomData<T>,
}

#[derive(Clone)]
pub struct Memo<T> {
    node: Rc<Node>,
    _marker: PhantomData<T>,
}

pub struct Effect {
    node: Rc<Node>,
}

fn record_dependency(dep: &Rc<Node>) {
    let frame_ptr = CURRENT_OBSERVER.0.get();
    if frame_ptr.is_null() {
        return;
    }
    let obs: &Rc<Node> = unsafe { &*(*frame_ptr).observer };
    let dep_ver = dep.inner.borrow().version;

    {
        let mut obs_inner = obs.inner.borrow_mut();
        let deps = &mut obs_inner.deps;
        let mut found = false;
        let mut i = 0;
        while i < deps.len() {
            if Rc::ptr_eq(&deps[i].node, dep) {
                deps[i].seen_version = dep_ver;
                found = true;
                break;
            }
            i += 1;
        }
        if !found {
            deps.push(DepEdge {
                node: Rc::clone(dep),
                seen_version: dep_ver,
            });
        }
    }

    {
        let obs_weak = Rc::downgrade(obs);
        let mut dep_inner = dep.inner.borrow_mut();
        let subs = &mut dep_inner.subs;
        let mut sub_found = false;
        let mut j = 0;
        while j < subs.len() {
            if subs[j].strong_count() == 0 {
                subs.swap_remove(j);
                continue;
            }
            if subs[j].ptr_eq(&obs_weak) {
                sub_found = true;
                break;
            }
            j += 1;
        }
        if !sub_found {
            subs.push(obs_weak);
        }
    }
}

// Push phase: mark direct subscribers Dirty and transitive subscribers Check,
// pruning dropped Weak subscribers and collecting dirty Effects.
fn propagate_dirty(node: &Rc<Node>, direct: bool, dirty_effects: &mut Vec<Rc<Node>>) {
    let mut live_subs: Vec<Rc<Node>> = Vec::new();
    {
        let mut inner = node.inner.borrow_mut();
        let subs = &mut inner.subs;
        let mut i = 0;
        while i < subs.len() {
            if let Some(sub) = subs[i].upgrade() {
                live_subs.push(sub);
                i += 1;
            } else {
                subs.swap_remove(i);
            }
        }
    }

    let target = if direct { State::Dirty } else { State::Check };
    let mut i = 0;
    while i < live_subs.len() {
        let sub = &live_subs[i];
        let (should_upgrade, is_effect) = {
            let mut sub_inner = sub.inner.borrow_mut();
            let cur = sub_inner.state;
            let upgrade = match (cur, target) {
                (State::Clean, _) => true,
                (State::Check, State::Dirty) => true,
                _ => false,
            };
            if upgrade {
                sub_inner.state = target;
            }
            (upgrade, sub_inner.kind == NodeKind::Effect)
        };
        if should_upgrade {
            if is_effect {
                dirty_effects.push(Rc::clone(sub));
            }
            propagate_dirty(sub, false, dirty_effects);
        }
        i += 1;
    }
}

// Pull phase: verify Check nodes against upstream versions before recomputing.
// Drops RefCell borrows before recursing or invoking user closures.
fn update_node(node: &Rc<Node>) {
    let state = node.inner.borrow().state;
    if state == State::Clean {
        return;
    }
    if state == State::Check {
        let dep_count = node.inner.borrow().deps.len();
        let mut changed = false;
        let mut i = 0;
        while i < dep_count {
            let (dep_node, seen_ver) = {
                let inner = node.inner.borrow();
                let edge = &inner.deps[i];
                (Rc::clone(&edge.node), edge.seen_version)
            };
            update_node(&dep_node);
            let cur_ver = dep_node.inner.borrow().version;
            if cur_ver != seen_ver {
                changed = true;
                break;
            }
            i += 1;
        }
        if !changed {
            node.inner.borrow_mut().state = State::Clean;
            return;
        }
        node.inner.borrow_mut().state = State::Dirty;
    }

    // State::Dirty -> recompute
    let kind = node.inner.borrow().kind;
    match kind {
        NodeKind::Signal => {
            node.inner.borrow_mut().state = State::Clean;
        }
        NodeKind::Memo => {
            let maybe_fn = {
                let mut inner = node.inner.borrow_mut();
                let f = inner.compute_fn.take();
                if f.is_some() {
                    inner.deps.clear();
                }
                f
            };
            if let Some(mut f) = maybe_fn {
                let frame = ObserverFrame {
                    observer: node as *const Rc<Node>,
                    prev: CURRENT_OBSERVER.0.get(),
                };
                CURRENT_OBSERVER.0.set(&frame as *const ObserverFrame);
                let _guard = ObserverGuard { prev: frame.prev };
                let next_val = f();
                drop(_guard);

                let mut inner = node.inner.borrow_mut();
                inner.compute_fn = Some(f);
                inner.compute_count += 1;
                if inner.version == 0 || inner.value != next_val {
                    inner.value = next_val;
                    inner.version += 1;
                }
            }
            node.inner.borrow_mut().state = State::Clean;
        }
        NodeKind::Effect => {
            let maybe_fn = {
                let mut inner = node.inner.borrow_mut();
                let f = inner.effect_fn.take();
                if f.is_some() {
                    inner.deps.clear();
                }
                f
            };
            if let Some(mut f) = maybe_fn {
                let frame = ObserverFrame {
                    observer: node as *const Rc<Node>,
                    prev: CURRENT_OBSERVER.0.get(),
                };
                CURRENT_OBSERVER.0.set(&frame as *const ObserverFrame);
                let _guard = ObserverGuard { prev: frame.prev };
                f();
                drop(_guard);

                let mut inner = node.inner.borrow_mut();
                inner.effect_fn = Some(f);
                inner.compute_count += 1;
            }
            node.inner.borrow_mut().state = State::Clean;
        }
    }
}

#[inline(never)]
pub fn create_signal(initial: i32) -> Signal<i32> {
    Signal {
        node: Rc::new(Node {
            inner: RefCell::new(NodeInner {
                kind: NodeKind::Signal,
                state: State::Clean,
                value: initial,
                version: 1,
                compute_count: 0,
                compute_fn: None,
                effect_fn: None,
                deps: Vec::new(),
                subs: Vec::new(),
            }),
        }),
        _marker: PhantomData,
    }
}

#[inline(never)]
pub fn create_memo_boxed(f: Box<dyn FnMut() -> i32>) -> Memo<i32> {
    Memo {
        node: Rc::new(Node {
            inner: RefCell::new(NodeInner {
                kind: NodeKind::Memo,
                state: State::Dirty,
                value: 0,
                version: 0,
                compute_count: 0,
                compute_fn: Some(f),
                effect_fn: None,
                deps: Vec::new(),
                subs: Vec::new(),
            }),
        }),
        _marker: PhantomData,
    }
}

pub fn create_memo(f: impl FnMut() -> i32 + 'static) -> Memo<i32> {
    create_memo_boxed(Box::new(f))
}

#[inline(never)]
pub fn create_effect_boxed(f: Box<dyn FnMut()>) -> Effect {
    let node = Rc::new(Node {
        inner: RefCell::new(NodeInner {
            kind: NodeKind::Effect,
            state: State::Dirty,
            value: 0,
            version: 0,
            compute_count: 0,
            compute_fn: None,
            effect_fn: Some(f),
            deps: Vec::new(),
            subs: Vec::new(),
        }),
    });
    update_node(&node);
    Effect { node }
}

pub fn create_effect(f: impl FnMut() + 'static) -> Effect {
    create_effect_boxed(Box::new(f))
}

impl Signal<i32> {
    #[inline(never)]
    pub fn get(&self) -> i32 {
        record_dependency(&self.node);
        self.node.inner.borrow().value
    }

    #[inline(never)]
    pub fn set(&self, val: i32) {
        let changed = {
            let mut inner = self.node.inner.borrow_mut();
            if inner.value == val {
                false
            } else {
                inner.value = val;
                inner.version += 1;
                true
            }
        };
        if !changed {
            return;
        }
        let mut dirty_effects: Vec<Rc<Node>> = Vec::new();
        propagate_dirty(&self.node, true, &mut dirty_effects);
        let mut i = 0;
        while i < dirty_effects.len() {
            let eff = &dirty_effects[i];
            if eff.inner.borrow().state != State::Clean {
                update_node(eff);
            }
            i += 1;
        }
    }
}

impl Memo<i32> {
    #[inline(never)]
    pub fn get(&self) -> i32 {
        update_node(&self.node);
        record_dependency(&self.node);
        self.node.inner.borrow().value
    }

    #[inline(never)]
    pub fn computes(&self) -> u32 {
        self.node.inner.borrow().compute_count
    }
}

impl Effect {
    #[inline(never)]
    pub fn runs(&self) -> u32 {
        self.node.inner.borrow().compute_count
    }
}
