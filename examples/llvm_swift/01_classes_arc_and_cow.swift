// Single-module Embedded Swift example exercising:
//   - ARC classes with deterministic deinit
//   - Monomorphized generics & heap-capturing closures
//   - Typed throws (zero existential boxing)
//   - Copy-on-Write (CoW) Array<Int32> mutation & sharing
//   - Zero leaked heap blocks verified via host::trace_mem_stats

@_extern(c, "trace_i32")
func _trace_i32(_ label: UnsafePointer<UInt8>, _ len: UInt32, _ val: Int32)

@_extern(c, "trace_mem_stats")
func _trace_mem_stats(_ label: UnsafePointer<UInt8>, _ len: UInt32)

@inline(never)
func trI32(_ label: StaticString, _ val: Int32) {
    _trace_i32(label.utf8Start, UInt32(label.utf8CodeUnitCount), val)
}

@inline(never)
func trMem(_ label: StaticString) {
    _trace_mem_stats(label.utf8Start, UInt32(label.utf8CodeUnitCount))
}

enum CalcError: Error {
    case divisionByZero
    case negativeInput(Int32)
}

@inline(never)
func checkedDiv(_ a: Int32, _ b: Int32) throws(CalcError) -> Int32 {
    if b == 0 { throw .divisionByZero }
    if a < 0 { throw .negativeInput(a) }
    return a / b
}

final class Resource {
    let id: Int32
    var value: Int32

    init(id: Int32, value: Int32) {
        self.id = id
        self.value = value
        trI32("res.init", id)
    }

    deinit {
        trI32("res.deinit", id)
    }
}

@inline(never)
func sumMapped<T>(_ items: [T], _ f: (T) -> Int32) -> Int32 {
    var acc: Int32 = 0
    for item in items {
        acc += f(item)
    }
    return acc
}

@inline(never)
func runWorkload() -> Int32 {
    var total: Int32 = 0

    // 1. Deterministic ARC class lifecycle & deinit
    do {
        let r1 = Resource(id: 1, value: 100)
        let r2 = Resource(id: 2, value: 250)
        total += r1.value + r2.value
    }

    // 2. Copy-on-Write Array semantics
    let a: [Int32] = [10, 20, 30]
    var b = a            // shares backing storage (refcount == 2)
    b.append(40)         // triggers CoW copy; `a` remains untouched
    b[0] = 99

    trI32("cow.a0", a[0])
    trI32("cow.a_len", Int32(a.count))
    trI32("cow.b0", b[0])
    trI32("cow.b_len", Int32(b.count))

    // 3. Monomorphized generics + capturing closure
    let bias: Int32 = 5
    let mappedA = sumMapped(a) { x in x + bias }
    let mappedB = sumMapped(b) { x in x * 2 }
    trI32("gen.mapped_a", mappedA)
    trI32("gen.mapped_b", mappedB)
    total += mappedA + mappedB

    // 4. Typed throws (zero existential boxing)
    do {
        let q = try checkedDiv(84, 2)
        trI32("throws.ok", q)
        total += q
    } catch {
        trI32("throws.unexpected", -1)
    }

    do {
        _ = try checkedDiv(10, 0)
    } catch let err {
        switch err {
        case .divisionByZero:
            trI32("throws.div0", 1)
            total += 1
        case .negativeInput(let v):
            trI32("throws.neg", v)
        }
    }

    return total
}

@_cdecl("main")
public func swiftMain() -> Int32 {
    trMem("mem.before")
    let res = runWorkload()
    trMem("mem.after")
    return res
}
