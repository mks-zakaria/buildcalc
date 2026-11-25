// Draws the app icon (a framing square on slate) to Resources/Assets.xcassets/AppIcon.appiconset/icon.png
//   swift tools/render_icon.swift
import AppKit

let s: CGFloat = 1024
// No alpha channel: App Store Connect rejects icons that have one.
let ctx = CGContext(data: nil, width: Int(s), height: Int(s), bitsPerComponent: 8, bytesPerRow: 0,
                    space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!

// slate background
let bg = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                    colors: [CGColor(red: 0.20, green: 0.23, blue: 0.27, alpha: 1), CGColor(red: 0.10, green: 0.12, blue: 0.15, alpha: 1)] as CFArray,
                    locations: [0, 1])!
ctx.drawLinearGradient(bg, start: CGPoint(x: 0, y: s), end: CGPoint(x: s, y: 0), options: [])

// framing square: an L with its corner at bottom-left
let orange = CGColor(red: 1.0, green: 0.50, blue: 0.12, alpha: 1)
let m: CGFloat = 190, arm: CGFloat = 150, long: CGFloat = s - 2 * m
let L = CGMutablePath()
L.move(to: CGPoint(x: m, y: m))
L.addLine(to: CGPoint(x: m + long, y: m))
L.addLine(to: CGPoint(x: m + long, y: m + arm))
L.addLine(to: CGPoint(x: m + arm, y: m + arm))
L.addLine(to: CGPoint(x: m + arm, y: m + long))
L.addLine(to: CGPoint(x: m, y: m + long))
L.closeSubpath()
ctx.setFillColor(orange)
ctx.addPath(L); ctx.fillPath()

// tick marks along both arms, every other one long
ctx.setFillColor(CGColor(red: 0.10, green: 0.12, blue: 0.15, alpha: 1))
let step: CGFloat = 61
var i = 1
var x = m + arm + step * 0.5
while x < m + long - 20 {
    let h: CGFloat = i % 2 == 0 ? 78 : 46
    ctx.fill(CGRect(x: x - 7, y: m + arm - h, width: 14, height: h))
    ctx.fill(CGRect(x: m + arm - h, y: x - 7, width: h, height: 14))
    x += step; i += 1
}

// the measured block the square is checking
ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.92))
let b = CGRect(x: m + arm + 70, y: m + arm + 70, width: long - arm - 70, height: long - arm - 70)
ctx.addPath(CGPath(roundedRect: b, cornerWidth: 36, cornerHeight: 36, transform: nil)); ctx.fillPath()

let out = URL(fileURLWithPath: "Resources/Assets.xcassets/AppIcon.appiconset/icon.png")
let dest = CGImageDestinationCreateWithURL(out as CFURL, "public.png" as CFString, 1, nil)!
CGImageDestinationAddImage(dest, ctx.makeImage()!, nil)
CGImageDestinationFinalize(dest)
print("wrote", out.path)
