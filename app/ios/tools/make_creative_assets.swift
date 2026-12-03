// App Store creative assets (iOS 27+): product page header (21:9) and search results image (3:2).
// Specs (developer.apple.com/help/app-store-connect/reference/app-information/creative-assets-specifications):
//   header 3840×1646, art safe area 1646×661 at (1097, 493)
//   search 3840×2560, art safe area 2168×1030 at (836, 765)
//   no alpha, no logos, short localized text only.
// The blueprint slab and its line drawings run to every edge (the crop differs per device); the
// roof truss and the line of text stay inside the safe area.
//   swift tools/make_creative_assets.swift <out dir>      (also writes preview/*-safe.png with the safe area outlined)
import AppKit
import CoreText

struct Spec { let name: String; let w: CGFloat; let h: CGFloat; let safe: CGRect }   // safe: top-left origin
let specs = [Spec(name: "header", w: 3840, h: 1646, safe: CGRect(x: 1097, y: 493, width: 1646, height: 661)),
             Spec(name: "search", w: 3840, h: 2560, safe: CGRect(x: 836, y: 765, width: 2168, height: 1030))]
let lines: [(String, String)] = [("en", "Construction calculator"), ("fr", "Calculatrice de chantier"),
    ("de", "Baurechner"), ("es", "Calculadora de obra"), ("it", "Calcolatrice edile"), ("pt", "Calculadora de obra"),
    ("nl", "Bouwrekenmachine"), ("pl", "Kalkulator budowlany"), ("ar", "حاسبة البناء")]

let rgb = CGColorSpaceCreateDeviceRGB()
func col(_ hex: UInt32, _ a: CGFloat = 1) -> CGColor {
    CGColor(red: CGFloat((hex >> 16) & 255) / 255, green: CGFloat((hex >> 8) & 255) / 255, blue: CGFloat(hex & 255) / 255, alpha: a)
}
func lerp(_ a: CGPoint, _ b: CGPoint, _ t: CGFloat) -> CGPoint { CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t) }
func meet(_ p1: CGPoint, _ d1: CGPoint, _ p2: CGPoint, _ d2: CGPoint) -> CGPoint {
    let den = d1.x * d2.y - d1.y * d2.x
    let t = ((p2.x - p1.x) * d2.y - (p2.y - p1.y) * d2.x) / den
    return CGPoint(x: p1.x + d1.x * t, y: p1.y + d1.y * t)
}

