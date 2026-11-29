@_cdecl("bench_collatz")
public func benchCollatz(_ n: Int32) -> Int32 {
    var total: Int32 = 0
    var i: Int32 = 1
    while i <= n {
        var x: UInt64 = UInt64(i)
        var steps: Int32 = 0
        while x != 1 {
            if (x & 1) == 0 { x >>= 1 }
            else { x = x &* 3 &+ 1 }
            steps &+= 1
        }
        total &+= steps
        i &+= 1
    }
    return total
}

@_cdecl("bench_sieve")
public func benchSieve(_ n: Int32) -> Int32 {
    let nInt = Int(n)
    var isComp = [UInt8](repeating: 0, count: nInt + 1)
    var count: Int32 = 0
    var i = 2
    while i <= nInt {
        if isComp[i] == 0 {
            count &+= 1
            if i &* i <= nInt {
                var j = i &* i
                while j <= nInt {
                    isComp[j] = 1
                    j &+= i
                }
            }
        }
        i &+= 1
    }
    return count
}

@inline(__always)
func siftDown(_ a: inout [Int32], _ start: Int, _ end: Int) {
    var root = start
    while root &* 2 &+ 1 <= end {
        let child = root &* 2 &+ 1
        var swapIdx = root
        if a[swapIdx] < a[child] { swapIdx = child }
        if child &+ 1 <= end && a[swapIdx] < a[child &+ 1] { swapIdx = child &+ 1 }
        if swapIdx == root { return }
        let tmp = a[root]
        a[root] = a[swapIdx]
        a[swapIdx] = tmp
        root = swapIdx
    }
}

@_cdecl("bench_vec_sort")
public func benchVecSort(_ n: Int32) -> Int32 {
    let nInt = Int(n)
    var data: [Int32] = []
    data.reserveCapacity(8)
    var rng: UInt32 = 123456789
    var i = 0
    while i < nInt {
        rng = rng &* 1664525 &+ 1013904223
        data.append(Int32(bitPattern: rng & 0xFFFF))
        i &+= 1
    }
    if nInt >= 2 {
        var start = (nInt - 2) / 2
        while true {
            siftDown(&data, start, nInt - 1)
            if start == 0 { break }
            start &-= 1
        }
        var end = nInt - 1
        while end > 0 {
            let tmp = data[end]
            data[end] = data[0]
            data[0] = tmp
            siftDown(&data, 0, end - 1)
            end &-= 1
        }
    }
    var checksum: UInt32 = 0
    i = 0
    while i < nInt {
        checksum = checksum &* 31 &+ UInt32(bitPattern: data[i])
        i &+= 1
    }
    return Int32(bitPattern: checksum)
}

final class Node {
    var left: Node?
    var right: Node?
    var val: Int32
    init(_ val: Int32, _ left: Node?, _ right: Node?) {
        self.val = val
        self.left = left
        self.right = right
    }
}

func makeTree(_ depth: Int32, _ val: Int32) -> Node {
    if depth > 0 {
        return Node(val, makeTree(depth &- 1, val &* 2), makeTree(depth &- 1, val &* 2 &+ 1))
    }
    return Node(val, nil, nil)
}

func sumTree(_ node: Node?) -> Int32 {
    guard let n = node else { return 0 }
    return n.val &+ sumTree(n.left) &+ sumTree(n.right)
}

@_cdecl("bench_tree")
public func benchTree(_ depth: Int32) -> Int32 {
    let root = makeTree(depth, 1)
    return sumTree(root)
}
