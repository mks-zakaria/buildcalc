// Frames raw captures (from UITests/ScreenWalk, exported by tools/shots.sh) into App Store
// marketing images: the app's blueprint slab, a caption that names the calculator the way people
// search for it, and the screen in a device outline.
//   swiftc -parse-as-library tools/make_store_shots.swift -o /tmp/trussshots
//   /tmp/trussshots <raw dir> <out dir> [iphone|ipad|duo]
// iphone = 6.9" 1320×2868 (APP_IPHONE_67), ipad = 13" 2064×2752 (APP_IPAD_PRO_3GEN_129),
// duo = iPhone Duo 1398×2034 (APP_IPHONE_DUO).
import SwiftUI
import AppKit

// `sub` lines are split by hand: each line gets its own white card, the way TikTok draws captions.
struct Shot { let file: String; let title: String; let sub: [String] }

let shots = [
    Shot(file: "18-stairs", title: "Stair Calculator", sub: ["Risers, stringer layout", "and a code check, in 3D"]),
    Shot(file: "10-concrete", title: "Concrete Calculator", sub: ["Yards, bags and cost", "for any slab"]),
    Shot(file: "19-cutlist", title: "Cut List Optimizer", sub: ["Plywood and boards laid", "out to scale, with kerf"]),
    Shot(file: "16-rafters", title: "Rafter & Roof Pitch", sub: ["Rafter length, rise", "and cut angles"]),
    Shot(file: "42-fraction-equals", title: "Feet-Inch Calculator", sub: ["Feet, inches and", "fractions to 1/32\""]),
    Shot(file: "01-home", title: "Every Calculator Free", sub: ["No subscription, no", "account, no signal"]),
    Shot(file: "15-roofing", title: "Roofing Calculator", sub: ["Squares, shingle", "bundles, underlayment"]),
    Shot(file: "17-framing", title: "Wall Framing", sub: ["Studs and plates at", "12, 16 or 24 in O.C."]),
    Shot(file: "14-drywall", title: "Drywall Calculator", sub: ["Sheets, screws and", "board area for any room"]),
    Shot(file: "21-tile", title: "Tile Calculator", sub: ["Pieces, boxes and cost,", "with waste"]),
]

/// One App Store canvas. `island` is the Dynamic Island in screen points (nil: none drawn).
struct Canvas {
    let W: CGFloat, H: CGFloat, devH: CGFloat, radius: CGFloat, bezel: CGFloat, cell: CGFloat
    let title: CGFloat, sub: CGFloat, top: CGFloat
    let screenPt: CGFloat, island: CGRect?
}
let canvases: [String: Canvas] = [
    "iphone": Canvas(W: 1320, H: 2868, devH: 2170, radius: 96, bezel: 22, cell: 88, title: 104, sub: 56, top: 120,
                     screenPt: 440, island: CGRect(x: 0, y: 11, width: 126, height: 37)),
    "ipad": Canvas(W: 2064, H: 2752, devH: 2060, radius: 64, bezel: 26, cell: 96, title: 118, sub: 62, top: 110,
                   screenPt: 1032, island: nil),
    "duo": Canvas(W: 1398, H: 2034, devH: 1480, radius: 72, bezel: 18, cell: 72, title: 86, sub: 46, top: 84,
                  screenPt: 0, island: nil),
]
@MainActor var canvas = canvases["iphone"]!

let slab = Color(red: 0x14 / 255, green: 0x1A / 255, blue: 0x22 / 255)
let grid = Color(red: 0x26 / 255, green: 0x30 / 255, blue: 0x3D / 255)
let orange = Color(red: 1, green: 0x8A / 255, blue: 0x3D / 255)

struct Blueprint: Shape {
    let cell: CGFloat
    func path(in r: CGRect) -> Path {
        var p = Path()
        var x: CGFloat = 0
        while x <= r.width { p.move(to: CGPoint(x: x, y: 0)); p.addLine(to: CGPoint(x: x, y: r.height)); x += cell }
        var y: CGFloat = 0
        while y <= r.height { p.move(to: CGPoint(x: 0, y: y)); p.addLine(to: CGPoint(x: r.width, y: y)); y += cell }
        return p
    }
}

struct Frame: View {
    let shot: Shot
    let image: NSImage

