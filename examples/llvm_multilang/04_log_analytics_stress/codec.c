#include <stddef.h>
#include <stdint.h>

// PackBits-style byte RLE codec:
//   header b in [0..127]   => literal run of (b + 1) bytes
//   header b in [128..255] => repeat run of (b - 128 + 3) copies of next byte
size_t rle_compress(const uint8_t* src, size_t src_len, uint8_t* dst, size_t dst_cap) {
    size_t i = 0;
    size_t o = 0;
    while (i < src_len) {
        // Check for repeat run of length >= 3
        size_t run = 1;
        while (i + run < src_len && run < 130 && src[i + run] == src[i]) {
            ++run;
        }
        if (run >= 3) {
            if (o + 2 > dst_cap) return 0;
            dst[o++] = (uint8_t)(128 + (run - 3));
            dst[o++] = src[i];
            i += run;
        } else {
            size_t lit_start = i;
            size_t lit_len = 0;
            while (i < src_len && lit_len < 128) {
                if (i + 2 < src_len && src[i] == src[i + 1] && src[i] == src[i + 2]) {
                    break;
                }
                ++i;
                ++lit_len;
            }
            if (o + 1 + lit_len > dst_cap) return 0;
            dst[o++] = (uint8_t)(lit_len - 1);
            for (size_t k = 0; k < lit_len; ++k) {
                dst[o++] = src[lit_start + k];
            }
        }
    }
    return o;
}

size_t rle_decompress(const uint8_t* src, size_t src_len, uint8_t* dst, size_t dst_cap) {
    size_t i = 0;
    size_t o = 0;
    while (i < src_len) {
        uint8_t hdr = src[i++];
        if (hdr < 128) {
            size_t n = (size_t)hdr + 1;
            if (i + n > src_len || o + n > dst_cap) return 0;
            for (size_t k = 0; k < n; ++k) {
                dst[o++] = src[i++];
            }
        } else {
            if (i >= src_len) return 0;
            uint8_t val = src[i++];
            size_t n = (size_t)(hdr - 128) + 3;
            if (o + n > dst_cap) return 0;
            for (size_t k = 0; k < n; ++k) {
                dst[o++] = val;
            }
        }
    }
    return o;
}

uint32_t fnv1a_32(const uint8_t* data, size_t len) {
    uint32_t h = 2166136261u;
    for (size_t i = 0; i < len; ++i) {
        h ^= (uint32_t)data[i];
        h *= 16777619u;
    }
    return h;
}
