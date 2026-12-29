import AppKit
import NetpulseCore
import Observation

@MainActor @Observable
final class Store {
    private(set) var meter: Meter
    private(set) var network: ActiveNetwork?
    @ObservationIgnored private var ticks = 0

    init() {
        let saved = UserDefaults.standard.data(forKey: "today")
            .flatMap { try? JSONDecoder().decode(DayTotal.self, from: $0) }
        meter = Meter(today: saved)
        tick()
        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.tick() }
        }
        // Common modes keep the numbers moving while a menu is open.
        RunLoop.main.add(timer, forMode: .common)
        NotificationCenter.default.addObserver(forName: NSApplication.willTerminateNotification,
                                               object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.save() }
        }
    }

    private func tick() {
        meter.add(readCounters(), at: Date())
        if ticks % 3 == 0 { network = ActiveNetwork.read() }
        ticks += 1
        if ticks % 10 == 0 { save() }
    }

    private func save() {
        UserDefaults.standard.set(try? JSONEncoder().encode(meter.today), forKey: "today")
    }
}
