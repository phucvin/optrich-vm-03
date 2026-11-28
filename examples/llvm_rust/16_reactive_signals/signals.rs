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
    node: u32,
    seen_version: u32,
}

struct ValueSlot {
    ptr: *mut (),
    drop_fn: fn(*mut ()),
}

impl Drop for ValueSlot {
    fn drop(&mut self) {
        if !self.ptr.is_null() {
            (self.drop_fn)(self.ptr);
        }
    }
}

struct Node {
    kind: NodeKind,
    state: State,
    version: u32,
    compute_count: u32,
    value: Option<ValueSlot>,
    recompute: Option<Box<dyn FnMut() -> bool>>,
    deps: Vec<DepEdge>,
    subs: Vec<u32>,
}

struct Slot {
    gen: u32,
    node: Option<Node>,
}

struct Runtime {
    slots: Vec<Slot>,
    free_list: Vec<u32>,
    observer_stack: Vec<u32>,
    effect_ids: Vec<u32>,
    scope_stack: Vec<Vec<u32>>,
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

pub struct Signal<T> {
    id: u32,
    gen: u32,
    _marker: PhantomData<T>,
}

impl<T> Copy for Signal<T> {}
impl<T> Clone for Signal<T> {
    fn clone(&self) -> Self {
        *self
    }
}

pub struct Memo<T> {
    id: u32,
    gen: u32,
    _marker: PhantomData<T>,
}

impl<T> Copy for Memo<T> {}
impl<T> Clone for Memo<T> {
    fn clone(&self) -> Self {
        *self
    }
}

#[derive(Copy, Clone)]
pub struct Effect {
    id: u32,
    gen: u32,
}

#[inline(always)]
fn pack_handle(id: u32, gen: u32) -> u64 {
    ((gen as u64) << 32) | (id as u64)
}

#[inline(always)]
fn unpack_handle(h: u64) -> (u32, u32) {
    (h as u32, (h >> 32) as u32)
}

impl Runtime {
    fn new(capacity: usize) -> Self {
        Self {
            slots: Vec::with_capacity(capacity),
            free_list: Vec::with_capacity(8),
            observer_stack: Vec::with_capacity(16),
            effect_ids: Vec::with_capacity(16),
            scope_stack: Vec::with_capacity(8),
        }
    }

    fn alloc_slot(&mut self, node: Node) -> (u32, u32) {
        let (id, gen) = if let Some(id) = self.free_list.pop() {
            let slot = &mut self.slots[id as usize];
            slot.node = Some(node);
            (id, slot.gen)
        } else {
            let id = self.slots.len() as u32;
            self.slots.push(Slot {
                gen: 1,
                node: Some(node),
            });
            (id, 1)
        };
        if let Some(scope) = self.scope_stack.last_mut() {
            scope.push(id);
        }
        (id, gen)
    }

    fn get_node(&self, id: u32, gen: u32) -> &Node {
        let slot = &self.slots[id as usize];
        if slot.gen != gen {
            panic!();
        }
        slot.node.as_ref().unwrap()
    }

    fn get_node_mut(&mut self, id: u32, gen: u32) -> &mut Node {
        let slot = &mut self.slots[id as usize];
        if slot.gen != gen {
            panic!();
        }
        slot.node.as_mut().unwrap()
    }

    fn dispose_by_id(&mut self, id: u32) {
        let node = match self.slots[id as usize].node.take() {
            Some(n) => n,
            None => return,
        };
        // Unlink from upstream dependencies' subscriber lists.
        let mut i = 0;
        while i < node.deps.len() {
            let dep_id = node.deps[i].node as usize;
            if let Some(dep_node) = self.slots[dep_id].node.as_mut() {
                let mut j = 0;
                while j < dep_node.subs.len() {
                    if dep_node.subs[j] == id {
                        dep_node.subs.swap_remove(j);
                        break;
                    }
                    j += 1;
                }
            }
            i += 1;
        }
        if node.kind == NodeKind::Effect {
            let mut k = 0;
            while k < self.effect_ids.len() {
                if self.effect_ids[k] == id {
                    self.effect_ids.swap_remove(k);
                    break;
                }
                k += 1;
            }
        }
        // `node` drops here, freeing its ValueSlot, boxed closure, deps, and subs.
        drop(node);
        self.slots[id as usize].gen = self.slots[id as usize].gen.wrapping_add(1);
        self.free_list.push(id);
    }

