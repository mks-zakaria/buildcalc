import Foundation

// MARK: input

/// What the user typed, keyed by field id. In US units a long measurement is two boxes,
/// "<id>.ft" and "<id>.in"; in metric it is one box, "<id>", in metres. Every reader below
/// hands back inches, square feet or degrees, so the formulas never change with the units.
struct Values {
    var raw: [String: String]
    var metric = false

    func num(_ id: String) -> Double? { MixedNumber.parse(raw[id] ?? "") }

    /// A long measurement in inches; nil while nothing is typed.
    func length(_ id: String) -> Double? {
        if metric { return num(id).map { $0 / Metric.mPerIn } }
        let ft = MixedNumber.parse(raw[id + ".ft"] ?? ""), inch = MixedNumber.parse(raw[id + ".in"] ?? "")
        if ft == nil && inch == nil { return nil }
        return (ft ?? 0) * 12 + (inch ?? 0)
    }

    /// A short measurement in inches, typed in inches, or in centimetres (millimetres for
    /// timber sections).
    func inch(_ id: String, mm: Bool = false) -> Double? {
        guard let x = num(id) else { return nil }
        return metric ? x / (mm ? 25.4 : 2.54) : x
    }

    /// An area in square feet, typed in sq ft or m².
    func sqFt(_ id: String) -> Double? { num(id).map { metric ? $0 / Metric.m2PerSqFt : $0 } }

    /// Roof pitch as rise per 12 of run, typed as rise in 12, or in degrees.
    func pitch(_ id: String) -> Double? {
        guard let x = num(id), x >= 0 else { return nil }
        guard metric else { return x }
        return x < 80 ? tan(x * .pi / 180) * 12 : nil
    }

    func choice(_ id: String) -> Int { Int(raw[id] ?? "") ?? 0 }
}

enum FieldKind: Equatable {
    case feetInches                                   // ft + in, or m
    case inches(mm: Bool = false)                     // in, or cm (mm)
    case number(unit: String, metric: String? = nil)
    case count
    case percent
    case money(per: String, metric: String? = nil)
    case choice([String], metric: [String]? = nil)
}

struct Field: Identifiable {
    let id: String
    let label: String
    let kind: FieldKind
    var def: String = ""
    /// Metric default; nil means the same as `def` (fine for counts, percentages and choices).
    var mdef: String? = nil
    var mlabel: String? = nil
    var showIf: ((Values) -> Bool)? = nil

    func label(metric: Bool) -> String { metric ? (mlabel ?? label) : label }

    func options(metric: Bool) -> [String] {
        if case .choice(let names, let metricNames) = kind { return metric ? (metricNames ?? names) : names }
        return []
    }
}

struct ResultRow: Codable, Equatable, Identifiable {
    var id: String { label }
    let label: String
    let value: String
    /// Marks the total cost, which the result card shows in its own band.
    var isCost: Bool? = nil
    /// Marks the quantity people buy from (bags, sheets, bundles, studs…): the answer panel
    /// shows it beside the main result. Optional, so older saved history still decodes.
    var isBuy: Bool? = nil
}

struct Calculator: Identifiable {
    let id: String
    let title: String
    var mtitle: String? = nil
    let subtitle: String
    var msubtitle: String? = nil
    let symbol: String
    let fields: [Field]
    /// Assumptions behind the numbers, shown under the results.
    let note: String
    var mnote: String? = nil
    /// Rows to show, the headline first, labels already in the app's language. Empty until
    /// the needed fields are filled.
    let compute: (Values) -> [ResultRow]

    func title(metric: Bool) -> String { metric ? (mtitle ?? title) : title }
    func subtitle(metric: Bool) -> String { metric ? (msubtitle ?? subtitle) : subtitle }
    func note(metric: Bool) -> String { metric ? (mnote ?? note) : note }

    func defaults(metric: Bool) -> [String: String] {
        var d: [String: String] = [:]
        for f in fields {
            let value = metric ? (f.mdef ?? f.def) : f.def
            guard !value.isEmpty else { continue }
            d[f.kind == .feetInches && !metric ? f.id + ".ft" : f.id] = value
        }
        return d
    }

    var defaults: [String: String] { defaults(metric: false) }
}

// MARK: output

private func row(_ label: String, _ value: String) -> ResultRow { ResultRow(label: label, value: value) }
/// A purchase quantity: shown in the answer panel next to the main result.
private func buy(_ label: String, _ value: String) -> ResultRow { ResultRow(label: label, value: value, isBuy: true) }
private func costRow(_ amount: Double) -> ResultRow { ResultRow(label: L("Cost"), value: Fmt.money(amount), isCost: true) }
private func positive(_ x: Double?) -> Double? { x.flatMap { $0 > 0 ? $0 : nil } }
private func whole(_ n: Int) -> String { Fmt.num(Double(n), 0) }

/// Puts a result worked out in inches or square feet into the form's units.
private struct Show {
    let metric: Bool
    init(_ v: Values) { metric = v.metric }

    /// Room- and building-sized lengths: feet-inches, or metres to the centimetre.
    func length(_ inches: Double) -> String {
        metric ? Fmt.num(inches * Metric.mPerIn, 2) + " m" : FtIn.format(inches: inches)
    }

