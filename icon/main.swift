import AppKit
import CoreGraphics

// Standalone icon generator — reuses the same ClockRenderer/Palettes used by
// the screensaver and companion app, so the icon always matches the real
// rendering. Run via build-icon.sh; not part of the shipped app/screensaver.

let size = 1024
let outputPath = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "AppIcon_1024.png"

guard let ctx = CGContext(
    data: nil,
    width: size, height: size,
    bitsPerComponent: 8,
    bytesPerRow: 0,
    space: CGColorSpaceCreateDeviceRGB(),
    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
) else {
    fatalError("Could not create bitmap context")
}

// 10:10:30 — the classic watch marketing position
var comps = DateComponents()
comps.year = 2026; comps.month = 1; comps.day = 1
comps.hour = 10; comps.minute = 10; comps.second = 30
let now = Calendar.current.date(from: comps)!

let pal = Palettes.dials["Sky Blue"]!

// ClockRenderer's polar() math assumes a flipped (Y-down) coordinate space,
// matching ClockScreenSaverView's `isFlipped = true`. A raw CGBitmapContext
// defaults to Y-up, so flip it the same way or the face renders upside-down.
ctx.translateBy(x: 0, y: CGFloat(size))
ctx.scaleBy(x: 1, y: -1)

ClockRenderer.draw(
    in: ctx,
    size: CGSize(width: size, height: size),
    pal: pal,
    now: now,
    clockSize: "Classic",
    showSeconds: true,
    night: false,
    movement: "Mechanical"
)

guard let cgImage = ctx.makeImage() else {
    fatalError("Could not create image from context")
}

let rep = NSBitmapImageRep(cgImage: cgImage)
guard let pngData = rep.representation(using: .png, properties: [:]) else {
    fatalError("Could not encode PNG")
}

try! pngData.write(to: URL(fileURLWithPath: outputPath))
print("Wrote \(outputPath)")
