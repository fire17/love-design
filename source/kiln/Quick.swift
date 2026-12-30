import Foundation
import AppKit

private func color(_ n: Int) -> NSColor {
    NSColor(srgbRed: CGFloat(n >> 16) / 255, green: CGFloat(n >> 8 & 255) / 255,
            blue: CGFloat(n & 255) / 255, alpha: 1)
}

private final class SlotButton: NSButton {
    override func draw(_ dirtyRect: NSRect) {
        if isHighlighted {
            NSColor.black.withAlphaComponent(0.08).setFill()
            NSBezierPath(roundedRect: bounds, xRadius: 10, yRadius: 10).fill()
        }
        if window?.firstResponder === self {
            NSColor.keyboardFocusIndicatorColor.setStroke()
            let ring = NSBezierPath(roundedRect: bounds.insetBy(dx: 3, dy: 3), xRadius: 8, yRadius: 8)
            ring.lineWidth = 2
            ring.stroke()
        }
    }
}

final class StudyB: NSView {
    override var isFlipped: Bool { true }
    private let slots = [("Kiln 01", "2:30 PM", "96 L"), ("Kiln 02", "10:00 AM", "72 L"),
                         ("Kiln 03", "11:30 AM", "120 L")]
    private let ink = color(0x202F2B), green = color(0x14614F), clay = color(0xAA4726)
    private let muted = color(0x626A63), line = color(0xDCDDD3)
    private var buttons = [SlotButton]()
    private var selected: Int?
    private var held = false

