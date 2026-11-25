import Foundation

/// Every material formula in one place, pure and unit-tested (Tests/FormulaTests.swift).
/// Lengths come in as inches; results say their unit in the name.
enum Formulas {
    static let cubicFeetPerYard = 27.0

    static func withWaste(_ x: Double, _ wastePct: Double) -> Double { x * (1 + max(0, wastePct) / 100) }
    static func up(_ x: Double) -> Int { x <= 0 || !x.isFinite ? 0 : Int((x - 1e-9).rounded(.up)) }

    // MARK: concrete

    /// Yield of a pre-mixed bag in cubic feet (the figures printed on 40/60/80 lb bags).
    static let bagYield: [(pounds: Int, cubicFeet: Double)] = [(80, 0.60), (60, 0.45), (40, 0.30)]

    static func slabCubicFeet(lengthIn: Double, widthIn: Double, thicknessIn: Double, quantity: Double) -> Double {
        lengthIn * widthIn * thicknessIn / 1728 * quantity
    }

    static func columnCubicFeet(diameterIn: Double, heightIn: Double, quantity: Double) -> Double {
        Double.pi * pow(diameterIn / 2, 2) * heightIn / 1728 * quantity
    }

    static func bags(cubicFeet: Double, yield: Double) -> Int { up(cubicFeet / yield) }

    /// Ready-mix bags sold in metric countries and the litres of concrete each makes.
    static let metricBagYield: [(kg: Int, litres: Double)] = [(25, 12), (35, 17)]
    /// Mixing it yourself, per m³: cement, and roughly 0.4 m³ of sand and 0.8 m³ of gravel.
    static let cementKgPerM3 = 350.0
    static let sandM3PerM3 = 0.4
    static let gravelM3PerM3 = 0.8

    /// Solid steps: each step is a block as high as every riser below it plus its own.
    static func stepsCubicFeet(widthIn: Double, riseIn: Double, runIn: Double, steps: Double) -> Double {
        widthIn * runIn * riseIn * steps * (steps + 1) / 2 / 1728
    }

    // MARK: rebar

    struct Rebar: Equatable {
        let lengthwiseBars: Int       // bars running along the length
        let lengthwiseBarIn: Double
        let crosswiseBars: Int
        let crosswiseBarIn: Double
        var totalIn: Double { Double(lengthwiseBars) * lengthwiseBarIn + Double(crosswiseBars) * crosswiseBarIn }
    }

    /// A grid kept `clearanceIn` back from every edge, bars every `spacingIn` both ways.
    static func rebar(lengthIn: Double, widthIn: Double, spacingIn: Double, clearanceIn: Double) -> Rebar? {
        let l = lengthIn - 2 * clearanceIn, w = widthIn - 2 * clearanceIn
        guard l > 0, w > 0, spacingIn > 0 else { return nil }
        return Rebar(lengthwiseBars: Int((w / spacingIn + 1e-9).rounded(.down)) + 1, lengthwiseBarIn: l,
                     crosswiseBars: Int((l / spacingIn + 1e-9).rounded(.down)) + 1, crosswiseBarIn: w)
    }

    // MARK: block

    /// Nominal face of a block in square inches, mortar joint included.
    static let blockFaces: [(name: String, lengthIn: Double, heightIn: Double)] = [
        ("16 × 8 in", 16, 8), ("16 × 4 in", 16, 4), ("12 × 8 in", 12, 8), ("8 × 8 in", 8, 8),
    ]
    static let metricBlockFaces: [(name: String, lengthIn: Double, heightIn: Double)] = [
        ("50 × 20 cm", 50 / 2.54, 20 / 2.54), ("50 × 25 cm", 50 / 2.54, 25 / 2.54), ("40 × 20 cm", 40 / 2.54, 20 / 2.54),
    ]
    /// Rule of thumb for standard 8 × 8 × 16 block: one 80 lb bag of mortar mix lays about 13.
    static let blocksPerMortarBag = 13.0
    /// The same rule per area, for 20 cm metric block: about 3.4 kg of mortar per 50 × 20 block.
    static let mortarKgPerMetricBlock = 3.4

