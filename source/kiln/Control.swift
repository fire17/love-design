import Foundation
import AppKit

private func ink(_ hex: Int) -> NSColor {
    NSColor(srgbRed: CGFloat(hex >> 16)/255, green: CGFloat(hex >> 8 & 255)/255,
            blue: CGFloat(hex & 255)/255, alpha: 1)
}
private let dark = 0x302820, muted = 0x726960, clay = 0xA73F20, jade = 0x236554

private func box(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat,
                 _ r: CGFloat, _ color: Int) {
    ink(color).setFill()
    NSBezierPath(roundedRect: NSRect(x:x,y:y,width:w,height:h), xRadius:r,yRadius:r).fill()
}
private func label(_ s: String, _ x: CGFloat, _ y: CGFloat, _ size: CGFloat,
                   _ color: Int = dark, _ weight: NSFont.Weight = .regular, center: Bool = false) {
    let a: [NSAttributedString.Key:Any] = [.font:NSFont.systemFont(ofSize:size, weight:weight),
                                            .foregroundColor:ink(color)]
    let width = center ? (s as NSString).size(withAttributes:a).width : 0
    (s as NSString).draw(at:NSPoint(x:x-width/2,y:y),withAttributes:a)
}

private final class SlotButton: NSButton {
    var paint: () -> Void = {}
    override var isFlipped: Bool { true }
    override func draw(_ dirtyRect: NSRect) {
        paint()
        if isHighlighted {
            NSColor.black.withAlphaComponent(0.07).setFill()
            NSBezierPath(roundedRect:bounds,xRadius:12,yRadius:12).fill()
        }
    }
}

final class StudyA: NSView {
    override var isFlipped: Bool { true }
    private let times = ["3:00 PM","11:30 AM","1:15 PM"]
    private let sizes = [32,48,86]
    private var selected = 1
    private var held = false
    private var controls = [SlotButton]()

    override init(frame: NSRect) {
        super.init(frame:frame)
        appearance = NSAppearance(named:.aqua)
        for i in 0...4 {
            let rect = i < 3 ? NSRect(x:24,y:100+i*77,width:532,height:69)
                             : NSRect(x:399,y:358,width:157,height:46)
            let b = SlotButton(frame:rect)
            b.tag = i
            b.identifier = NSUserInterfaceItemIdentifier(i < 3 ? "kiln\(i)" : i == 3 ? "hold" : "undo")
            b.isBordered = false
            b.setButtonType(.momentaryChange)
            b.title = ""
            b.target = self
            b.action = #selector(choose(_:))
            b.paint = { [weak self] in self?.paint(i) }
            controls.append(b)
            addSubview(b)
        }
        update()
    }
    required init?(coder: NSCoder) { nil }

    @objc private func choose(_ b: SlotButton) {
        if b.tag < 3 {
            guard !held && b.tag > 0 else { return }
            selected = b.tag
        } else {
            held = b.tag == 3
        }
        update()
    }
    private func status(_ i:Int) -> String {
        if i == 0 { return "Cooling" }
        return held && i == selected ? "Held" : "Available"
    }
    private func update() {
        for (i,b) in controls.enumerated() {
            b.isHidden = i == 3 ? held : i == 4 && !held
            b.isEnabled = i >= 3 || (i > 0 && !held)
            b.setAccessibilityLabel(i < 3 ? "Kiln 0\(i+1), \(status(i)), opens \(times[i]), \(sizes[i]) liters" + (i == selected ? ", selected" : "") : i == 3 ? "Hold slot" : "Undo hold")
            b.needsDisplay = true
        }
        needsDisplay = true
    }

    private func kiln(_ i: Int) {
        let w = CGFloat(33+i*4), x = 40-w/2
        let glaze = [0xD5824C,0x82A89D,0xD8AD69][i]
        box(x+4,51,6,5,1,dark)
        box(x+w-10,51,6,5,1,dark)
        box(x,17,w,36,6,dark)
        box(x+1.5,18,w-3,33,5,glaze)
        box(x+3,22,4,25,2,0xFFF2D5)
        box(35,11,10,6,2,dark)
        box(x-1,14,w+2,7,3,dark)
        box(x+1,15.5,w-2,4,2,0xF7E1BF)
        box(x,26,w,1.5,0,0x544639)
        box(x,43,w,1.5,0,0x544639)
        box(34,29,12,12,6,dark)
        box(37,32,6,6,3,i == 0 ? 0xFFAA45 : 0xFFEAC9)
        box(x+w-3,28,7,13,2,dark)
        box(x+w-1,30,3,4,1,0xF7D7AF)
    }
    private func paint(_ i:Int) {
        let accent = held ? jade : clay
        if i >= 3 {
            box(0,0,157,46,12,accent)
            label(i == 3 ? "Hold slot" : "Undo hold",78.5,13,16,0xFFFFFF,.semibold,center:true)
            return
        }
        let chosen = i == selected
        let edge: CGFloat = chosen ? 2 : 1
        box(0,0,532,69,13,chosen ? accent : 0xDDD6CB)
        let paper = chosen ? (held ? 0xE6F2EB : 0xFFF0E5) : i == 0 ? 0xF2EEE6 : 0xFFFEFB
        box(edge,edge,532-2*edge,69-2*edge,13-edge,paper)
        kiln(i)
        label("Kiln 0\(i+1)",78,13,17,dark,.semibold)
        let tone = i == 0 ? 0x984513 : jade
        box(79,42,7,7,4,tone)
        label(status(i),92,37,13,tone,.medium)
        label(times[i],223,24,16,i == 0 ? muted : dark,.medium)
        label("\(sizes[i]) L",373,24,16,i == 0 ? muted : dark,.medium)
        if chosen {
            box(488,23,23,23,12,accent)
            label("✓",499.5,24,16,0xFFFFFF,.bold,center:true)
        } else if i > 0 && !held {
            box(489,24,21,21,11,0xAEA497)
            box(490.5,25.5,18,18,9,paper)
        }
    }

    override func draw(_ dirtyRect: NSRect) {
        ink(0xF9F6EF).setFill()
        bounds.fill()
        for i in 0...2 {
            let x = CGFloat(26 + 10*i), y: CGFloat = i == 1 ? 18 : 26
            box(x,y,7,54-y,4,i == 1 ? clay : 0xD97543)
        }
        label("Kiln",65,12,35,dark,.bold)
        label(held ? "Today  ·  1 available" : "Today  ·  2 available",481,28,15,muted,.medium,center:true)
        label("KILN",43,76,12,muted,.semibold)
        label("OPENS",247,76,12,muted,.semibold)
        label("FREE VOLUME",397,76,12,muted,.semibold)
        box(24,341,532,1,0,0xDDD6CB)
        label(held ? "Slot held for Kiln 0\(selected+1)" : "Kiln 0\(selected+1) selected",27,357,17,held ? jade : dark,.semibold)
        label("Today at \(times[selected])  ·  \(sizes[selected]) L",27,383,14,muted)
    }
}
