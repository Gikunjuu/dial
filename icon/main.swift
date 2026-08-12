import AppKit

// Rasterizes an SVG at a given pixel size, straight from the vector, so
// every icon size stays crisp instead of being downsampled from one master.
// AppKit has loaded SVGs natively into NSImage since Catalina — no
// third-party dependency needed.
//
// Usage: generate-icon <input.svg> <size> <output.png>

let args = CommandLine.arguments
guard args.count == 4, let size = Double(args[2]) else {
    FileHandle.standardError.write("Usage: generate-icon <input.svg> <size> <output.png>\n".data(using: .utf8)!)
    exit(1)
}

let svgPath = args[1]
let outputPath = args[3]
let pixelSize = CGFloat(size)

guard let svgImage = NSImage(contentsOfFile: svgPath) else {
    fatalError("Could not load SVG at \(svgPath)")
}

guard let ctx = CGContext(
    data: nil,
    width: Int(pixelSize), height: Int(pixelSize),
    bitsPerComponent: 8,
    bytesPerRow: 0,
    space: CGColorSpaceCreateDeviceRGB(),
    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
) else {
    fatalError("Could not create bitmap context")
}

// A raw CGBitmapContext is Y-up (unflipped) by default — tell AppKit that
// so NSImage draws right-side up instead of upside-down.
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)

svgImage.draw(in: CGRect(x: 0, y: 0, width: pixelSize, height: pixelSize),
              from: .zero, operation: .sourceOver, fraction: 1.0)

NSGraphicsContext.restoreGraphicsState()

guard let cgImage = ctx.makeImage() else {
    fatalError("Could not create image from context")
}

let rep = NSBitmapImageRep(cgImage: cgImage)
guard let pngData = rep.representation(using: .png, properties: [:]) else {
    fatalError("Could not encode PNG")
}

try! pngData.write(to: URL(fileURLWithPath: outputPath))
print("Wrote \(outputPath) at \(Int(pixelSize))x\(Int(pixelSize))")
