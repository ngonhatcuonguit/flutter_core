// Run from the repository root on macOS with swift tool/draw_app_icon.swift
import AppKit

// A paper roof, a yen sign, and a clearly labeled training ribbon.
func render(_ size: Int, to file: String) throws {
    let surface = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8,
        bytesPerRow: size*4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
        bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    let ctx = NSGraphicsContext(cgContext:surface,flipped:false)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = ctx
    let canvas = ctx.cgContext
    let scale = CGFloat(size) / 100
    canvas.scaleBy(x: scale, y: scale)
    NSColor.white.setFill()
    NSRect(x:0,y:0,width:100,height:100).fill()
    let cherry = NSColor(srgbRed:0.89,green:0.02,blue:0.22,alpha:1)
    let berry = NSColor(srgbRed:0.69,green:0.01,blue:0.14,alpha:1)
    func polygon(_ points: [(CGFloat,CGFloat)], _ color: NSColor) {
      let path=NSBezierPath()
      for (index,p) in points.enumerated() {
        let point=NSPoint(x:p.0,y:p.1)
        if index == 0 { path.move(to:point) } else { path.line(to:point) }
      }
      path.close()
      color.setFill()
      path.fill()
    }
    polygon([(12,71),(50,90),(88,71),(88,66),(12,66)],cherry)
    polygon([(50,90),(88,71),(88,66),(61,66)],berry)
    polygon([(21,62),(32,62),(27,39),(16,39)],cherry)
    polygon([(72,62),(83,62),(78,39),(67,39)],cherry)
    polygon([(12,35),(85,35),(85,29),(12,29)],berry)
    let yen = NSBezierPath()
    yen.lineWidth=4.4
    yen.move(to:NSPoint(x:40,y:62))
    yen.line(to:NSPoint(x:50,y:52))
    yen.line(to:NSPoint(x:60,y:62))
    yen.move(to:NSPoint(x:50,y:52))
    yen.line(to:NSPoint(x:50,y:38))
    for y in [50,44] {
      yen.move(to:NSPoint(x:40,y:y))
      yen.line(to:NSPoint(x:60,y:y))
    }
    cherry.setStroke()
    yen.stroke()
    let text="DEMO" as NSString
    let attrs:[NSAttributedString.Key:Any] = [.font:NSFont.systemFont(ofSize:16,weight:.black),
                                             .foregroundColor:berry, .kern:1.4]
    text.draw(at:NSPoint(x:(100-text.size(withAttributes:attrs).width)/2,y:6),withAttributes:attrs)
    NSGraphicsContext.restoreGraphicsState()
    let bitmap = NSBitmapImageRep(cgImage:surface.makeImage()!)
    try bitmap.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:file))
}
let iconDir = "ios/Runner/Assets.xcassets/AppIcon.appiconset"
let meta = try JSONSerialization.jsonObject(with:Data(contentsOf:URL(fileURLWithPath:iconDir + "/Contents.json"))) as! [String:Any]
for entry in meta["images"] as! [[String:String]] {
  let width = Double(entry["size"]!.split(separator:"x")[0])!
  let density = Double(entry["scale"]!.dropLast())!
  try render(Int(width*density),to:iconDir + "/" + entry["filename"]!)
}
for (name,size) in ["mdpi":48,"hdpi":72,"xhdpi":96,"xxhdpi":144,"xxxhdpi":192] {
  try render(size,to:"android/app/src/main/res/mipmap-" + name + "/ic_launcher.png")
}
try render(288,to:"assets/demo/training.png")
