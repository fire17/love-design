import AppKit
import Foundation

private typealias P = NSPoint
private typealias R = NSRect
private typealias C = NSColor
private typealias F = CGFloat

private func ink(_ h:Int, _ a:F = 1) -> C {
    C(srgbRed:F(h>>16)/255, green:F((h>>8)&255)/255, blue:F(h&255)/255, alpha:a)
}
private let pearl = ink(0xfff9f0), honey = ink(0xffd4a1), night = ink(0x0a0c1d)
private func box(_ r:R,_ radius:F,_ fill:C,_ edge:C? = nil) {
    let b = NSBezierPath(roundedRect:r, xRadius:radius,yRadius:radius)
    fill.setFill(); b.fill()
    if let edge { edge.setStroke(); b.lineWidth = 1; b.stroke() }
}
private func dot(_ p:P,_ r:F,_ c:C) {
    c.setFill()
    NSBezierPath(ovalIn:R(x:p.x-r,y:p.y-r,width:r*2,height:r*2)).fill()
}
private func trace(_ pts:[P],_ c:C,_ w:F = 0) {
    let b = NSBezierPath(); b.move(to:pts[0])
    for p in pts.dropFirst() { b.line(to:p) }
    if w == 0 { b.close(); c.setFill(); b.fill() }
    else { c.setStroke(); b.lineWidth = w; b.lineCapStyle = .round; b.stroke() }
}
private func light(_ p:P,_ r:F,_ c:C) {
    NSGradient(starting:c,ending:c.withAlphaComponent(0))!.draw(fromCenter:p,radius:0,toCenter:p,radius:r,options:[])
}
private func label(_ s:String,_ x:F,_ y:F,_ size:F,_ color:C = pearl,_ weight:NSFont.Weight = .regular,_ spacing:F = 0,_ serif:Bool = false,_ centered:Bool = false) {
    let font = serif ? NSFont(name:"Baskerville",size:size) ?? NSFont.systemFont(ofSize:size) : NSFont.systemFont(ofSize:size,weight:weight)
    let a = NSAttributedString(string:s,attributes:[.font:font,.foregroundColor:color,.kern:spacing])
    a.draw(at:P(x: centered ? x-a.size().width/2 : x,y:y-a.size().height/2))
}
private func icon(_ name:String,_ x:F,_ y:F,_ size:F,_ color:C) {
    guard let im = NSImage(systemSymbolName:name,accessibilityDescription:nil)?.withSymbolConfiguration(.init(pointSize:size,weight:.medium))?.withSymbolConfiguration(.init(hierarchicalColor:color)) else {return}
    im.draw(in:R(x:x-im.size.width/2,y:y-im.size.height/2,width:im.size.width,height:im.size.height),from:.zero,operation:.sourceOver,fraction:1,respectFlipped:true,hints:nil)
}
private func gleam(_ x:F,_ y:F,_ r:F,_ c:C) {
    let d = r*0.16
    trace([P(x:x-r*0.75,y:y),P(x:x-d,y:y-d),P(x:x,y:y-r),P(x:x+d,y:y-d),P(x:x+r*0.75,y:y),P(x:x+d,y:y+d),P(x:x,y:y+r),P(x:x-d,y:y+d)],c)
}
private struct Field {
    var state:UInt64
    mutating func next() -> F {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return F(state>>32)/4294967296
    }
}
private struct Scene {
    let name:String, time:String, direction:String, bearing:String, myth:String
    let points:[P], paths:[[Int]], stars:[String], colors:[Int]
    var lines:[String] {name.components(separatedBy:" · ")}
    func title(_ x:F,_ y:F,_ size:F,_ small:Bool = false) {
        let two = lines.count>1
        let face = two ? size*(small ? 0.9:0.93):size
        label(lines[0],x,two ? y-face*0.4:y,face,pearl,small ? .medium:.regular,size>40 ? -1:0,!small)
        if two {
            if small {
                label(lines[1],x,y+face*0.90,12,ink(0xd6d9ef),.medium)
            } else {
                let font=NSFont(name:"Baskerville-Italic",size:face*0.77) ?? NSFont.systemFont(ofSize:face*0.77)
                let title=NSAttributedString(string:lines[1],attributes:[.foregroundColor:honey,.font:font])
                title.draw(at:P(x:x,y:y+face*0.56-title.size().height/2))
            }
        }
    }
}
private let skies = [
    Scene(name:"Cassiopeia",time:"21:10",direction:"North",bearing:"N",myth:"THE QUEEN",
          points:[P(x:-116,y:-30),P(x:-62,y:36),P(x:-25,y:-14),P(x:42,y:35),P(x:111,y:-59)],
          paths:[[0,1,2,3,4]],stars:["ε","δ","γ","α","β"],colors:[0x0a1029,0x293973,0x7865a7,0xffab91]),
    Scene(name:"Orion",time:"22:45",direction:"Southeast",bearing:"SE",myth:"THE HUNTER",
          points:[P(x:-74,y:-84),P(x:50,y:-95),P(x:-24,y:10),P(x:0,y:-1),P(x:24,y:-12),P(x:-39,y:96),P(x:69,y:80)],
          paths:[[0,1,4,3,2,0],[2,5,6,4]],stars:["α","γ","ζ","ε","δ","κ","β"],colors:[0x100f28,0x422f66,0x934c80,0xff9676]),
    Scene(name:"Cygnus",time:"23:30",direction:"West",bearing:"W",myth:"THE SWAN",
          points:[P(x:69,y:-89),P(x:18,y:-25),P(x:-22,y:32),P(x:-73,y:95),P(x:-65,y:-76),P(x:98,y:40)],
          paths:[[0,1,2,3],[4,1,5]],stars:["α","γ","η","β","δ","ε"],colors:[0x060f25,0x14385c,0x277283,0x9adaae]),
    Scene(name:"Ursa Major · The Great Bear",time:"00:10",direction:"Northeast",bearing:"NE",myth:"AFTER MIDNIGHT",
          points:[P(x:-111,y:-49),P(x:-65,y:-59),P(x:-28,y:-30),P(x:7,y:6),P(x:26,y:61),P(x:89,y:56),P(x:106,y:-7)],
          paths:[[0,1,2,3,4,5,6,3]],stars:["η","ζ","ε","δ","γ","β","α"],colors:[0x050926,0x22265c,0x4b68ac,0xbddeff])
]

