import Foundation

/// Decimal units, as Finder and Activity Monitor use.
public enum Format {
    public static func speed(_ bytesPerSecond: Double) -> String { bytes(bytesPerSecond) + "/s" }

    public static func bytes(_ value: Double) -> String {
        var number = max(value, 0) / 1000
        var units = ["KB", "MB", "GB", "TB"][...]
        // 999.5 would print as "1000", so it moves to the next unit.
        while number >= 999.5, units.count > 1 {
            number /= 1000
            units = units.dropFirst()
        }
        let decimals = units.first != "KB" && number < 99.95 ? 1 : 0
        return String(format: "%.\(decimals)f %@", number, units.first!)
    }
}