// ---- the truss, drawn in the icon's 1024 box (y up) exactly as tools/render_icon.swift draws it
let heelL = CGPoint(x: 112, y: 352), heelR = CGPoint(x: 912, y: 352), apex = CGPoint(x: 512, y: 830)
func inset(_ d: CGFloat) -> [CGPoint] {
    let pts = [heelL, apex, heelR]
    let c = CGPoint(x: (heelL.x + apex.x + heelR.x) / 3, y: (heelL.y + apex.y + heelR.y) / 3)
    var ls: [(CGPoint, CGPoint)] = []
    for (a, b) in [(pts[0], pts[1]), (pts[1], pts[2]), (pts[2], pts[0])] {
        let dv = CGPoint(x: b.x - a.x, y: b.y - a.y), len = hypot(dv.x, dv.y)
        var n = CGPoint(x: -dv.y / len * d, y: dv.x / len * d)
        let m = CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
        if (c.x - m.x) * n.x + (c.y - m.y) * n.y < 0 { n = CGPoint(x: -n.x, y: -n.y) }
        ls.append((CGPoint(x: a.x + n.x, y: a.y + n.y), dv))
    }
    return (0..<3).map { i in meet(ls[(i + 2) % 3].0, ls[(i + 2) % 3].1, ls[i].0, ls[i].1) }
}
func drawTruss(_ ctx: CGContext) {
    func member(_ a: CGPoint, _ b: CGPoint, _ w: CGFloat) {
        let dx = b.x - a.x, dy = b.y - a.y, len = hypot(dx, dy), nx = -dy / len * w / 2, ny = dx / len * w / 2
        let band = CGMutablePath()
        band.move(to: CGPoint(x: a.x + nx, y: a.y + ny)); band.addLine(to: CGPoint(x: b.x + nx, y: b.y + ny))
        band.addLine(to: CGPoint(x: b.x - nx, y: b.y - ny)); band.addLine(to: CGPoint(x: a.x - nx, y: a.y - ny)); band.closeSubpath()
        ctx.saveGState(); ctx.addPath(band); ctx.clip()
        let g = CGGradient(colorsSpace: rgb, colors: [col(0xFFA25C), col(0xFF8A3D), col(0xD9561A)] as CFArray, locations: [0, 0.45, 1])!
        ctx.drawLinearGradient(g, start: CGPoint(x: a.x + nx, y: a.y + ny), end: CGPoint(x: a.x - nx, y: a.y - ny),
                               options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        ctx.restoreGState()
        ctx.addPath(band); ctx.setStrokeColor(col(0x7A2A08, 0.55)); ctx.setLineWidth(3); ctx.strokePath()
    }
    func plate(_ c: CGPoint, _ s: CGFloat) {
        let r = CGRect(x: c.x - s / 2, y: c.y - s / 2, width: s, height: s)
        let p = CGPath(roundedRect: r, cornerWidth: 10, cornerHeight: 10, transform: nil)
        ctx.saveGState(); ctx.addPath(p); ctx.clip()
        let g = CGGradient(colorsSpace: rgb, colors: [col(0xF1F4F8), col(0xB9C2CE)] as CFArray, locations: [0, 1])!
        ctx.drawLinearGradient(g, start: CGPoint(x: r.minX, y: r.maxY), end: CGPoint(x: r.maxX, y: r.minY), options: [])
        ctx.restoreGState()
        ctx.addPath(p); ctx.setStrokeColor(col(0x10151C, 0.6)); ctx.setLineWidth(3); ctx.strokePath()
    }
    let mid = inset(38), jApex = mid[1]
    let b1 = lerp(mid[0], mid[2], 1.0 / 3), b2 = lerp(mid[0], mid[2], 2.0 / 3)
    let t1 = lerp(mid[0], jApex, 0.5), t2 = lerp(mid[2], jApex, 0.5)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -14), blur: 30, color: col(0, 0.55))
    ctx.beginTransparencyLayer(auxiliaryInfo: nil)
    ctx.saveGState()
    let outer = CGMutablePath(); outer.addLines(between: [heelL, apex, heelR]); outer.closeSubpath()
    ctx.addPath(outer); ctx.clip()
    for (a, b) in [(b1, t1), (b1, jApex), (b2, jApex), (b2, t2)] { member(a, b, 50) }
    ctx.restoreGState()
    let inner = inset(76)
    let frame = CGMutablePath(); frame.addLines(between: [heelL, apex, heelR]); frame.closeSubpath()
    frame.addLines(between: inner); frame.closeSubpath()
    ctx.saveGState(); ctx.addPath(frame); ctx.clip(using: .evenOdd)
    let g = CGGradient(colorsSpace: rgb, colors: [col(0xFFA25C), col(0xFF8A3D), col(0xD9561A)] as CFArray, locations: [0, 0.5, 1])!
    ctx.drawLinearGradient(g, start: CGPoint(x: 0, y: apex.y), end: CGPoint(x: 0, y: heelL.y - 80), options: [])
    ctx.restoreGState()
    ctx.addPath(frame); ctx.setStrokeColor(col(0x7A2A08, 0.55)); ctx.setLineWidth(3); ctx.strokePath()
    ctx.endTransparencyLayer(); ctx.restoreGState()
    for p in [b1, b2, t1, t2] { plate(p, 58) }
    plate(CGPoint(x: jApex.x, y: jApex.y - 6), 62)
    plate(lerp(mid[0], jApex, 0.07), 56); plate(lerp(mid[2], jApex, 0.07), 56)
    // span dimension line
    let y: CGFloat = 196
    ctx.setStrokeColor(col(0xA7B1BF)); ctx.setFillColor(col(0xA7B1BF)); ctx.setLineWidth(9); ctx.setLineCap(.round)
    ctx.move(to: CGPoint(x: heelL.x + 40, y: y)); ctx.addLine(to: CGPoint(x: heelR.x - 40, y: y)); ctx.strokePath()
    for x in [heelL.x + 40, heelR.x - 40] { ctx.move(to: CGPoint(x: x, y: y - 46)); ctx.addLine(to: CGPoint(x: x, y: y + 46)); ctx.strokePath() }
    for (x, d) in [(heelL.x + 40, CGFloat(1)), (heelR.x - 40, CGFloat(-1))] {
        let a = CGMutablePath(); a.move(to: CGPoint(x: x + 6 * d, y: y))
        a.addLine(to: CGPoint(x: x + 56 * d, y: y + 26)); a.addLine(to: CGPoint(x: x + 56 * d, y: y - 26)); a.closeSubpath()
        ctx.addPath(a); ctx.fillPath()
    }
}
let trussBox = CGRect(x: 90, y: 140, width: 844, height: 720)   // what drawTruss covers, in its 1024 box