    /// Lengths that get cut: feet-inches, or metres to the millimetre.
    func cut(_ inches: Double) -> String {
        metric ? Fmt.num(inches * Metric.mPerIn, 3) + " m" : FtIn.format(inches: inches)
    }

    /// Small heights: inches, or centimetres.
    func small(_ inches: Double) -> String {
        metric ? Fmt.num(inches * 2.54, 1) + " cm" : FtIn.format(inches: inches)
    }

    func area(_ sqFt: Double, _ decimals: Int = 1) -> String {
        metric ? Fmt.num(sqFt * Metric.m2PerSqFt, decimals) + " m²" : Fmt.num(sqFt, decimals) + " sq ft"
    }
}

// MARK: calculators

enum Catalog {
    static let fractionID = "fraction"
    static let cutListID = "cutlist"

    static let all: [Calculator] = [concrete, gravel, block, rebar, drywall, roofing, rafters, framing, stairs, lumber, tile, paint, convert]

    static func find(_ id: String) -> Calculator? { all.first { $0.id == id } }

    /// Choices whose sizes differ between the two systems, shared with the 3D models.
    static func blockFace(_ v: Values) -> (lengthIn: Double, heightIn: Double) {
        let list = v.metric ? Formulas.metricBlockFaces : Formulas.blockFaces
        let face = list[min(v.choice("size"), list.count - 1)]
        return (face.lengthIn, face.heightIn)
    }

    static func studSpacing(_ v: Values) -> Double {
        let list = v.metric ? [40, 60, 62.5].map { $0 / 2.54 } : [16.0, 24.0, 12.0]
        return list[min(v.choice("spacing"), list.count - 1)]
    }

    // MARK: concrete

    static let concrete = Calculator(
        id: "concrete", title: "Concrete", subtitle: "Slabs, footings, columns, steps", symbol: "cube.fill",
        fields: [
            Field(id: "shape", label: "Shape", kind: .choice(["Slab / footing", "Round column", "Round slab", "Steps"])),
            Field(id: "length", label: "Length", kind: .feetInches, showIf: { $0.choice("shape") == 0 }),
            Field(id: "width", label: "Width", kind: .feetInches, showIf: { $0.choice("shape") == 0 }),
            Field(id: "slabDiameter", label: "Diameter", kind: .feetInches, showIf: { $0.choice("shape") == 2 }),
            Field(id: "thickness", label: "Thickness", kind: .inches(), def: "4", mdef: "10", showIf: { [0, 2].contains($0.choice("shape")) }),
            Field(id: "diameter", label: "Diameter", kind: .inches(), showIf: { $0.choice("shape") == 1 }),
            Field(id: "height", label: "Height", kind: .feetInches, showIf: { $0.choice("shape") == 1 }),
            Field(id: "stepWidth", label: "Step width", kind: .feetInches, showIf: { $0.choice("shape") == 3 }),
            Field(id: "stepRise", label: "Rise per step", kind: .inches(), def: "7", mdef: "17", showIf: { $0.choice("shape") == 3 }),
            Field(id: "stepRun", label: "Run per step", kind: .inches(), def: "11", mdef: "28", showIf: { $0.choice("shape") == 3 }),
            Field(id: "steps", label: "Number of steps", kind: .count, showIf: { $0.choice("shape") == 3 }),
            Field(id: "quantity", label: "Quantity", kind: .count, def: "1"),
            Field(id: "waste", label: "Waste", kind: .percent, def: "10"),
            Field(id: "price", label: "Price", kind: .money(per: "cu yd", metric: "m³")),
        ],
        note: "Bag counts use the usual yields: 0.60 cu ft per 80 lb bag, 0.45 per 60 lb, 0.30 per 40 lb. Steps are figured as solid concrete.",
        mnote: "Ready-mix bags make about 12 L of concrete per 25 kg bag and 17 L per 35 kg bag. To mix it yourself, allow 350 kg of cement, about 400 L of sand and 800 L of gravel per m³. Steps are figured as solid concrete.",
        compute: { v in
            let qty = positive(v.num("quantity")) ?? 1
            var cubicFeet: Double
            switch v.choice("shape") {
            case 0:
                guard let l = positive(v.length("length")), let w = positive(v.length("width")),
                      let t = positive(v.inch("thickness")) else { return [] }
                cubicFeet = Formulas.slabCubicFeet(lengthIn: l, widthIn: w, thicknessIn: t, quantity: qty)
            case 2:
                guard let d = positive(v.length("slabDiameter")), let t = positive(v.inch("thickness")) else { return [] }
                cubicFeet = Formulas.columnCubicFeet(diameterIn: d, heightIn: t, quantity: qty)
            case 3:
                guard let w = positive(v.length("stepWidth")), let rise = positive(v.inch("stepRise")),
                      let run = positive(v.inch("stepRun")), let n = positive(v.num("steps")) else { return [] }
                cubicFeet = Formulas.stepsCubicFeet(widthIn: w, riseIn: rise, runIn: run, steps: n.rounded()) * qty
            default:
                guard let d = positive(v.inch("diameter")), let h = positive(v.length("height")) else { return [] }
                cubicFeet = Formulas.columnCubicFeet(diameterIn: d, heightIn: h, quantity: qty)
            }
            cubicFeet = Formulas.withWaste(cubicFeet, v.num("waste") ?? 0)
            let price = positive(v.num("price"))
            if v.metric {
                let m3 = cubicFeet * Metric.m3PerCuFt
                var rows = [row(L("Cubic metres"), Fmt.num(m3, 2)), row(L("Litres"), Fmt.num(m3 * 1000, 0))]
                for bag in Formulas.metricBagYield {
                    rows.append(buy(LF("%ld kg bags of ready-mix", bag.kg), whole(Formulas.up(m3 * 1000 / bag.litres))))
                }
                rows.append(row(L("Cement, 25 kg bags (mix it yourself)"), whole(Formulas.up(m3 * Formulas.cementKgPerM3 / 25))))
                rows.append(row(L("Sand (approx.)"), Fmt.num(m3 * Formulas.sandM3PerM3, 2) + " m³"))
                rows.append(row(L("Gravel (approx.)"), Fmt.num(m3 * Formulas.gravelM3PerM3, 2) + " m³"))
                if let p = price { rows.append(costRow(m3 * p)) }
                return rows
            }
            let yards = cubicFeet / Formulas.cubicFeetPerYard
            var rows = [row(L("Cubic yards"), Fmt.num(yards, 2)), row(L("Cubic feet"), Fmt.num(cubicFeet, 1))]
            for bag in Formulas.bagYield {
                rows.append(buy(LF("%ld lb bags", bag.pounds), whole(Formulas.bags(cubicFeet: cubicFeet, yield: bag.cubicFeet))))
            }
            if let p = price { rows.append(costRow(yards * p)) }
            return rows
        })

