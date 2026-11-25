import Foundation
import simd

/// One solid of a calculator's 3D preview, in inches: x = length, y = up, z = width.
struct Part: Equatable {
    enum Tint { case concrete, gravel, sand, soil, mulch, asphalt, wall, roof, tile, grout, wood, landing, steel }
    var size: SIMD3<Float>
    var center: SIMD3<Float>
    var tint: Tint
    var cylinder = false        // size.x = diameter, size.y = height
    var tilt: Float = 0         // radians about the z axis, through the centre
}

/// Builds a to-scale model from the same inputs the calculator uses, so the picture shows
/// which dimension is which and changes as the numbers change. Empty until there is enough to draw.
enum Model3D {
    private static func f(_ x: Double) -> Float { Float(x) }
    private static func pos(_ x: Double?) -> Double? { x.flatMap { $0 > 0 && $0.isFinite ? $0 : nil } }

    static func parts(for id: String, _ v: Values) -> [Part] {
        switch id {
        case "concrete": return concrete(v)
        case "gravel": return gravel(v)
        case "drywall", "paint": return room(v)
        case "roofing": return roof(v)
        case "tile": return tile(v)
        case "lumber": return lumber(v)
        case "framing": return framing(v)
        case "stairs": return stairs(v)
        case "block": return block(v)
        case "rebar": return rebar(v)
        case "rafters": return rafters(v)
        default: return []
        }
    }

    static func concrete(_ v: Values) -> [Part] {
        switch v.choice("shape") {
        case 0:
            guard let l = pos(v.length("length")), let w = pos(v.length("width")), let t = pos(v.inch("thickness")) else { return [] }
            return [Part(size: [f(l), f(t), f(w)], center: [0, f(t / 2), 0], tint: .concrete)]
        case 2:
            guard let d = pos(v.length("slabDiameter")), let t = pos(v.inch("thickness")) else { return [] }
            return [Part(size: [f(d), f(t), f(d)], center: [0, f(t / 2), 0], tint: .concrete, cylinder: true)]
        case 3:
            guard let w = pos(v.length("stepWidth")), let rise = pos(v.inch("stepRise")), let run = pos(v.inch("stepRun")),
                  let n = pos(v.num("steps")), n <= 40 else { return [] }
            return (0..<Int(n.rounded())).map { i in
                let h = Double(i + 1) * rise
                return Part(size: [f(run), f(h), f(w)], center: [f(Double(i) * run + run / 2), f(h / 2), 0], tint: .concrete)
            }
        default: break
        }
        guard let d = pos(v.inch("diameter")), let h = pos(v.length("height")) else { return [] }
        return [Part(size: [f(d), f(h), f(d)], center: [0, f(h / 2), 0], tint: .concrete, cylinder: true)]
    }

    static func gravel(_ v: Values) -> [Part] {
        guard let depth = pos(v.inch("depth")) else { return [] }
        let tint: Part.Tint = [.gravel, .sand, .soil, .mulch, .asphalt][min(v.choice("material"), 4)]
        if v.choice("shape") == 0 {
            guard let l = pos(v.length("length")), let w = pos(v.length("width")) else { return [] }
            return [Part(size: [f(l), f(depth), f(w)], center: [0, f(depth / 2), 0], tint: tint)]
        }
        guard let d = pos(v.length("diameter")) else { return [] }
        return [Part(size: [f(d), f(depth), f(d)], center: [0, f(depth / 2), 0], tint: tint, cylinder: true)]
    }

    /// Total wall length drawn as a square room of that perimeter.
    static func room(_ v: Values) -> [Part] {
        guard let l = pos(v.length("length")), let h = pos(v.length("height")) else { return [] }
        let side = f(l / 4), hh = f(h), t: Float = 4.5
        return [
            Part(size: [side, hh, t], center: [0, hh / 2, -side / 2], tint: .wall),
            Part(size: [side, hh, t], center: [0, hh / 2, side / 2], tint: .wall),
            Part(size: [t, hh, side], center: [-side / 2, hh / 2, 0], tint: .wall),
            Part(size: [t, hh, side], center: [side / 2, hh / 2, 0], tint: .wall),
            Part(size: [side, 2, side], center: [0, 1, 0], tint: .grout),
        ]
    }

