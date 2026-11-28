#include <stddef.h>
#include <stdint.h>

extern void trace_handle(const uint8_t* label_ptr, uint32_t label_len, const void* ptr)
    __attribute__((import_module("host")));
extern void trace_i32(const uint8_t* label_ptr, uint32_t label_len, int32_t val)
    __attribute__((import_module("host")));

void scale_slice(int32_t* ptr, size_t len, int32_t factor) {
    static const uint8_t lbl[] = "c.scale_slice.ptr";
    trace_handle(lbl, sizeof(lbl) - 1, ptr);
    for (size_t i = 0; i < len; ++i) {
        ptr[i] *= factor;
    }
}

int32_t dot_product(const int32_t* a, const int32_t* b, size_t len) {
    int32_t sum = 0;
    for (size_t i = 0; i < len; ++i) {
        sum += a[i] * b[i];
    }
    static const uint8_t lbl[] = "c.dot_product";
    trace_i32(lbl, sizeof(lbl) - 1, sum);
    return sum;
}