/// Faint drafting-line drawings of other jobs the app handles, out past the safe area.
func drawSketches(_ ctx: CGContext, _ s: Spec, _ safeUp: CGRect) {
    ctx.saveGState()
    ctx.setStrokeColor(col(0x3A4759)); ctx.setLineWidth(5); ctx.setLineCap(.round); ctx.setLineJoin(.round)
    let u = s.h / 1646 * 60                                   // drawing unit
    // stairs, rising to the left edge
    let sx = safeUp.minX - u * 1.5, sy = s.h * 0.12
    let stairs = CGMutablePath(); stairs.move(to: CGPoint(x: sx, y: sy))
    var p = CGPoint(x: sx, y: sy)
    for _ in 0..<9 { p.y += u * 1.1; stairs.addLine(to: p); p.x -= u * 1.5; stairs.addLine(to: p) }
    stairs.addLine(to: CGPoint(x: p.x, y: sy)); stairs.closeSubpath()
    ctx.addPath(stairs); ctx.strokePath()
    // a slab with rebar grid, lower right
    let slab = CGRect(x: safeUp.maxX + u * 1.2, y: s.h * 0.1, width: u * 11, height: u * 2.2)
    ctx.stroke(slab)
    for i in 1..<11 { ctx.move(to: CGPoint(x: slab.minX + CGFloat(i) * u, y: slab.minY + u * 0.5)); ctx.addLine(to: CGPoint(x: slab.minX + CGFloat(i) * u, y: slab.maxY - u * 0.5)) }
    ctx.strokePath()
    // a cut-list sheet, upper right
    let sheet = CGRect(x: safeUp.maxX + u * 1.6, y: s.h * 0.62, width: u * 10, height: u * 5)
    ctx.stroke(sheet)
    ctx.stroke(CGRect(x: sheet.minX, y: sheet.minY, width: u * 4, height: u * 5))
    ctx.stroke(CGRect(x: sheet.minX + u * 4, y: sheet.minY + u * 2.5, width: u * 6, height: u * 2.5))
    // a wall frame, upper left
    let wall = CGRect(x: safeUp.minX - u * 13, y: s.h * 0.64, width: u * 10, height: u * 5)
    ctx.stroke(wall)
    for i in 1..<7 { let x = wall.minX + CGFloat(i) * wall.width / 7; ctx.move(to: CGPoint(x: x, y: wall.minY)); ctx.addLine(to: CGPoint(x: x, y: wall.maxY)) }
    ctx.strokePath()
    ctx.restoreGState()
}