    // MARK: gravel, mulch, soil

    static let gravel = Calculator(
        id: "gravel", title: "Gravel & Mulch", subtitle: "Gravel, sand, soil, mulch, asphalt", symbol: "mountain.2.fill",
        fields: [
            Field(id: "material", label: "Material", kind: .choice(Formulas.materials.map(\.name))),
            Field(id: "shape", label: "Area", kind: .choice(["Rectangle", "Circle"])),
            Field(id: "length", label: "Length", kind: .feetInches, showIf: { $0.choice("shape") == 0 }),
            Field(id: "width", label: "Width", kind: .feetInches, showIf: { $0.choice("shape") == 0 }),
            Field(id: "diameter", label: "Diameter", kind: .feetInches, showIf: { $0.choice("shape") == 1 }),
            Field(id: "depth", label: "Depth", kind: .inches(), def: "3", mdef: "5"),
            Field(id: "waste", label: "Waste", kind: .percent, def: "10"),
            Field(id: "price", label: "Price", kind: .money(per: "cu yd", metric: "m³")),
        ],
        note: "Weight uses a typical loose density (gravel 1.4, sand 1.35, topsoil 1.1, mulch 0.4, compacted asphalt 1.96 tons per cubic yard). Actual loads change with moisture and grade, so confirm with your supplier.",
        mnote: "Weight uses a typical loose density (gravel 1.66, sand 1.60, topsoil 1.31, mulch 0.47, compacted asphalt 2.33 tonnes per m³). Actual loads change with moisture and grade, so confirm with your supplier.",
        compute: { v in
            guard let depth = positive(v.inch("depth")) else { return [] }
            let area: Double
            if v.choice("shape") == 0 {
                guard let l = positive(v.length("length")), let w = positive(v.length("width")) else { return [] }
                area = Formulas.rectAreaSqFt(lengthIn: l, widthIn: w)
            } else {
                guard let d = positive(v.length("diameter")) else { return [] }
                area = Formulas.circleAreaSqFt(diameterIn: d)
            }
            let show = Show(v)
            let cubicFeet = Formulas.withWaste(Formulas.fillCubicFeet(areaSqFt: area, depthIn: depth), v.num("waste") ?? 0)
            let yards = cubicFeet / Formulas.cubicFeetPerYard
            let material = Formulas.materials[min(v.choice("material"), Formulas.materials.count - 1)]
            let price = positive(v.num("price"))
            if v.metric {
                let m3 = cubicFeet * Metric.m3PerCuFt
                var rows = [
                    row(L("Cubic metres"), Fmt.num(m3, 2)),
                    row(L("Tonnes (approx.)"), Fmt.num(yards * material.tonsPerYard * Metric.tonnesPerShortTon, 2)),
                    row(L("Area"), show.area(area)),
                    buy(L("50 L bags"), whole(Formulas.up(m3 * 1000 / 50))),
                ]
                if let p = price { rows.append(costRow(m3 * p)) }
                return rows
            }
            var rows = [
                row(L("Cubic yards"), Fmt.num(yards, 2)),
                row(L("Tons (approx.)"), Fmt.num(yards * material.tonsPerYard, 2)),
                row(L("Cubic feet"), Fmt.num(cubicFeet, 1)),
                row(L("Area"), show.area(area)),
                buy(L("2 cu ft bags"), whole(Formulas.up(cubicFeet / 2))),
            ]
            if let p = price { rows.append(costRow(yards * p)) }
            return rows
        })

