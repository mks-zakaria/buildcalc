import Foundation

/// Cut-list optimiser: how many sheets (plywood, MDF) or boards a list of parts needs, and
/// where each part is cut. Everything is in inches inside; the screen converts.
///
/// Sheets use guillotine cuts: every cut runs straight across the piece being cut, the way a
/// table saw or track saw works, so every plan can actually be cut in the shop. Boards are
/// filled best-fit decreasing. Both leave one saw kerf between neighbouring parts.
enum CutList {
    struct Part: Codable, Equatable, Identifiable {
        var id = UUID()
        var name: String
        /// Raw text as typed (inches with fractions, or mm), so a saved list reopens as typed.
        var length: String
        var width: String
        var qty: String
    }

    /// One part where it is cut from its stock piece. `x` runs along the stock's length.
    struct Placed: Equatable {
        let name: String
        let x, y, length, width: Double
        let rotated: Bool
    }

    struct Plan: Equatable {
        /// Parts on each sheet or board, in the order the stock is used.
        let stock: [[Placed]]
        /// Parts too big for the stock, by name.
        let tooBig: [String]
        let stockLength: Double
        let stockWidth: Double
        let usedArea: Double

        var count: Int { stock.count }
        /// Share of the bought stock that ends up as offcuts and sawdust.
        var wastePercent: Double {
            let bought = Double(count) * stockLength * stockWidth
            return bought > 0 ? max(0, 1 - usedArea / bought) * 100 : 0
        }
    }

    /// A part to cut, already in inches.
    struct Need: Equatable {
        let name: String
        let length: Double
        let width: Double
        let qty: Int
    }

    static let maxPieces = 500

    /// Inches with sixteenths, without feet: 34.5 → "34 1/2", 17.4375 → "17 7/16".
    static func inchText(_ x: Double) -> String {
        let sixteenths = Int((x * 16).rounded())
        var whole = sixteenths / 16, num = sixteenths % 16, den = 16
        while num > 0 && num % 2 == 0 { num /= 2; den /= 2 }
        if num == 0 { return "\(whole)" }
        if whole == 0 { whole = 0; return "\(num)/\(den)" }
        return "\(whole) \(num)/\(den)"
    }

    // MARK: sheets

    private struct Free { var x, y, l, w: Double }

