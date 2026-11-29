#include <stdint.h>
#include <stddef.h>

__attribute__((import_module("host"), import_name("trace_handle")))
extern void trace_handle(const char* label, uint32_t label_len, const void* ptr);

void c_scale_slice(int32_t* ptr, size_t len, int32_t factor) {
    trace_handle("c.slice.ptr", 11, ptr);
    for (size_t i = 0; i < len; ++i) {
        ptr[i] *= factor;
    }
}
