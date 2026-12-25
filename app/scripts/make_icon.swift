#!/usr/bin/env swift
// Generate Sofia's macOS AppIcon.icns from the brand Drop geometry.
// Usage: swift app/scripts/make_icon.swift [output.icns]
import AppKit
import CoreGraphics
import Foundation

let outPath = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "app/Resources/AppIcon.icns"

func color(_ hex: UInt32, alpha: CGFloat = 1.0) -> CGColor {
    CGColor(
        colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!,
        components: [
            CGFloat((hex >> 16) & 0xFF) / 255.0,
            CGFloat((hex >> 8) & 0xFF) / 255.0,
            CGFloat(hex & 0xFF) / 255.0,
            alpha,
        ]
    )!
}

func drawIcon(size px: Int) -> NSBitmapImageRep {
    let s = CGFloat(px)
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: px,
        pixelsHigh: px,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    )!
    rep.size = NSSize(width: s, height: s)

    NSGraphicsContext.saveGraphicsState()
    let ctx = NSGraphicsContext(bitmapImageRep: rep)!.cgContext
    let cs = CGColorSpace(name: CGColorSpace.sRGB)!

    // Flip to top-left origin so DropShape coordinates match SwiftUI directly.
    ctx.translateBy(x: 0, y: s)
    ctx.scaleBy(x: 1, y: -1)

    // Standard macOS Big Sur+ icon inset (~9.7% margin, continuous-feel rounded rect).
    let inset = s * (100.0 / 1024.0)
    let box = CGRect(x: inset, y: inset, width: s - 2 * inset, height: s - 2 * inset)
    let radius = box.width * 0.225
    let squircle = CGPath(roundedRect: box, cornerWidth: radius, cornerHeight: radius, transform: nil)

    // Subtle outer elevation shadow.
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -s * 0.018), blur: s * 0.032, color: color(0x000000, alpha: 0.32))
    ctx.addPath(squircle)
    ctx.setFillColor(color(0x0E1222))
    ctx.fillPath()
    ctx.restoreGState()

    // Clip to squircle for background + glow + rim.
    ctx.saveGState()
    ctx.addPath(squircle)
    ctx.clip()

    // Simplora deep-navy to electric-blue gradient background.
    let bgGrad = CGGradient(
        colorsSpace: cs,
        colors: [color(0x60A5FA), color(0x1A6BFF), color(0x0B3D91)] as CFArray,
        locations: [0.0, 0.45, 1.0]
    )!
    ctx.drawLinearGradient(
        bgGrad,
        start: CGPoint(x: box.maxX, y: box.minY),
        end: CGPoint(x: box.minX, y: box.maxY),
        options: []
    )

    // Subtle crisp glass inner rim.
    ctx.addPath(squircle)
    ctx.setStrokeColor(color(0xFFFFFF, alpha: 0.28))
    ctx.setLineWidth(max(1.0, s * 0.012))
    ctx.strokePath()

    // Orbital ring (dead center, original proportions).
    let cx = box.midX
    let cy = box.midY
    let ringR = box.width * 0.30
    let ringRect = CGRect(x: cx - ringR, y: cy - ringR, width: ringR * 2, height: ringR * 2)
    ctx.setStrokeColor(color(0xFFFFFF, alpha: 0.28))
    ctx.setLineWidth(max(1.5, box.width * 0.036))
    ctx.strokeEllipse(in: ringRect)

    // Crisp 4-point AI spark in pure white (dead center).
    let sparkR = box.width * 0.26
    let ir = sparkR * 0.34
    let spark = CGMutablePath()
    spark.move(to: CGPoint(x: cx, y: cy - sparkR))
    spark.addQuadCurve(to: CGPoint(x: cx + sparkR, y: cy), control: CGPoint(x: cx + ir * 0.55, y: cy - ir * 0.55))
    spark.addQuadCurve(to: CGPoint(x: cx, y: cy + sparkR), control: CGPoint(x: cx + ir * 0.55, y: cy + ir * 0.55))
    spark.addQuadCurve(to: CGPoint(x: cx - sparkR, y: cy), control: CGPoint(x: cx - ir * 0.55, y: cy + ir * 0.55))
    spark.addQuadCurve(to: CGPoint(x: cx, y: cy - sparkR), control: CGPoint(x: cx - ir * 0.55, y: cy - ir * 0.55))
    spark.closeSubpath()

    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -s * 0.01), blur: s * 0.03, color: color(0x0B3D91, alpha: 0.45))
    ctx.addPath(spark)
    ctx.setFillColor(color(0xFFFFFF))
    ctx.fillPath()
    ctx.restoreGState()

    // Satellite accent dot on the orbit.
    let dotR = box.width * 0.048
    let dotCenter = CGPoint(x: cx + box.width * 0.21, y: cy - box.height * 0.21)
    ctx.setFillColor(color(0xFFFFFF, alpha: 0.94))
    ctx.fillEllipse(in: CGRect(x: dotCenter.x - dotR, y: dotCenter.y - dotR, width: dotR * 2, height: dotR * 2))

    // Smooth deeply-rounded bottom-right white corner swoop containing the Simplora S mark.
    let w = box.width, h = box.height, x0 = box.minX, y0 = box.minY
    let tab = CGMutablePath()
    tab.move(to: CGPoint(x: x0 + w * 0.50, y: y0 + h))
    tab.addCurve(
        to: CGPoint(x: x0 + w * 0.72, y: y0 + h * 0.68),
        control1: CGPoint(x: x0 + w * 0.59, y: y0 + h * 0.94),
        control2: CGPoint(x: x0 + w * 0.63, y: y0 + h * 0.75)
    )
    tab.addCurve(
        to: CGPoint(x: x0 + w, y: y0 + h * 0.52),
        control1: CGPoint(x: x0 + w * 0.80, y: y0 + h * 0.61),
        control2: CGPoint(x: x0 + w * 0.93, y: y0 + h * 0.60)
    )
    tab.addLine(to: CGPoint(x: x0 + w, y: y0 + h))
    tab.closeSubpath()

    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: -s * 0.010, height: s * 0.010), blur: s * 0.036, color: color(0x06255C, alpha: 0.34))
    ctx.addPath(tab)
    ctx.setFillColor(color(0xFFFFFF))
    ctx.fillPath()
    ctx.restoreGState()

    ctx.saveGState()
    ctx.addPath(tab)
    ctx.clip()
    let tabGrad = CGGradient(
        colorsSpace: cs,
        colors: [color(0xFFFFFF), color(0xF1F5F9)] as CFArray,
        locations: [0.0, 1.0]
    )!
    ctx.drawLinearGradient(
        tabGrad,
        start: CGPoint(x: x0 + w * 0.62, y: y0 + h * 0.62),
        end: CGPoint(x: x0 + w, y: y0 + h),
        options: []
    )
    ctx.restoreGState()

    // Exact Simplora vector S mark centered inside the white rounded swoop.
    let dSimplora = "M108.06 11.6 L106.62 13.69 L105 15.64 L103.21 17.44 L101.28 19.08 L99.22 20.57 L97.04 21.88 L94.77 22.99 L92.4 23.9 L89.97 24.64 L87.48 25.19 L84.97 25.57 L82.43 25.81 L79.88 25.95 L77.33 26 L74.77 26 L72.21 26 L69.66 26 L67.1 26 L64.54 26 L61.98 26 L59.43 26 L56.87 26 L54.31 26 L51.76 26.03 L49.21 26.15 L46.68 26.41 L44.19 26.85 L41.76 27.54 L39.42 28.49 L37.2 29.69 L35.14 31.13 L33.24 32.81 L31.54 34.67 L30.08 36.72 L28.89 38.93 L27.93 41.27 L27.22 43.7 L26.8 46.19 L26.66 48.7 L26.75 51.22 L27.11 53.71 L27.79 56.15 L28.71 58.51 L29.82 60.78 L31.15 62.94 L32.65 64.99 L34.27 66.96 L35.97 68.86 L37.74 70.71 L39.55 72.52 L41.4 74.28 L43.28 76.01 L45.18 77.72 L47.08 79.42 L48.97 81.14 L50.84 82.89 L52.67 84.68 L54.48 86.48 L56.29 88.29 L66.3 98.49 L56.76 98.99 L54.2 99 L51.64 99 L49.09 98.99 L46.53 98.93 L43.99 98.76 L41.46 98.5 L38.94 98.12 L36.44 97.59 L33.98 96.92 L31.57 96.12 L29.2 95.18 L26.88 94.12 L24.62 92.94 L22.42 91.65 L20.29 90.25 L18.26 88.73 L16.31 87.08 L14.46 85.32 L12.72 83.46 L11.09 81.51 L9.58 79.46 L8.19 77.32 L6.93 75.11 L5.79 72.82 L4.77 70.49 L3.84 68.11 L3.02 65.7 L2.3 63.25 L1.66 60.77 L1.11 58.28 L0.67 55.77 L0.35 53.24 L0.14 50.7 L0.08 48.15 L0.19 45.61 L0.43 43.07 L0.78 40.55 L1.25 38.04 L1.84 35.55 L2.53 33.1 L3.35 30.68 L4.29 28.32 L5.36 26 L6.56 23.75 L7.87 21.57 L9.28 19.44 L10.79 17.39 L12.41 15.41 L14.13 13.54 L15.97 11.78 L17.91 10.15 L19.98 8.65 L22.13 7.3 L24.36 6.06 L26.65 4.93 L29 3.95 L31.4 3.11 L33.85 2.4 L36.33 1.84 L38.85 1.46 L41.39 1.17 L43.92 0.9 L46.46 0.66 L49.01 0.46 L51.55 0.26 L54.1 0.1 L56.65 0.02 L59.2 0 L61.76 0 L64.32 0 L66.88 0 L69.43 0 L71.99 0 L74.55 0 L77.1 0 L79.66 0 L82.22 0 L84.78 0 L87.33 0 L89.89 0 L92.45 0 L95 0 L97.56 0 L113.21 0.7 Z M13.08 140.88 L14.37 138.69 L15.83 136.61 L17.47 134.65 L19.26 132.83 L21.19 131.17 L23.26 129.69 L25.45 128.43 L27.76 127.38 L30.16 126.53 L32.64 125.9 L35.15 125.47 L37.68 125.2 L40.24 125.05 L42.8 125 L45.37 125 L47.93 125 L50.5 125 L53.06 125 L55.63 125 L58.2 125 L60.76 125 L63.33 125 L65.89 124.99 L68.46 124.93 L71.01 124.76 L73.55 124.49 L76.07 124.08 L78.55 123.46 L80.95 122.64 L83.26 121.61 L85.45 120.34 L87.48 118.82 L89.32 117.08 L90.96 115.15 L92.38 113.06 L93.58 110.82 L94.52 108.46 L95.19 106.02 L95.64 103.53 L95.86 100.99 L95.83 98.45 L95.58 95.91 L95.11 93.42 L94.4 90.99 L93.41 88.66 L92.18 86.44 L90.74 84.35 L89.13 82.37 L87.41 80.48 L85.62 78.64 L83.81 76.81 L82 75 L80.19 73.19 L78.37 71.37 L76.56 69.56 L74.74 67.74 L72.93 65.93 L71.11 64.11 L69.3 62.3 L67.49 60.49 L65.68 58.67 L56.93 49.85 L69.38 50 L71.94 50.01 L74.5 50.08 L77.06 50.23 L79.6 50.47 L82.14 50.83 L84.65 51.32 L87.13 51.94 L89.58 52.68 L91.97 53.57 L94.31 54.6 L96.58 55.77 L98.78 57.07 L100.93 58.48 L103 59.98 L105.01 61.57 L106.93 63.26 L108.76 65.04 L110.47 66.94 L112.07 68.93 L113.56 71.01 L114.94 73.17 L116.22 75.38 L117.38 77.66 L118.42 80 L119.34 82.39 L120.14 84.82 L120.81 87.29 L121.37 89.78 L121.85 92.3 L122.26 94.83 L122.53 97.37 L122.67 99.92 L122.66 102.46 L122.47 105 L122.13 107.54 L121.66 110.06 L121.11 112.56 L120.47 115.04 L119.71 117.48 L118.8 119.87 L117.75 122.2 L116.58 124.47 L115.26 126.66 L113.84 128.79 L112.32 130.85 L110.71 132.84 L108.99 134.73 L107.17 136.52 L105.25 138.22 L103.26 139.83 L101.19 141.34 L99.06 142.75 L96.86 144.07 L94.6 145.25 L92.27 146.31 L89.9 147.27 L87.48 148.12 L85.03 148.87 L82.56 149.53 L80.06 150.09 L77.54 150.49 L74.99 150.76 L72.44 150.93 L69.88 150.99 L67.31 151 L64.75 151 L62.18 151 L59.62 151 L57.05 151 L54.48 151 L51.92 151 L49.35 151 L46.79 151 L44.22 151 L41.66 151 L39.09 151 L36.52 151 L33.96 151 L31.39 151 L28.83 151 L26.26 151 L9.87 150.66 Z"
    let sPath = CGMutablePath()
    for sub in dSimplora.components(separatedBy: "Z") {
        let trimmed = sub.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { continue }
        var first = true
        for tok in trimmed.components(separatedBy: CharacterSet(charactersIn: "ML")).filter({ !$0.trimmingCharacters(in: .whitespaces).isEmpty }) {
            let coords = tok.trimmingCharacters(in: .whitespaces).split(separator: " ").compactMap { Double($0) }
            if coords.count == 2 {
                let pt = CGPoint(x: coords[0], y: coords[1])
                if first { sPath.move(to: pt); first = false } else { sPath.addLine(to: pt) }
            }
        }
        sPath.closeSubpath()
    }
    let sScale = (w * 0.21) / 156.0
    let sCenterX = x0 + w * 0.81
    let sCenterY = y0 + h * 0.81
    ctx.saveGState()
    ctx.translateBy(x: sCenterX - 62.0 * sScale, y: sCenterY - 75.5 * sScale)
    ctx.scaleBy(x: sScale, y: sScale)
    ctx.addPath(sPath)
    ctx.clip(using: .evenOdd)
    let sGrad = CGGradient(
        colorsSpace: cs,
        colors: [color(0x1D4ED8), color(0x0B3D91)] as CFArray,
        locations: [0.0, 1.0]
    )!
    ctx.drawLinearGradient(
        sGrad,
        start: CGPoint(x: 0, y: 0),
        end: CGPoint(x: 0, y: 151),
        options: []
    )
    ctx.restoreGState()

    ctx.restoreGState()  // unclip squircle
    NSGraphicsContext.restoreGraphicsState()
    return rep
}

