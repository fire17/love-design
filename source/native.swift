import AppKit
@_silgen_name("space_score") func score(_ n:Int32,_ r:Int32,_ f:Int32,_ a:Int32,_ c:Int32)->Int32
@_silgen_name("fit_score") func fit(_ p:Int32,_ d:Int32,_ v:Int32,_ m:Int32,_ a:Int32,_ h:Int32)->Int32
@_silgen_name("adjust") func adjust(_ p:Int32,_ e:Int32,_ v:Int32,_ strength:Int32)->Int32
@_silgen_name("accept_change") func accept(_ old:Int32,_ next:Int32,_ p:Int32,_ t:Int32,_ k:Int32)->Int32
let app = NSApplication.shared
let ink=NSColor(srgbRed:0.12,green:0.2,blue:0.18,alpha:1)
let accent=NSColor(srgbRed:0.62,green:0.20,blue:0.09,alpha:1)
class Panel:NSObject, NSApplicationDelegate {
 let window=NSWindow(contentRect:NSRect(x:0,y:0,width:680,height:476),styleMask:[.titled,.closable,.miniaturizable],backing:.buffered,defer:false)
 var sliders:[NSSlider]=[],values:[NSTextField]=[]
 let names=["Decision value","Cost of a mistake","Frequency","Area on screen","Competing emphasis"]
 var heading=NSTextField(),number=NSTextField(),body=NSTextField(),section=NSTextField()
 var prior:[Int32]?
 func text(_ s:String,_ x:Int,_ y:Int,_ w:Int,_ h:Int,_ size:CGFloat,_ color:NSColor=ink,_ weight:NSFont.Weight = .regular)->NSTextField {
  let l=NSTextField(wrappingLabelWithString:s)
  l.frame=NSRect(x:x,y:y,width:w,height:h); l.textColor=color;l.font = .systemFont(ofSize:size,weight:weight)
  window.contentView!.addSubview(l);return l
 }
 func button(_ title:String,_ x:Int,_ key:String,_ act:Selector,_ width:Int=110)->NSButton{
  let b=NSButton(title:title,target:self,action:act); b.bezelStyle = .rounded
  b.frame=NSRect(x:x,y:22,width:width,height:34);b.keyEquivalent=key
  window.contentView!.addSubview(b);return b
 }
 func make(){
  window.title="Love Design   /   Screen budget"; window.appearance=NSAppearance(named:.aqua)
  window.backgroundColor=NSColor(srgbRed:0.98,green:0.97,blue:0.94,alpha:1)
  window.contentView!.wantsLayer=true;window.contentView!.layer?.backgroundColor=window.backgroundColor.cgColor
  _=text("Does this belong here?",28,396,628,52,31,ink,.bold)
  _=text("Name one region and test what it earns on the screen.",30,371,603,30,15)
  section=NSTextField(string:"Delivery time next to the action")
  section.frame=NSRect(x:30,y:329,width:620,height:30)
  section.font = .systemFont(ofSize:16);section.setAccessibilityLabel("Screen region")
  window.contentView!.addSubview(section)
  for (i,name) in names.enumerated(){
   let y=281-i*51
   _=text(name,30,y,260,24,14,ink,.medium)
   let s=NSSlider(value:Double([9,7,8,14,2][i]),minValue:0,maxValue:i==3 ? 100:10,target:self,action:#selector(update))
   s.frame=NSRect(x:28,y:y-21,width:290,height:24);s.trackFillColor=accent
   s.setAccessibilityLabel(name);window.contentView!.addSubview(s);sliders.append(s)
   values.append(text("",321,y-22,51,24,13))
  }
  number=text("",394,230,264,76,56,accent,.bold)
  heading=text("",396,185,264,52,22,ink,.semibold)
  body=text("",398,74,246,120,15)
  _=button("Try a banner",25,"b",#selector(sample),130)
  _=button("Undo preset",158,"z",#selector(undo),120)
  _=button("Open studio ↗",502,"o",#selector(studio),152)
  update()
 }
 @objc func update(){
  let v=sliders.map{$0.intValue}
  for (i,l) in values.enumerated(){l.stringValue="\(v[i])"+(i==3 ? "%":"")}
  let n=score(v[0],v[1],v[2],v[3],v[4])
  number.stringValue="\(n) / 100"
  heading.stringValue=v[1]>=9 ? "Protect this fact" : n>=58 ? "Keep in view" : n>=30 ? "Compress" : "Try removing it"
  body.stringValue=v[1]>=9 ? "If a mistake would be costly, keep the fact at the point of action even when it is rarely needed." : n>=58 ? "Place it beside the decision. Cover it for one trial. Can someone still predict the outcome?" : n>=30 ? "Keep the fact visible. Move details one step away and test whether recovery still works." : "Try the task without this region. Restore it if someone loses context or cannot undo a mistake."
 }
 var previousName=""
 @objc func sample(){prior=sliders.map{$0.intValue};previousName=section.stringValue;section.stringValue="Decorative welcome banner";set([2,1,2,34,7])}
 func set(_ a:[Int32]){for (s,v) in zip(sliders,a){s.intValue=v};update()}
 @objc func undo(){if let p=prior {set(p);section.stringValue=previousName; prior=nil}}
 @objc func studio(){let url=Bundle.main.bundleURL.deletingLastPathComponent().appendingPathComponent("Studio.html");if FileManager.default.fileExists(atPath:url.path){NSWorkspace.shared.open(url)}else{body.stringValue="Place Studio.html beside this app and try again."}}
 func applicationShouldTerminateAfterLastWindowClosed(_ sender:NSApplication)->Bool {true}
}
let panel=Panel()
if CommandLine.arguments.contains("--test"){
 app.setActivationPolicy(.prohibited);panel.make()
 precondition(score(9,7,8,14,2)==71 && score(0,9,0,100,10)==100 && score(0,0,0,100,10)==0)
 precondition(fit(70,2,2,2,10,10)==66 && adjust(10,50,100,8)==14 && accept(10,30,1,1,0)==0)
 let old=panel.number.stringValue;panel.sample();precondition(old != panel.number.stringValue);panel.undo();precondition(old==panel.number.stringValue)
 panel.set([1,9,1,98,10]);precondition(panel.heading.stringValue=="Protect this fact")
 panel.set([9,7,8,14,2])
 if let pp=CommandLine.arguments.last,pp.hasSuffix(".png"),let v=panel.window.contentView,let rep=v.bitmapImageRepForCachingDisplay(in:v.bounds){v.cacheDisplay(in:v.bounds,to:rep);try rep.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:pp))}
 print("PASS native UI, scoring, reversal, safety, ranking and cost gate")
}else{
 app.setActivationPolicy(.regular);app.delegate=panel;panel.make()
 let menu=NSMenu(),top=NSMenuItem(),sub=NSMenu();menu.addItem(top);top.submenu=sub;sub.addItem(withTitle:"Quit Love Design",action:#selector(NSApplication.terminate(_:)),keyEquivalent:"q")
 let edit=NSMenuItem(),items=NSMenu(title:"Edit");menu.addItem(edit);edit.submenu=items
 for (name,sel,k) in [("Cut","cut:","x"),("Copy","copy:","c"),("Paste","paste:","v"),("Select All","selectAll:","a")]{items.addItem(withTitle:name,action:Selector(sel),keyEquivalent:k)}
 app.mainMenu=menu;panel.window.center();panel.window.makeKeyAndOrderFront(nil);app.activate(ignoringOtherApps:true);app.run()
}