    /// Walls 8' high (not an input) under a gable roof at the entered pitch; ridge along z.
    static func roof(_ v: Values) -> [Part] {
        guard let l = pos(v.length("length")), let w = pos(v.length("width")), let pitch = v.pitch("pitch") else { return [] }
        let wall = 96.0, half = w / 2, rise = half * pitch / 12
        let slope = (half * half + rise * rise).squareRoot(), angle = atan2(rise, half)
        let y = wall + rise / 2 + 3
        return [
            Part(size: [f(w - 12), f(wall), f(l - 12)], center: [0, f(wall / 2), 0], tint: .wall),
            Part(size: [f(slope), 6, f(l)], center: [f(-half / 2), f(y), 0], tint: .roof, tilt: f(angle)),
            Part(size: [f(slope), 6, f(l)], center: [f(half / 2), f(y), 0], tint: .roof, tilt: f(-angle)),
        ]
    }

    static func tile(_ v: Values) -> [Part] {
        guard let l = pos(v.length("length")), let w = pos(v.length("width")),
              let tl = pos(v.inch("tileLength")), let tw = pos(v.inch("tileWidth")) else { return [] }
        var parts = [Part(size: [f(l), 2, f(w)], center: [0, 1, 0], tint: .tile)]
        let nx = Int((l / tl).rounded(.up)), nz = Int((w / tw).rounded(.up))
        guard nx <= 60, nz <= 60 else { return parts }             // too fine to draw: plain floor
        let joint = f(max(l, w) / 250)
        for i in 1..<max(nx, 1) {
            parts.append(Part(size: [joint, 2.4, f(w)], center: [f(-l / 2 + Double(i) * tl), 1.2, 0], tint: .grout))
        }
        for k in 1..<max(nz, 1) {
            parts.append(Part(size: [f(l), 2.4, joint], center: [0, 1.2, f(-w / 2 + Double(k) * tw)], tint: .grout))
        }
        return parts
    }

    /// Up to eight of the pieces, side by side.
    static func lumber(_ v: Values) -> [Part] {
        guard let t = pos(v.inch("thickness", mm: true)), let w = pos(v.inch("width", mm: true)), let l = pos(v.length("length")) else { return [] }
        let n = min(max(Int(pos(v.num("quantity")) ?? 1), 1), 8), gap = w * 0.25
        let total = Double(n) * w + Double(n - 1) * gap
        return (0..<n).map { i in
            Part(size: [f(l), f(t), f(w)], center: [0, f(t / 2), f(-total / 2 + w / 2 + Double(i) * (w + gap))], tint: .wood)
        }
    }

    /// Plates and studs at the chosen spacing, drawn 8' high (height is not an input).
    static func framing(_ v: Values) -> [Part] {
        guard let l = pos(v.length("length")) else { return [] }
        let spacing = Catalog.studSpacing(v), h = 96.0, p = 1.5, d: Float = 3.5
        var parts = [
            Part(size: [f(l), f(p), d], center: [0, f(p / 2), 0], tint: .wood),
            Part(size: [f(l), f(p), d], center: [0, f(h - p / 2), 0], tint: .wood),
            Part(size: [f(l), f(p), d], center: [0, f(h - p * 1.5), 0], tint: .wood),
        ]
        let studs = Formulas.studCount(wallLengthIn: l, spacingIn: spacing)
        guard studs <= 120 else { return parts }
        for i in 0..<studs {
            let x = min(Double(i) * spacing + p / 2, l - p / 2) - l / 2
            parts.append(Part(size: [f(p), f(h - 3 * p), d], center: [f(x), f(h / 2 - p / 2), 0], tint: .wood))
        }
        return parts
    }

    /// The real number of steps at the stair's width, with the upper floor as a landing.
    static func stairs(_ v: Values) -> [Part] {
        guard let rise = pos(v.length("rise")), let maxRiser = pos(v.inch("maxRiser")), let tread = pos(v.inch("tread")),
              let s = Formulas.stairs(totalRiseIn: rise, maxRiserIn: maxRiser, treadDepthIn: tread), s.risers <= 60 else { return [] }
        let width = f(min(240, pos(v.inch("width")) ?? 36))
        var parts: [Part] = []
        for i in 0..<s.treads {
            let h = Double(i + 1) * s.riserHeightIn
            parts.append(Part(size: [f(tread), f(h), width], center: [f(Double(i) * tread + tread / 2), f(h / 2), 0], tint: .wood))
        }
        let landing = tread * 2.5
        parts.append(Part(size: [f(landing), f(rise), width], center: [f(s.totalRunIn + landing / 2), f(rise / 2), 0], tint: .landing))
        return parts
    }

