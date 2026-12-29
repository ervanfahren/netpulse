import Foundation

/// Speed in bytes per second at one moment.
public struct Sample: Equatable, Sendable {
    public let time: Date
    public let down: Double
    public let up: Double
}

/// Bytes moved during one calendar day.
public struct DayTotal: Codable, Equatable, Sendable {
    public var day: Date
    public var down: Double = 0
    public var up: Double = 0

    public init(day: Date) { self.day = day }
}

/// Turns successive counter reads into speeds, a 60 second history and today's total.
public struct Meter: Sendable {
    public static let span: TimeInterval = 60
    /// Above 12 Gbit/s the difference comes from a counter reset, not from traffic.
    static let fastest: Double = 1_500_000_000
    /// A longer pause means the Mac slept, and the graph starts over.
    static let gap: TimeInterval = 5

    public private(set) var history: [Sample] = []
    public private(set) var today: DayTotal
    private var last: (time: Date, counters: [String: Counter])?
    private let calendar: Calendar

    public init(today: DayTotal? = nil, now: Date = Date(), calendar: Calendar = .current) {
        self.calendar = calendar
        self.today = today ?? DayTotal(day: calendar.startOfDay(for: now))
        roll(now)
    }

    public var current: Sample? { history.last }

    public mutating func add(_ counters: [String: Counter], at time: Date) {
        roll(time)
        defer { last = (time, counters) }
        guard let last else { return }
        let elapsed = time.timeIntervalSince(last.time)
        guard elapsed > 0 else { return }

        var down = 0.0, up = 0.0
        // An interface seen for the first time only sets its starting point.
        for (name, new) in counters {
            guard let old = last.counters[name] else { continue }
            let received = Double(new.down &- old.down), sent = Double(new.up &- old.up)
            if received / elapsed <= Self.fastest { down += received }
            if sent / elapsed <= Self.fastest { up += sent }
        }
        today.down += down
        today.up += up
        if elapsed > Self.gap { history = [] }
        history.append(Sample(time: time, down: down / elapsed, up: up / elapsed))
        history.removeAll { time.timeIntervalSince($0.time) > Self.span }
    }

    private mutating func roll(_ time: Date) {
        let day = calendar.startOfDay(for: time)
        if day != today.day { today = DayTotal(day: day) }
    }
}
