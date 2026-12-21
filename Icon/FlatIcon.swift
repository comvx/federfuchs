import AppKit

// Classic .icns fallback for machines with only Command Line Tools.
// Icon Composer applies its own mask and lighting to the same layers.
let root = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
let target = URL(fileURLWithPath: CommandLine.arguments[2], isDirectory: true)
let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 1024, pixelsHigh: 1024,
   bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
   colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
func color(_ rgb: Int) -> NSColor {
    NSColor(srgbRed: CGFloat(rgb >> 16) / 255, green: CGFloat(rgb >> 8 & 255) / 255,
            blue: CGFloat(rgb & 255) / 255, alpha: 1)
}

let frame = NSRect(x: 96, y: 96, width: 832, height: 832)
let mask = NSBezierPath(roundedRect: frame, xRadius: 188, yRadius: 188)
let shadow = NSShadow()
shadow.shadowBlurRadius = 26
shadow.shadowOffset = NSSize(width: 0, height: -14)
shadow.shadowColor = NSColor.black.withAlphaComponent(0.27)
NSGraphicsContext.saveGraphicsState()
shadow.set()
color(0x113834).setFill()
mask.fill()
NSGraphicsContext.restoreGraphicsState()
mask.addClip()
NSGradient(colors: [color(0x103c3d), color(0x1d6961), color(0x439d83)])!.draw(in: frame, angle: 90)
NSColor.white.withAlphaComponent(0.2).setStroke()
mask.lineWidth = 9
mask.stroke()
for layer in ["Fox", "Quill"] {
    let image = NSImage(contentsOf: root.appending(path: "Assets/\(layer).svg"))!
    image.draw(in: frame)
}
NSGraphicsContext.current = nil
let image = NSImage(size: bitmap.size)
image.addRepresentation(bitmap)
for size in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let suffix = scale == 1 ? "" : "@2x"
        let url = target.appending(path: "icon_\(size)x\(size)\(suffix).png")
        let width = size * scale
        let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: width, pixelsHigh: width,
            bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
            colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
        NSGraphicsContext.current?.imageInterpolation = .high
        image.draw(in: NSRect(x: 0, y: 0, width: width, height: width))
        NSGraphicsContext.current = nil
        try rep.representation(using: .png, properties: [:])!.write(to: url)
    }
}