    fn record_dependency(&mut self, dep_id: u32) {
        let obs_id = match self.observer_stack.last().copied() {
            Some(o) => o,
            None => return,
        };
        let dep_ver = match self.slots[dep_id as usize].node.as_ref() {
            Some(n) => n.version,
            None => return,
        };
        if let Some(obs) = self.slots[obs_id as usize].node.as_mut() {
            let deps = &mut obs.deps;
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
        }
        if let Some(dep) = self.slots[dep_id as usize].node.as_mut() {
            let subs = &mut dep.subs;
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
    }

    // Push phase: mark direct subscribers Dirty and transitive subscribers Check.
    fn propagate_dirty(&mut self, id: u32, direct: bool) {
        let sub_count = match self.slots[id as usize].node.as_ref() {
            Some(n) => n.subs.len(),
            None => return,
        };
        let mut i = 0;
        while i < sub_count {
            let sub_id = self.slots[id as usize].node.as_ref().unwrap().subs[i];
            let target = if direct { State::Dirty } else { State::Check };
            let should_upgrade = if let Some(sub) = self.slots[sub_id as usize].node.as_mut() {
                let upgrade = match (sub.state, target) {
                    (State::Clean, _) => true,
                    (State::Check, State::Dirty) => true,
                    _ => false,
                };
                if upgrade {
                    sub.state = target;
                }
                upgrade
            } else {
                false
            };
            if should_upgrade {
                self.propagate_dirty(sub_id, false);
            }
            i += 1;
        }
    }
}

// Pull phase: verify Check nodes against upstream versions before recomputing.
// Releases &mut Runtime before invoking user closures so re-entrant calls are sound.
fn update_node(id: u32) {
    let state = with_rt(|rt| match rt.slots[id as usize].node.as_ref() {
        Some(n) => n.state,
        None => State::Clean,
    });
    if state == State::Clean {
        return;
    }
    if state == State::Check {
        let dep_count = with_rt(|rt| rt.slots[id as usize].node.as_ref().unwrap().deps.len());
        let mut changed = false;
        let mut i = 0;
        while i < dep_count {
            let (dep_id, seen_ver) = with_rt(|rt| {
                let edge = &rt.slots[id as usize].node.as_ref().unwrap().deps[i];
                (edge.node, edge.seen_version)
            });
            update_node(dep_id);
            let cur_ver = with_rt(|rt| match rt.slots[dep_id as usize].node.as_ref() {
                Some(n) => n.version,
                None => seen_ver.wrapping_add(1),
            });
            if cur_ver != seen_ver {
                changed = true;
                break;
            }
            i += 1;
        }
        if !changed {
            with_rt(|rt| {
                if let Some(n) = rt.slots[id as usize].node.as_mut() {
                    n.state = State::Clean;
                }
            });
            return;
        }
        with_rt(|rt| {
            if let Some(n) = rt.slots[id as usize].node.as_mut() {
                n.state = State::Dirty;
            }
        });
    }

    let kind = with_rt(|rt| rt.slots[id as usize].node.as_ref().unwrap().kind);
    match kind {
        NodeKind::Signal => {
            with_rt(|rt| {
                if let Some(n) = rt.slots[id as usize].node.as_mut() {
                    n.state = State::Clean;
                }
            });
        }
        NodeKind::Memo | NodeKind::Effect => {
            let maybe_fn = with_rt(|rt| {
                let n = rt.slots[id as usize].node.as_mut().unwrap();
                let f = n.recompute.take();
                if f.is_some() {
                    n.deps.clear();
                    rt.observer_stack.push(id);
                }
                f
            });
            if let Some(mut f) = maybe_fn {
                let value_changed = f();
                with_rt(|rt| {
                    rt.observer_stack.pop();
                    if let Some(n) = rt.slots[id as usize].node.as_mut() {
                        n.recompute = Some(f);
                        n.compute_count += 1;
                        if kind == NodeKind::Memo && (n.version == 0 || value_changed) {
                            n.version += 1;
                        }
                    }
                });
            }
            with_rt(|rt| {
                if let Some(n) = rt.slots[id as usize].node.as_mut() {
                    n.state = State::Clean;
                }
            });
        }
    }
}

fn flush_effects() {
    let n = with_rt(|rt| rt.effect_ids.len());
    let mut i = 0;
    while i < n {
        let (eff_id, is_dirty) = with_rt(|rt| {
            let id = rt.effect_ids[i];
            let dirty = match rt.slots[id as usize].node.as_ref() {
                Some(node) => node.state != State::Clean,
                None => false,
            };
            (id, dirty)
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
pub fn enter_scope() {
    with_rt(|rt| rt.scope_stack.push(Vec::new()));
}

#[inline(never)]
pub fn exit_scope() {
    let owned = with_rt(|rt| rt.scope_stack.pop());
    if let Some(ids) = owned {
        let mut i = ids.len();
        while i > 0 {
            i -= 1;
            with_rt(|rt| rt.dispose_by_id(ids[i]));
        }
    }
}

pub fn with_scope<R>(f: impl FnOnce() -> R) -> R {
    enter_scope();
    struct ScopeGuard;
    impl Drop for ScopeGuard {
        fn drop(&mut self) {
            exit_scope();
        }
    }
    let _guard = ScopeGuard;
    f()
}

#[inline(never)]
pub fn alloc_signal(val_ptr: *mut (), drop_fn: fn(*mut ())) -> u64 {
    with_rt(|rt| {
        let (id, gen) = rt.alloc_slot(Node {
            kind: NodeKind::Signal,
            state: State::Clean,
            version: 1,
            compute_count: 0,
            value: Some(ValueSlot {
                ptr: val_ptr,
                drop_fn,
            }),
            recompute: None,
            deps: Vec::new(),
            subs: Vec::with_capacity(4),
        });
        pack_handle(id, gen)
    })
}

#[inline(never)]
pub fn alloc_memo_slot() -> u64 {
    with_rt(|rt| {
        let (id, gen) = rt.alloc_slot(Node {
            kind: NodeKind::Memo,
            state: State::Dirty,
            version: 0,
            compute_count: 0,
            value: None,
            recompute: None,
            deps: Vec::with_capacity(4),
            subs: Vec::with_capacity(4),
        });
        pack_handle(id, gen)
    })
}

#[inline(never)]
pub fn set_memo_recompute(id: u32, gen: u32, recompute: Box<dyn FnMut() -> bool>) {
    with_rt(|rt| {
        rt.get_node_mut(id, gen).recompute = Some(recompute);
    });
}

#[inline(never)]
pub fn alloc_effect(recompute: Box<dyn FnMut() -> bool>) -> u64 {
    let (id, gen) = with_rt(|rt| {
        let (id, gen) = rt.alloc_slot(Node {
            kind: NodeKind::Effect,
            state: State::Dirty,
            version: 0,
            compute_count: 0,
            value: None,
            recompute: Some(recompute),
            deps: Vec::with_capacity(4),
            subs: Vec::new(),
        });
        rt.effect_ids.push(id);
        (id, gen)
    });
    update_node(id);
    pack_handle(id, gen)
}

#[inline(never)]
pub fn signal_read_ptr(id: u32, gen: u32) -> *const () {
    with_rt(|rt| {
        let ptr = rt.get_node(id, gen).value.as_ref().unwrap().ptr as *const ();
        rt.record_dependency(id);
        ptr
    })
}

#[inline(never)]
pub fn signal_write_ptr(id: u32, gen: u32) -> *mut () {
    with_rt(|rt| rt.get_node_mut(id, gen).value.as_mut().unwrap().ptr)
}

#[inline(never)]
pub fn signal_notify(id: u32, gen: u32) {
    with_rt(|rt| {
        rt.get_node_mut(id, gen).version += 1;
        rt.propagate_dirty(id, true);
    });
    flush_effects();
}

#[inline(never)]
pub fn memo_pull_ptr(id: u32, gen: u32) -> *const () {
    update_node(id);
    with_rt(|rt| {
        let ptr = rt.get_node(id, gen).value.as_ref().unwrap().ptr as *const ();
        rt.record_dependency(id);
        ptr
    })
}

#[inline(never)]
pub fn memo_set_value(id: u32, gen: u32, val_ptr: *mut (), drop_fn: fn(*mut ())) {
    with_rt(|rt| {
        rt.get_node_mut(id, gen).value = Some(ValueSlot {
            ptr: val_ptr,
            drop_fn,
        });
    });
}

#[inline(never)]
pub fn memo_current_ptr(id: u32, gen: u32) -> *const () {
    with_rt(|rt| match rt.get_node(id, gen).value.as_ref() {
        Some(v) => v.ptr as *const (),
        None => core::ptr::null(),
    })
}

#[inline(never)]
pub fn node_compute_count(id: u32, gen: u32) -> u32 {
    with_rt(|rt| rt.get_node(id, gen).compute_count)
}

#[inline(never)]
pub fn dispose_node(id: u32, gen: u32) {
    with_rt(|rt| {
        if rt.slots[id as usize].gen == gen {
            rt.dispose_by_id(id);
        }
    });
}

#[inline(never)]
pub fn arena_slot_count() -> u32 {
    with_rt(|rt| rt.slots.len() as u32)
}

#[inline(never)]
pub fn arena_free_count() -> u32 {
    with_rt(|rt| rt.free_list.len() as u32)
}

fn drop_boxed<T>(ptr: *mut ()) {
    unsafe {
        drop(Box::from_raw(ptr as *mut T));
    }
}

pub fn create_signal<T: 'static>(initial: T) -> Signal<T> {
    let ptr = Box::into_raw(Box::new(initial)) as *mut ();
    let (id, gen) = unpack_handle(alloc_signal(ptr, drop_boxed::<T>));
    Signal {
        id,
        gen,
        _marker: PhantomData,
    }
}

pub fn create_memo<T: PartialEq + 'static>(mut f: impl FnMut() -> T + 'static) -> Memo<T> {
    let (id, gen) = unpack_handle(alloc_memo_slot());
    set_memo_recompute(
        id,
        gen,
        Box::new(move || {
            let next = f();
            let cur_ptr = memo_current_ptr(id, gen);
            let changed = if cur_ptr.is_null() {
                true
            } else {
                unsafe { &*(cur_ptr as *const T) != &next }
            };
            if changed {
                let ptr = Box::into_raw(Box::new(next)) as *mut ();
                memo_set_value(id, gen, ptr, drop_boxed::<T>);
            }
            changed
        }),
    );
    Memo {
        id,
        gen,
        _marker: PhantomData,
    }
}

pub fn create_effect(mut f: impl FnMut() + 'static) -> Effect {
    let (id, gen) = unpack_handle(alloc_effect(Box::new(move || {
        f();
        false
    })));
    Effect { id, gen }
}

impl<T: 'static> Signal<T> {
    pub fn get(self) -> T
    where
        T: Clone,
    {
        let ptr = signal_read_ptr(self.id, self.gen) as *const T;
        unsafe { (*ptr).clone() }
    }

    pub fn with<R>(self, f: impl FnOnce(&T) -> R) -> R {
        let ptr = signal_read_ptr(self.id, self.gen) as *const T;
        f(unsafe { &*ptr })
    }

    pub fn set(self, val: T)
    where
        T: PartialEq,
    {
        let ptr = signal_write_ptr(self.id, self.gen) as *mut T;
        let changed = unsafe {
            if *ptr == val {
                false
            } else {
                *ptr = val;
                true
            }
        };
        if changed {
            signal_notify(self.id, self.gen);
        }
    }

    pub fn dispose(self) {
        dispose_node(self.id, self.gen);
    }
}

impl<T: 'static> Memo<T> {
    pub fn get(self) -> T
    where
        T: Clone,
    {
        let ptr = memo_pull_ptr(self.id, self.gen) as *const T;
        unsafe { (*ptr).clone() }
    }

    pub fn with<R>(self, f: impl FnOnce(&T) -> R) -> R {
        let ptr = memo_pull_ptr(self.id, self.gen) as *const T;
        f(unsafe { &*ptr })
    }

    pub fn computes(self) -> u32 {
        node_compute_count(self.id, self.gen)
    }

    pub fn dispose(self) {
        dispose_node(self.id, self.gen);
    }
}

impl Effect {
    pub fn runs(self) -> u32 {
        node_compute_count(self.id, self.gen)
    }

    pub fn dispose(self) {
        dispose_node(self.id, self.gen);
    }
}
