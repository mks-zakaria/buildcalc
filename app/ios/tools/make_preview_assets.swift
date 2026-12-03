// Stills for the App Store preview video (886×1920, the 6.9" preview size): the blueprint slab
// with a device outline (bg.png), a rounded mask for the footage (mask.png), and one TikTok-style
// caption per feature (cap1.png …) that tools/compose_preview.sh lays over the footage.
//   swiftc -parse-as-library tools/make_preview_assets.swift -o /tmp/trusspa && /tmp/trusspa <out dir>
import SwiftUI
import AppKit

let W: CGFloat = 886, H: CGFloat = 1920
let vid = CGRect(x: 102, y: 380, width: 682, height: 1482)   // where the footage sits
let radius: CGFloat = 54
let captions: [(String, [String])] = [
    ("Stair Calculator", ["Risers, stringers and", "a code check, in 3D"]),
    ("Concrete Calculator", ["Yards and bags", "for any slab"]),
    ("Cut List Optimizer", ["Parts laid out on", "sheets, with kerf"]),
    ("Feet-Inch Calculator", ["Feet, inches and", "fractions to 1/32\""]),
]
let slab = Color(red: 0x14 / 255, green: 0x1A / 255, blue: 0x22 / 255)
let grid = Color(red: 0x26 / 255, green: 0x30 / 255, blue: 0x3D / 255)
let orange = Color(red: 1, green: 0x8A / 255, blue: 0x3D / 255)

struct Blueprint: Shape {
    let cell: CGFloat
    func path(in r: CGRect) -> Path {
        var p = Path(); var x: CGFloat = 0
        while x <= r.width { p.move(to: CGPoint(x: x, y: 0)); p.addLine(to: CGPoint(x: x, y: r.height)); x += cell }
        var y: CGFloat = 0
        while y <= r.height { p.move(to: CGPoint(x: 0, y: y)); p.addLine(to: CGPoint(x: r.width, y: y)); y += cell }
        return p
    }
}

struct Background: View {
    var body: some View {
        ZStack(alignment: .topLeading) {
            slab
            Blueprint(cell: 59).stroke(grid, lineWidth: 1.5)
            RoundedRectangle(cornerRadius: radius, style: .continuous).fill(Color.black)
                .frame(width: vid.width + 28, height: vid.height + 28)
                .shadow(color: .black.opacity(0.55), radius: 34, y: 20)
                .overlay(RoundedRectangle(cornerRadius: radius + 10, style: .continuous)
                    .stroke(orange.opacity(0.9), lineWidth: 4).padding(-10))
                .offset(x: vid.minX - 14, y: vid.minY - 14)
        }
        .frame(width: W, height: H)
    }
}

struct Mask: View {
    var body: some View {
        ZStack { Color.black; RoundedRectangle(cornerRadius: radius - 8, style: .continuous).fill(Color.white) }
            .frame(width: vid.width, height: vid.height)
    }
}

struct Caption: View {
    let text: String, size: CGFloat, weight: Font.Weight, pad: CGFloat, r: CGFloat
    var body: some View {
        Text(text)
            .font(.system(size: size, weight: weight)).foregroundStyle(Color(red: 0.07, green: 0.08, blue: 0.10))
            .lineLimit(1).minimumScaleFactor(0.6)
            .padding(.horizontal, pad).padding(.vertical, pad * 0.42)
            .background(RoundedRectangle(cornerRadius: r, style: .continuous).fill(Color.white))
            .shadow(color: .black.opacity(0.35), radius: 12, y: 6)
    }
}

struct CaptionCard: View {
    let title: String, sub: [String]
    var body: some View {
        VStack(spacing: 0) {
            Caption(text: title, size: 70, weight: .heavy, pad: 24, r: 20)
                .rotationEffect(.degrees(-1.5)).padding(.bottom, 18)
            VStack(spacing: -4) { ForEach(sub, id: \.self) { Caption(text: $0, size: 38, weight: .bold, pad: 17, r: 14) } }
        }
        .frame(width: W, height: vid.minY - 20, alignment: .center)
        .padding(.top, 10)
        .frame(width: W, height: vid.minY, alignment: .top)
    }
}

@MainActor func save<V: View>(_ v: V, _ url: URL, opaque: Bool) {
    let r = ImageRenderer(content: v); r.scale = 1
    guard var cg = r.cgImage else { print("render failed", url.lastPathComponent); return }
    if opaque {
        let ctx = CGContext(data: nil, width: cg.width, height: cg.height, bitsPerComponent: 8, bytesPerRow: 0,
                            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
        ctx.draw(cg, in: CGRect(x: 0, y: 0, width: cg.width, height: cg.height)); cg = ctx.makeImage()!
    }
    let d = CGImageDestinationCreateWithURL(url as CFURL, "public.png" as CFString, 1, nil)!
    CGImageDestinationAddImage(d, cg, nil); CGImageDestinationFinalize(d)
    print("wrote", url.lastPathComponent, cg.width, "x", cg.height)
}

@main
struct MakePreviewAssets {
    @MainActor static func main() {
        let out = URL(fileURLWithPath: CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : ".")
        try? FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
        save(Background(), out.appendingPathComponent("bg.png"), opaque: true)
        save(Mask(), out.appendingPathComponent("mask.png"), opaque: true)
        for (i, c) in captions.enumerated() {
            save(CaptionCard(title: c.0, sub: c.1), out.appendingPathComponent("cap\(i + 1).png"), opaque: false)
        }
    }
}
