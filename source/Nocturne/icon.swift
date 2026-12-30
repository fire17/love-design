import AppKit
let app = NSApplication.shared
app.setActivationPolicy(.prohibited)
let directory=URL(fileURLWithPath:"Nocturne.iconset")
try FileManager.default.createDirectory(at:directory,withIntermediateDirectories:true)
func col(_ n:Int)->NSColor{
 NSColor(srgbRed:CGFloat(n >> 16)/255,green:CGFloat(n>>8&255)/255,blue:CGFloat(n&255)/255,alpha:1)
}
for dimension in [16,32,128,256,512] {
 for scale in 1...2 {
  let side=dimension*scale
  let rep=NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:side,pixelsHigh:side,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
  NSGraphicsContext.saveGraphicsState()
  NSGraphicsContext.current=NSGraphicsContext(bitmapImageRep:rep)
  let context=NSGraphicsContext.current!.cgContext
  context.scaleBy(x:CGFloat(side)/100,y:CGFloat(side)/100)
  let shape=NSBezierPath(roundedRect:NSMakeRect(7,7,86,86),xRadius:19,yRadius:19)
  NSGradient(colors:[col(0xfa937c),col(0x7258a2),col(0x28357c),col(0x080d2d)])!.draw(in:shape,angle:90)
  shape.addClip()
  func star(_ x:CGFloat,_ y:CGFloat,_ size:CGFloat){
   let path=NSBezierPath()
   path.move(to:NSPoint(x:x,y:y+size))
   for j in 1..<8 {
    let a=CGFloat(j)*CGFloat.pi/4, r=j%2==0 ? size:size*0.27
    path.line(to:NSPoint(x:x+sin(a)*r*0.8,y:y+cos(a)*r))
   }
   path.close(); col(0xffedbd).setFill();path.fill()
  }
  let pts:[NSPoint]=[NSPoint(x:20,y:57),NSPoint(x:34,y:40),NSPoint(x:45,y:53),NSPoint(x:60,y:41),NSPoint(x:76,y:66)]
  let line = NSBezierPath();line.move(to:pts[0]);for p in pts.dropFirst(){line.line(to:p)}
  NSColor.white.setStroke();line.lineWidth=1.7;line.stroke()
  for (j,p) in pts.enumerated(){star(p.x,p.y,j==4 ? 13:7)}
  star(28,72,2.5);star(44,78,3);star(60,64,2);star(80,47,2)
  let ridge=NSBezierPath()
  ridge.move(to:NSPoint(x:0,y:24))
  for (x,y) in [(17,32),(30,21),(37,26),(49,16),(52,18),(61,17),(77,30),(91,23),(100,28),(100,0),(0,0)]{ridge.line(to:NSPoint(x:x,y:y))}
  ridge.close();col(0x13193a).setFill();ridge.fill()
  NSGraphicsContext.restoreGraphicsState()
  let name="icon_\(dimension)x\(dimension)"+(scale==2 ? "@2x":"")+".png"
  try rep.representation(using:.png,properties:[:])!.write(to:directory.appendingPathComponent(name))
 }
}
