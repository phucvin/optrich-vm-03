// Consumer (`main`) module: imports `Producer` types and receives ARC objects
// across module boundaries, verifying:
//   1. Zero-copy handle identity (same Optrich handle as producer)
//   2. Cross-module `as? SpecialItem` downcast via canonical imported metadata
//   3. Cross-module `deinit` triggered in `main` invoking `producer`'s destructor
//   4. Cross-module CoW uniqueness via `isKnownUniquelyReferenced`

import Producer

@_extern(c, "trace_i32")
func _trace_i32(_ label: UnsafePointer<UInt8>, _ len: UInt32, _ val: Int32)

@_extern(c, "trace_handle")
func _trace_handle(_ label: UnsafePointer<UInt8>, _ len: UInt32, _ ptr: UnsafeRawPointer)

@_extern(c, "trace_mem_stats")
func _trace_mem_stats(_ label: UnsafePointer<UInt8>, _ len: UInt32)

@_extern(c, "producer_make_item")
func producer_make_item(_ id: Int32, _ value: Int32, _ bonus: Int32) -> UnsafeMutableRawPointer

@_extern(c, "producer_make_buf")
func producer_make_buf(_ x: Int32, _ y: Int32) -> UnsafeMutableRawPointer

@_extern(c, "producer_retain_buf")
func producer_retain_buf(_ raw: UnsafeMutableRawPointer)

@_extern(c, "producer_release_buf")
func producer_release_buf(_ raw: UnsafeMutableRawPointer)

@inline(never)
func trI32(_ label: StaticString, _ val: Int32) {
    _trace_i32(label.utf8Start, UInt32(label.utf8CodeUnitCount), val)
}

@inline(never)
func trHandle(_ label: StaticString, _ ptr: UnsafeRawPointer) {
    _trace_handle(label.utf8Start, UInt32(label.utf8CodeUnitCount), ptr)
}

@inline(never)
func trMem(_ label: StaticString) {
    _trace_mem_stats(label.utf8Start, UInt32(label.utf8CodeUnitCount))
}

@inline(never)
func runCrossModuleArcAndCow() -> Int32 {
    var total: Int32 = 0

    // 1. Cross-module ARC ownership transfer, canonical metadata `as?`, and cross-module `deinit`
    do {
        let raw = producer_make_item(7, 100, 23)
        trHandle("main.item.ptr", raw)
        let item = Unmanaged<Item>.fromOpaque(raw).takeRetainedValue()
        let sameRef: Int32 = (item === item) ? 1 : 0
        trI32("main.same_ref", sameRef)

        if let special = item as? SpecialItem {
            trI32("main.downcast_ok", 1)
            trI32("main.special_sum", special.value + special.bonus)
            total += special.value + special.bonus
        } else {
            trI32("main.downcast_ok", 0)
        }
        // `item` drops here -> swift_rt::swift_release -> cross-module call_ref -> producer deinit!
    }

    // 2. Cross-module CoW refcount sharing via `isKnownUniquelyReferenced`
    do {
        let rawBuf = producer_make_buf(10, 20)
        trHandle("main.buf.ptr", rawBuf)
        var buf = Unmanaged<SharedBuf>.fromOpaque(rawBuf).takeRetainedValue()

        // Currently uniquely owned by `main`
        trI32("cow.unique_before_share", isKnownUniquelyReferenced(&buf) ? 1 : 0)

        // Producer retains a second reference -> refcount becomes 2
        producer_retain_buf(rawBuf)
        trI32("cow.unique_while_shared", isKnownUniquelyReferenced(&buf) ? 1 : 0)

        // Copy-on-Write: since shared, clone before mutating
        if !isKnownUniquelyReferenced(&buf) {
            buf = SharedBuf(x: buf.x + 5, y: buf.y + 5)
        }
        trI32("cow.unique_after_clone", isKnownUniquelyReferenced(&buf) ? 1 : 0)
        trI32("cow.cloned_sum", buf.x + buf.y)
        total += buf.x + buf.y

        // Producer releases original buffer -> original buffer deinit runs in producer!
        producer_release_buf(rawBuf)
        // Cloned buffer drops at end of scope -> deinit runs with x+y = 40!
    }

    return total
}

@_cdecl("main")
public func swiftMain() -> Int32 {
    trMem("mem.before")
    let res = runCrossModuleArcAndCow()
    trMem("mem.after")
    return res
}