    // MARK: block wall

    static let block = Calculator(
        id: "block", title: "Block Wall", subtitle: "Blocks and mortar", symbol: "square.grid.3x2.fill",
        fields: [
            Field(id: "length", label: "Wall length", kind: .feetInches),
            Field(id: "height", label: "Wall height", kind: .feetInches),
            Field(id: "size", label: "Block face", kind: .choice(Formulas.blockFaces.map(\.name), metric: Formulas.metricBlockFaces.map(\.name))),
            Field(id: "waste", label: "Waste", kind: .percent, def: "5"),
            Field(id: "price", label: "Price", kind: .money(per: "block")),
        ],
        note: "Block faces are nominal sizes, mortar joint included (a 16 × 8 block covers 0.89 sq ft). Mortar is a rule of thumb for standard 8 × 8 × 16 block: about 13 blocks per 80 lb bag of mortar mix. Openings are not taken off.",
        mnote: "Block faces are nominal sizes, mortar joint included (a 50 × 20 block covers 0.10 m², 10 blocks per m²). Mortar is a rule of thumb for 20 cm block: about 3.4 kg per block, sold in 25 kg bags. Openings are not taken off.",
        compute: { v in
            guard let l = positive(v.length("length")), let h = positive(v.length("height")) else { return [] }
            let face = blockFace(v)
            let blocks = Formulas.up(Formulas.withWaste(l * h / (face.lengthIn * face.heightIn), v.num("waste") ?? 0))
            var rows = [
                buy(L("Blocks"), whole(blocks)),
                row(L("Courses"), whole(Formulas.up(h / face.heightIn))),
                row(L("Wall area"), Show(v).area(l * h / 144)),
            ]
            if v.choice("size") == 0 {
                rows.append(v.metric
                    ? row(L("Mortar, 25 kg bags (approx.)"), whole(Formulas.up(Double(blocks) * Formulas.mortarKgPerMetricBlock / 25)))
                    : row(L("Mortar, 80 lb bags (approx.)"), whole(Formulas.up(Double(blocks) / Formulas.blocksPerMortarBag))))
            }
            if let p = positive(v.num("price")) { rows.append(costRow(Double(blocks) * p)) }
            return rows
        })

    // MARK: rebar

    private static let rebarSticks = ["20 ft", "10 ft", "40 ft"]
    private static let rebarSticksMetric = ["6 m", "12 m"]

    static let rebar = Calculator(
        id: "rebar", title: "Rebar", subtitle: "Grid for a slab", symbol: "grid",
        fields: [
            Field(id: "length", label: "Slab length", kind: .feetInches),
            Field(id: "width", label: "Slab width", kind: .feetInches),
            Field(id: "spacing", label: "Grid spacing", kind: .inches(), def: "18", mdef: "20"),
            Field(id: "clearance", label: "Edge clearance", kind: .inches(), def: "3", mdef: "5"),
            Field(id: "stick", label: "Bar length sold", kind: .choice(rebarSticks, metric: rebarSticksMetric)),
            Field(id: "price", label: "Price", kind: .money(per: "ft", metric: "m")),
        ],
        note: "Bars run both ways, kept back from every edge by the clearance. The bar count is total length divided by the bar length sold; add for laps where bars are spliced.",
        compute: { v in
            guard let l = positive(v.length("length")), let w = positive(v.length("width")),
                  let s = positive(v.inch("spacing")),
                  let r = Formulas.rebar(lengthIn: l, widthIn: w, spacingIn: s, clearanceIn: max(0, v.inch("clearance") ?? 0)) else { return [] }
            let show = Show(v)
            let feet = r.totalIn / 12
            let options = (v.metric ? [6.0, 12.0].map { $0 / 0.3048 } : [20.0, 10.0, 40.0])
            let pick = min(v.choice("stick"), options.count - 1)
            let stickName = (v.metric ? rebarSticksMetric : rebarSticks)[pick]
            let length = v.metric ? feet * 0.3048 : feet
            var rows = [
                row(L("Total rebar"), Fmt.num(length, 1) + (v.metric ? " m" : " ft")),
                row(L("Bars lengthwise"), "\(r.lengthwiseBars) × \(show.length(r.lengthwiseBarIn))"),
                row(L("Bars crosswise"), "\(r.crosswiseBars) × \(show.length(r.crosswiseBarIn))"),
                row(v.metric ? LF("%@ bars to buy", stickName) : LF("%@ sticks", stickName), whole(Formulas.up(feet / options[pick]))),
            ]
            if let p = positive(v.num("price")) { rows.append(costRow(length * p)) }
            return rows
        })

    // MARK: drywall