let fm = FileManager.default
let tmpDir = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("Sofia-\(ProcessInfo.processInfo.processIdentifier).iconset")
try? fm.removeItem(at: tmpDir)
try fm.createDirectory(at: tmpDir, withIntermediateDirectories: true)

// iconset names: icon_<pt>x<pt>.png and the 2x variant with an "@2x" suffix.
let specs: [(String, Int)] = [16, 32, 128, 256, 512].flatMap { pt in
    [1, 2].map { scale in ("icon_\(pt)x\(pt)\(scale == 2 ? "@" + "2x" : "").png", pt * scale) }
}

for (name, px) in specs {
    let rep = drawIcon(size: px)
    let data = rep.representation(using: .png, properties: [:])!
    try data.write(to: tmpDir.appendingPathComponent(name))
}

let outURL = URL(fileURLWithPath: outPath)
try fm.createDirectory(at: outURL.deletingLastPathComponent(), withIntermediateDirectories: true)

let proc = Process()
proc.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
proc.arguments = ["-c", "icns", tmpDir.path, "-o", outURL.path]
try proc.run()
proc.waitUntilExit()
guard proc.terminationStatus == 0 else {
    fputs("iconutil failed with status \(proc.terminationStatus)\n", stderr)
    exit(1)
}

// Keep a 512px preview copy only if SOFIA_ICON_PREVIEW is set.
if let preview = ProcessInfo.processInfo.environment["SOFIA_ICON_PREVIEW"], !preview.isEmpty {
    try? fm.removeItem(atPath: preview)
    try fm.copyItem(at: tmpDir.appendingPathComponent("icon_512x512.png"), to: URL(fileURLWithPath: preview))
}

try? fm.removeItem(at: tmpDir)
print("wrote \(outURL.path)")
