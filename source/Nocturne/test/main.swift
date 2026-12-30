import AppKit
let a=NSApplication.shared;a.setActivationPolicy(.prohibited);a.appearance=NSAppearance(named:.aqua)
let w=NSWindow(contentRect:NSRect(x:0,y:0,width:860,height:600),styleMask:[.titled],backing:.buffered,defer:false)
let v=TrialView(frame:w.contentView!.bounds);w.contentView!.addSubview(v)
func capture(_ name:String){
 RunLoop.current.run(until:Date().addingTimeInterval(0.54))
 v.layoutSubtreeIfNeeded();v.displayIfNeeded()
 let rep=v.bitmapImageRepForCachingDisplay(in:v.bounds)!
 v.cacheDisplay(in:v.bounds,to:rep)
 try! rep.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:name+".png"))
}
func findButton(_ p:NSView,_ id:String)->NSButton?{
 for b in p.subviews {if let q=b as? NSButton,q.identifier?.rawValue==id {return q};if let q=findButton(b,id){return q}}
 return nil
}
func tap(_ id:String){
 guard let b=findButton(v,id),b.isEnabled,!b.isHidden else { print("missing",id);exit(2)}
 precondition(b.sendAction(b.action!,to:b.target))
}
capture("start")
tap("saved");capture("empty");tap("sky")
tap("toggle");tap("opt1");tap("toggle");tap("undo")
tap(findButton(v,"opt3")==nil ? "opt2" : "opt3");tap("toggle");capture("last");tap("saved");capture("end");tap("sky");tap("toggle");tap("undo");print("OK")
func key(_ c:String,_ code:UInt16){
 let e=NSEvent.keyEvent(with:.keyDown,location:.zero,modifierFlags:[],timestamp:0,windowNumber:w.windowNumber,context:nil,characters:c,charactersIgnoringModifiers:c,isARepeat:false,keyCode:code)!
 precondition(v.performKeyEquivalent(with:e))
}
key("2",19)
precondition(findButton(v,"open3") != nil && findButton(v,"open0") != nil)
tap("open3")
key("",124)
precondition(findButton(v,"opt0")?.state == .on)
key("",123)
precondition(findButton(v,"opt3")?.state == .on)
key("s",1);key("u",32)
tap("opt1");tap("toggle");tap("opt2");tap("toggle");tap("saved")
capture("all")
for i in 0...3 {tap("remove"+String(i))}
precondition(findButton(v,"browse") != nil)
tap("undo");precondition(findButton(v,"open3") != nil)
tap("remove3");tap("browse");precondition(findButton(v,"opt0") != nil)
print("All keyboard, removal, undo and recovery tests passed")
