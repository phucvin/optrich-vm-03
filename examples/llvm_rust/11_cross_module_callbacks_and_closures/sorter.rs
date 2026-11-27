#![no_std]

#[derive(Copy, Clone)]
pub struct Record {
    pub key: i32,
    pub val: i32,
}

#[inline(never)]
pub fn insertion_sort_by<F: FnMut(&Record, &Record) -> i32>(arr: &mut [Record], mut cmp: F) {
    let mut i = 1;
    while i < arr.len() {
        let key_rec = arr[i];
        let mut j = i;
        while j > 0 && cmp(&arr[j - 1], &key_rec) > 0 {
            arr[j] = arr[j - 1];
            j -= 1;
        }
        arr[j] = key_rec;
        i += 1;
    }
}

/// Non-generic dyn-closure entry point for cross-module dynamic dispatch via call_ref.
#[inline(never)]
pub fn insertion_sort_dyn(arr: &mut [Record], cmp: &mut dyn FnMut(&Record, &Record) -> i32) {
    let mut i = 1;
    while i < arr.len() {
        let key_rec = arr[i];
        let mut j = i;
        while j > 0 && cmp(&arr[j - 1], &key_rec) > 0 {
            arr[j] = arr[j - 1];
            j -= 1;
        }
        arr[j] = key_rec;
        i += 1;
    }
}
