import AppKit
import NetpulseCore

/// Two stacked lines, download on top. A fixed width keeps the neighbouring items still.
enum StatusImage {
    static func make(down: Double?, up: Double?) -> NSImage {
        let attributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedDigitSystemFont(ofSize: 9, weight: .medium),
            .foregroundColor: NSColor.black,
        ]
        func width(_ text: String) -> CGFloat { ceil((text as NSString).size(withAttributes: attributes).width) }
        let size = NSSize(width: width("↓") + 3 + width("999 MB/s"), height: 22)
        let lines = [("↓", down, 11.0), ("↑", up, 0.0)].map { arrow, speed, y in
            (arrow, speed.map(Format.speed) ?? "–", y)
        }
        let image = NSImage(size: size, flipped: false) { rect in
            for (arrow, text, y) in lines {
                (arrow as NSString).draw(at: NSPoint(x: 0, y: y), withAttributes: attributes)
                (text as NSString).draw(at: NSPoint(x: rect.width - width(text), y: y), withAttributes: attributes)
            }
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = "Download \(lines[0].1), upload \(lines[1].1)"
        return image
    }
}