    static let drywall = Calculator(
        id: "drywall", title: "Drywall", subtitle: "Sheets, screws, mud, tape", symbol: "rectangle.split.3x1.fill",
        fields: [
            Field(id: "length", label: "Total wall length", kind: .feetInches),
            Field(id: "height", label: "Wall height", kind: .feetInches, def: "8", mdef: "2.5"),
            Field(id: "ceiling", label: "Ceiling area", kind: .number(unit: "sq ft", metric: "m²")),
            Field(id: "doors", label: "Doors", kind: .count),
            Field(id: "windows", label: "Windows", kind: .count),
            Field(id: "sheet", label: "Sheet size", kind: .choice(["4 × 8", "4 × 10", "4 × 12"], metric: ["1.2 × 2.5 m", "1.2 × 2.6 m", "1.2 × 3.0 m"])),
            Field(id: "waste", label: "Waste", kind: .percent, def: "10"),
        ],
        note: "Each door takes off 21 sq ft and each window 15 sq ft. Screws, tape and joint compound are rules of thumb: about 1 screw per sq ft, 370 ft of tape and 9.4 gal of ready-mixed compound per 1,000 sq ft.",
        mnote: "Each door takes off 1.95 m² and each window 1.39 m². Screws, tape and joint compound are rules of thumb: about 11 screws, 1.2 m of tape and 0.38 L of ready-mixed compound per m² of board.",
        compute: { v in
            let walls = positive(v.length("length")).flatMap { l in
                positive(v.length("height")).map { h in
                    Formulas.wallAreaSqFt(lengthIn: l, heightIn: h, doors: v.num("doors") ?? 0, windows: v.num("windows") ?? 0)
                }
            } ?? 0
            let net = walls + (positive(v.sqFt("ceiling")) ?? 0)
            guard net > 0 else { return [] }
            let area = Formulas.withWaste(net, v.num("waste") ?? 0)
            let sizes = v.metric ? Formulas.metricSheetSqFt : Formulas.sheetSqFt
            let sheet = sizes[min(v.choice("sheet"), sizes.count - 1)]
            let gallons = Formulas.jointCompoundGallons(areaSqFt: area), tape = Formulas.drywallTapeFeet(areaSqFt: area)
            return [
                buy(L("Sheets"), whole(Formulas.up(area / sheet))),
                row(L("Board area"), Show(v).area(net, 0)),
                row(L("Screws (approx.)"), whole(Formulas.drywallScrews(areaSqFt: area))),
                row(L("Joint compound"), v.metric ? Fmt.num(gallons * Metric.litresPerGal, 0) + " L" : Fmt.num(gallons, 1) + " gal"),
                row(L("Tape"), v.metric ? Fmt.num(tape * 0.3048, 0) + " m" : Fmt.num(tape, 0) + " ft"),
            ]
        })

    // MARK: roofing

    static let roofing = Calculator(
        id: "roofing", title: "Roofing", subtitle: "Squares, bundles, underlayment", msubtitle: "Roof area, shingles, underlayment", symbol: "house.fill",
        fields: [
            Field(id: "length", label: "Building length", kind: .feetInches),
            Field(id: "width", label: "Building width", kind: .feetInches),
            Field(id: "pitch", label: "Pitch (rise in 12)", kind: .number(unit: "/ 12", metric: "°"), def: "6", mdef: "30", mlabel: "Roof pitch"),
            Field(id: "waste", label: "Waste", kind: .percent, def: "10"),
            Field(id: "roll", label: "Underlayment roll", kind: .number(unit: "sq ft", metric: "m²"), def: "400", mdef: "75"),
        ],
        note: "Measure the footprint including overhangs. Roof area is the footprint times the pitch factor, which holds for gable and hip roofs of one pitch. 1 square = 100 sq ft, 3 bundles per square.",
        mnote: "Measure the footprint including overhangs. Roof area is the footprint times the pitch factor, which holds for gable and hip roofs of one pitch. Shingle packs are figured at 3 m² each; check the pack.",
        compute: { v in
            guard let l = positive(v.length("length")), let w = positive(v.length("width")), let pitch = v.pitch("pitch") else { return [] }
            let show = Show(v)
            let factor = Formulas.pitchFactor(rise: pitch)
            let net = Formulas.rectAreaSqFt(lengthIn: l, widthIn: w) * factor
            let area = Formulas.withWaste(net, v.num("waste") ?? 0)
            let rolls = positive(v.sqFt("roll")).map { row(L("Underlayment rolls"), whole(Formulas.up(area / $0))) }
            if v.metric {
                let m2 = area * Metric.m2PerSqFt
                var rows = [
                    row(L("Roof area, with waste"), show.area(area)),
                    buy(L("Shingle packs (3 m² each)"), whole(Formulas.up(m2 / 3))),
                    row(L("Roof area"), show.area(net)),
                    row(L("Pitch factor"), Fmt.num(factor, 3)),
                ]
                if let rolls { rows.insert(rolls, at: 2) }
                return rows
            }
            let squares = area / Formulas.squareSqFt
            var rows = [
                row(L("Squares"), Fmt.num(squares, 1)),
                buy(L("Shingle bundles"), whole(Formulas.up(squares * Formulas.bundlesPerSquare))),
                row(L("Roof area"), show.area(net, 0)),
                row(L("Pitch factor"), Fmt.num(factor, 3)),
            ]
            if let rolls { rows.insert(rolls, at: 2) }
            return rows
        })

    // MARK: rafters

