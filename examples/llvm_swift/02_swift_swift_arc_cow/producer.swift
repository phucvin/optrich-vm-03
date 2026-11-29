// Producer module: defines ARC classes (Item, SpecialItem, SharedBuf)
// whose instances are handed off zero-copy across module boundaries to `main`.

@_extern(c, "trace_i32")
func _trace_i32(_ label: UnsafePointer<UInt8>, _ len: UInt32, _ val: Int32)

@_extern(c, "trace_handle")
func _trace_handle(_ label: UnsafePointer<UInt8>, _ len: UInt32, _ ptr: UnsafeRawPointer)

@inline(never)
func pTrI32(_ label: StaticString, _ val: Int32) {
    _trace_i32(label.utf8Start, UInt32(label.utf8CodeUnitCount), val)
}

@inline(never)
func pTrHandle(_ label: StaticString, _ ptr: UnsafeRawPointer) {
    _trace_handle(label.utf8Start, UInt32(label.utf8CodeUnitCount), ptr)
}

public class Item {
    public let id: Int32
    public var value: Int32

    public init(id: Int32, value: Int32) {
        self.id = id
        self.value = value
        pTrI32("producer.item.init", id)
    }

    deinit {
        pTrI32("producer.item.deinit", id)
    }
}

public final class SpecialItem: Item {
    public var bonus: Int32

    public init(id: Int32, value: Int32, bonus: Int32) {
        self.bonus = bonus
        super.init(id: id, value: value)
    }

    deinit {
        pTrI32("producer.special.deinit", bonus)
    }
}

public final class SharedBuf {
    public var x: Int32
    public var y: Int32

    public init(x: Int32, y: Int32) {
        self.x = x
        self.y = y
    }

    deinit {
        pTrI32("producer.buf.deinit", x + y)
    }
}

@_cdecl("producer_make_item")
public func producerMakeItem(_ id: Int32, _ value: Int32, _ bonus: Int32) -> UnsafeMutableRawPointer {
    let item: Item = SpecialItem(id: id, value: value, bonus: bonus)
    let raw = Unmanaged.passRetained(item).toOpaque()
    pTrHandle("producer.item.ptr", raw)
    return raw
}

@_cdecl("producer_make_buf")
public func producerMakeBuf(_ x: Int32, _ y: Int32) -> UnsafeMutableRawPointer {
    let buf = SharedBuf(x: x, y: y)
    let raw = Unmanaged.passRetained(buf).toOpaque()
    pTrHandle("producer.buf.ptr", raw)
    return raw
}

@_cdecl("producer_retain_buf")
public func producerRetainBuf(_ raw: UnsafeMutableRawPointer) {
    _ = Unmanaged<SharedBuf>.fromOpaque(raw).retain()
}

@_cdecl("producer_release_buf")
public func producerReleaseBuf(_ raw: UnsafeMutableRawPointer) {
    Unmanaged<SharedBuf>.fromOpaque(raw).release()
}
