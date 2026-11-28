#include <stddef.h>
#include <stdint.h>

extern void trace_i32(const uint8_t* label_ptr, uint32_t label_len, int32_t val)
    __attribute__((import_module("host")));

extern int32_t my_fma(int32_t a, int32_t b, int32_t c)
    __attribute__((import_module("mathlib"), import_name("fma_i32")));

int32_t main(void) {
    static const uint8_t lbl[] = "c.import_attr.fma";
    int32_t r = my_fma(7, 8, 9);
    trace_i32(lbl, sizeof(lbl) - 1, r);
    return r;
}