    static let rafters = Calculator(
        id: "rafters", title: "Rafters", subtitle: "Length, rise, cut angles", symbol: "triangle.fill",
        fields: [
            Field(id: "span", label: "Building width (span)", kind: .feetInches),
            Field(id: "pitch", label: "Pitch (rise in 12)", kind: .number(unit: "/ 12", metric: "°"), def: "6", mdef: "30", mlabel: "Roof pitch"),
            Field(id: "overhang", label: "Overhang (level)", kind: .inches(), def: "12", mdef: "30"),
            Field(id: "ridge", label: "Ridge board thickness", kind: .inches(), def: "1 1/2", mdef: "4"),
        ],
        note: "Common rafter for a gable roof. Run is half the span less half the ridge board. Line length goes from the ridge board to the outside of the wall; the overhang is measured level and added along the slope. Check against your plans before cutting.",
        compute: { v in
            guard let span = positive(v.length("span")), let pitch = v.pitch("pitch"),
                  let r = Formulas.rafter(spanIn: span, pitch: pitch, overhangIn: max(0, v.inch("overhang") ?? 0),
                                          ridgeIn: max(0, v.inch("ridge") ?? 0)) else { return [] }
            let show = Show(v)
            return [
                row(L("Rafter length"), show.cut(r.totalIn)),
                row(L("Line length"), show.cut(r.lineLengthIn)),
                row(L("Rise"), show.cut(r.riseIn)),
                row(L("Run"), show.cut(r.runIn)),
                row(L("Roof angle (plumb cut)"), Fmt.num(r.angleDegrees, 1) + "°"),
                row(L("Level (seat) cut"), Fmt.num(90 - r.angleDegrees, 1) + "°"),
            ]
        })

    // MARK: wall framing

    static let framing = Calculator(
        id: "framing", title: "Wall Framing", subtitle: "Studs and plates", symbol: "square.split.2x1.fill",
        fields: [
            Field(id: "length", label: "Wall length", kind: .feetInches),
            Field(id: "spacing", label: "Stud spacing", kind: .choice(["16\" on center", "24\" on center", "12\" on center"],
                                                                      metric: ["40 cm on center", "60 cm on center", "62.5 cm on center"])),
            Field(id: "extra", label: "Extra studs", kind: .count),
        ],
        note: "Studs for one straight wall: one per spacing plus the end stud. Add extra studs for corners, openings and blocking. Plates are one bottom and a double top.",
        compute: { v in
            guard let l = positive(v.length("length")) else { return [] }
            let studs = Formulas.studCount(wallLengthIn: l, spacingIn: studSpacing(v)) + Int(v.num("extra") ?? 0)
            return [
                buy(L("Studs"), whole(studs)),
                v.metric ? row(L("Plate timber"), Fmt.num(l * Metric.mPerIn * 3, 2) + " m")
                         : row(L("Plate lumber"), Fmt.num(l / 12 * 3, 1) + " " + L("linear ft")),
                row(L("Wall length"), Show(v).length(l)),
            ]
        })

    // MARK: stairs

    static let stairs = Calculator(
        id: "stairs", title: "Stairs", subtitle: "Risers, stringers, layout", symbol: "stairs",
        fields: [
            Field(id: "rise", label: "Total rise", kind: .feetInches),
            Field(id: "maxRiser", label: "Max riser height", kind: .inches(), def: "7 3/4", mdef: "18"),
            Field(id: "tread", label: "Tread depth", kind: .inches(), def: "10", mdef: "27"),
            Field(id: "width", label: "Stair width", kind: .inches(), def: "36", mdef: "90"),
            Field(id: "treadThick", label: "Tread thickness", kind: .inches(), def: "1", mdef: "3"),
        ],
        note: "Uses the fewest risers that stay at or under your maximum riser height. Mark each step on the stringer with the framing square set to the riser and tread figures. Cut the bottom of the stringer shorter by one tread thickness so the first step comes out the same height as the others. Stringers are spaced at most 16 in apart; each board allows one extra tread of length for the end cuts. A step is comfortable when two risers plus one tread come to 24–25 in. The code check uses the IRC (7¾ in riser, 10 in tread); local rules can differ.",
        mnote: "Uses the fewest risers that stay at or under your maximum riser height. Mark each step on the stringer with the rise and going figures. Cut the bottom of the stringer shorter by one tread thickness so the first step comes out the same height as the others. Stringers are spaced at most 40 cm apart; each board allows one extra tread of length for the end cuts. A step is comfortable when two risers plus one tread come to 60–64 cm. Stair rules differ by place, so check your local code.",
        compute: { v in
            guard let rise = positive(v.length("rise")), let maxRiser = positive(v.inch("maxRiser")),
                  let tread = positive(v.inch("tread")),
                  let s = Formulas.stairs(totalRiseIn: rise, maxRiserIn: maxRiser, treadDepthIn: tread) else { return [] }
            let show = Show(v)
            let width = positive(v.inch("width")) ?? (v.metric ? 90 / 2.54 : 36)
            let stringers = Formulas.stringers(widthIn: width, maxSpacingIn: v.metric ? 40 / 2.54 : 16)
            var rows = [
                row(L("Risers"), whole(s.risers)),
                row(L("Riser height"), show.small(s.riserHeightIn)),
                row(L("Treads"), whole(s.treads)),
            ]
            if let board = Formulas.stringerBoard(stringerIn: s.stringerIn, treadIn: tread, metric: v.metric) {
                let size = v.metric ? Fmt.num(board * Metric.mPerIn, 1) + " m" : Fmt.num(board / 12, 0) + " ft 2×12"
                rows.append(buy(L("Stringer boards"), "\(stringers) × \(size)"))
            } else {
                rows.append(buy(L("Stringers"), whole(stringers)))
            }
            rows += [
                row(L("Total run"), show.cut(s.totalRunIn)),
                row(L("Stringer length"), show.cut(s.stringerIn)),
                row(L("Stair angle"), Fmt.num(s.angleDeg, 1) + "°"),
                row(v.metric ? L("Layout marks (rise × going)") : L("Framing square (rise × run)"),
                    show.small(s.riserHeightIn) + " × " + show.small(tread)),
            ]
            if let t = positive(v.inch("treadThick")) {
                rows.append(row(L("Cut stringer bottom by"), show.small(t)))
            }
            let stride = s.strideIn
            let (low, high) = v.metric ? (60 / 2.54, 64 / 2.54) : (24.0, 25.0)
            let comfort = stride < low - 1e-6 ? L("short stride") : stride > high + 1e-6 ? L("long stride") : L("comfortable")
            // in decimal inches: as feet-inches 24.6 in would read 2' 5/8"
            let strideText = v.metric ? show.small(stride) : Fmt.num(stride, 1) + " in"
            rows.append(row(L("Step comfort (2 risers + tread)"), strideText + " · " + comfort))
            if !v.metric {
                var problems: [String] = []
                if s.riserHeightIn > Formulas.ircMaxRiserIn + 1e-6 { problems.append(L("riser over 7¾ in")) }
                if tread < Formulas.ircMinTreadIn - 1e-6 { problems.append(L("tread under 10 in")) }
                rows.append(row(L("IRC code check"), problems.isEmpty ? L("passes") : problems.joined(separator: ", ")))
            }
            return rows
        })

