import AppKit
import Foundation
let app = NSApplication.shared
let testing=CommandLine.arguments.contains("--test")
app.setActivationPolicy(testing ? .prohibited : .regular)
app.appearance=NSAppearance(named:.aqua)
final class Host: NSObject, NSApplicationDelegate {
 let win=NSWindow(contentRect:NSRect(x:0,y:0,width:1212,height:538),styleMask:[.titled,.closable,.miniaturizable],backing:.buffered,defer:false)
 var shown=[Bool.random(),false],views:[NSView]=[],names:[NSTextField]=[]
 func applicationShouldTerminateAfterLastWindowClosed(_ sender:NSApplication)->Bool{true}
 func layer(_ title:String,_ x:Int,_ y:Int,_ width:Int,_ font:CGFloat)->NSTextField{
  let t=NSTextField(labelWithString:title);t.font=NSFont.systemFont(ofSize:font,weight:.medium);t.frame=NSRect(x:x,y:y,width:width,height:26);win.contentView!.addSubview(t);return t
 }
 func make(_ i:Int){
  let r=NSRect(x:17+i*598,y:18,width:580,height:430)
  let view:NSView=shown[i] ? StudyB(frame:r) : StudyA(frame:r)
  if views.count>i {views[i].removeFromSuperview();views[i]=view}else{views.append(view)}
  win.contentView!.addSubview(view);view.layoutSubtreeIfNeeded()
 }
 @objc func swap(){shown.swapAt(0,1);for i in 0...1{make(i);names[i].stringValue=i==0 ? "A" : "B"}}
 @objc func reveal(){for i in 0...1{names[i].stringValue=(i==0 ? "A" : "B")+(shown[i] ? "    Love Design · short" : "    Control")}}
 func build(){
  win.title="Love Design   /   Kiln"
  shown[1] = !shown[0]
  if testing{shown=[false,true]}
  _=layer("Hold the larger available kiln. Then undo.",19,488,780,19)
  for i in 0...1{
   names.append(layer(i==0 ? "A":"B",20+i*598,452,500,16));make(i)
   let b=NSButton(title:i==0 ? "Reveal":"Swap & reset",target:self,action:i==0 ? #selector(reveal):#selector(swap));b.frame=NSRect(x:920+i*135,y:485,width:135,height:35);win.contentView!.addSubview(b)
  }
 }
 func test(_ dir:String){
  func button(_ view:NSView,_ id:String)->NSButton? {
   if let btn=view as? NSButton,btn.identifier?.rawValue==id{return btn}
   for v in view.subviews{if let found=button(v,id){return found}}
   return nil
  }
  for (i,v) in views.enumerated(){
   func capture(_ stage:Int){
    v.layoutSubtreeIfNeeded();v.displayIfNeeded()
    let rep=v.bitmapImageRepForCachingDisplay(in:v.bounds)!
    v.cacheDisplay(in:v.bounds,to:rep)
    try! rep.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:dir+"/\(i)-\(stage).png"))
   }
   func tap(_ s:String)->Bool{
    guard let b=button(v,s),b.isEnabled,!b.isHiddenOrHasHiddenAncestor,let action=b.action else{return false}
    return b.sendAction(action,to:b.target)
   }
   func available(_ s:String)->Bool{
    guard let b=button(v,s) else{return false}
    return !b.isHiddenOrHasHiddenAncestor && b.isEnabled
   }
   capture(0)
   print(i,"busy protected",!available("kiln0"),"select",tap("kiln2"),"hold",tap("hold"),"undo visible",available("undo"))
   capture(1)
   print(i,"undo",tap("undo"),"second select",tap("kiln1"),"second hold",tap("hold"),"undo again",tap("undo"))
  }
  reveal();swap()
 }
}
let host=Host()
app.delegate=host;host.build()
if testing{host.test(CommandLine.arguments.last!)}else{
 let menu=NSMenu(),item=NSMenuItem(),sub=NSMenu();menu.addItem(item);item.submenu=sub;sub.addItem(withTitle:"Quit Kiln",action:#selector(NSApplication.terminate(_:)),keyEquivalent:"q");app.mainMenu=menu
 host.win.center();host.win.makeKeyAndOrderFront(nil);app.activate(ignoringOtherApps:true);app.run()
}
