// Draws the Truss app icon to Resources/Assets.xcassets/AppIcon.appiconset/icon.png
//   swift tools/render_icon.swift            (writes the 1024 px icon)
//   swift tools/render_icon.swift <out.png>  (writes elsewhere, for previews)
//
// The mark is a Fink roof truss — the "W" truss on most American houses — on the app's
// blueprint slab: the brand name drawn as the thing it names. Lumber members in the
// jobsite orange, steel gusset plates at every joint, and a span dimension line under the
// bottom chord, because the app measures what you build.
import AppKit

let s: CGFloat = 1024
let rgb = CGColorSpaceCreateDeviceRGB()
// No alpha channel: App Store Connect rejects icons that have one.
let ctx = CGContext(data: nil, width: Int(s), height: Int(s), bitsPerComponent: 8, bytesPerRow: 0,
                    space: rgb, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!

func col(_ hex: UInt32, _ a: CGFloat = 1) -> CGColor {
    CGColor(red: CGFloat((hex >> 16) & 255) / 255, green: CGFloat((hex >> 8) & 255) / 255,
            blue: CGFloat(hex & 255) / 255, alpha: a)
}

// ---- slab background with the blueprint grid (tokens: slab #141A22, grid #26303D)
let bg = CGGradient(colorsSpace: rgb, colors: [col(0x1C2430), col(0x10151C)] as CFArray, locations: [0, 1])!
ctx.drawLinearGradient(bg, start: CGPoint(x: 0, y: s), end: CGPoint(x: s, y: 0), options: [])
ctx.setStrokeColor(col(0x26303D))
for i in stride(from: CGFloat(64), to: s, by: 64) {
    ctx.setLineWidth(i.truncatingRemainder(dividingBy: 256) == 0 ? 4 : 2)
    ctx.move(to: CGPoint(x: i, y: 0)); ctx.addLine(to: CGPoint(x: i, y: s))
    ctx.move(to: CGPoint(x: 0, y: i)); ctx.addLine(to: CGPoint(x: s, y: i))
    ctx.strokePath()
}

// ---- truss geometry (y grows upward)
let heelL = CGPoint(x: 112, y: 352), heelR = CGPoint(x: 912, y: 352)
let apex = CGPoint(x: 512, y: 830)
func lerp(_ a: CGPoint, _ b: CGPoint, _ t: CGFloat) -> CGPoint { CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t) }