    // MARK: rafters

    struct Rafter: Equatable {
        let runIn: Double
        let riseIn: Double
        let lineLengthIn: Double      // ridge board face to outside of the wall
        let overhangIn: Double        // extra rafter beyond the wall, along the slope
        let angleDegrees: Double
        var totalIn: Double { lineLengthIn + overhangIn }
    }

    /// Common rafter for a gable roof: half the span less half the ridge board, at `pitch` in 12.
    static func rafter(spanIn: Double, pitch: Double, overhangIn: Double, ridgeIn: Double) -> Rafter? {
        let run = spanIn / 2 - ridgeIn / 2
        guard run > 0, pitch >= 0, overhangIn >= 0 else { return nil }
        let factor = pitchFactor(rise: pitch)
        return Rafter(runIn: run, riseIn: run * pitch / 12, lineLengthIn: run * factor,
                      overhangIn: overhangIn * factor, angleDegrees: atan2(pitch, 12) * 180 / .pi)
    }

    // MARK: gravel, mulch, soil

    /// Typical loose weight in tons per cubic yard. Real loads vary with moisture and grade.
    static let materials: [(name: String, tonsPerYard: Double)] = [
        ("Gravel", 1.4), ("Sand", 1.35), ("Topsoil", 1.1), ("Mulch", 0.4), ("Asphalt", 1.96),
    ]

    static func rectAreaSqFt(lengthIn: Double, widthIn: Double) -> Double { lengthIn * widthIn / 144 }
    static func circleAreaSqFt(diameterIn: Double) -> Double { Double.pi * pow(diameterIn / 2, 2) / 144 }
    static func fillCubicFeet(areaSqFt: Double, depthIn: Double) -> Double { areaSqFt * depthIn / 12 }

    // MARK: unit conversion (exact definitions)

    static let lengthUnits: [(name: String, inches: Double)] = [
        ("ft", 12), ("in", 1), ("yd", 36), ("m", 1 / 0.0254), ("cm", 1 / 2.54), ("mm", 1 / 25.4),
    ]
    static let areaUnits: [(name: String, sqFt: Double)] = [
        ("sq ft", 1), ("sq in", 1.0 / 144), ("sq yd", 9), ("sq m", 1 / 0.09290304), ("acres", 43560),
    ]
    static let volumeUnits: [(name: String, cuFt: Double)] = [
        ("cu ft", 1), ("cu yd", 27), ("cu in", 1.0 / 1728), ("cu m", 1 / 0.028316846592),
        ("gallons", 231.0 / 1728), ("liters", 1 / 28.316846592),
    ]

    // MARK: walls (drywall, paint)

    static let doorSqFt = 21.0      // 3' × 7'
    static let windowSqFt = 15.0    // 3' × 5'

    static func wallAreaSqFt(lengthIn: Double, heightIn: Double, doors: Double, windows: Double) -> Double {
        max(0, lengthIn * heightIn / 144 - doors * doorSqFt - windows * windowSqFt)
    }

    static let sheetSqFt = [32.0, 40.0, 48.0]                 // 4×8, 4×10, 4×12
    static let metricSheetSqFt = [3.0, 3.12, 3.6].map { $0 / Metric.m2PerSqFt }   // 1.2 × 2.5, 2.6, 3.0 m
    // Rules of thumb per 1,000 sq ft of board: about 1 screw per sq ft, 370 ft of tape,
    // 9.4 gal of ready-mixed joint compound.
    static func drywallScrews(areaSqFt: Double) -> Int { up(areaSqFt) }
    static func drywallTapeFeet(areaSqFt: Double) -> Double { areaSqFt * 0.37 }
    static func jointCompoundGallons(areaSqFt: Double) -> Double { areaSqFt * 0.0094 }