    /// The wall with its courses marked.
    static func block(_ v: Values) -> [Part] {
        guard let l = pos(v.length("length")), let h = pos(v.length("height")) else { return [] }
        let face = Catalog.blockFace(v)
        var parts = [Part(size: [f(l), f(h), 8], center: [0, f(h / 2), 0], tint: .concrete)]
        let courses = Int((h / face.heightIn).rounded(.up)), joint = f(max(l, h) / 300)
        guard courses <= 60 else { return parts }
        for i in 1..<max(courses, 1) {
            parts.append(Part(size: [f(l) + 0.4, joint, 8.4], center: [0, f(Double(i) * face.heightIn), 0], tint: .grout))
        }
        return parts
    }

    /// The slab with the bar grid lying on it.
    static func rebar(_ v: Values) -> [Part] {
        guard let l = pos(v.length("length")), let w = pos(v.length("width")), let s = pos(v.inch("spacing")) else { return [] }
        let c = max(0, v.inch("clearance") ?? 0)
        guard let r = Formulas.rebar(lengthIn: l, widthIn: w, spacingIn: s, clearanceIn: c),
              r.lengthwiseBars <= 80, r.crosswiseBars <= 80 else { return [] }
        let bar = f(max(l, w) / 220), t: Float = 4
        var parts = [Part(size: [f(l), t, f(w)], center: [0, t / 2, 0], tint: .concrete)]
        for i in 0..<r.lengthwiseBars {
            parts.append(Part(size: [f(r.lengthwiseBarIn), bar, bar], center: [0, t + bar / 2, f(-w / 2 + c + Double(i) * s)], tint: .steel))
        }
        for k in 0..<r.crosswiseBars {
            parts.append(Part(size: [bar, bar, f(r.crosswiseBarIn)], center: [f(-l / 2 + c + Double(k) * s), t + bar * 1.5, 0], tint: .steel))
        }
        return parts
    }

    /// One pair of rafters over a ceiling joist, seen from the gable end.
    static func rafters(_ v: Values) -> [Part] {
        guard let span = pos(v.length("span")), let pitch = v.pitch("pitch"),
              let r = Formulas.rafter(spanIn: span, pitch: pitch, overhangIn: max(0, v.inch("overhang") ?? 0),
                                      ridgeIn: max(0, v.inch("ridge") ?? 0)) else { return [] }
        let angle = atan2(pitch, 12), depth: Float = 5.5, thick: Float = 1.5
        // each rafter is centred on the middle of its full length, measured down from the ridge
        let mid = r.totalIn / 2, dx = mid * cos(angle), dy = mid * sin(angle)
        return [
            Part(size: [f(span), 3.5, thick], center: [0, 1.75, 0], tint: .landing),
            Part(size: [f(r.totalIn), depth, thick], center: [f(-dx), f(r.riseIn - dy) + 3.5, 0], tint: .wood, tilt: f(angle)),
            Part(size: [f(r.totalIn), depth, thick], center: [f(dx), f(r.riseIn - dy) + 3.5, 0], tint: .wood, tilt: f(-angle)),
        ]
    }

    /// Starting turn of the model, in radians. Stairs are shown from the bottom step so the
    /// treads and risers read as steps instead of a flat side.
    static func startYaw(for id: String) -> Float { id == "stairs" ? 1.0 : id == "rafters" ? -0.25 : -0.6 }

    /// Centre of the model and the size that has to fit the preview: a wide, flat model is
    /// limited by its footprint, a tall one by its height.
    /// `aspect` is the picture's width over its height (the live preview is about 2.2).
    static func bounds(_ parts: [Part], aspect: Float = 2.2) -> (center: SIMD3<Float>, radius: Float, footprint: Float, floor: Float) {
        guard let first = parts.first else { return ([0, 0, 0], 1, 1, 0) }
        var lo = first.center - first.size / 2, hi = first.center + first.size / 2
        for p in parts {
            // a part tilted about z covers more x and y than its own size
            let c = abs(cos(p.tilt)), s = abs(sin(p.tilt))
            let reach = SIMD3<Float>(p.size.x * c + p.size.y * s, p.size.x * s + p.size.y * c, p.size.z) / 2
            lo = simd_min(lo, p.center - reach); hi = simd_max(hi, p.center + reach)
        }
        let half = (hi - lo) / 2
        let footprint = (half.x * half.x + half.z * half.z).squareRoot()
        // The camera looks down about 23°; a wider picture leaves more room for the footprint.
        let fit = max(footprint / (aspect * 0.86), 0.92 * half.y + 0.39 * footprint)
        return ((lo + hi) / 2, max(fit * 1.2, 0.001), footprint, lo.y)
    }
}
