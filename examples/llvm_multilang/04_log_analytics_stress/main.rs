#![no_std]
extern crate alloc;
use alloc::vec;
use alloc::vec::Vec;

#[repr(C)]
#[derive(Clone, Copy)]
struct LogRecord {
    ts: u32,
    status: u32,
    latency_us: u32,
    bytes: u32,
    path_ptr: *const u8,
    path_len: usize,
}

#[repr(C)]
#[derive(Clone, Copy)]
struct AnalyticsSummary {
    total_records: u32,
    api_records: u32,
    error_records: u32,
    p95_latency_us: u32,
    total_bytes: u64,
    path_hash: u32,
}

#[link(wasm_import_module = "host")]
extern "C" {
    fn trace_i32(label_ptr: *const u8, label_len: u32, val: i32);
    fn trace_i64(label_ptr: *const u8, label_len: u32, val: i64);
    fn trace_handle(label_ptr: *const u8, label_len: u32, ptr: *const u8);
    fn trace_mem_stats(label_ptr: *const u8, label_len: u32);
}

#[link(wasm_import_module = "codec")]
extern "C" {
    fn rle_compress(src: *const u8, src_len: usize, dst: *mut u8, dst_cap: usize) -> usize;
    fn rle_decompress(src: *const u8, src_len: usize, dst: *mut u8, dst_cap: usize) -> usize;
    fn fnv1a_32(data: *const u8, len: usize) -> u32;
}

#[link(wasm_import_module = "parser")]
extern "C" {
    fn parse_logs(buf: *const u8, len: usize, out: *mut LogRecord, max_out: usize) -> usize;
}

#[link(wasm_import_module = "analytics")]
extern "C" {
    fn analyze_logs(records: *const LogRecord, count: usize, out: *mut AnalyticsSummary);
}

fn write_bytes(buf: &mut [u8], pos: &mut usize, src: &[u8]) {
    let end = *pos + src.len();
    buf[*pos..end].copy_from_slice(src);
    *pos = end;
}

fn write_u32(buf: &mut [u8], pos: &mut usize, mut v: u32) {
    let mut digits = [0u8; 10];
    let mut n = 0usize;
    if v == 0 {
        buf[*pos] = b'0';
        *pos += 1;
        return;
    }
    while v > 0 {
        digits[n] = b'0' + (v % 10) as u8;
        v /= 10;
        n += 1;
    }
    while n > 0 {
        n -= 1;
        buf[*pos] = digits[n];
        *pos += 1;
    }
}

fn generate_logs(n_lines: u32) -> (Vec<u8>, usize) {
    let paths: [&[u8]; 4] = [
        b"/api/orders",
        b"/api/users",
        b"/health",
        b"/static/app.js",
    ];
    let statuses: [u32; 5] = [200, 200, 200, 404, 503];
    let mut buf = vec![0u8; (n_lines as usize) * 80];
    let mut pos = 0usize;
    for i in 0..n_lines {
        let ts = 1700000000u32 + i * 7;
        let status = statuses[(i as usize) % statuses.len()];
        let lat = 120u32 + ((i * 73 + 19) % 4000);
        let bytes = 256u32 + ((i * 131) % 8192);
        let path = paths[(i as usize) % paths.len()];

        write_bytes(&mut buf, &mut pos, b"ts=");
        write_u32(&mut buf, &mut pos, ts);
        write_bytes(&mut buf, &mut pos, b" status=");
        write_u32(&mut buf, &mut pos, status);
        write_bytes(&mut buf, &mut pos, b" lat=");
        write_u32(&mut buf, &mut pos, lat);
        write_bytes(&mut buf, &mut pos, b" bytes=");
        write_u32(&mut buf, &mut pos, bytes);
        write_bytes(&mut buf, &mut pos, b" path=");
        write_bytes(&mut buf, &mut pos, path);
        buf[pos] = b'\n';
        pos += 1;
    }
    (buf, pos)
}

fn tr_i32(lbl: &str, v: i32) {
    unsafe { trace_i32(lbl.as_ptr(), lbl.len() as u32, v); }
}
fn tr_i64(lbl: &str, v: i64) {
    unsafe { trace_i64(lbl.as_ptr(), lbl.len() as u32, v); }
}
fn tr_handle(lbl: &str, p: *const u8) {
    unsafe { trace_handle(lbl.as_ptr(), lbl.len() as u32, p); }
}
fn tr_mem(lbl: &str) {
    unsafe { trace_mem_stats(lbl.as_ptr(), lbl.len() as u32); }
}

#[no_mangle]
pub extern "C" fn run_pipeline(n_lines: u32) -> i32 {
    tr_mem("mem.before");
    let ret = {
        let (raw, raw_len) = generate_logs(n_lines);
        let orig_hash = unsafe { fnv1a_32(raw.as_ptr(), raw_len) };

        // 1. Compress via C codec module
        let mut comp = vec![0u8; raw_len * 2 + 16];
        let comp_len = unsafe { rle_compress(raw.as_ptr(), raw_len, comp.as_mut_ptr(), comp.len()) };

        // 2. Decompress via C codec module into a fresh Rust Vec<u8>
        let mut decomp = vec![0u8; raw_len];
        let decomp_len = unsafe { rle_decompress(comp.as_ptr(), comp_len, decomp.as_mut_ptr(), decomp.len()) };
        let decomp_hash = unsafe { fnv1a_32(decomp.as_ptr(), decomp_len) };

        tr_i32("raw.len", raw_len as i32);
        tr_i32("comp.len", comp_len as i32);
        tr_i32("roundtrip.ok", if decomp_len == raw_len && decomp_hash == orig_hash { 1 } else { 0 });

        // 3. Zero-copy parse via C parser module (LogRecord::path_ptr borrows `decomp`'s handle!)
        let empty = LogRecord {
            ts: 0, status: 0, latency_us: 0, bytes: 0,
            path_ptr: core::ptr::null(), path_len: 0,
        };
        let mut records = vec![empty; n_lines as usize];
        let n_parsed = unsafe { parse_logs(decomp.as_ptr(), decomp_len, records.as_mut_ptr(), records.len()) };

        // Prove zero-copy: records[0].path_ptr shares exact handle with decomp
        tr_handle("decomp.buf", decomp.as_ptr());
        tr_handle("rec0.path", records[0].path_ptr);

        // 4. Analyze via Rust analytics module (calls C fnv1a_32 + sorts latencies)
        let mut summary = AnalyticsSummary {
            total_records: 0, api_records: 0, error_records: 0,
            p95_latency_us: 0, total_bytes: 0, path_hash: 0,
        };
        unsafe { analyze_logs(records.as_ptr(), n_parsed, &mut summary); }

        tr_i32("summary.total", summary.total_records as i32);
        tr_i32("summary.api", summary.api_records as i32);
        tr_i32("summary.errors", summary.error_records as i32);
        tr_i32("summary.p95_us", summary.p95_latency_us as i32);
        tr_i64("summary.bytes", summary.total_bytes as i64);
        tr_i32("summary.path_hash", summary.path_hash as i32);

        (summary.total_records as i32) + (summary.api_records as i32) + (summary.error_records as i32)
    };
    tr_mem("mem.after");
    ret
}

#[no_mangle]
pub extern "C" fn main() -> i32 {
    run_pipeline(128)
}