    static func paintGallons(areaSqFt: Double, coats: Double, coveragePerGallon: Double) -> Double {
        coveragePerGallon > 0 ? areaSqFt * coats / coveragePerGallon : 0
    }

    // MARK: roofing

    /// Roof surface per unit of footprint for a pitch of `rise` in 12.
    static func pitchFactor(rise: Double) -> Double { (1 + pow(rise / 12, 2)).squareRoot() }
    static let squareSqFt = 100.0
    static let bundlesPerSquare = 3.0

    // MARK: tile, lumber, framing

    static func tileCount(areaSqFt: Double, tileLengthIn: Double, tileWidthIn: Double) -> Int {
        tileLengthIn > 0 && tileWidthIn > 0 ? up(areaSqFt * 144 / (tileLengthIn * tileWidthIn)) : 0
    }

    static func boardFeet(thicknessIn: Double, widthIn: Double, lengthIn: Double, quantity: Double) -> Double {
        thicknessIn * widthIn * (lengthIn / 12) / 12 * quantity
    }

    /// Studs for a straight wall: one per spacing plus the end stud.
    static func studCount(wallLengthIn: Double, spacingIn: Double) -> Int {
        spacingIn > 0 && wallLengthIn > 0 ? up(wallLengthIn / spacingIn) + 1 : 0
    }

    // MARK: stairs

    struct Stairs: Equatable {
        let risers: Int
        let riserHeightIn: Double
        let treads: Int
        let treadIn: Double
        let totalRunIn: Double
        let stringerIn: Double

        /// Pitch of the flight, in degrees from the floor.
        var angleDeg: Double { atan2(riserHeightIn, treadIn) * 180 / .pi }
        /// The stride rule: two risers plus one tread (comfortable at 24–25 in, 60–64 cm).
        var strideIn: Double { 2 * riserHeightIn + treadIn }
    }

    /// Stringers under a stair `widthIn` wide, no more than `maxSpacingIn` apart (16 in, or
    /// 40 cm in metric), and never fewer than two.
    static func stringers(widthIn: Double, maxSpacingIn: Double) -> Int {
        guard widthIn > 0, maxSpacingIn > 0 else { return 2 }
        return max(2, up(widthIn / maxSpacingIn) + 1)
    }

    /// Stock lengths sold for stringer boards: even feet from 8 to 20 ft, or 2.4 to 6 m.
    static let usBoardFeet: [Double] = [8, 10, 12, 14, 16, 18, 20]
    static let metricBoardMetres: [Double] = [2.4, 3.0, 3.6, 4.2, 4.8, 5.4, 6.0]

    /// The shortest stock board, in inches, that holds a stringer `stringerIn` long plus one
    /// tread for the level and plumb cuts at the ends; nil when no stock length is long enough.
    static func stringerBoard(stringerIn: Double, treadIn: Double, metric: Bool) -> Double? {
        let need = stringerIn + treadIn
        let stock = metric ? metricBoardMetres.map { $0 / Metric.mPerIn } : usBoardFeet.map { $0 * 12 }
        return stock.first { $0 >= need - 1e-6 }
    }

    /// US building code (IRC R311.7.5): risers at most 7¾ in, treads at least 10 in.
    static let ircMaxRiserIn = 7.75
    static let ircMinTreadIn = 10.0

    /// Fewest risers that keep each riser at or under `maxRiserIn`.
    static func stairs(totalRiseIn: Double, maxRiserIn: Double, treadDepthIn: Double) -> Stairs? {
        guard totalRiseIn > 0, maxRiserIn > 0, treadDepthIn > 0 else { return nil }
        let risers = max(1, up(totalRiseIn / maxRiserIn))
        let treads = risers - 1
        let run = Double(treads) * treadDepthIn
        return Stairs(risers: risers, riserHeightIn: totalRiseIn / Double(risers), treads: treads,
                      treadIn: treadDepthIn, totalRunIn: run, stringerIn: (totalRiseIn * totalRiseIn + run * run).squareRoot())
    }
}
