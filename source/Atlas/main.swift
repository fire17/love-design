import AppKit
import QuartzCore

@_silgen_name("next_item") func nextStop(_ mask:Int32, _ n:Int32) -> Int32
@_silgen_name("mark_done") func visit(_ mask:Int32, _ i:Int32, _ n:Int32) -> Int32
@_silgen_name("mark_open") func unvisit(_ mask:Int32, _ i:Int32, _ n:Int32) -> Int32
@_silgen_name("finished_count") func completed(_ mask:Int32, _ n:Int32) -> Int32
typealias G = CGFloat
typealias P = NSPoint
typealias R = NSRect
typealias C = NSColor
let W:G=1140, H:G=760
let all=R(x:0,y:0,width:W,height:H)
func rect(_ x:G,_ y:G,_ w:G,_ h:G)->R{R(x:x,y:y,width:w,height:h)}
func pt(_ x:G,_ y:G)->P{P(x:x,y:y)}
func color(_ h:Int,_ a:G=1)->C{C(srgbRed:G((h>>16)&255)/255,green:G((h>>8)&255)/255,blue:G(h&255)/255,alpha:a)}
let paper=color(0xF8F6EF),ink=color(0x172E2A),muted=color(0x5B6C67),accent=color(0xC34D2E),mint=color(0xD7F5AF)
var cg:CGContext {NSGraphicsContext.current!.cgContext}
func saved(_ paint:()->Void){NSGraphicsContext.saveGraphicsState();paint();NSGraphicsContext.restoreGraphicsState()}
func rounded(_ r:R,_ d:G=0)->NSBezierPath {NSBezierPath(roundedRect:r,xRadius:d,yRadius:d)}
func fill(_ r:R,_ c:C,_ d:G=0){c.setFill();rounded(r,d).fill()}
func border(_ r:R,_ c:C,_ d:G,_ w:G=1){c.setStroke();let p=rounded(r,d);p.lineWidth=w;p.stroke()}
func dot(_ x:G,_ y:G,_ radius:G,_ c:C){c.setFill();NSBezierPath(ovalIn:rect(x-radius,y-radius,radius*2,radius*2)).fill()}
func path(_ pts:[P],_ c:C,_ w:G=0,_ dash:[G]=[]){
 guard let f=pts.first else{return};cg.beginPath();cg.move(to:f);for p in pts.dropFirst(){cg.addLine(to:p)}
 if w==0 {cg.closePath(); cg.setFillColor(c.cgColor);cg.fillPath()} else {cg.setLineDash(phase:0,lengths:dash);cg.setLineWidth(w);cg.setLineCap(.round);cg.setLineJoin(.round);cg.setStrokeColor(c.cgColor);cg.strokePath()}
}
func fade(_ r:R,_ a:C,_ b:C,_ horizontal:Bool=false){
 saved {cg.clip(to:r); let g=CGGradient(colorsSpace:CGColorSpaceCreateDeviceRGB(), colors:[a.cgColor,b.cgColor] as CFArray,locations:[0,1])!
 cg.drawLinearGradient(g,start:r.origin,end:horizontal ? pt(r.maxX,r.minY) : pt(r.minX,r.maxY),options:[])}
}
func font(_ size:G,_ face:String="",_ wt:NSFont.Weight = .regular)->NSFont{
 if !face.isEmpty, let f=NSFont(name:face,size:size){return f};return .systemFont(ofSize:size,weight:wt)
}
let book="Baskerville", italic="Baskerville-Italic"
@discardableResult func label(_ str:String,_ x:G,_ y:G,_ size:G,_ c:C,_ wt:NSFont.Weight = .regular,_ face:String="",_ kern:G=0,_ align:G=0)->G {
 let a:[NSAttributedString.Key:Any]=[.font:font(size,face,wt),.foregroundColor:c,.kern:kern]
 let s=NSAttributedString(string:str,attributes:a), width=s.size().width
 s.draw(at:pt(x-width*align,y));return width
}
func cap(_ str:String,_ x:G,_ y:G,_ c:C,_ size:G=11,_ align:G=0){label(str.uppercased(),x,y,size,c,.bold,"",1.6,align)}
func symbol(_ id:String,_ x:G,_ y:G,_ size:G,_ c:C,_ weight:NSFont.Weight = .medium) {
 if id == "safari.fill" {
 let r=size*0.52
 border(rect(x-r,y-r,r*2,r*2),c,r,1.6)
 path([pt(x+r*0.57,y-r*0.57),pt(x+r*0.18,y+r*0.20),pt(x-r*0.57,y+r*0.57),pt(x-r*0.20,y-r*0.18)],c)
 return
 }
 let config=NSImage.SymbolConfiguration(pointSize:size,weight:weight).applying(.init(paletteColors:[c]))
 guard let s=NSImage(systemSymbolName:id,accessibilityDescription:nil)?.withSymbolConfiguration(config) else{return}
 let d=s.size; s.draw(in:rect(x-d.width/2,y-d.height/2,d.width,d.height),from:.zero,operation:.sourceOver,fraction:1,respectFlipped:true,hints:nil)
}
func bitmap(_ w:Int,_ h:Int,_ factor:Int=1,_ draw:()->Void)->NSImage{
 let b=NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:w*factor,pixelsHigh:h*factor,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
 saved {let context=NSGraphicsContext(bitmapImageRep:b)!;NSGraphicsContext.current=NSGraphicsContext(cgContext:context.cgContext,flipped:true);cg.translateBy(x:0,y:G(h*factor));cg.scaleBy(x:G(factor),y:-G(factor));draw()}
 let img=NSImage(size:NSSize(width:w,height:h));img.addRepresentation(b);return img
}
extension NSImage {
 func writePNG(_ name:String){let b=representations.first! as! NSBitmapImageRep;try! b.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:name))}
 func place(_ r:R,_ opacity:G=1){draw(in:r,from:.zero,operation:.sourceOver,fraction:opacity,respectFlipped:true,hints:[.interpolation:NSImageInterpolation.high.rawValue])}
}
struct Dice {
 var n:UInt64
 mutating func value(_ a:G=0,_ b:G=1)->G{
 n=n &* 6364136223846793005 &+ 1442695040888963407
 return a+(b-a)*G(n>>32)/4294967296
 }
}
let grained:NSImage = {
 let k=240
 let b=NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:k,pixelsHigh:k,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
 var d=Dice(n:34)
 for j in 0..<k*k{let a=UInt8(d.value(0,20)), v:UInt8=d.value()>0.5 ? a : 0;let p=b.bitmapData!.advanced(by:j*4); p[0]=v;p[1]=v;p[2]=v;p[3]=a}
 let im=NSImage(size:NSSize(width:k,height:k));im.addRepresentation(b);return im
}()
func grain(_ r:R,_ opacity:G=1){
 saved{cg.clip(to:r);for y in stride(from:r.minY,to:r.maxY,by:240){for x in stride(from:r.minX,to:r.maxX,by:240){grained.place(rect(x,y,240,240),opacity)}}}
}
struct Trek {
 var name:String,alt:String,region:String,terrain:String,km:String,hours:String,rise:String
 var stops:[String],notes:[String],colors:[Int],position:P
 var title:String{name+" "+alt}
}
let treks=[
 Trek(name:"After the",alt:"Blue Hour",region:"North Cascades",terrain:"Alpine lake",km:"8.4",hours:"3h 20",rise:"420",
 stops:["Silver firs","The saddle","Mirror inlet","West shore"],
 notes:["Listen for the tapping of a sapsucker\nabove the soft floor of fir needles.","The trees thin here, framing the first\nclean view of the snow line.","Watch for a second mountain rising\nin the glassy water below.","Wait for the last strip of coral light\nto leave the ridge."],
 colors:[0x477E94,0xFFD9B0,0xFFE5A8,0x9AB1B4,0x5C8494,0x2A5366,0x143443,0x0C212A,0xFFFBDE,0x6FA6B0],position:pt(692,205)),
 Trek(name:"Ember",alt:"Canyon",region:"Colorado Plateau",terrain:"Red sandstone",km:"6.2",hours:"2h 15",rise:"215",
 stops:["Salt flats","Ochre bluff","Twin spires","Sunset rim"],
 notes:["A thin veil of salt glints in the light\nwhere the summer pools once stood.","Follow the layers of ochre and rust\nacross an ancient dune face.","Two narrow towers hold the last\nsoft shadows of the afternoon.","From the rim, the canyon unfolds\nin bands of copper and burnt sienna."],
 colors:[0xE78454,0xFEE3A6,0xFFF2AA,0xEDAB6D,0xCC673D,0x953D30,0x572C2C,0x2C2227,0xFFD188,0xD57F43],position:pt(903,510)),
 Trek(name:"Isles of",alt:"Mist",region:"Pacific Coast",terrain:"Coastal cliffs",km:"4.8",hours:"1h 40",rise:"145",
 stops:["Pebble cove","Windward point","Sea stacks","Lantern hill"],
 notes:["Waves slide over the smooth stones\nwith a sound like falling rain.","Salt-twisted pines lean away from\nthe winds off the open sea.","Watch the fog curl around towers\nof basalt just beyond the breakers.","At dusk, a single lamp casts a line\nof gold over the water."],
 colors:[0x599B96,0xFFE7B3,0xFFFAD1,0x9FB8A5,0x5A9386,0x286C69,0x124D49,0x0B2D32,0xF6EDC2,0x83BFAD],position:pt(380,273)),
 Trek(name:"The Last",alt:"Alpenglow",region:"Sierra Nevada",terrain:"High country",km:"11.6",hours:"4h 50",rise:"720",
 stops:["Aspen grove","Granite stair","Tarn basin","Rose summit"],
 notes:["Morning light catches the trembling\nsilver backs of the aspen leaves.","Look for long ribbons of quartz\nbetween steps of granite.","A tiny lake holds the sky between\ntwo walls of glacial rock.","The highest peaks turn from violet\nto rose as the sun fades."],
 colors:[0x594D86,0xFFA783,0xFFE3A5,0xBE8292,0x875F84,0x573E65,0x332847,0x201D34,0xFFCCB7,0xB0778F],position:pt(575,485))
]
var images:[Int:NSImage]=[:]
func scene(_ index:Int,_ box:R,_ round:G=0,_ focus:G=0.72){
 if images[index]==nil{images[index]=bitmap(1140,600,2){paint(index)}}
 saved{rounded(box,round).addClip();let s=max(box.width/W,box.height/600)
 images[index]!.place(rect(box.minX+(box.width-W*s)*focus,box.minY+(box.height-600*s)*0.42,W*s,600*s))}
}
func paint(_ k:Int){
 var rng=Dice(n:UInt64(719+k*431))
 func rand(_ a:G=0,_ b:G=1)->G{rng.value(a,b)}
 let cols=treks[k].colors.map{color($0)}, sky=rect(0,0,W,600)
 fade(rect(0,0,W,402),cols[0],cols[1]);fill(rect(0,400,W,200),cols[1])
 let sx:G=[855,755,768,878][k], sy:G=[201,207,196,190][k]
 dot(sx,sy,91,cols[2].withAlphaComponent(0.14));dot(sx,sy,81,cols[2])
 for _ in 0..<62 {let x=rand(0,1140),y=rand(65,290),w=rand(18,156),h=rand(1,6)
 path([pt(x-w,y),pt(x-w*0.22,y-h),pt(x+w*0.5,y-h*0.4),pt(x+w,y)],cols[1].withAlphaComponent(rand(0.2,0.55)))}
 func pine(_ x:G,_ y:G,_ h:G,_ c:C){
 var v=[pt(x,y-h)]
 for i in 1...13 {let t=G(i)/13;v.append(pt(x+h*t*rand(0.075,0.164),y-h*(1-t)));v.append(pt(x+h*t*0.047,y-h*(1-t+0.043)))}
 for i in (1...13).reversed(){let t=G(i)/13;v.append(pt(x-h*t*0.042,y-h*(1-t+0.04)));v.append(pt(x-h*t*rand(0.08,0.156),y-h*(1-t)))}
 path(v,c);fill(rect(x-h*0.014,y-h*0.14,h*0.028,h*0.23),c)
 }
 func ridge(_ list:[(G,G)],_ c:C,_ rough:G,_ trees:G=0,_ end:G=600){
 var v:[P]=[]
 for (a,b) in zip(list,list.dropFirst()){
 let n=max(1,Int((b.0-a.0)/3))
 for i in 0..<n{let t=G(i)/G(n),x=a.0+(b.0-a.0)*t
 let y=a.1+(b.1-a.1)*t+rough*(sin(x/14)+sin(x/6)*0.4+rand(-0.52,0.52))
 v.append(pt(x,y))
 if trees>0 && rand()>0.31 {pine(x,y+1,rand(trees*0.20,trees),c)}
 }}
 v += [pt(list.last!.0,list.last!.1),pt(list.last!.0,end),pt(list.first!.0,end)]
 path(v,c)
 }
 let coast=k==2, desert=k==1
 for layer in 0...2{
 var land:[(G,G)]=[]
 for x in stride(from:0,through:1160,by:40){
 let b=G(layer)*30+(coast ? 292 : 232)
 land.append((G(x),b+rand(-34,25)+sin(G(x)/74)*24))
 }
 ridge(land,cols[3+min(1,layer)],4)
 }
 func peak(_ x:G,_ y:G,_ size:G){
 saved{cg.translateBy(x:x,y:y);cg.scaleBy(x:size,y:size)
 ridge([(-280,242),(-165,129),(-140,131),(-103,66),(-76,77),(-42,19),(-34,28),(0,0),(23,14),(98,115),(107,109),(182,190),(260,246)],cols[5],4)
 path([pt(-4,0),pt(44,111),pt(35,98),pt(79,209),pt(9,156),pt(-43,227),pt(-75,183),pt(-174,230),pt(-109,151),pt(-85,143),pt(-69,105),pt(-52,93)],cols[4])
 ridge([(-171,141),(-139,122),(-102,62),(-76,75),(-44,24),(-36,32),(0,-2),(17,15),(33,21),(91,103)],cols[8],2,0,157)
 path([pt(-179,161),pt(-118,97),pt(-130,131),pt(-91,89),pt(-70,100),pt(-34,48),pt(-61,107),pt(-44,92),pt(-80,157),pt(0,26),pt(12,68),pt(-3,59),pt(33,139),pt(22,76),pt(51,100),pt(29,48),pt(105,114),pt(146,181),pt(-177,199)],cols[5])
 for _ in 0..<48{let x=rand(-140,114),y=rand(72,151)+abs(x)*0.44
 path([pt(x,y),pt(x*1.52,y+rand(30,84)),pt(x-13,y+21)],cols[4].withAlphaComponent(rand(0.18,0.67)))}
 }}
 if desert{
 for (x,y,s) in [(G(538),G(189),G(1)),(878,136,1.1),(1013,225,0.7)]{
 saved{cg.translateBy(x:x,y:y);cg.scaleBy(x:s,y:s)
 ridge([(-146,300),(-72,221),(-48,26),(-38,17),(-34,1),(17,0),(26,21),(49,30),(63,188),(160,300)],cols[5],2)
 path([pt(-44,24),pt(-35,1),pt(14,1),pt(1,166),pt(-14,91),pt(-37,210),pt(-37,85),pt(-74,224)],cols[4])
 for _ in 0..<17 {let y=rand(27,192);fill(rect(-44,y,rand(16,92),rand(1,6)),cols[3].withAlphaComponent(0.18))}
 }}
 } else if !coast {peak(490,183,0.89);peak(1006,177,0.98);peak(k==3 ? 787 : 691,k==3 ? 100:126,1.19)}
 ridge([(0,180),(331,274),(419,260),(694,359),(816,378),(1030,308),(1141,276)],cols[5],5,desert ? 0:13)
 fade(rect(0,379,W,221),cols[9],cols[5]);fade(rect(0,379,W,108),cols[1].withAlphaComponent(0.42),cols[1].withAlphaComponent(0))
 for _ in 0..<1050 {let y=rand(380,600);let x=rand(0,W);fill(rect(x,y,rand(3,106),rand(0.3,2.2)),cols[rand()>0.5 ? 5 : 1].withAlphaComponent(rand(0.03,0.22)))}
 for _ in 0..<167 {let y=rand(381,570),w=(y-381)*0.34
 fill(rect(sx+rand(-w,w)-18,y,rand(5,46),rand(1,3)),cols[2].withAlphaComponent(rand(0.13,0.7)))}
 if coast {
 for (x,y,h) in [(G(647),G(412),G(121)),(578,410,65),(902,436,162)]{
 ridge([(x-h*0.4,y),(x-h*0.17,y-h*0.8),(x,y-h),(x+h*0.16,y-h*0.96),(x+h*0.37,y-h*0.19),(x+h*0.58,y)],cols[6],3,0,y)
 fill(rect(x-66,y,165,2),cols[8])
 }
 }
 ridge([(0,213),(226,303),(437,337),(630,412),(712,437)],cols[6],3,desert ? 0:37,439)
 ridge([(891,449),(993,406),(1141,332)],cols[6],2,desert ? 0:34,451)
 ridge([(0,360),(367,461),(566,526),(668,601)],cols[7],4,desert ? 0:72)
 ridge([(780,604),(962,513),(1072,480),(1141,412)],cols[7],3,desert ? 0:67)
 if !desert{
 for _ in 0..<33{let x=rand(1003,1176);pine(x,534,rand(45,125)+(x-1003)*1.26,cols[7])}
 pine(1081,494,322,cols[7]);pine(1017,523,205,cols[7]);pine(51,495,365,cols[7])
 }
 for i in 0..<7{let x=sx-153+G(i)*23,y=sy-87+sin(G(i)*0.7)*17+rand(-9,8),w=rand(4,10)
 path([pt(x-w,y-3),pt(x-3,y-2),pt(x,y+1),pt(x+4,y-2),pt(x+w,y-4)],cols[6],1.65)}
 grain(sky,0.95)
}
enum Screen:Int {case home,map,library,detail}
final class ControlElement:NSAccessibilityElement {
 weak var atlas:Atlas?
 var actionName = ""
 override func accessibilityPerformPress()->Bool{
 guard let atlas=atlas else{return false}
 atlas.performAction(actionName)
 return true
 }
}
final class Atlas:NSView {
 var elements=[String:ControlElement]()
 override func accessibilityChildren()->[Any]?{
 guard let window=window else{return []}
 return controls.map{control in
 let r=control.0, name=control.1
 let item=elements[name] ?? ControlElement()
 elements[name]=item;item.atlas=self;item.actionName=name;item.setAccessibilityRole(.button)
 item.setAccessibilityParent(self);item.setAccessibilityLabel(name)
 let frame=rect(origin.x+r.minX*scale,origin.y+r.minY*scale,r.width*scale,r.height*scale)
 item.setAccessibilityFrame(window.convertToScreen(convert(frame,to:nil)))
 return item
 }
 }
 override func viewDidMoveToWindow(){
 super.viewDidMoveToWindow()
 setAccessibilityElement(true);setAccessibilityRole(.group);setAccessibilityLabel("Field Atlas")
 }

