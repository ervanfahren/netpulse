import Darwin
import Foundation
import SystemConfiguration

/// The interface that carries the default route.
public struct ActiveNetwork: Equatable, Sendable {
    public enum Kind: Sendable { case wifi, wired, vpn }

    public let interface: String
    public let name: String
    public let kind: Kind
    public let address: String?

    public static func read() -> ActiveNetwork? {
        guard let store = SCDynamicStoreCreate(nil, "Netpulse" as CFString, nil, nil) else { return nil }
        let primary = ["IPv4", "IPv6"].lazy.compactMap { family -> String? in
            let value = SCDynamicStoreCopyValue(store, "State:/Network/Global/\(family)" as CFString)
            return (value as? [String: Any])?["PrimaryInterface"] as? String
        }.first
        guard let primary else { return nil }

        let address = address(of: primary)
        if primary.hasPrefix("utun") || primary.hasPrefix("ppp") || primary.hasPrefix("ipsec") {
            return ActiveNetwork(interface: primary, name: "VPN", kind: .vpn, address: address)
        }
        let all = SCNetworkInterfaceCopyAll() as? [SCNetworkInterface] ?? []
        let match = all.first { SCNetworkInterfaceGetBSDName($0) as String? == primary }
        let name = match.flatMap { SCNetworkInterfaceGetLocalizedDisplayName($0) as String? }
        let type = match.flatMap { SCNetworkInterfaceGetInterfaceType($0) }
        let wifi = type == kSCNetworkInterfaceTypeIEEE80211
        return ActiveNetwork(interface: primary, name: name ?? primary, kind: wifi ? .wifi : .wired, address: address)
    }

    private static func address(of interface: String) -> String? {
        var list: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&list) == 0 else { return nil }
        defer { freeifaddrs(list) }
        for item in sequence(first: list, next: { $0?.pointee.ifa_next }) {
            guard let entry = item?.pointee, let socket = entry.ifa_addr,
                  socket.pointee.sa_family == UInt8(AF_INET),
                  String(cString: entry.ifa_name) == interface else { continue }
            var host = [CChar](repeating: 0, count: Int(NI_MAXHOST))
            guard getnameinfo(socket, socklen_t(socket.pointee.sa_len), &host, socklen_t(host.count),
                              nil, 0, NI_NUMERICHOST) == 0 else { continue }
            return String(decoding: host.prefix { $0 != 0 }.map(UInt8.init(bitPattern:)), as: UTF8.self)
        }
        return nil
    }
}
