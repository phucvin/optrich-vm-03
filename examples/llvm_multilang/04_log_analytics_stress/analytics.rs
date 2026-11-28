#![no_std]
extern crate alloc;
use alloc::vec::Vec;

#[repr(C)]
#[derive(Clone, Copy)]
pub struct LogRecord {
    pub ts: u32,
    pub status: u32,
    pub latency_us: u32,
    pub bytes: u32,
    pub path_ptr: *const u8,
    pub path_len: usize,
}

#[repr(C)]
#[derive(Clone, Copy)]
pub struct AnalyticsSummary {
    pub total_records: u32,
    pub api_records: u32,
    pub error_records: u32,
    pub p95_latency_us: u32,
    pub total_bytes: u64,
    pub path_hash: u32,
}

#[link(wasm_import_module = "codec")]
extern "C" {
    fn fnv1a_32(data: *const u8, len: usize) -> u32;
}

fn starts_with_api(path: &[u8]) -> bool {
    path.len() >= 5
        && path[0] == b'/'
        && path[1] == b'a'
        && path[2] == b'p'
        && path[3] == b'i'
        && path[4] == b'/'
}

#[no_mangle]
pub extern "C" fn analyze_logs(
    records_ptr: *const LogRecord,
    count: usize,
    out: *mut AnalyticsSummary,
) {
    let records = unsafe { core::slice::from_raw_parts(records_ptr, count) };
    let mut api_count: u32 = 0;
    let mut err_count: u32 = 0;
    let mut total_bytes: u64 = 0;
    let mut path_hash: u32 = 0;
    let mut latencies: Vec<u32> = Vec::with_capacity(count);

    for rec in records {
        total_bytes += rec.bytes as u64;
        if rec.status >= 500 {
            err_count += 1;
        }
        let path = unsafe { core::slice::from_raw_parts(rec.path_ptr, rec.path_len) };
        if starts_with_api(path) {
            api_count += 1;
            latencies.push(rec.latency_us);
            let h = unsafe { fnv1a_32(rec.path_ptr, rec.path_len) };
            path_hash = path_hash.wrapping_mul(31).wrapping_add(h);
        }
    }

    latencies.sort_unstable();
    let p95 = if latencies.is_empty() {
        0
    } else {
        let idx = (latencies.len() * 95) / 100;
        let clamped = if idx >= latencies.len() { latencies.len() - 1 } else { idx };
        latencies[clamped]
    };

    unsafe {
        (*out) = AnalyticsSummary {
            total_records: count as u32,
            api_records: api_count,
            error_records: err_count,
            p95_latency_us: p95,
            total_bytes,
            path_hash,
        };
    }
}
