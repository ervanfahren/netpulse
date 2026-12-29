import Foundation
import Testing
@testable import NetpulseCore

private let start = Date(timeIntervalSince1970: 1_800_000_000)
private var utc: Calendar {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "UTC")!
    return calendar
}

private func meter(at time: Date = start) -> Meter { Meter(now: time, calendar: utc) }
private func en0(_ down: UInt32, _ up: UInt32) -> [String: Counter] { ["en0": Counter(down: down, up: up)] }

@Test func speedAndTotal() {
    var m = meter()
    m.add(en0(1000, 500), at: start)
    #expect(m.current == nil)
    m.add(en0(5000, 1500), at: start + 2)
    #expect(m.current?.down == 2000)
    #expect(m.current?.up == 500)
    #expect(m.today.down == 4000)
}

@Test func counterWraps() {
    var m = meter()
    m.add(en0(UInt32.max - 999, 0), at: start)
    m.add(en0(1000, 0), at: start + 1)
    #expect(m.current?.down == 2000)
}

@Test func resetAndNewInterfaceCountNothing() {
    var m = meter()
    m.add(en0(50_000, 50_000), at: start)
    m.add(["en0": Counter(down: 0, up: 0), "en7": Counter(down: 9_000_000, up: 9)], at: start + 1)
    #expect(m.today.down == 0)
    #expect(m.today.up == 0)
}

@Test func historyKeepsOneMinuteAndRestartsAfterSleep() {
    var m = meter()
    for second in 0...90 { m.add(en0(UInt32(second), 0), at: start + Double(second)) }
    #expect(m.history.count == 61)
    m.add(en0(1000, 0), at: start + 600)
    #expect(m.history.count == 1)
}

@Test func newDayStartsFromZero() {
    let midnight = utc.startOfDay(for: start) + 86_400
    var m = meter(at: midnight - 2)
    m.add(en0(0, 0), at: midnight - 2)
    m.add(en0(100, 0), at: midnight - 1)
    #expect(m.today.down == 100)
    m.add(en0(130, 0), at: midnight)
    #expect(m.today.down == 30)
    var saved = DayTotal(day: utc.startOfDay(for: start))
    saved.down = 7
    #expect(Meter(today: saved, now: start, calendar: utc).today.down == 7)
    #expect(Meter(today: saved, now: start + 86_400, calendar: utc).today.down == 0)
}

@Test func formatting() {
    #expect(Format.speed(0) == "0 KB/s")
    #expect(Format.speed(12_400) == "12 KB/s")
    #expect(Format.speed(999_600) == "1.0 MB/s")
    #expect(Format.speed(120_000_000) == "120 MB/s")
    #expect(Format.bytes(2_340_000_000) == "2.3 GB")
}