    override init(frame: NSRect) {
        super.init(frame: frame)
        setup()
    }
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }
    private func setup() {
        appearance = NSAppearance(named: .aqua)
        for (i, id) in ["kiln0","kiln1","kiln2","hold","undo"].enumerated() {
            let b = SlotButton(frame: .zero)
            b.identifier = NSUserInterfaceItemIdentifier(id)
            b.isBordered = false
            b.tag = i
            b.target = self
            b.action = #selector(choose(_:))
            b.setButtonType(.momentaryChange)
            if i == 3 { b.keyEquivalent = "\r" }
            if i == 4 { b.keyEquivalent = "z"; b.keyEquivalentModifierMask = .command }
            addSubview(b)
            buttons.append(b)
        }
        refresh()
    }
    override func layout() {
        super.layout()
        for (i,b) in buttons.enumerated() {
            b.frame = i < 3 ? NSRect(x: 24, y: 102 + 70 * CGFloat(i), width: bounds.width - 48, height: 62)
                : NSRect(x: bounds.width - 166, y: 351, width: 142, height: 48)
        }
    }
    @objc private func choose(_ b: NSButton) {
        guard b.isEnabled, !b.isHidden else { return }
        if b.tag < 3 { selected = b.tag }
        else { held = b.tag == 3 }
        refresh()
        if b.tag >= 3 { window?.makeFirstResponder(buttons[held ? 4 : 3]) }
    }
    private func status(_ i: Int) -> String {
        i == 0 ? "Cooling" : held && selected == i ? "Held" : "Ready"
    }
    private func refresh() {
        for (i,s) in slots.enumerated() {
            let b = buttons[i]
            b.isEnabled = i > 0 && !held
            b.title = "\(s.0), \(status(i)), opens \(s.1), \(s.2)" + (selected == i ? ", selected" : "")
            b.setAccessibilityLabel(b.title)
        }
        buttons[3].title = "Hold slot"
        buttons[3].isEnabled = selected != nil && !held
        buttons[3].isHidden = held
        buttons[4].title = "Undo"
        buttons[4].isHidden = !held
        buttons[4].isEnabled = held
        needsDisplay = true
    }
    private func label(_ s: String, _ x: CGFloat, _ y: CGFloat, _ size: CGFloat,
                       _ weight: NSFont.Weight, _ c: NSColor, center: Bool = false) {
        let a = NSAttributedString(string: s, attributes: [.font: NSFont.systemFont(ofSize: size, weight: weight),
                                                         .foregroundColor: c])
        a.draw(at: NSPoint(x: x - (center ? a.size().width / 2 : 0), y: y - a.size().height / 2))
    }
    private func box(_ r: NSRect, _ radius: CGFloat, _ fill: NSColor, _ border: NSColor? = nil, _ width: CGFloat = 1) {
        let p = NSBezierPath(roundedRect: r, xRadius: radius, yRadius: radius)
        fill.setFill()
        p.fill()
        if let c = border { c.setStroke(); p.lineWidth = width; p.stroke() }
    }
    private func kiln(_ y: CGFloat, hot: Bool) {
        let c = hot ? clay : green
        box(NSRect(x: 40, y: y-11, width: 29, height: 25), 6, c)
        box(NSRect(x: 45, y: y-6, width: 19, height: 15), 4, hot ? color(0xFFB270) : color(0xD3EBDA))
        for x in [45, 59] {
            box(NSRect(x: x, y: Int(y)+12, width: 5, height: 5), 1, c)
        }
        if hot {
            for x in [47,54,61] {
                let p = NSBezierPath()
                p.move(to: NSPoint(x: CGFloat(x), y: y-14))
                p.curve(to: NSPoint(x: CGFloat(x), y: y-22),
                        controlPoint1: NSPoint(x: CGFloat(x)+4, y: y-17),
                        controlPoint2: NSPoint(x: CGFloat(x)-4, y: y-19))
                c.setStroke(); p.lineWidth = 1.7; p.stroke()
            }
        } else { label("✓", 54, y+1, 13, .bold, c, center: true) }
    }
    override func draw(_ dirtyRect: NSRect) {
        let w = bounds.width
        color(0xF7F6EF).setFill()
        bounds.fill()
        label("Kiln", 24, 36, 33, .bold, ink)
        label("Today", w-179, 39, 15, .medium, muted)
        box(NSRect(x: w-121, y: 25, width: 97, height: 28), 14, color(0xDDEBDE))
        label(held ? "1 available" : "2 available", w-72, 39, 13, .semibold, green, center: true)
        for (name,x) in [("KILN",40),("STATUS",184),("OPENS",292),("VOLUME",411)] {
            label(name, CGFloat(x), 84, 11, .bold, muted)
        }
        for (i,s) in slots.enumerated() {
            let r = buttons[i].frame
            let y = r.midY
            let on = i == selected
            box(r, 11, on ? color(0xE6F2E9) : .white, on ? green : line, on ? 2 : 1)
            kiln(y, hot: i == 0)
            label(s.0, 82, y, 17, .semibold, ink)
            label(status(i), 184, y, 15, .semibold, i == 0 ? clay : green)
            label(s.1, 292, y, 15, .medium, ink)
            label(s.2, 411, y, 15, .medium, ink)
            if i > 0 {
                box(NSRect(x: w-60, y: y-10, width: 20, height: 20), 10, on ? green : .white,
                    on ? green : color(0x949F96), 1.5)
                if on { label("✓", w-50, y, 14, .bold, .white, center: true) }
            }
        }
        box(NSRect(x: 24, y: 327, width: w-48, height: 1), 0, line)
        let title = selected.map { slots[$0].0 + (held ? " held" : " selected") + " · " + slots[$0].1 } ?? "Choose a ready kiln"
        label(title, 24, 363, 17, .semibold, held ? green : ink)
        label(held ? "Your hold lasts until you undo or quit." : "Holds apply only on this Mac for this session.",
              24, 388, 13, .regular, muted)
        let b = buttons[held ? 4 : 3]
        box(b.frame, 10, b.isEnabled ? green : line)
        label(b.title, b.frame.midX, b.frame.midY, 16, .semibold, b.isEnabled ? .white : muted, center: true)
    }
}
