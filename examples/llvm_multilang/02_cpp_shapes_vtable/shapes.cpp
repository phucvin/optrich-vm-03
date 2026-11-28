#include <stddef.h>
#include <stdint.h>

extern "C" {
void trace_i32(const uint8_t* label_ptr, uint32_t label_len, int32_t val)
    __attribute__((import_module("host")));
void trace_mem_stats(const uint8_t* label_ptr, uint32_t label_len)
    __attribute__((import_module("host")));
void* malloc(size_t sz);
void free(void* p);
}

struct Shape {
    virtual int32_t area() const = 0;
    virtual int32_t perimeter() const = 0;
    virtual ~Shape() {}
};

struct Rect final : Shape {
    int32_t w;
    int32_t h;
    Rect(int32_t w_, int32_t h_) : w(w_), h(h_) {}
    int32_t area() const override { return w * h; }
    int32_t perimeter() const override { return 2 * (w + h); }
};

struct Square final : Shape {
    int32_t s;
    explicit Square(int32_t s_) : s(s_) {}
    int32_t area() const override { return s * s; }
    int32_t perimeter() const override { return 4 * s; }
};

// Placement new (no <new> header needed in freestanding wasm64)
inline void* operator new(size_t, void* p) noexcept { return p; }

__attribute__((noinline))
static int32_t sum_shapes(const Shape* const* shapes, size_t n) {
    int32_t total = 0;
    for (size_t i = 0; i < n; ++i) {
        total += shapes[i]->area() + shapes[i]->perimeter();
    }
    return total;
}

extern "C" int32_t main() {
    static const uint8_t l_before[] = "mem.before";
    static const uint8_t l_area[]   = "cpp.rect_area";
    static const uint8_t l_total[]  = "cpp.total_score";
    static const uint8_t l_after[]  = "mem.after";

    trace_mem_stats(l_before, sizeof(l_before) - 1);

    Rect* r = new (malloc(sizeof(Rect))) Rect(6, 7);
    Square* sq = new (malloc(sizeof(Square))) Square(5);

    trace_i32(l_area, sizeof(l_area) - 1, r->area());

    const Shape* list[2] = { r, sq };
    int32_t total = sum_shapes(list, 2);
    trace_i32(l_total, sizeof(l_total) - 1, total);

    free(sq);
    free(r);

    trace_mem_stats(l_after, sizeof(l_after) - 1);
    return total;
}
