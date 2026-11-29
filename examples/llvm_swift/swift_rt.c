#include <stdint.h>
#include <stddef.h>

extern void* malloc(size_t size);
extern void free(void* ptr);

typedef struct HeapMetadata {
    struct HeapMetadata* superclass;
    void (*destroy)(void*);
} HeapMetadata;

typedef struct HeapObject {
    HeapMetadata* metadata;
    int64_t refcount;
} HeapObject;

#define IMMORTAL_MASK INT64_C(0x7FFFFFFFFFFFFFFF)

static inline int is_heap_ptr(const void* obj) {
    return obj != NULL && ((int64_t)(uintptr_t)obj) > -1;
}

void* swift_allocObject(HeapMetadata* metadata, size_t requiredSize, size_t requiredAlignMask) {
    (void)requiredAlignMask;
    HeapObject* obj = (HeapObject*)malloc(requiredSize);
    obj->metadata = metadata;
    obj->refcount = 1;
    return obj;
}

void* swift_initStackObject(HeapMetadata* metadata, void* object) {
    HeapObject* obj = (HeapObject*)object;
    obj->metadata = metadata;
    obj->refcount = INT64_C(-9223372036854775807); // high bit set (stack-allocated), count = 1
    return object;
}

void* swift_initStaticObject(HeapMetadata* metadata, void* object) {
    HeapObject* obj = (HeapObject*)object;
    obj->metadata = metadata;
    obj->refcount = -1; // immortal
    return object;
}

void* swift_retain(void* object) {
    if (!is_heap_ptr(object)) return object;
    HeapObject* obj = (HeapObject*)object;
    if ((obj->refcount & IMMORTAL_MASK) == IMMORTAL_MASK) return object;
    obj->refcount += 1;
    return object;
}

void* swift_retain_n(void* object, uint32_t n) {
    if (!is_heap_ptr(object)) return object;
    HeapObject* obj = (HeapObject*)object;
    if ((obj->refcount & IMMORTAL_MASK) == IMMORTAL_MASK) return object;
    obj->refcount += (int64_t)n;
    return object;
}

void swift_release_n(void* object, uint32_t n) {
    if (!is_heap_ptr(object)) return;
    HeapObject* obj = (HeapObject*)object;
    int64_t old = obj->refcount;
    if ((old & IMMORTAL_MASK) == IMMORTAL_MASK) return;
    int64_t next = old - (int64_t)n;
    obj->refcount = next;
    if ((next & IMMORTAL_MASK) == 0) {
        obj->refcount = old | IMMORTAL_MASK;
        obj->metadata->destroy(object);
    }
}

void swift_release(void* object) {
    swift_release_n(object, 1);
}

void swift_deallocObject(void* object, size_t allocatedSize, size_t allocatedAlignMask) {
    (void)allocatedSize;
    (void)allocatedAlignMask;
    free(object);
}

void swift_deallocClassInstance(void* object, size_t allocatedSize, size_t allocatedAlignMask) {
    (void)allocatedSize;
    (void)allocatedAlignMask;
    HeapObject* obj = (HeapObject*)object;
    if (obj->refcount >= 0) {
        free(object);
    }
}

uint8_t swift_isUniquelyReferenced_nonNull_native(const void* object) {
    const HeapObject* obj = (const HeapObject*)object;
    return obj->refcount == 1 ? 1 : 0;
}

uint8_t swift_isUniquelyReferenced_native(const void* object) {
    if (!is_heap_ptr(object)) return 0;
    const HeapObject* obj = (const HeapObject*)object;
    return obj->refcount == 1 ? 1 : 0;
}

int64_t swift_retainCount(const void* object) {
    if (!is_heap_ptr(object)) return 0;
    const HeapObject* obj = (const HeapObject*)object;
    return obj->refcount & IMMORTAL_MASK;
}

void* swift_dynamicCastClass(const void* object, const HeapMetadata* targetType) {
    if (!object) return NULL;
    const HeapObject* obj = (const HeapObject*)object;
    const HeapMetadata* meta = obj->metadata;
    while (meta) {
        if (meta == targetType) return (void*)object;
        meta = meta->superclass;
    }
    return NULL;
}

void* swift_slowAlloc(size_t bytes, size_t alignMask) {
    (void)alignMask;
    return malloc(bytes);
}

void swift_slowDealloc(void* ptr, size_t bytes, size_t alignMask) {
    (void)bytes;
    (void)alignMask;
    free(ptr);
}

void swift_once(int64_t* predicate, void (*fn)(void*), void* context) {
    if (*predicate < 0) return;
    *predicate = 1;
    fn(context);
    *predicate = -1;
}

void swift_beginAccess(void* pointer, void* buffer, size_t flags, void* pc) {
    (void)pointer; (void)buffer; (void)flags; (void)pc;
}

void swift_endAccess(void* buffer) {
    (void)buffer;
}

void swift_setDeallocating(void* object) {
    (void)object;
}
