import Darwin

/// Bytes an interface has moved. Without an entitlement macOS reports these modulo 2^32
/// (in 1 KiB steps), so only the wrapped difference between two reads means anything.
public struct Counter: Equatable, Sendable {
    public var down: UInt32
    public var up: UInt32

    public init(down: UInt32, up: UInt32) {
        self.down = down
        self.up = up
    }
}

/// Counters of the physical `en*` interfaces (Wi-Fi, Ethernet, tethering). VPN traffic passes
/// through them too, so adding tunnels would count it twice.
public func readCounters() -> [String: Counter] {
    var mib: [Int32] = [CTL_NET, PF_ROUTE, 0, 0, NET_RT_IFLIST2, 0]
    var length = 0
    guard sysctl(&mib, 6, nil, &length, nil, 0) == 0 else { return [:] }
    var buffer = [UInt8](repeating: 0, count: length)
    guard sysctl(&mib, 6, &buffer, &length, nil, 0) == 0 else { return [:] }

    var result: [String: Counter] = [:]
    buffer.withUnsafeBytes { raw in
        var offset = 0
        while offset + MemoryLayout<if_msghdr>.size <= length {
            let header = raw.loadUnaligned(fromByteOffset: offset, as: if_msghdr.self)
            guard header.ifm_msglen > 0 else { break }
            if Int32(header.ifm_type) == RTM_IFINFO2, offset + MemoryLayout<if_msghdr2>.size <= length {
                let message = raw.loadUnaligned(fromByteOffset: offset, as: if_msghdr2.self)
                var name = [CChar](repeating: 0, count: Int(IF_NAMESIZE))
                if if_indextoname(UInt32(message.ifm_index), &name) != nil {
                    let text = String(decoding: name.prefix { $0 != 0 }.map(UInt8.init(bitPattern:)), as: UTF8.self)
                    if text.hasPrefix("en") {
                        result[text] = Counter(down: UInt32(truncatingIfNeeded: message.ifm_data.ifi_ibytes),
                                               up: UInt32(truncatingIfNeeded: message.ifm_data.ifi_obytes))
                    }
                }
            }
            offset += Int(header.ifm_msglen)
        }
    }
    return result
}
