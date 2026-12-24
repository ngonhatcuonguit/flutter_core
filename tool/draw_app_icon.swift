// Run from the repository root on macOS with swift tool/draw_app_icon.swift
import AppKit

// The vector also supplies the in-app launcher and search result.
// Let the asset catalog and SpringBoard apply the native mask and lighting.
let store = CommandLine.arguments.contains("--store")
let source = store ? "app_store" : "app_training"
guard let artwork = NSImage(contentsOfFile: "assets/icons/\(source).svg") else {
    fatalError("Unable to load the launcher SVG")
}
artwork.cacheMode = .never
func render(_ size: Int, to file: String) throws {
    let surface = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8,
        bytesPerRow: size * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
        bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: surface, flipped: false)
    let bounds = NSRect(x: 0, y: 0, width: size, height: size)
    NSColor.white.setFill()
    bounds.fill()
    artwork.draw(in: bounds, from: .zero, operation: .sourceOver, fraction: 1)
    if store {
        let edge = CGFloat(size)
        let tag = NSRect(x: 0, y: 0, width: edge, height: edge * 0.29)
        NSColor(srgbRed: 0.03, green: 0.15, blue: 0.41, alpha: 1).setFill()
        tag.fill()
        let title = NSAttributedString(string: "DEMO", attributes: [
            .font: NSFont.systemFont(ofSize: edge * 0.20, weight: .heavy),
            .foregroundColor: NSColor.white
        ])
        title.draw(at: NSPoint(x: (edge - title.size().width) / 2,
                               y: (tag.height - title.size().height) / 2))
    }
    NSGraphicsContext.restoreGraphicsState()
    let bitmap = NSBitmapImageRep(cgImage: surface.makeImage()!)
    try bitmap.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: file))
}
let iconDir = store ? "ios/DemoPBank/Assets.xcassets/AppIcon.appiconset" : "ios/Runner/Assets.xcassets/AppIcon.appiconset"
let meta = try JSONSerialization.jsonObject(with:Data(contentsOf:URL(fileURLWithPath:iconDir + "/Contents.json"))) as! [String:Any]
for entry in meta["images"] as! [[String:String]] {
  let width = Double(entry["size"]!.split(separator:"x")[0])!
  let density = Double(entry["scale"]!.dropLast())!
  try render(Int(width*density),to:iconDir + "/" + entry["filename"]!)
}
if store { exit(0) }
for (name,size) in ["mdpi":48,"hdpi":72,"xhdpi":96,"xxhdpi":144,"xxxhdpi":192] {
  try render(size,to:"android/app/src/main/res/mipmap-" + name + "/ic_launcher.png")
}
