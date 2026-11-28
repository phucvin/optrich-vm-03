#include <stddef.h>
#include <stdint.h>

typedef struct {
    uint32_t ts;
    uint32_t status;
    uint32_t latency_us;
    uint32_t bytes;
    const uint8_t* path_ptr;
    size_t path_len;
} LogRecord;

static size_t parse_u32(const uint8_t* buf, size_t len, size_t pos, uint32_t* out) {
    uint32_t v = 0;
    while (pos < len) {
        uint8_t c = buf[pos];
        if (c < '0' || c > '9') break;
        v = v * 10u + (uint32_t)(c - '0');
        ++pos;
    }
    *out = v;
    return pos;
}

// Parses lines of format: "ts=<u32> status=<u32> lat=<u32> bytes=<u32> path=<str>\n"
// Zero-copy: path_ptr points directly into caller's `buf` handle.
size_t parse_logs(const uint8_t* buf, size_t len, LogRecord* out, size_t max_out) {
    size_t pos = 0;
    size_t count = 0;
    while (pos < len && count < max_out) {
        // Skip leading whitespace / empty lines
        while (pos < len && (buf[pos] == ' ' || buf[pos] == '\n' || buf[pos] == '\r')) ++pos;
        if (pos >= len) break;

        LogRecord rec;
        rec.ts = 0;
        rec.status = 0;
        rec.latency_us = 0;
        rec.bytes = 0;
        rec.path_ptr = buf + pos;
        rec.path_len = 0;

        while (pos < len && buf[pos] != '\n') {
            while (pos < len && buf[pos] == ' ') ++pos;
            if (pos >= len || buf[pos] == '\n') break;

            size_t key_start = pos;
            while (pos < len && buf[pos] != '=' && buf[pos] != ' ' && buf[pos] != '\n') ++pos;
            size_t key_len = pos - key_start;
            if (pos < len && buf[pos] == '=') ++pos;

            if (key_len == 2 && buf[key_start] == 't' && buf[key_start + 1] == 's') {
                pos = parse_u32(buf, len, pos, &rec.ts);
            } else if (key_len == 6 && buf[key_start] == 's' && buf[key_start + 1] == 't') {
                pos = parse_u32(buf, len, pos, &rec.status);
            } else if (key_len == 3 && buf[key_start] == 'l' && buf[key_start + 1] == 'a') {
                pos = parse_u32(buf, len, pos, &rec.latency_us);
            } else if (key_len == 5 && buf[key_start] == 'b' && buf[key_start + 1] == 'y') {
                pos = parse_u32(buf, len, pos, &rec.bytes);
            } else if (key_len == 4 && buf[key_start] == 'p' && buf[key_start + 1] == 'a') {
                size_t val_start = pos;
                while (pos < len && buf[pos] != ' ' && buf[pos] != '\n' && buf[pos] != '\r') ++pos;
                rec.path_ptr = buf + val_start;
                rec.path_len = pos - val_start;
            } else {
                while (pos < len && buf[pos] != ' ' && buf[pos] != '\n') ++pos;
            }
        }
        if (pos < len && buf[pos] == '\n') ++pos;
        out[count++] = rec;
    }
    return count;
}