private func landscape(_ index:Int) {
    let c = skies[index].colors
    var f = Field(state:UInt64(17+index*37))
    let gradient = NSGradient(colors:c.map{ink($0)})!
    gradient.draw(from:.zero,to:P(x:0,y:390),options:[.drawsAfterEndingLocation])
    light(P(x:600,y:380),300,ink(c[3],0.48))
    // Diffuse dust lanes across the zenith.
    for i in 0..<4400 {
        let t = f.next()
        let spread = (f.next()+f.next()+f.next()-1.5)
        let x = 340 + t*540
        let y = (index == 1 ? t : 1-t)*400 - 49 + spread*92 + 19*sin(t*12)
        let p = P(x:x,y:y)
        if i<105 { light(p,18+f.next()*48,ink(0xbebdff,0.067)) }
        else { dot(p,0.16+0.54*f.next(),ink(0xffedf0,0.08+0.45*f.next())) }
    }
    for i in 0..<1360 {
        let x = f.next()*860, y = f.next()*355
        let a = f.next(), b = f.next()
        dot(P(x:x,y:y),0.24 + a*a*0.84,ink(0xf0f4ff,0.18+b*0.7))
        if i%68 == 0 {
            light(P(x:x,y:y),10,ink(0x91bcff,0.46))
            gleam(x,y,2+3*a,pearl)
        }
    }
    for _ in 0..<53 {
        let x = f.next()*860, y = 286+f.next()*95
        let w = 30+f.next()*155
        trace([P(x:x-w,y:y+2),P(x:x,y:y-3*f.next()),P(x:x+w,y:y-4),P(x:x+17,y:y+1)],ink(c[3],0.115))
    }
    // Ragged peaks, with illuminated eastern faces.
    for layer in 0...3 {
        let l = F(layer)
        var ridge = [P]()
        var x:F = -45
        while x<920 {
            let valley = max(0,1-abs(x-555)/280)
            let y = 335+23*l+valley*32-(17+l*9)*f.next()+10*sin(x*0.033+l)
            ridge.append(P(x:x,y:y))
            x += 26+f.next()*52
        }
        var jagged = [P]()
        for j in 1..<ridge.count {
            let a = ridge[j-1], b = ridge[j]
            for k in 0..<25 {
                let u = F(k)/25
                jagged.append(P(x:a.x+(b.x-a.x)*u,y:a.y+(b.y-a.y)*u+f.next()*4))
            }
        }
        let color = [ink(0x48386b,0.44),ink(0x302a59,0.72),ink(0x1c2042),ink(0x11152c)][layer]
        trace(jagged+[P(x:910,y:550),P(x:-50,y:550)],color)
        if layer<3 {
            for j in 1..<(ridge.count-1) where ridge[j].y < ridge[j+1].y {
                let a = ridge[j], b = ridge[j+1]
                let dy = b.y-a.y
                trace([P(x:a.x,y:a.y+2),P(x:b.x,y:b.y+3),P(x:a.x+12,y:a.y+dy*0.57),P(x:a.x+21,y:b.y+8),P(x:a.x-4,y:a.y+dy*0.55)],ink(c[3],0.13))
            }
        } else {
            for p in jagged {
                let h = (6+f.next()*32)*(0.32+abs(p.x-535)/340)
                let x = p.x, y = p.y+6
                for j in 0...2 {
                    let w = h*(0.07+F(j)*0.032), top = y-h*(1-F(j)*0.21)
                    trace([P(x:x,y:top),P(x:x-w,y:top+h*0.58),P(x:x+w,y:top+h*0.58)],color)
                }
            }
        }
    }
    NSGradient(starting:night.withAlphaComponent(0.87),ending:night.withAlphaComponent(0))!.draw(from:P(x:0,y:200),to:P(x:495,y:200),options:[])
    NSGradient(starting:night.withAlphaComponent(0),ending:night)!.draw(from:P(x:0,y:370),to:P(x:0,y:465),options:[.drawsAfterEndingLocation])
}