    // MARK: lumber

    static let lumber = Calculator(
        id: "lumber", title: "Board Feet", mtitle: "Timber", subtitle: "Lumber volume and cost", msubtitle: "Volume and cost", symbol: "ruler.fill",
        fields: [
            Field(id: "thickness", label: "Thickness", kind: .inches(mm: true), def: "2", mdef: "50"),
            Field(id: "width", label: "Width", kind: .inches(mm: true), def: "4", mdef: "100"),
            Field(id: "length", label: "Length", kind: .feetInches, def: "8", mdef: "4"),
            Field(id: "quantity", label: "Pieces", kind: .count, def: "1"),
            Field(id: "price", label: "Price", kind: .money(per: "board ft", metric: "m³")),
        ],
        note: "Board feet = thickness (in) × width (in) × length (ft) ÷ 12, using the nominal size you enter.",
        mnote: "Volume = thickness × width × length × pieces, using the sizes you enter.",
        compute: { v in
            guard let t = positive(v.inch("thickness", mm: true)), let w = positive(v.inch("width", mm: true)),
                  let l = positive(v.length("length")) else { return [] }
            let qty = positive(v.num("quantity")) ?? 1
            let price = positive(v.num("price"))
            if v.metric {
                let m3 = t * w * l * qty * Metric.m3PerCuIn
                var rows = [row(L("Cubic metres"), Fmt.num(m3, 3)), row(L("Linear metres"), Fmt.num(l * Metric.mPerIn * qty, 2) + " m")]
                if let p = price { rows.append(costRow(m3 * p)) }
                return rows
            }
            let bf = Formulas.boardFeet(thicknessIn: t, widthIn: w, lengthIn: l, quantity: qty)
            var rows = [row(L("Board feet"), Fmt.num(bf, 2)), row(L("Linear feet"), Fmt.num(l / 12 * qty, 2))]
            if let p = price { rows.append(costRow(bf * p)) }
            return rows
        })

    // MARK: tile & pavers

    static let tile = Calculator(
        id: "tile", title: "Tile & Pavers", subtitle: "Tile, pavers, flooring", symbol: "square.grid.3x3.fill",
        fields: [
            Field(id: "length", label: "Room length", kind: .feetInches),
            Field(id: "width", label: "Room width", kind: .feetInches),
            Field(id: "tileLength", label: "Tile or paver length", kind: .inches(), def: "12", mdef: "30"),
            Field(id: "tileWidth", label: "Tile or paver width", kind: .inches(), def: "12", mdef: "30"),
            Field(id: "perBox", label: "Pieces per box", kind: .count),
            Field(id: "waste", label: "Waste", kind: .percent, def: "10"),
            Field(id: "price", label: "Price", kind: .money(per: "sq ft", metric: "m²")),
        ],
        note: "Joints are not subtracted, so the count leans slightly high. Use 15% waste for diagonal layouts. For pavers, figure the gravel and sand base with Gravel & Mulch.",
        compute: { v in
            guard let l = positive(v.length("length")), let w = positive(v.length("width")),
                  let tl = positive(v.inch("tileLength")), let tw = positive(v.inch("tileWidth")) else { return [] }
            let show = Show(v)
            let net = Formulas.rectAreaSqFt(lengthIn: l, widthIn: w)
            let area = Formulas.withWaste(net, v.num("waste") ?? 0)
            let tiles = Formulas.tileCount(areaSqFt: area, tileLengthIn: tl, tileWidthIn: tw)
            var rows = [row(L("Pieces"), whole(tiles))]
            if let box = positive(v.num("perBox")) { rows.append(buy(L("Boxes"), whole(Formulas.up(Double(tiles) / box)))) }
            rows.append(row(L("Floor area"), show.area(net)))
            rows.append(row(L("With waste"), show.area(area)))
            if let p = positive(v.num("price")) { rows.append(costRow((v.metric ? area * Metric.m2PerSqFt : area) * p)) }
            return rows
        })