    var body: some View {
        let c = canvas
        let devH = c.devH, devW = devH * image.size.width / image.size.height, radius = c.radius
        return ZStack(alignment: .top) {
            slab
            Blueprint(cell: c.cell).stroke(grid, lineWidth: 2)
            VStack(spacing: 0) {
                // TikTok-style caption: black type on white cards that hug each line
                Caption(text: shot.title, size: c.title, weight: .heavy, pad: c.title * 0.33, radius: c.title * 0.29)
                    .rotationEffect(.degrees(-1.5))
                    .padding(.bottom, c.title * 0.25)
                VStack(spacing: -c.sub * 0.11) {
                    ForEach(shot.sub, id: \.self) { line in
                        Caption(text: line, size: c.sub, weight: .bold, pad: c.sub * 0.43, radius: c.sub * 0.36)
                    }
                }
                Image(nsImage: image)
                    .resizable().interpolation(.high)
                    .frame(width: devW, height: devH)
                    .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
                    // UI-test screenshots leave out the Dynamic Island; draw it as the device shows it
                    // (iPhone 17 Pro Max: 126 × 37 pt, 11 pt from the top, on a 440 pt wide screen)
                    .overlay(alignment: .top) {
                        if let isl = c.island {
                            let k = devW / c.screenPt
                            Capsule().fill(Color.black).frame(width: isl.width * k, height: isl.height * k).padding(.top, isl.minY * k)
                        }
                    }
                    .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).stroke(Color.black, lineWidth: c.bezel))
                    .overlay(RoundedRectangle(cornerRadius: radius + c.bezel * 0.55, style: .continuous)
                        .stroke(orange.opacity(0.9), lineWidth: c.bezel * 0.27).padding(-c.bezel * 0.68))
                    .shadow(color: .black.opacity(0.55), radius: 50, y: 30)
                    .padding(.top, c.top * 0.25)
            }
            .padding(.top, c.top)
        }
        .frame(width: c.W, height: c.H)
    }
}

/// One caption line on a white card, the TikTok "background" text style.
@MainActor struct Caption: View {
    let text: String, size: CGFloat, weight: Font.Weight, pad: CGFloat, radius: CGFloat
    var body: some View {
        Text(text)
            .font(.system(size: size, weight: weight)).foregroundStyle(Color(red: 0.07, green: 0.08, blue: 0.10))
            .lineLimit(1).minimumScaleFactor(0.6)
            .padding(.horizontal, pad).padding(.vertical, pad * 0.42)
            .background(RoundedRectangle(cornerRadius: radius, style: .continuous).fill(Color.white))
            .shadow(color: .black.opacity(0.35), radius: 18, y: 8)
            .frame(maxWidth: canvas.W - 120)
    }
}

@main
struct MakeShots {
    @MainActor static func main() {
        let args = CommandLine.arguments
        guard args.count >= 3 else { print("usage: <raw dir> <out dir> [iphone|ipad|duo]"); exit(1) }
        if args.count > 3 { guard let c = canvases[args[3]] else { print("unknown canvas", args[3]); exit(1) }; canvas = c }
        let raw = URL(fileURLWithPath: args[1]), out = URL(fileURLWithPath: args[2])
        try? FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
        let files = (try? FileManager.default.contentsOfDirectory(atPath: raw.path)) ?? []
        for (i, s) in shots.enumerated() {
            guard let name = files.first(where: { $0.hasPrefix(s.file) && $0.hasSuffix(".png") }),
                  let img = NSImage(contentsOf: raw.appendingPathComponent(name)) else { print("missing", s.file); continue }
            let r = ImageRenderer(content: Frame(shot: s, image: img))
            r.scale = 1
            guard let cg = r.cgImage else { print("render failed", s.file); continue }
            // flatten onto an opaque context: App Store Connect rejects screenshots with alpha
            let ctx = CGContext(data: nil, width: cg.width, height: cg.height, bitsPerComponent: 8, bytesPerRow: 0,
                                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
            ctx.draw(cg, in: CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
            let dest = out.appendingPathComponent(String(format: "%d-%@.png", i + 1, s.file))
            let d = CGImageDestinationCreateWithURL(dest as CFURL, "public.png" as CFString, 1, nil)!
            CGImageDestinationAddImage(d, ctx.makeImage()!, nil); CGImageDestinationFinalize(d)
            print("wrote", dest.lastPathComponent, cg.width, "x", cg.height)
        }
    }
}