/// A piece of lumber from a to b: a filled band with a lit top face and a darker edge.
func member(_ a: CGPoint, _ b: CGPoint, width w: CGFloat) {
    let dx = b.x - a.x, dy = b.y - a.y, len = hypot(dx, dy)
    let nx = -dy / len * w / 2, ny = dx / len * w / 2
    let band = CGMutablePath()
    band.move(to: CGPoint(x: a.x + nx, y: a.y + ny)); band.addLine(to: CGPoint(x: b.x + nx, y: b.y + ny))
    band.addLine(to: CGPoint(x: b.x - nx, y: b.y - ny)); band.addLine(to: CGPoint(x: a.x - nx, y: a.y - ny))
    band.closeSubpath()
    ctx.saveGState()
    ctx.addPath(band); ctx.clip()
    let wood = CGGradient(colorsSpace: rgb, colors: [col(0xFFA25C), col(0xFF8A3D), col(0xD9561A)] as CFArray,
                          locations: [0, 0.45, 1])!
    ctx.drawLinearGradient(wood, start: CGPoint(x: a.x + nx, y: a.y + ny), end: CGPoint(x: a.x - nx, y: a.y - ny),
                           options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    ctx.restoreGState()
    ctx.addPath(band); ctx.setStrokeColor(col(0x7A2A08, 0.55)); ctx.setLineWidth(3); ctx.strokePath()
}

/// Steel gusset plate, square to the bottom chord: plain brushed steel, which stays legible at 60 px.
func plate(_ c: CGPoint, _ size: CGFloat) {
    let r = CGRect(x: c.x - size / 2, y: c.y - size / 2, width: size, height: size)
    let p = CGPath(roundedRect: r, cornerWidth: 10, cornerHeight: 10, transform: nil)
    ctx.saveGState(); ctx.addPath(p); ctx.clip()
    let steel = CGGradient(colorsSpace: rgb, colors: [col(0xF1F4F8), col(0xB9C2CE)] as CFArray, locations: [0, 1])!
    ctx.drawLinearGradient(steel, start: CGPoint(x: r.minX, y: r.maxY), end: CGPoint(x: r.maxX, y: r.minY), options: [])
    ctx.restoreGState()
    ctx.addPath(p); ctx.setStrokeColor(col(0x10151C, 0.6)); ctx.setLineWidth(3); ctx.strokePath()
}

/// Intersection of the lines p1+t*d1 and p2+u*d2.
func meet(_ p1: CGPoint, _ d1: CGPoint, _ p2: CGPoint, _ d2: CGPoint) -> CGPoint {
    let den = d1.x * d2.y - d1.y * d2.x
    let t = ((p2.x - p1.x) * d2.y - (p2.y - p1.y) * d2.x) / den
    return CGPoint(x: p1.x + d1.x * t, y: p1.y + d1.y * t)
}
/// The three chords as one frame: the outer triangle minus the triangle offset inward by w,
/// so the apex and heels are clean joints instead of overlapping board ends.
func chordFrame(width w: CGFloat) -> CGPath {
    let pts = [heelL, apex, heelR]
    var inner: [CGPoint] = []
    let c = CGPoint(x: (heelL.x + apex.x + heelR.x) / 3, y: (heelL.y + apex.y + heelR.y) / 3)
    func shifted(_ a: CGPoint, _ b: CGPoint) -> (CGPoint, CGPoint) {
        let d = CGPoint(x: b.x - a.x, y: b.y - a.y), len = hypot(d.x, d.y)
        var n = CGPoint(x: -d.y / len * w, y: d.x / len * w)
        let m = CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
        if (c.x - m.x) * n.x + (c.y - m.y) * n.y < 0 { n = CGPoint(x: -n.x, y: -n.y) }   // point inward
        return (CGPoint(x: a.x + n.x, y: a.y + n.y), d)
    }
    let edges = [(pts[0], pts[1]), (pts[1], pts[2]), (pts[2], pts[0])].map { shifted($0.0, $0.1) }
    for i in 0..<3 { let e1 = edges[(i + 2) % 3], e2 = edges[i]; inner.append(meet(e1.0, e1.1, e2.0, e2.1)) }
    let path = CGMutablePath()
    path.addLines(between: pts); path.closeSubpath()
    path.addLines(between: inner); path.closeSubpath()
    return path
}

/// Triangle (heelL, apex, heelR) offset inward by d.
func inset(_ d: CGFloat) -> [CGPoint] {
    let pts = [heelL, apex, heelR]
    let c = CGPoint(x: (heelL.x + apex.x + heelR.x) / 3, y: (heelL.y + apex.y + heelR.y) / 3)
    var lines: [(CGPoint, CGPoint)] = []
    for (a, b) in [(pts[0], pts[1]), (pts[1], pts[2]), (pts[2], pts[0])] {
        let dv = CGPoint(x: b.x - a.x, y: b.y - a.y), len = hypot(dv.x, dv.y)
        var n = CGPoint(x: -dv.y / len * d, y: dv.x / len * d)
        let m = CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
        if (c.x - m.x) * n.x + (c.y - m.y) * n.y < 0 { n = CGPoint(x: -n.x, y: -n.y) }
        lines.append((CGPoint(x: a.x + n.x, y: a.y + n.y), dv))
    }
    return (0..<3).map { i in meet(lines[(i + 2) % 3].0, lines[(i + 2) % 3].1, lines[i].0, lines[i].1) }
}
let mid = inset(38)                       // centreline triangle: [heelL, apex, heelR]
let jApex = mid[1]
let b1 = lerp(mid[0], mid[2], 1.0 / 3), b2 = lerp(mid[0], mid[2], 2.0 / 3)   // bottom-chord panel points
let t1 = lerp(mid[0], jApex, 0.5), t2 = lerp(mid[2], jApex, 0.5)             // top-chord midpoints
let webs = [(b1, t1), (b1, jApex), (b2, jApex), (b2, t2)]

// shadow under the whole truss, so it sits on the slab
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -14), blur: 30, color: col(0x000000, 0.55))
ctx.beginTransparencyLayer(auxiliaryInfo: nil)
ctx.saveGState()
let outer = CGMutablePath(); outer.addLines(between: [heelL, apex, heelR]); outer.closeSubpath()
ctx.addPath(outer); ctx.clip()
for (a, b) in webs { member(a, b, width: 50) }
ctx.restoreGState()
let frame = chordFrame(width: 76)
ctx.saveGState()
ctx.addPath(frame); ctx.clip(using: .evenOdd)
let wood = CGGradient(colorsSpace: rgb, colors: [col(0xFFA25C), col(0xFF8A3D), col(0xD9561A)] as CFArray, locations: [0, 0.5, 1])!
ctx.drawLinearGradient(wood, start: CGPoint(x: 0, y: apex.y), end: CGPoint(x: 0, y: heelL.y - 80), options: [])
ctx.restoreGState()
ctx.addPath(frame); ctx.setStrokeColor(col(0x7A2A08, 0.55)); ctx.setLineWidth(3); ctx.strokePath()
ctx.endTransparencyLayer()
ctx.restoreGState()

for p in [b1, b2, t1, t2] { plate(p, 58) }
plate(CGPoint(x: jApex.x, y: jApex.y - 6), 62)
plate(lerp(mid[0], jApex, 0.07), 56)
plate(lerp(mid[2], jApex, 0.07), 56)

// ---- span dimension line under the truss
let dimY: CGFloat = 196
ctx.setStrokeColor(col(0xA7B1BF)); ctx.setFillColor(col(0xA7B1BF)); ctx.setLineWidth(9); ctx.setLineCap(.round)
ctx.move(to: CGPoint(x: heelL.x + 40, y: dimY)); ctx.addLine(to: CGPoint(x: heelR.x - 40, y: dimY)); ctx.strokePath()
for x in [heelL.x + 40, heelR.x - 40] {           // extension ticks
    ctx.move(to: CGPoint(x: x, y: dimY - 46)); ctx.addLine(to: CGPoint(x: x, y: dimY + 46)); ctx.strokePath()
}
for (x, d) in [(heelL.x + 40, CGFloat(1)), (heelR.x - 40, CGFloat(-1))] {   // arrowheads
    let a = CGMutablePath()
    a.move(to: CGPoint(x: x + 6 * d, y: dimY)); a.addLine(to: CGPoint(x: x + 56 * d, y: dimY + 26))
    a.addLine(to: CGPoint(x: x + 56 * d, y: dimY - 26)); a.closeSubpath()
    ctx.addPath(a); ctx.fillPath()
}

let path = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "Resources/Assets.xcassets/AppIcon.appiconset/icon.png"
let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath: path) as CFURL, "public.png" as CFString, 1, nil)!
CGImageDestinationAddImage(dest, ctx.makeImage()!, nil)
CGImageDestinationFinalize(dest)
print("wrote", path)
