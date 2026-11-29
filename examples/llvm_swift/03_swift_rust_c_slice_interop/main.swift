// Embedded Swift <-> C <-> Rust zero-copy slice interop:
// Swift owns a CoW Array<Int32> backing buffer and passes its pointer directly
// to C (`c_scale_slice`) and Rust (`rust_sum_and_bias`) with zero copying.

@_extern(c, "trace_i32")
func _trace_i32(_ label: UnsafePointer<UInt8>, _ len: UInt32, _ val: Int32)

@_extern(c, "trace_handle")
func _trace_handle(_ label: UnsafePointer<UInt8>, _ len: UInt32, _ ptr: UnsafeRawPointer)

@_extern(c, "trace_mem_stats")
func _trace_mem_stats(_ label: UnsafePointer<UInt8>, _ len: UInt32)

@_extern(c, "c_scale_slice")
func c_scale_slice(_ ptr: UnsafeMutablePointer<Int32>, _ len: Int, _ factor: Int32)

@_extern(c, "rust_sum_and_bias")
func rust_sum_and_bias(_ ptr: UnsafeMutablePointer<Int32>, _ len: Int, _ bias: Int32) -> Int32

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
func runInterop() -> Int32 {
    var arr: [Int32] = [10, 20, 30, 40, 50]
    let sum: Int32 = arr.withUnsafeMutableBufferPointer { buf in
        guard let base = buf.baseAddress else { return 0 }
        trHandle("swift.slice.ptr", base)
        // Zero-copy call into C: [10,20,30,40,50] * 3 -> [30,60,90,120,150]
        c_scale_slice(base, buf.count, 3)
        // Zero-copy call into Rust: +5 each -> [35,65,95,125,155], sum = 475
        return rust_sum_and_bias(base, buf.count, 5)
    }
    trI32("swift.first", arr[0])
    trI32("swift.last", arr[4])
    trI32("swift.sum", sum)
    return sum
}

@_cdecl("main")
public func swiftMain() -> Int32 {
    trMem("mem.before")
    let res = runInterop()
    trMem("mem.after")
    return res
}