func render(_ s: Spec, _ code: String, _ text: String, outline: Bool) -> CGImage {
    let W = Int(s.w), H = Int(s.h)
    let ctx = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: 0, space: rgb,
                        bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    let bg = CGGradient(colorsSpace: rgb, colors: [col(0x1C2430), col(0x10151C)] as CFArray, locations: [0, 1])!
    ctx.drawLinearGradient(bg, start: CGPoint(x: 0, y: s.h), end: CGPoint(x: s.w, y: 0), options: [])
    let cell = s.h / 1646 * 64
    var i = 0; var x: CGFloat = 0
    while x < s.w { ctx.setStrokeColor(col(0x26303D)); ctx.setLineWidth(i % 4 == 0 ? 4 : 2)
        ctx.move(to: CGPoint(x: x, y: 0)); ctx.addLine(to: CGPoint(x: x, y: s.h)); ctx.strokePath(); x += cell; i += 1 }
    i = 0; var y: CGFloat = 0
    while y < s.h { ctx.setStrokeColor(col(0x26303D)); ctx.setLineWidth(i % 4 == 0 ? 4 : 2)
        ctx.move(to: CGPoint(x: 0, y: y)); ctx.addLine(to: CGPoint(x: s.w, y: y)); ctx.strokePath(); y += cell; i += 1 }
    let safeUp = CGRect(x: s.safe.minX, y: s.h - s.safe.maxY, width: s.safe.width, height: s.safe.height)
    drawSketches(ctx, s, safeUp)

    // key art: truss on one side, the line on the other (mirrored for Arabic)
    let rtl = code == "ar"
    let th = safeUp.height * 0.8, tw = th * trussBox.width / trussBox.height
    let gap = safeUp.width * 0.04
    let textW = safeUp.width - tw - gap
    let trussX = rtl ? safeUp.maxX - tw : safeUp.minX
    ctx.saveGState()
    ctx.translateBy(x: trussX, y: safeUp.minY + (safeUp.height - th) / 2)
    ctx.scaleBy(x: tw / trussBox.width, y: th / trussBox.height)
    ctx.translateBy(x: -trussBox.minX, y: -trussBox.minY)
    drawTruss(ctx)
    ctx.restoreGState()

    // text: largest size that fits in two lines
    let textRect = CGRect(x: rtl ? safeUp.minX : safeUp.minX + tw + gap, y: safeUp.minY, width: textW, height: safeUp.height)
    var size = safeUp.height * 0.26
    var frame: CTFrame!
    while true {
        let font = NSFont.systemFont(ofSize: size, weight: .heavy)
        let para = NSMutableParagraphStyle(); para.alignment = rtl ? .right : .left; para.lineHeightMultiple = 0.92
        para.baseWritingDirection = rtl ? .rightToLeft : .leftToRight
        let str = NSAttributedString(string: text, attributes: [.font: font, .foregroundColor: NSColor.white, .paragraphStyle: para])
        let fs = CTFramesetterCreateWithAttributedString(str)
        let fit = CTFramesetterSuggestFrameSizeWithConstraints(fs, CFRange(), nil, CGSize(width: textRect.width, height: .greatestFiniteMagnitude), nil)
        let nLines = Int((fit.height / (font.ascender - font.descender + font.leading) / 0.92).rounded())
        // never break inside a word: the longest word must fit the text column on its own
        let longest = text.split(separator: " ").map { NSAttributedString(string: String($0), attributes: [.font: font]).size().width }.max() ?? 0
        if (fit.height <= textRect.height * 0.8 && nLines <= 2 && longest <= textRect.width * 0.98) || size < 40 {
            let r = CGRect(x: textRect.minX, y: textRect.midY - fit.height / 2, width: textRect.width, height: fit.height + 4)
            frame = CTFramesetterCreateFrame(fs, CFRange(), CGPath(rect: r, transform: nil), nil); break
        }
        size *= 0.94
    }
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -size * 0.06), blur: size * 0.15, color: col(0, 0.45))
    CTFrameDraw(frame, ctx)
    ctx.restoreGState()
    // orange underline under the text block, like the screenshots' accent bar
    if outline {
        ctx.setStrokeColor(CGColor(red: 0.2, green: 0.85, blue: 0.3, alpha: 1)); ctx.setLineWidth(6); ctx.stroke(safeUp)
    }
    return ctx.makeImage()!
}

func write(_ img: CGImage, _ url: URL) {
    let d = CGImageDestinationCreateWithURL(url as CFURL, "public.png" as CFString, 1, nil)!
    CGImageDestinationAddImage(d, img, nil); CGImageDestinationFinalize(d)
}
let out = URL(fileURLWithPath: CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "store/creative")
try? FileManager.default.createDirectory(at: out.appendingPathComponent("preview"), withIntermediateDirectories: true)
for s in specs {
    for (code, text) in lines {
        write(render(s, code, text, outline: false), out.appendingPathComponent("\(s.name)-\(code).png"))
        if code == "en" || code == "ar" {
            write(render(s, code, text, outline: true), out.appendingPathComponent("preview/\(s.name)-\(code)-safe.png"))
        }
    }
    print("wrote", s.name, "×", lines.count)
}