private func constellation(_ i:Int,_ x:F,_ y:F,_ scale:F,_ color:C,_ progress:F = 1) {
    let s = skies[i], large = scale == 1
    let pts = s.points.map{P(x:x+$0.x*scale,y:y+$0.y*scale)}
    if large {
        for j in 0..<120 {
            let a = F(j)*CGFloat.pi/60
            func polar(_ r:F)->P { P(x:x+sin(a)*r,y:y-cos(a)*r) }
            let major = j%10 == 0
            trace([polar(major ? 142:147),polar(151)],ink(0xffedcf,major ? 0.8:0.36),major ? 1.3:0.75)
        }
        let ring = NSBezierPath(ovalIn:R(x:x-155,y:y-155,width:310,height:310))
        ink(0xffefd3,0.22).setStroke(); ring.lineWidth = 0.8; ring.stroke()
        label(s.bearing,x,y-175,12,honey,.bold,1,false,true)
        trace([P(x:x,y:y-159),P(x:x+4,y:y-150),P(x:x-4,y:y-150)],honey)
    }
    for path in s.paths {
        for j in 1..<path.count {
            let a = pts[path[j-1]], b = pts[path[j]]
            let t = max(0,min(1,progress*F(path.count-1)-F(j-1)))
            let segment = [a,P(x:a.x+(b.x-a.x)*t,y:a.y+(b.y-a.y)*t)]
            if large { trace(segment,ink(0x93cdff,0.17),5) }
            trace(segment,color.withAlphaComponent(large ? 0.9:0.73),large ? 1.55:1)
        }
    }
    for (j,p) in pts.enumerated() {
        if large {
            let r:F = s.stars[j]=="α" ? 1.38:1
            light(p,29*r,ink(0xaad6ff,0.49)); light(p,12*r,ink(0xfff8e0,0.85))
            gleam(p.x,p.y,12*r,pearl)
            dot(p,3.3*r,.white)
            let tag = P(x:p.x+7,y:p.y+(s.points[j].y>0 ? 19:-19))
            label(s.stars[j],tag.x,tag.y+0.8,17,night.withAlphaComponent(0.75),.regular,0,true,true)
            label(s.stars[j],tag.x,tag.y,17,pearl,.regular,0,true,true)
        } else {dot(p,scale>0.25 ? 2.6:2.1,color)}
    }
}
private final class Control:NSButton {
    var paint:((Bool)->Void)?
    private var hover = false
    override var isFlipped:Bool { true }
    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        for area in trackingAreas where area.owner === self { removeTrackingArea(area) }
        addTrackingArea(NSTrackingArea(rect:bounds,options:[.activeInKeyWindow,.mouseEnteredAndExited,.inVisibleRect],owner:self,userInfo:nil))
    }
    override func mouseEntered(with event:NSEvent) { hover = true; needsDisplay = true }
    override func mouseExited(with event:NSEvent) { hover = false; needsDisplay = true }
    override func resetCursorRects() { addCursorRect(bounds,cursor:.pointingHand) }
    override func draw(_ dirtyRect:NSRect) { paint?(hover || cell?.isHighlighted == true) }
}