    /// Packs `needs` onto sheets `stockL` × `stockW`. With `canRotate` false the grain must run
    /// along the sheet's length, so parts are never turned.
    static func sheets(_ needs: [Need], stockL: Double, stockW: Double, kerf: Double, canRotate: Bool) -> Plan {
        guard stockL > 0, stockW > 0 else { return Plan(stock: [], tooBig: [], stockLength: stockL, stockWidth: stockW, usedArea: 0) }
        let k = max(0, kerf)
        // Every part carries one kerf on its far sides; the sheet gets one extra kerf so the
        // last part on an edge does not need a cut beyond the sheet.
        let sheetL = stockL + k, sheetW = stockW + k
        var pieces: [Need] = []
        for n in needs where n.length > 0 && n.width > 0 && n.qty > 0 {
            for _ in 0..<min(n.qty, maxPieces) { pieces.append(Need(name: n.name, length: n.length, width: n.width, qty: 1)) }
        }
        pieces = Array(pieces.prefix(maxPieces))
        // Biggest first: long side, then area. Large parts placed late are the ones that fail.
        pieces.sort { (max($0.length, $0.width), $0.length * $0.width) > (max($1.length, $1.width), $1.length * $1.width) }

        var free: [[Free]] = []
        var placed: [[Placed]] = []
        var tooBig: [String] = []
        var used = 0.0

        func fits(_ l: Double, _ w: Double, in f: Free) -> Bool { l <= f.l + 1e-9 && w <= f.w + 1e-9 }

        for p in pieces {
            let options: [(l: Double, w: Double, rotated: Bool)] =
                canRotate && abs(p.length - p.width) > 1e-9
                ? [(p.length + k, p.width + k, false), (p.width + k, p.length + k, true)]
                : [(p.length + k, p.width + k, false)]
            guard options.contains(where: { fits($0.l, $0.w, in: Free(x: 0, y: 0, l: sheetL, w: sheetW)) }) else {
                tooBig.append(p.name); continue
            }
            // Best short-side fit over every open sheet; a new sheet only when nothing fits.
            var best: (sheet: Int, rect: Int, option: Int, score: Double, score2: Double)?
            for (si, rects) in free.enumerated() {
                for (ri, f) in rects.enumerated() {
                    for (oi, o) in options.enumerated() where fits(o.l, o.w, in: f) {
                        let short = min(f.l - o.l, f.w - o.w), long = max(f.l - o.l, f.w - o.w)
                        if best == nil || short < best!.score - 1e-9 || (abs(short - best!.score) < 1e-9 && long < best!.score2) {
                            best = (si, ri, oi, short, long)
                        }
                    }
                }
            }
            if best == nil {
                free.append([Free(x: 0, y: 0, l: sheetL, w: sheetW)])
                placed.append([])
                let si = free.count - 1
                let oi = options.firstIndex { fits($0.l, $0.w, in: free[si][0]) } ?? 0
                best = (si, 0, oi, 0, 0)
            }
            let b = best!
            let o = options[b.option]
            let f = free[b.sheet].remove(at: b.rect)
            placed[b.sheet].append(Placed(name: p.name, x: f.x, y: f.y, length: o.l - k, width: o.w - k, rotated: o.rotated))
            used += p.length * p.width
            // Split the leftover with one straight cut along the shorter leftover side, which
            // keeps the bigger offcut in one piece.
            let restL = f.l - o.l, restW = f.w - o.w
            var parts: [Free]
            if restL < restW {
                parts = [Free(x: f.x + o.l, y: f.y, l: restL, w: o.w), Free(x: f.x, y: f.y + o.w, l: f.l, w: restW)]
            } else {
                parts = [Free(x: f.x + o.l, y: f.y, l: restL, w: f.w), Free(x: f.x, y: f.y + o.w, l: o.l, w: restW)]
            }
            free[b.sheet] += parts.filter { $0.l > k + 1e-9 && $0.w > k + 1e-9 }
        }
        return Plan(stock: placed, tooBig: tooBig, stockLength: stockL, stockWidth: stockW, usedArea: used)
    }

    // MARK: boards

    /// Cuts `needs` (lengths only) from boards `stockL` long, best-fit decreasing. Width is
    /// only used for the drawing and the waste figure.
    static func boards(_ needs: [Need], stockL: Double, boardWidth: Double, kerf: Double) -> Plan {
        guard stockL > 0 else { return Plan(stock: [], tooBig: [], stockLength: stockL, stockWidth: boardWidth, usedArea: 0) }
        let k = max(0, kerf), w = max(boardWidth, 1)
        var pieces: [Need] = []
        for n in needs where n.length > 0 && n.qty > 0 {
            for _ in 0..<min(n.qty, maxPieces) { pieces.append(Need(name: n.name, length: n.length, width: w, qty: 1)) }
        }
        pieces = Array(pieces.prefix(maxPieces)).sorted { $0.length > $1.length }
        var left: [Double] = []          // room left on each board, kerf included
        var placed: [[Placed]] = []
        var tooBig: [String] = []
        var used = 0.0
        for p in pieces {
            let need = p.length + k
            guard need <= stockL + k + 1e-9 else { tooBig.append(p.name); continue }
            let fit = left.indices.filter { left[$0] >= need - 1e-9 }.min { left[$0] < left[$1] }
            let i: Int
            if let fit { i = fit } else { left.append(stockL + k); placed.append([]); i = left.count - 1 }
            let x = stockL + k - left[i]
            placed[i].append(Placed(name: p.name, x: x, y: 0, length: p.length, width: w, rotated: false))
            left[i] -= need
            used += p.length * w
        }
        return Plan(stock: placed, tooBig: tooBig, stockLength: stockL, stockWidth: w, usedArea: used)
    }
}