 override var isFlipped:Bool {true}
 override var acceptsFirstResponder:Bool {true}
 var page=Screen.home,back=Screen.home,index=0,hero=0,stop=0,marks=[Int32](repeating:0,count:4),stars=[0,2],selected=0
 var trek:Trek{treks[index]}
 var controls:[(R,String,()->Void)]=[]
 var hover="",focused = -1,down="",message="",undo:(()->Void)?
 var previous:NSImage?,began=0.0,timer:Timer?,noteTimer:Timer?
 var startTab=0
 var transition:G{
 guard previous != nil else{return 1}
 let t=min(1,max(0,(CACurrentMediaTime()-began)/0.32))
 return 1-(1-t)*(1-t)*(1-t)
 }
 var scale:G{min(bounds.width/W,bounds.height/H)}
 var origin:P{pt((bounds.width-W*scale)/2,(bounds.height-H*scale)/2)}
 var zoom:G=1,shift=pt(0,0),drag:P?,panned=false
 func point(_ e:NSEvent)->P{let p=convert(e.locationInWindow,from:nil);return pt((p.x-origin.x)/scale,(p.y-origin.y)/scale)}
 func target(_ p:P)->String{controls.last{$0.0.contains(p)}?.1 ?? ""}
 func hit(_ r:R,_ name:String,_ action:@escaping ()->Void){
 controls.append((r,name,action))
 if name==hover || name==down{fill(r,color(0xffffff,down==name ? 0.25:0.12),min(21,r.height/2));border(r,ink.withAlphaComponent(0.17),min(21,r.height/2))}
 }
 func performAction(_ name:String){if let a=controls.last(where:{$0.1==name}){a.2()}}
 override func mouseMoved(with e:NSEvent){let s=target(point(e)); if hover != s{hover=s;needsDisplay=true}; (s.isEmpty ? (page == .map ? NSCursor.openHand:NSCursor.arrow) : NSCursor.pointingHand).set()}
 override func mouseDown(with e:NSEvent){let p=point(e);down=target(p);drag=p;panned=false;focused = -1;needsDisplay=true;if page == .map && down.isEmpty{NSCursor.closedHand.set()}}
 override func mouseDragged(with e:NSEvent){if page == .map,down.isEmpty,let old=drag{let p=point(e);shift=pt(shift.x+p.x-old.x,shift.y+p.y-old.y);drag=p;panned=true;clampMap();needsDisplay=true}}
 override func mouseUp(with e:NSEvent){let p=target(point(e));let d=down;down="";drag=nil;if !panned && p==d && !d.isEmpty {performAction(d)};mouseMoved(with:e);needsDisplay=true}
 override func keyDown(with e:NSEvent){
 let k=e.charactersIgnoringModifiers ?? ""
 switch e.keyCode {
 case 48: focused=(focused+(e.modifierFlags.contains(.shift) ? controls.count-1:1))%controls.count;needsDisplay=true
 case 36,49: if controls.indices.contains(focused){controls[focused].2()}else if page == .detail{toggle()}else if page != .library || !stars.isEmpty{open(active)}
 case 53: if !message.isEmpty{message="";needsDisplay=true}else{show(page == .detail ? back : .home)}
 case 123,124:let d=e.keyCode==123 ? -1:1
 if page == .detail{change{stop=(stop+d+4)%4}}else if page == .library{if !stars.isEmpty{change{selected=(selected+d+stars.count)%stars.count}}}else if page == .home{rotate(d)}else{change{index=(index+d+4)%4;resetMap()}}
 default:
 if let n=Int(k),n>0,n<=3{show(Screen(rawValue:n-1)!)}else if k=="s" && (page != .library || !stars.isEmpty){star(active)}else if k=="u",!message.isEmpty{revert()}else{super.keyDown(with:e)}
 }
 }
 var active:Int{page == .home ? hero : page == .library ? (stars.isEmpty ? hero:stars[selected]) : index}
 func change(_ work:()->Void){
 hover="";focused = -1;message="";timer?.invalidate()
 if window != nil && !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion{
 startTab=(page == .detail ? back:page).rawValue
 previous=bitmap(1140,760){render(false)};began=CACurrentMediaTime()
 timer=Timer.scheduledTimer(withTimeInterval:1/60,repeats:true){[weak self] t in
 guard let s=self else{t.invalidate();return}
 if CACurrentMediaTime()-s.began>0.32{t.invalidate();s.previous=nil};s.needsDisplay=true}
 }
 work();needsDisplay=true
 }
 func show(_ screen:Screen){change{page=screen;if screen == .map{resetMap()}}}
 func rotate(_ d:Int){change{hero=(hero+d+4)%4}}
 func open(_ i:Int){change{if page != .detail{back=page};page = .detail;index=i;stop=max(0,Int(nextStop(marks[i],4)))}}
 func notice(_ text:String,_ reverse:@escaping ()->Void){
 message=text;undo=reverse;noteTimer?.invalidate();noteTimer=Timer.scheduledTimer(withTimeInterval:4,repeats:false){[weak self]_ in self?.message="";self?.needsDisplay=true};needsDisplay=true
 }
 func revert(){undo?();message="";undo=nil;needsDisplay=true}
 func star(_ i:Int){
 let old=stars,sel=selected
 if let a=stars.firstIndex(of:i){stars.remove(at:a);selected=max(0,min(selected,stars.count-1))}else{stars.insert(i,at:0);selected=0}
 notice(stars.contains(i) ? "Saved to library":"Removed from library"){[weak self] in self?.stars=old;self?.selected=sel}
 }
 func toggle(){let old=marks[index],a=stop,i=index,done=old & (1<<a) != 0
 change{marks[i]=done ? unvisit(old,Int32(a),4):visit(old,Int32(a),4);let next=nextStop(marks[i],4);if !done && next>=0{stop=Int(next)}}
 notice(done ? "Stop reopened" : marks[i]==15 ? "Journey complete":"Stop visited"){[weak self] in self?.marks[i]=old;self?.stop=a}
 }
 override func draw(_ dirtyRect:R){
 fill(bounds,ink);cg.translateBy(x:origin.x,y:origin.y);cg.scaleBy(x:scale,y:scale);cg.clip(to:all);render()
 if let prev=previous{let t=transition;prev.place(rect(-10*t,-7*t,W+20*t,H+14*t),1-t)
 let count=controls.count
 dock()
 controls.removeLast(controls.count-count)}
 }
 func render(_ includeDock:Bool=true){
 controls.removeAll();fill(all,paper)
 switch page{case .home:home();case .detail:detail();case .map:mapView();case .library:library()}
 if includeDock {dock()}
 if controls.indices.contains(focused){border(controls[focused].0.insetBy(dx:-3,dy:-3),color(0x359DF8),14,3)}
 if !message.isEmpty{
 fill(rect(820,678,288,53),ink,26);label(message,842,696,14,paper,.medium)
 label("Undo",1051,695,15,mint,.bold);hit(rect(1035,682,68,45),"Undo"){[unowned self] in revert()}
 }
 }
 func circle(_ x:G,_ y:G,_ icon:String,_ name:String,_ dark:Bool,_ action:@escaping ()->Void){
 dot(x,y,21,dark ? ink.withAlphaComponent(0.62):paper);border(rect(x-21,y-21,42,42),(dark ? paper:ink).withAlphaComponent(0.22),21)
 symbol(icon,x,y,16,dark ? paper:ink);hit(rect(x-21,y-21,42,42),name,action)
 }
 func heart(_ i:Int,_ x:G,_ y:G,_ dark:Bool=true){
 circle(x,y,stars.contains(i) ? "bookmark.fill":"bookmark","Bookmark "+treks[i].title,dark){[unowned self] in star(i)}
 }
 func button(_ x:G,_ y:G,_ width:G,_ name:String,_ icon:String,_ dark:Bool,_ action:@escaping ()->Void){
 let r=rect(x,y,width,48), c=dark ? paper:ink;fill(r,dark ? ink:paper,24)
 label(name,x+21,y+14,16,c,.semibold);symbol(icon,x+width-26,y+24,15,c,.semibold);hit(r,name,action)
 }
 func brand(_ c:C){
 symbol("mountain.2.fill",107,40,22,c);label("Field Atlas",131,25,26,c,.medium,book,-0.6)
 }
 func dock(){
 let tabs=["Discover","Map","Library"],icons=["safari.fill","map.fill","books.vertical.fill"]
 saved{cg.setShadow(offset:CGSize(width:0,height:-6),blur:18,color:color(0x081B18,0.2).cgColor);fill(rect(369,671,402,66),ink,33)}
 border(rect(369,671,402,66),paper.withAlphaComponent(0.2),33)
 let xs:[G]=[377,519,631],widths:[G]=[142,112,132],current=(page == .detail ? back:page).rawValue
 let t=transition
 let px=xs[startTab]*(1-t)+xs[current]*t
 let pw=widths[startTab]*(1-t)+widths[current]*t
 fill(rect(px,679,pw,50),mint,25)
 for i in 0...2{let x=xs[i],w=widths[i],c=(abs((x+w/2)-(px+pw/2))<pw/2) ? ink : paper
 let r=rect(x,679,w,50)
 symbol(icons[i],x+29,704,18,c);label(tabs[i],x+48,694,16,c,.semibold)
 hit(r,tabs[i]){[unowned self] in show(Screen(rawValue:i)!)}
 }
 }
 func home(){
 let t=treks[hero];scene(hero,rect(0,0,W,456));fade(rect(0,0,740,456),color(0x051A24,0.68),color(0x051A24,0),true)
 brand(paper)
 cap("Vol. 01    /    Wild places",1094,33,paper,11,1)
 fill(rect(54,104,27,2),mint);cap(t.region,94,98,mint)
 label(t.name,51,121,78,paper,.regular,book,-2.8)
 label(t.alt,50,197,88,paper,.regular,italic,-2)
 label(t.km+" km    ·    "+t.hours+" min    ·    "+t.terrain,56,306,16,paper,.medium)
 button(54,355,191,"Explore route","arrow.right",false){[unowned self] in open(hero)}
 heart(hero,278,379);circle(1023,405,"chevron.left","Previous",true){[unowned self] in rotate(-1)}
 circle(1075,405,"chevron.right","Next",true){[unowned self] in rotate(1)}
 label("0"+String(hero+1)+"   /   04",980,397,13,paper,.semibold,"",0.8,1)
 label("More to explore",52,475,31,ink,.medium,book,-0.65)
 cap("The field collection",1086,488,muted,10,1)
 for n in 0..<3{
 let i=(hero+n+1)%4,t=treks[i],x:G=54+G(n)*350,r=rect(x,524,332,121)
 scene(i,r,15);saved{rounded(r,15).addClip();fade(r,color(0x0C1C22,0.73),color(0x0C1C22,0),true)}
 cap(t.region,x+18,588,paper,9);label(t.title,x+17,603,26,paper,.medium,book,-0.5)
 hit(r,"Explore "+t.title){[unowned self] in open(i)}
 heart(i,x+301,555)
 }
 }
 func detail(){
 scene(index,rect(461,0,679,760),0,[0.72,0.59,0.88,0.48][stop]);fade(rect(461,323,679,437),color(0x0C2228,0),color(0x081A1C,0.94))
 circle(115,42,"arrow.left","Back",false){[unowned self] in show(back)}
 label("Back",148,33,15,ink,.semibold);hit(rect(144,21,60,42),"Return"){[unowned self] in show(back)}
 heart(index,410,42,false)
 cap(trek.region,42,105,accent)
 label(trek.name,40,129,59,ink,.medium,book,-1.9)
 label(trek.alt,40,187,63,ink,.regular,italic,-1.4)
 for (i,num) in [trek.km+" km",trek.hours+" min",trek.rise+" m"].enumerated(){
 let x=42+G(i)*132
 cap(["Distance","Duration","Ascent"][i],x,278,muted,10); label(num,x,300,19,ink,.medium)
 }
 fill(rect(42,343,373,1),ink.withAlphaComponent(0.17));cap("Itinerary",42,365,muted);cap("\(completed(marks[index],4)) of 4",414,365,muted,11,1)
 fill(rect(68,415,1,153),ink.withAlphaComponent(0.22))
 for j in 0..<4{
 let r=rect(41,392+G(j)*50,376,46),on=stop==j,done=marks[index] & (1<<j) != 0
 if on{fill(r,color(0xDEE9DA),13)}
 dot(68,r.midY,13,done ? ink:paper);border(rect(55,r.midY-13,26,26),ink.withAlphaComponent(0.31),13)
 if done{symbol("checkmark",68,r.midY,12,mint)}else{label(String(j+1),68,r.midY-8,13,ink,.semibold,"",0,0.5)}
 label(trek.stops[j],97,r.midY-11,17,ink,on ? .semibold:.regular)
 if on{symbol("arrow.right",392,r.midY,15,ink)}
 hit(r,trek.stops[j]){[unowned self] in change{stop=j}}
 }
 let done=marks[index] & (1<<stop) != 0
 button(42,609,203,done ? "Reopen stop":"Mark as visited",done ? "arrow.uturn.backward":"checkmark",true){[unowned self] in toggle()}
 circle(282,633,"map","Show on map",false){[unowned self] in show(.map)}
 cap("Field note   /   0\(stop+1)",507,483,mint,12);label(trek.stops[stop],505,508,54,paper,.regular,book,-1)
 for (i,l) in trek.notes[stop].split(separator:"\n").enumerated(){label(String(l),508,580+G(i)*25,19,paper,.medium)}
 }
 func library(){
 fill(rect(625,0,515,H),color(0xE5E9DF));grain(all,0.31);brand(ink)
 cap("Your collection   /   0\(stars.count)",56,118,accent);label("Saved routes",50,143,65,ink,.regular,book,-2)
 if stars.isEmpty{
 label("Keep a place for later.",55,276,32,ink,.regular,italic)
 label("Bookmark any route to add it here.",56,326,17,muted)
 button(54,391,202,"Find a route","arrow.right",true){[unowned self] in show(.home)}
 symbol("bookmark",882,362,88,muted);return
 }
 for (n,i) in stars.enumerated(){
 let r=rect(40,239+G(n)*97,551,89),t=treks[i]
 if n==selected{fill(r,.white,15)}
 scene(i,rect(54,r.minY+12,89,65),9)
 label(t.title,166,r.minY+16,25,ink,.medium,book,-0.5)
 label(t.km+" km   ·   \(completed(marks[i],4)) of 4 stops",167,r.minY+51,14,muted)
 hit(r,t.title){[unowned self] in if selected==n{open(i)}else{change{selected=n}}}
 heart(i,552,r.midY,false)
 }
 let i=stars[selected],t=treks[i]
 saved{cg.setShadow(offset:CGSize(width:0,height:-9),blur:21,color:ink.withAlphaComponent(0.2).cgColor);fill(rect(694,74,377,496),paper)}
 scene(i,rect(710,90,345,362));cap(t.region,882,475,accent,10,0.5)
 label(t.title,882,500,37,ink,.regular,book,-1,0.5)
 button(783,596,198,"Open journey","arrow.right",true){[unowned self] in open(i)}
 }
 var chart:NSImage?
 func resetMap(){shift = .zero;zoom=1}
 func clampMap(){
 let x=950*zoom-570, y=650*zoom-380
 shift.x=max(-x,min(x,shift.x));shift.y=max(-y,min(y,shift.y))
 }
 override func scrollWheel(with e:NSEvent){
 if page == .map {shift=pt(shift.x+e.scrollingDeltaX,shift.y+e.scrollingDeltaY);clampMap();needsDisplay=true}
 }
 override func magnify(with e:NSEvent){
 guard page == .map else{return}
 let p=point(e), old=zoom
 zoom=max(1,min(2.5,zoom*(1+e.magnification)))
 shift=pt((p.x-570)*(1-zoom/old)+shift.x*zoom/old,(p.y-380)*(1-zoom/old)+shift.y*zoom/old)
 clampMap();needsDisplay=true
 }
 func mapView(){
 if chart==nil {chart=bitmap(1900,1300,2){terrain()}}
 func loc(_ p:P)->P{pt((p.x-570)*zoom+570+shift.x,(p.y-380)*zoom+380+shift.y)}
 fill(all,color(0xA6CAC9));let corner=loc(pt(-380,-270));chart!.place(rect(corner.x,corner.y,1900*zoom,1300*zoom))
 for i in 0...3{
 let t=treks[i],p=loc(t.position),on=i==index
 let c=on ? accent:ink
 dot(p.x,p.y,28,paper.withAlphaComponent(0.5));dot(p.x,p.y,22,c);symbol(on ? "location.fill":"mountain.2.fill",p.x,p.y,16,paper)
 let r=rect(p.x-84,p.y+29,168,32);fill(r,paper,16)
 label(t.title,p.x,p.y+34,18,ink,.semibold,book,-0.3,0.5)
 hit(rect(p.x-84,p.y-22,168,83),t.title){[unowned self] in change{index=i}}
 }
 fill(rect(0,0,295,76),paper,24);fill(rect(0,0,260,52),paper);brand(ink)
 fill(rect(37,377,280,341),paper,22);scene(index,rect(49,389,256,122),14)
 cap(trek.region,58,530,accent,10)
 label(trek.title,57,553,30,ink,.regular,book,-1)
 label(trek.km+" km    ·    "+trek.terrain,59,598,15,muted)
 button(56,647,190,"Explore route","arrow.right",true){[unowned self] in open(index)}
 heart(index,275,671,false)
 for i in 0...2{circle(1083,70+G(i)*53,["plus","minus","scope"][i],["Zoom in","Zoom out","Recenter"][i],false){[unowned self] in change{if i==2{resetMap()}else{let target=trek.position;zoom=max(1,min(2.5,zoom+(i==0 ? 0.5 : -0.5)));if zoom==1{resetMap()}else{shift=pt((570-target.x)*zoom,(380-target.y)*zoom);clampMap()}}}}}
 }
}
func terrain(){
 let b=rect(0,0,1900,1300);fill(b,color(0xA9CFCA))
 var dice=Dice(n:621)
 for l in 0...7{
 var points=[P]()
 for y in stride(from:G(0),through:1300,by:4){
 let x=630+cos(y/64)*54+sin(y/114)*83+sin(y/21)*21+sin(y/9)*7+dice.value(-5,5)+G(l)*17
 points.append(pt(x,y))
 }
 if l==4 {path(points+[pt(1900,1300),pt(1900,0)],color(0xE6E5CD))}
 path(points,color(l<4 ? 0xEBF4DB:0xD6CFAF,0.7),1.3)
 }
 saved{cg.translateBy(x:380,y:270)
 for j in 0...15{
 let x=dice.value(503,1412),y=dice.value(-192,1010)
 for i in 0..<19{
 let s=G(19-i)*9
 var pts:[P]=[]
 for t in 0...144{let a=G(t)/72*G.pi
 let r=s*(1+0.17*sin(3*a+G(j))+0.08*cos(7*a)+0.03*sin(12*a+s/26))
 pts.append(pt(x+r*cos(a)*0.77,y+r*sin(a)))
 }
 if i%4==0{path(pts,color(0x749C70,0.13))}
 path(pts+[pts[0]],color(0x7C8761,0.43),0.8)
 }
 }
 let river=[pt(1215,-283),pt(956,55),pt(963,138),pt(828,259),pt(802,308),pt(666,404),pt(602,400),pt(468,463),pt(374,461),pt(262,505)]
 path(river,color(0x91BBB8),10)
 let trail=[pt(380,273),pt(430,300),pt(529,285),pt(541,249),pt(621,258),pt(692,205),pt(772,294),pt(747,362),pt(783,377),pt(881,410),pt(903,510),pt(813,584),pt(704,571),pt(575,485),pt(553,401),pt(473,318),pt(380,273)]
 path(trail,paper,6);path(trail,accent,2,[6,6])
 cap("The North Range",628,63,muted,12);cap("Rose Basin",613,596,muted,10);cap("Salt Sea",94,246,muted,13)
 };grain(b,0.76)
}
let app=NSApplication.shared
let icon=CommandLine.arguments.contains("--icon")
let test=CommandLine.arguments.contains("--capture") || icon
app.setActivationPolicy(test ? .prohibited : .regular)
let atlas=Atlas(frame:all)
final class Delegate:NSObject, NSApplicationDelegate{
 func applicationShouldTerminateAfterLastWindowClosed(_ sender:NSApplication)->Bool{true}
}
let delegate=Delegate();app.delegate=delegate
if icon {
 let sizes=[16,32,128,256,512]
 try! FileManager.default.createDirectory(atPath:"Atlas.iconset",withIntermediateDirectories:true)
 for n in sizes {for f in 1...2{
 let picture=bitmap(n,n,f){
 let s=G(n)/1024;cg.scaleBy(x:s,y:s)
 saved{
 cg.setShadow(offset:CGSize(width:0,height:-13),blur:27,color:color(0,0.33).cgColor)
 fill(rect(94,91,836,836),ink,190)
 }
 rounded(rect(94,91,836,836),190).addClip()
 scene(0,rect(94,91,836,836),0,0.69)
 border(rect(95,92,834,834),paper.withAlphaComponent(0.32),190,5)
 }
 picture.writePNG("Atlas.iconset/icon_\(n)x\(n)"+(f==1 ? "":"@2x")+".png")
 }}
} else if test {
 func shot(_ name:String){bitmap(1140,760){atlas.render()}.writePNG(name+".png")}
 func click(_ name:String){precondition(atlas.controls.contains{$0.1==name},name);atlas.performAction(name)}
 shot("discover");click("Explore route");shot("journey")
 click("Mark as visited");precondition(atlas.marks[0]==1 && atlas.stop==1);shot("progress");click("Undo");precondition(atlas.marks[0]==0)
 click("Show on map");shot("map");click("Zoom in");precondition(atlas.zoom>1);click("Recenter");click("Library");shot("library")
 click("Bookmark After the Blue Hour");shot("removed");click("Bookmark Isles of Mist");shot("empty");click("Undo");precondition(atlas.stars==[2])
 for i in 0..<4{atlas.hero=i;atlas.page = .home;shot("hero\(i)")}
 for i in 0...3{
 atlas.open(i)
 for j in 0...3{
 precondition(atlas.stop==j)
 atlas.toggle()
 precondition(completed(atlas.marks[i],4)==Int32(j+1))
 }
 atlas.toggle();precondition(completed(atlas.marks[i],4)==3);atlas.revert()
 precondition(atlas.marks[i]==15)
 }
 atlas.page = .home;atlas.hero=0;atlas.message=""
 let _=bitmap(1140,760){atlas.render()}
 let clickPoint=pt(103,380)
 precondition(atlas.target(clickPoint)=="Explore route")
 func key(_ code:UInt16,_ text:String=""){
 atlas.keyDown(with:NSEvent.keyEvent(with:.keyDown,location:.zero,modifierFlags:[],timestamp:0,windowNumber:0,context:nil,characters:text,charactersIgnoringModifiers:text,isARepeat:false,keyCode:code)!)
 }
 key(124);precondition(atlas.hero==1);key(36);precondition(atlas.index==1 && atlas.page == .detail)
 key(53);precondition(atlas.page == .home);key(19,"2");precondition(atlas.page == .map)
 key(20,"3");precondition(atlas.page == .library)
 let testWindow=NSWindow(contentRect:rect(0,0,900,600),styleMask:.borderless,backing:.buffered,defer:false)
 testWindow.contentView=atlas;atlas.show(.home);atlas.timer?.invalidate();atlas.previous=nil
 let mini=bitmap(900,600){atlas.draw(atlas.bounds)}
 mini.writePNG("compact.png")
 precondition(atlas.accessibilityChildren()?.count==atlas.controls.count)
 precondition(!testWindow.isVisible && app.activationPolicy() == .prohibited)
 let screenPoint=atlas.convert(pt(103*atlas.scale,380*atlas.scale),to:nil)
 func event(_ type:NSEvent.EventType)->NSEvent{NSEvent.mouseEvent(with:type,location:screenPoint,modifierFlags:[],timestamp:0,windowNumber:testWindow.windowNumber,context:nil,eventNumber:1,clickCount:1,pressure:0.8)!}
 atlas.mouseDown(with:event(.leftMouseDown));atlas.mouseUp(with:event(.leftMouseUp));precondition(atlas.page == .detail)
 print("PASS all 16 stops, undo, reopen, map, bookmarks, empty recovery, scaled mouse events, accessibility control count and keyboard")
} else {
 let win=NSWindow(contentRect:all,styleMask:[.titled,.closable,.miniaturizable,.resizable,.fullSizeContentView],backing:.buffered,defer:false)
 win.title="Field Atlas";win.titleVisibility = .hidden;win.titlebarAppearsTransparent=true;win.isMovableByWindowBackground=false
 win.contentView=atlas;win.contentAspectRatio=NSSize(width:1140,height:760);win.contentMinSize=NSSize(width:900,height:600)
 win.center();win.acceptsMouseMovedEvents=true;win.makeFirstResponder(atlas)
 let menu=NSMenu(),item=NSMenuItem(),sub=NSMenu();menu.addItem(item);item.submenu=sub;sub.addItem(withTitle:"Quit Field Atlas",action:#selector(NSApplication.terminate(_:)),keyEquivalent:"q");let file=NSMenuItem(),fileMenu=NSMenu(title:"File")
 menu.addItem(file);file.submenu=fileMenu;fileMenu.addItem(withTitle:"Close Window",action:#selector(NSWindow.performClose(_:)),keyEquivalent:"w")
 app.mainMenu=menu
 win.makeKeyAndOrderFront(nil);app.activate(ignoringOtherApps:true);app.run()
}