    // MARK: paint

    static let paint = Calculator(
        id: "paint", title: "Paint", subtitle: "Gallons for walls", msubtitle: "Litres for walls", symbol: "paintbrush.fill",
        fields: [
            Field(id: "length", label: "Total wall length", kind: .feetInches),
            Field(id: "height", label: "Wall height", kind: .feetInches, def: "8", mdef: "2.5"),
            Field(id: "doors", label: "Doors", kind: .count),
            Field(id: "windows", label: "Windows", kind: .count),
            Field(id: "coats", label: "Coats", kind: .count, def: "2"),
            Field(id: "coverage", label: "Coverage", kind: .number(unit: "sq ft / gal", metric: "m² / L"), def: "350", mdef: "10"),
        ],
        note: "Each door takes off 21 sq ft and each window 15 sq ft. Coverage is printed on the can; 350 sq ft per gallon is a common figure for smooth walls.",
        mnote: "Each door takes off 1.95 m² and each window 1.39 m². Coverage is printed on the can; 10 m² per litre is a common figure for smooth walls.",
        compute: { v in
            guard let l = positive(v.length("length")), let h = positive(v.length("height")),
                  let coverage = positive(v.num("coverage")) else { return [] }
            let area = Formulas.wallAreaSqFt(lengthIn: l, heightIn: h, doors: v.num("doors") ?? 0, windows: v.num("windows") ?? 0)
            guard area > 0 else { return [] }
            let coats = positive(v.num("coats")) ?? 1
            if v.metric {
                let litres = area * Metric.m2PerSqFt * coats / coverage
                return [
                    row(L("Litres needed"), Fmt.num(litres, 1) + " L"),
                    row(L("2.5 L cans"), whole(Formulas.up(litres / 2.5))),
                    row(L("10 L cans"), whole(Formulas.up(litres / 10))),
                    row(L("Paintable area"), Show(v).area(area, 1)),
                ]
            }
            let gallons = Formulas.paintGallons(areaSqFt: area, coats: coats, coveragePerGallon: coverage)
            return [
                buy(L("Gallons to buy"), whole(Formulas.up(gallons))),
                row(L("Exact amount"), Fmt.num(gallons, 2) + " gal"),
                row(L("Paintable area"), Show(v).area(area, 0)),
            ]
        })

    // MARK: unit converter

    static let convert = Calculator(
        id: "convert", title: "Convert", subtitle: "Length, area, volume", symbol: "arrow.left.arrow.right",
        fields: [
            Field(id: "kind", label: "Measure", kind: .choice(["Length", "Area", "Volume"])),
            Field(id: "value", label: "Value", kind: .number(unit: "")),
            Field(id: "lengthUnit", label: "From", kind: .choice(Formulas.lengthUnits.map(\.name)), showIf: { $0.choice("kind") == 0 }),
            Field(id: "areaUnit", label: "From", kind: .choice(Formulas.areaUnits.map(\.name)), showIf: { $0.choice("kind") == 1 }),
            Field(id: "volumeUnit", label: "From", kind: .choice(Formulas.volumeUnits.map(\.name)), showIf: { $0.choice("kind") == 2 }),
        ],
        note: "Fractions work in the value box: type 3 1/2 for three and a half. Gallons are US gallons.",
        compute: { v in
            guard let x = v.num("value"), x >= 0 else { return [] }
            switch v.choice("kind") {
            case 0:
                let inches = x * Formulas.lengthUnits[min(v.choice("lengthUnit"), Formulas.lengthUnits.count - 1)].inches
                return [row(L("Feet and inches"), FtIn.format(inches: inches))]
                    + Formulas.lengthUnits.map { row(L($0.name), Fmt.num(inches / $0.inches, 4)) }
            case 1:
                let sqFt = x * Formulas.areaUnits[min(v.choice("areaUnit"), Formulas.areaUnits.count - 1)].sqFt
                return Formulas.areaUnits.map { row(L($0.name), Fmt.num(sqFt / $0.sqFt, 4)) }
            default:
                let cuFt = x * Formulas.volumeUnits[min(v.choice("volumeUnit"), Formulas.volumeUnits.count - 1)].cuFt
                return Formulas.volumeUnits.map { row(L($0.name), Fmt.num(cuFt / $0.cuFt, 4)) }
            }
        })
}
