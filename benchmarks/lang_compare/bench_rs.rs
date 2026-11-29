#![no_std]
extern crate alloc;
use alloc::boxed::Box;
use alloc::vec;
use alloc::vec::Vec;

#[no_mangle]
pub extern "C" fn bench_collatz(n: i32) -> i32 {
    let mut total: i32 = 0;
    let mut i: i32 = 1;
    while i <= n {
        let mut x: u64 = i as u64;
        let mut steps: i32 = 0;
        while x != 1 {
            if (x & 1) == 0 { x >>= 1; }
            else { x = x.wrapping_mul(3).wrapping_add(1); }
            steps += 1;
        }
        total = total.wrapping_add(steps);
        i += 1;
    }
    total
}

#[no_mangle]
pub extern "C" fn bench_sieve(n: i32) -> i32 {
    let n_usize = n as usize;
    let mut is_comp = vec![0u8; n_usize + 1];
    let mut count: i32 = 0;
    let mut i: usize = 2;
    while i <= n_usize {
        if is_comp[i] == 0 {
            count += 1;
            if (i as u64) * (i as u64) <= (n_usize as u64) {
                let mut j = i * i;
                while j <= n_usize {
                    is_comp[j] = 1;
                    j += i;
                }
            }
        }
        i += 1;
    }
    count
}

fn sift_down(a: &mut [i32], start: usize, end: usize) {
    let mut root = start;
    while root * 2 + 1 <= end {
        let child = root * 2 + 1;
        let mut swap_idx = root;
        if a[swap_idx] < a[child] { swap_idx = child; }
        if child + 1 <= end && a[swap_idx] < a[child + 1] { swap_idx = child + 1; }
        if swap_idx == root { return; }
        a.swap(root, swap_idx);
        root = swap_idx;
    }
}

#[no_mangle]
pub extern "C" fn bench_vec_sort(n: i32) -> i32 {
    let n_usize = n as usize;
    let mut data: Vec<i32> = Vec::with_capacity(8);
    let mut rng: u32 = 123456789u32;
    for _ in 0..n_usize {
        rng = rng.wrapping_mul(1664525u32).wrapping_add(1013904223u32);
        data.push((rng & 0xFFFFu32) as i32);
    }
    if n_usize >= 2 {
        let mut start = (n_usize - 2) / 2;
        loop {
            sift_down(&mut data, start, n_usize - 1);
            if start == 0 { break; }
            start -= 1;
        }
        let mut end = n_usize - 1;
        while end > 0 {
            data.swap(0, end);
            sift_down(&mut data, 0, end - 1);
            end -= 1;
        }
    }
    let mut checksum: u32 = 0;
    for &x in &data {
        checksum = checksum.wrapping_mul(31u32).wrapping_add(x as u32);
    }
    checksum as i32
}

struct Node {
    left: Option<Box<Node>>,
    right: Option<Box<Node>>,
    val: i32,
}

fn make_tree(depth: i32, val: i32) -> Box<Node> {
    if depth > 0 {
        Box::new(Node {
            left: Some(make_tree(depth - 1, val.wrapping_mul(2))),
            right: Some(make_tree(depth - 1, val.wrapping_mul(2).wrapping_add(1))),
            val,
        })
    } else {
        Box::new(Node { left: None, right: None, val })
    }
}

fn sum_tree(node: &Node) -> i32 {
    let l = match &node.left { Some(n) => sum_tree(n), None => 0 };
    let r = match &node.right { Some(n) => sum_tree(n), None => 0 };
    node.val.wrapping_add(l).wrapping_add(r)
}

#[no_mangle]
pub extern "C" fn bench_tree(depth: i32) -> i32 {
    let root = make_tree(depth, 1);
    sum_tree(&root)
}
