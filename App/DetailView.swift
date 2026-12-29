import Charts
import NetpulseCore
import SwiftUI

struct DetailView<Settings: View>: View {
    let meter: Meter
    let network: ActiveNetwork?
    let quit: () -> Void
    @ViewBuilder let settings: Settings

    @Environment(\.colorScheme) private var scheme
    /// Seconds ago under the pointer, on the graph.
    @State private var hovered: Double?

    private var downColor: Color { scheme == .dark ? Color(hex: 0x3987E5) : Color(hex: 0x2A78D6) }
    private var upColor: Color { scheme == .dark ? Color(hex: 0xD95926) : Color(hex: 0xEB6834) }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                speed("Download", "arrow-down-1", downColor, meter.current?.down)
                speed("Upload", "arrow-up-1", upColor, meter.current?.up)
            }
            .padding(16)
            graph.padding(.horizontal, 16).padding(.bottom, 16)
            Divider()
            today.padding(16)
            Divider()
            connection.padding(16)
            Divider()
            footer
        }
        .frame(width: 300)
    }

    private func speed(_ title: String, _ name: String, _ color: Color, _ value: Double?) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                icon(name, size: 12).foregroundStyle(color)
                Text(title).font(.system(size: 11)).foregroundStyle(.secondary)
            }
            Text(value.map(Format.speed) ?? "–").font(.system(size: 20, weight: .semibold)).monospacedDigit()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var graph: some View {
        let now = meter.current?.time ?? Date()
        let points = meter.history.map { (ago: $0.time.timeIntervalSince(now), sample: $0) }
        // The floor keeps idle chatter from filling the whole graph.
        let top = max(meter.history.map { max($0.down, $0.up) }.max() ?? 0, 10_000) * 1.1
        let picked = hovered.flatMap { x in points.min { abs($0.ago - x) < abs($1.ago - x) } }

        return VStack(alignment: .leading, spacing: 6) {
            Text(picked.map { "\(Int(-$0.ago.rounded())) s ago · ↓ \(Format.speed($0.sample.down)) · ↑ \(Format.speed($0.sample.up))" }
                 ?? "Last 60 seconds")
                .font(.system(size: 11)).foregroundStyle(.secondary).monospacedDigit()
            Chart {
                ForEach(points, id: \.sample.time) { point in
                    LineMark(x: .value("Seconds", point.ago), y: .value("Speed", point.sample.down),
                             series: .value("Direction", "Download"))
                        .foregroundStyle(downColor)
                        .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                    LineMark(x: .value("Seconds", point.ago), y: .value("Speed", point.sample.up),
                             series: .value("Direction", "Upload"))
                        .foregroundStyle(upColor)
                        .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                }
                if let picked {
                    RuleMark(x: .value("Seconds", picked.ago)).foregroundStyle(.secondary.opacity(0.5))
                }
            }
            .chartXScale(domain: -Meter.span...0)
            .chartYScale(domain: 0...top)
            .chartXAxis(.hidden)
            .chartYAxis {
                AxisMarks(position: .trailing, values: [0, top / 2, top]) { value in
                    AxisGridLine()
                    AxisValueLabel {
                        Text(Format.speed(value.as(Double.self) ?? 0)).font(.system(size: 9))
                            .frame(width: 48, alignment: .leading)
                    }
                }
            }
            .chartXSelection(value: $hovered)
            .frame(height: 90)
        }
    }

    private var today: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Today").font(.system(size: 12, weight: .semibold))
            row("Downloaded", Format.bytes(meter.today.down))
            row("Uploaded", Format.bytes(meter.today.up))
            Text("Counted while Netpulse is running.").font(.system(size: 11)).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title).foregroundStyle(.secondary)
            Spacer()
            Text(value).monospacedDigit()
        }
        .font(.system(size: 12))
    }

    private var connection: some View {
        HStack(spacing: 10) {
            icon(network.map { $0.kind == .wifi ? "connectivity-1" : "connectivity-13" } ?? "connectivity-2", size: 18)
            VStack(alignment: .leading, spacing: 2) {
                Text(network?.name ?? "Not connected").font(.system(size: 12, weight: .medium))
                if let network {
                    Text([network.interface, network.address].compactMap(\.self).joined(separator: " · "))
                        .font(.system(size: 11)).foregroundStyle(.secondary).textSelection(.enabled)
                }
            }
            Spacer()
        }
    }

    private var footer: some View {
        HStack(spacing: 14) {
            Spacer()
            Menu { settings } label: { icon("setting-18", size: 13) }
                .menuStyle(.button).menuIndicator(.hidden).fixedSize()
                .help("Settings").accessibilityLabel("Settings")
            Button("Quit", action: quit).font(.system(size: 12, weight: .medium))
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    private func icon(_ name: String, size: CGFloat) -> some View {
        Image(name).resizable().renderingMode(.template).frame(width: size, height: size)
    }
}

private extension Color {
    init(hex: UInt32) {
        self.init(.sRGB, red: Double(hex >> 16) / 255, green: Double(hex >> 8 & 255) / 255,
                  blue: Double(hex & 255) / 255)
    }
}