final class TrialView:NSView {
    private var selected = 0
    private var saved = Set<Int>()
    private var change:Int?
    private var tonight = false
    private var began:TimeInterval = 0
    private var timer:Timer?
    private let art = skies.indices.map { i in
        NSImage(size:NSSize(width:860,height:540),flipped:true) { _ in landscape(i); return true }
    }
    override var isFlipped:Bool { true }
    override init(frame:NSRect) {
        super.init(frame:frame)
        wantsLayer = true
        rebuild()
    }
    required init?(coder:NSCoder) { fatalError() }
    override var acceptsFirstResponder:Bool {true}
    override func performKeyEquivalent(with event:NSEvent) -> Bool {
        if event.modifierFlags.intersection([.command,.option,.control]).isEmpty {
            let id:String
            switch event.keyCode {
            case 123 where !tonight: id = "previous"
            case 124 where !tonight: id = "next"
            default:
                switch event.charactersIgnoringModifiers?.lowercased() {
                case "1": id = "sky"
                case "2": id = "saved"
                case "s": id = "toggle"
                case "u": id = "undo"
                default: return super.performKeyEquivalent(with:event)
                }
            }
            if let b=subviews.first(where:{$0.identifier?.rawValue==id}) as? NSButton {press(b);return true}
        }
        return super.performKeyEquivalent(with:event)
    }
    private func button(_ id:String,_ title:String,_ x:F,_ y:F,_ w:F,_ h:F,_ paint:@escaping (Bool)->Void) {
        let b = Control(frame:R(x:x,y:y,width:w,height:h))
        b.identifier = NSUserInterfaceItemIdentifier(id)
        b.title = title; b.toolTip = title; b.focusRingType = .exterior; b.isBordered = false; b.setAccessibilityLabel(title)
        b.target = self; b.action = #selector(press(_:)); b.paint = paint
        if id=="sky" || id=="saved" || id.hasPrefix("opt") {
            b.state = (id=="sky" && !tonight || id=="saved" && tonight || id=="opt"+String(selected)) ? .on : .off
        }
        addSubview(b)
    }
    private func flip(_ i:Int) {
        if saved.contains(i) { saved.remove(i) } else { saved.insert(i) }
    }
    @objc private func press(_ sender:NSButton) {
        guard let id = sender.identifier?.rawValue else {return}
        switch id {
        case "saved": tonight = true
        case "sky","browse": tonight = false
        case "toggle": flip(selected); change = selected
        case "undo": if let i = change { flip(i); change = nil }
        default:
            guard let i = (id=="previous" ? (selected+skies.count-1)%skies.count : id=="next" ? (selected+1)%skies.count : Int(id.suffix(1))) else {return}
            if id.hasPrefix("remove") { flip(i); change = i }
            else {
                selected = i; tonight = false
                began = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion ? 0 : Date.timeIntervalSinceReferenceDate
                timer?.invalidate()
                if began > 0 { timer = Timer.scheduledTimer(timeInterval:1/50,target:self,selector:#selector(tick),userInfo:nil,repeats:true) }
            }
        }
        rebuild()
        if let focus=subviews.first(where:{$0.identifier==sender.identifier}) {
            window?.makeFirstResponder(focus)
        } else {window?.makeFirstResponder(self)}
    }
    @objc private func tick() {
        needsDisplay = true
        if Date.timeIntervalSinceReferenceDate-began >= 0.38 {timer?.invalidate(); timer = nil}
    }
    private func rebuild() {
        subviews.forEach{$0.removeFromSuperview()}
        needsDisplay = true
        let count = saved.count
        for j in 0...1 {
            let active = tonight == (j==1)
            let name = j==0 ? "Sky":"Tonight"
            button(j==0 ? "sky":"saved",name,305+F(j)*115,548,j==0 ? 105:142,40) { hot in
                let c = active ? honey:ink(0xc3c8df)
                if hot || active { box(R(x:0,y:0,width:j==0 ? 105:142,height:40),20,ink(0xffffff,hot ? 0.13:0.075)) }
                icon(j==0 ? "sparkles":"bookmark.fill",j==0 ? 32:23,20,15,c)
                label(name,j==0 ? 49:40,20,14,c,.semibold)
                if j==1 {
                    dot(P(x:119,y:20),11,count>0 ? honey:c.withAlphaComponent(0.17))
                    label(String(count),119,20,12,count>0 ? night:c,.bold,0,false,true)
                }
            }
        }
        if change != nil {
            button("undo","Undo bookmark change (U)",747,551,82,34) { hot in
                box(R(x:0,y:0,width:82,height:34),17,ink(0xffffff,hot ? 0.2:0.1))
                icon("arrow.uturn.backward",19,17,12,honey)
                label("Undo",33,17,13,honey,.semibold)
            }
        }
        if tonight {
            if saved.isEmpty {
                button("browse","Browse sky",354,338,152,42) { hot in
                    box(R(x:0,y:0,width:152,height:42),21,hot ? pearl:honey)
                    label("Browse sky",76,21,15,night,.semibold,0,false,true)
                }
            }
            for (j,i) in saved.sorted().enumerated() {
                let s = skies[i], y = 155+F(j)*91
                button("open\(i)","View "+s.name,38,y,704,82) { hot in
                    if hot {box(R(x:0,y:0,width:704,height:82),16,ink(0xffffff,0.06))}
                    constellation(i,94,41,0.30,pearl)
                    label(s.time,191,41,16,honey,.semibold,1)
                    s.title(290,41,32)
                    label(s.direction,521,29,15,pearl,.medium)
                    label("\(s.points.count) main stars",521,54,14,ink(0xc5c9e2))
                    icon("chevron.right",680,41,14,pearl)
                }
                button("remove\(i)","Remove "+s.name,749,y+11,62,60) { hot in
                    if hot { dot(P(x:31,y:30),23,ink(0xffffff,0.14)) }
                    icon("bookmark.fill",31,30,19,honey)
                }
            }
            return
        }
        for j in 0...1 {
            button(j==0 ? "previous":"next",j==0 ? "Previous constellation (←)":"Next constellation (→)",36+F(j)*129,550,36,36) {hot in
                dot(P(x:18,y:18),17,ink(0xffffff,hot ? 0.21:0.08))
                icon(j==0 ? "arrow.left":"arrow.right",18,18,14,pearl)
            }
        }
        let has = saved.contains(selected)
        let text = has ? "Saved for tonight":"Save for tonight"
        button("toggle",has ? "Remove from Tonight":text,40,251,192,45) { hot in
            let c = has ? honey:night
            box(R(x:1,y:1,width:190,height:43),22,has ? ink(0x10162e,hot ? 1:0.75):(hot ? pearl:honey),honey)
            icon(has ? "bookmark.fill":"bookmark",27,22,15,c)
            label(has && hot ? "Remove bookmark" : text,46,22,15,c,.semibold)
        }
        for (i,s) in skies.enumerated() {
            let active = i==selected, marked = saved.contains(i)
            button("opt\(i)",s.name,35+F(i)*200,445,190,72) { hot in
                let c = active ? honey:ink(0xc1cae9)
                box(R(x:1,y:1,width:188,height:70),15,ink(active ? 0xffcf99:0xc6d2ff,hot ? 0.17:(active ? 0.11:0.054)),active ? honey:ink(0xffffff,0.10))
                constellation(i,31,36,0.172,c)
                label(s.time,62,s.lines.count>1 ? 16:24,12,c,.semibold,1.2)
                s.title(62,s.lines.count>1 ? 42:47,17,true)
                if marked { icon("bookmark.fill",170,18,12,honey) }
            }
        }
    }

    override func draw(_ dirtyRect:NSRect) {
        night.setFill(); bounds.fill()
        art[selected].draw(in:R(x:0,y:0,width:860,height:540),from:.zero,operation:.sourceOver,fraction:tonight ? 0.36:1,respectFlipped:true,hints:nil)
        icon("moon.stars.fill",51,40,21,honey)
        label("NOCTURNE",78,41,14,pearl,.bold,3)
        if tonight {
            if saved.isEmpty {
                for i in skies.indices { constellation(i,145+F(i)*190,455+(i%2==0 ? 12:-11),0.39,ink(skies[i].colors[3])) }
                icon("bookmark",430,202,40,honey)
                gleam(456,176,10,honey)
                label("Nothing saved yet",430,261,42,pearl,.regular,0,true,true)
                label("Save a constellation from Sky to see it here.",430,300,16,pearl,.regular,0,false,true)
            } else {
                label("Tonight",40,113,47,pearl,.regular,0,true)
                for (j,i) in saved.sorted().enumerated() {
                    let r = R(x:38,y:155+F(j)*91,width:784,height:82)
                    box(r,16,ink(0x191e39),ink(0xffffff,0.11))
                    NSGraphicsContext.saveGraphicsState()
                    NSBezierPath(roundedRect:r,xRadius:16,yRadius:16).addClip()
                    light(P(x:131,y:r.maxY),156,ink(skies[i].colors[2],0.85))
                    NSGraphicsContext.restoreGraphicsState()
                }
            }
        } else {
            let s = skies[selected]
            let top:F = s.lines.count>1 ? 95:123
            label(s.time,41,top,14,honey,.semibold,1.4)
            trace([P(x:98,y:top),P(x:130,y:top)],honey,1)
            label(s.myth,144,top,12,honey,.semibold,2)
            s.title(39,s.lines.count>1 ? 152:171,s.lines.count>1 ? 54:59)
            icon("location.north",49,219,14,honey)
            label(s.direction,67,219,16,pearl,.medium)
            gleam(171,219,9,honey)
            label("\(s.points.count) main stars",189,219,16,pearl,.medium)
            let t = min(1,(Date.timeIntervalSinceReferenceDate-began)/0.38)
            constellation(selected,611,208,1,pearl,F(1-(1-t)*(1-t)))
        }
        box(R(x:0,y:536,width:860,height:64),0,ink(0x090b18))
        trace([P(x:0,y:536),P(x:860,y:536)],ink(0xffffff,0.10),1)
          if let i = change {
            let text = skies[i].lines[0] + (saved.contains(i) ? " saved":" removed")
            label(text,661,568,13,pearl,.medium,0,false,true)
        }
        if !tonight {
            label("0"+String(selected+1)+"   /   04",88,568,12,pearl,.semibold,1)
        } else {
            label("By viewing time",40,568,13,ink(0xd8d9ef),.medium)
        }
    }
}
