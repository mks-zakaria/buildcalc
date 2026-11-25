import XCTest
@testable import BuildCalc

final class FormulaTests: XCTestCase {

    // MARK: text ↔ numbers

    func testMixedNumbers() {
        XCTAssertEqual(MixedNumber.parse("3"), 3)
        XCTAssertEqual(MixedNumber.parse("3.5"), 3.5)
        XCTAssertEqual(MixedNumber.parse("1/2"), 0.5)
        XCTAssertEqual(MixedNumber.parse("3 1/2"), 3.5)
        XCTAssertEqual(MixedNumber.parse("3-1/2"), 3.5)
        XCTAssertEqual(MixedNumber.parse("7 3/4"), 7.75)
        XCTAssertNil(MixedNumber.parse(""))
        XCTAssertNil(MixedNumber.parse("1/0"))
        XCTAssertNil(MixedNumber.parse("abc"))
        XCTAssertNil(MixedNumber.parse("3 4"))
        XCTAssertNil(MixedNumber.parse("-3"))
    }

    func testFeetInchFormatting() {
        XCTAssertEqual(FtIn.format(inches: 147.5), "12' 3-1/2\"")
        XCTAssertEqual(FtIn.format(inches: 96), "8' 0\"")
        XCTAssertEqual(FtIn.format(inches: 0.875), "7/8\"")
        XCTAssertEqual(FtIn.format(inches: 7.2), "7-3/16\"")
        XCTAssertEqual(FtIn.format(inches: 11.99), "1' 0\"")          // rounds up across the foot
        XCTAssertEqual(FtIn.format(inches: 0), "0\"")
    }

    func testExpressions() {
        XCTAssertEqual(Expression.evaluate("12' 3 1/2\" + 4' 7/8\"")?.display, "16' 4-3/8\"")
        XCTAssertEqual(Expression.evaluate("8' − 3 1/2\"")?.display, "7' 8-1/2\"")
        XCTAssertEqual(Expression.evaluate("10' ÷ 4")?.display, "2' 6\"")
        XCTAssertEqual(Expression.evaluate("2 + 3 × 4")?.display, "14")
        XCTAssertEqual(Expression.evaluate("12' × 10'")?.display, "120 sq ft")
        XCTAssertEqual(Expression.evaluate("10' × 10' × 4\"")?.display, "33.33 cu ft")
        XCTAssertEqual(Expression.evaluate("10' ÷ 16\"")?.display, "7.5")
        XCTAssertEqual(Expression.evaluate("12' 3\"")?.value, 147)
        XCTAssertNil(Expression.evaluate("12' + 3"))                  // feet plus a bare number
        XCTAssertNil(Expression.evaluate("12' +"))
        XCTAssertNil(Expression.evaluate("5 ÷ 0"))
        XCTAssertNil(Expression.evaluate(""))
    }

    // MARK: materials

    func testConcrete() {
        // 10' × 10' × 4" slab = 33.33 cu ft = 1.23 cu yd
        let cf = Formulas.slabCubicFeet(lengthIn: 120, widthIn: 120, thicknessIn: 4, quantity: 1)
        XCTAssertEqual(cf, 33.333, accuracy: 0.001)
        XCTAssertEqual(cf / Formulas.cubicFeetPerYard, 1.2346, accuracy: 0.0001)
        XCTAssertEqual(Formulas.bags(cubicFeet: cf, yield: 0.60), 56)
        XCTAssertEqual(Formulas.bags(cubicFeet: 0.60, yield: 0.60), 1)   // exactly one bag stays one bag
        // 12" × 4' column = π × 0.5² × 4 = 3.1416 cu ft
        XCTAssertEqual(Formulas.columnCubicFeet(diameterIn: 12, heightIn: 48, quantity: 1), 3.1416, accuracy: 0.0001)
        XCTAssertEqual(Formulas.withWaste(100, 10), 110, accuracy: 1e-9)
    }

    func testFill() {
        // 10' × 20' at 3" deep = 50 cu ft = 1.85 cu yd
        let area = Formulas.rectAreaSqFt(lengthIn: 120, widthIn: 240)
        XCTAssertEqual(area, 200)
        XCTAssertEqual(Formulas.fillCubicFeet(areaSqFt: area, depthIn: 3), 50)
        XCTAssertEqual(Formulas.circleAreaSqFt(diameterIn: 120), 78.54, accuracy: 0.01)
    }

    func testWallsAndPaint() {
        // 48' of wall at 8' = 384 sq ft, minus one door and two windows = 333
        let area = Formulas.wallAreaSqFt(lengthIn: 576, heightIn: 96, doors: 1, windows: 2)
        XCTAssertEqual(area, 333)
        XCTAssertEqual(Formulas.paintGallons(areaSqFt: 350, coats: 2, coveragePerGallon: 350), 2)
        XCTAssertEqual(Formulas.wallAreaSqFt(lengthIn: 12, heightIn: 12, doors: 5, windows: 0), 0)   // never negative
    }

    func testRoofing() {
        XCTAssertEqual(Formulas.pitchFactor(rise: 0), 1)
        XCTAssertEqual(Formulas.pitchFactor(rise: 6), 1.1180, accuracy: 0.0001)
        XCTAssertEqual(Formulas.pitchFactor(rise: 12), 1.4142, accuracy: 0.0001)
    }

    func testTileLumberFraming() {
        XCTAssertEqual(Formulas.tileCount(areaSqFt: 100, tileLengthIn: 12, tileWidthIn: 12), 100)
        XCTAssertEqual(Formulas.tileCount(areaSqFt: 100, tileLengthIn: 12, tileWidthIn: 24), 50)
        XCTAssertEqual(Formulas.boardFeet(thicknessIn: 2, widthIn: 4, lengthIn: 96, quantity: 1), 5.3333, accuracy: 0.0001)
        XCTAssertEqual(Formulas.boardFeet(thicknessIn: 1, widthIn: 12, lengthIn: 12, quantity: 10), 10)
        XCTAssertEqual(Formulas.studCount(wallLengthIn: 144, spacingIn: 16), 10)    // 12' wall, 16" o.c.
        XCTAssertEqual(Formulas.studCount(wallLengthIn: 144, spacingIn: 24), 7)
    }

    func testStairs() {
        // 9' rise, 7-3/4" max: 108 / 7.75 = 13.9 → 14 risers of 7.714"
        let s = Formulas.stairs(totalRiseIn: 108, maxRiserIn: 7.75, treadDepthIn: 10)
        XCTAssertEqual(s?.risers, 14)
        XCTAssertEqual(s?.treads, 13)
        XCTAssertEqual(s?.riserHeightIn ?? 0, 7.7143, accuracy: 0.0001)
        XCTAssertEqual(s?.totalRunIn, 130)
        XCTAssertEqual(s?.stringerIn ?? 0, 169.0, accuracy: 0.1)
        XCTAssertNil(Formulas.stairs(totalRiseIn: 0, maxRiserIn: 7.75, treadDepthIn: 10))
        XCTAssertEqual(s?.angleDeg ?? 0, 37.65, accuracy: 0.01)
        XCTAssertEqual(s?.strideIn ?? 0, 25.43, accuracy: 0.01)
    }

    func testStairExtras() {
        // 36" wide at 16" max spacing: 3 gaps → 4 stringers; narrow stairs still get 2
        XCTAssertEqual(Formulas.stringers(widthIn: 36, maxSpacingIn: 16), 4)
        XCTAssertEqual(Formulas.stringers(widthIn: 32, maxSpacingIn: 16), 3)
        XCTAssertEqual(Formulas.stringers(widthIn: 10, maxSpacingIn: 16), 2)
        // 169" stringer + 10" tread = 179" → the 16' board (192"); nothing past 20'
        XCTAssertEqual(Formulas.stringerBoard(stringerIn: 169, treadIn: 10, metric: false), 192)
        XCTAssertNil(Formulas.stringerBoard(stringerIn: 250, treadIn: 10, metric: false))

        // 9' 1 1/2" rise with the defaults: 15 risers of 7.3", run 140", stringer 177.7" + 10" → 16'
        let c = Catalog.stairs
        let rows = c.compute(Values(raw: c.defaults.merging(["rise.ft": "9", "rise.in": "1 1/2"]) { $1 }))
        let r = Dictionary(uniqueKeysWithValues: rows.map { ($0.label, $0.value) })
        XCTAssertEqual(rows.first?.label, "Risers")
        XCTAssertEqual(r["Risers"], "15")
        XCTAssertEqual(r["Stringer boards"], "4 × 16 ft 2×12")
        XCTAssertEqual(rows.first { $0.isBuy == true }?.label, "Stringer boards")
        XCTAssertEqual(r["Stair angle"], "36.1°")
        XCTAssertEqual(r["Step comfort (2 risers + tread)"], "24.6 in · comfortable")
        XCTAssertEqual(r["IRC code check"], "passes")

        // An 8" riser limit with a 9" tread breaks both IRC rules
        let steep = c.compute(Values(raw: c.defaults.merging(["rise.ft": "8", "maxRiser": "8", "tread": "9"]) { $1 }))
        let check = steep.first { $0.label == "IRC code check" }?.value ?? ""
        XCTAssertTrue(check.contains("7¾") && check.contains("10 in"), check)
    }

    // MARK: whole calculators, as the screen calls them

    func testConcreteCalculator() {
        var raw = Catalog.concrete.defaults
        XCTAssertTrue(Catalog.concrete.compute(Values(raw: raw)).isEmpty)       // nothing entered yet
        raw["length.ft"] = "10"; raw["width.ft"] = "10"
        let rows = Catalog.concrete.compute(Values(raw: raw))
        XCTAssertEqual(rows.first, ResultRow(label: "Cubic yards", value: "1.36"))   // 1.2346 + 10%
        XCTAssertEqual(rows.first { $0.label == "80 lb bags" }?.value, "62")         // 36.67 / 0.6
        raw["price"] = "150"
        XCTAssertEqual(Catalog.concrete.compute(Values(raw: raw)).last, ResultRow(label: "Cost", value: "$203.70", isCost: true))
    }

    func testEveryCalculatorHandlesEmptyAndJunkInput() {
        for calc in Catalog.all {
            XCTAssertTrue(calc.compute(Values(raw: [:])).isEmpty, calc.id)
            var junk: [String: String] = [:]
            for f in calc.fields { junk[f.id] = "abc"; junk[f.id + ".ft"] = "//"; junk[f.id + ".in"] = "1/0" }
            XCTAssertTrue(calc.compute(Values(raw: junk)).isEmpty, calc.id)
        }
    }

    func test3DModels() {
        // every calculator draws something from its example inputs, and nothing from an empty form
        for calc in Catalog.all {
            XCTAssertTrue(Model3D.parts(for: calc.id, Values(raw: [:])).isEmpty, calc.id)
            let demo = calc.defaults.merging(DebugDemo.inputs[calc.id] ?? [:]) { $1 }
            XCTAssertFalse(calc.compute(Values(raw: demo)).isEmpty, calc.id)
            let parts = Model3D.parts(for: calc.id, Values(raw: demo))
            if calc.id == "convert" { continue }            // nothing to draw
            XCTAssertFalse(parts.isEmpty, calc.id)
            XCTAssertTrue(parts.allSatisfy { $0.size.x > 0 && $0.size.y > 0 && $0.size.z > 0 }, calc.id)
        }
        // 9' 1-1/2" rise = 15 risers: 14 steps plus the landing, the top step one riser below it
        let stairs = Model3D.stairs(Values(raw: ["rise.ft": "9", "rise.in": "1 1/2", "maxRiser": "7 3/4", "tread": "10"]))
        XCTAssertEqual(stairs.count, 15)
        XCTAssertEqual(stairs.last?.size.y ?? 0, 109.5, accuracy: 0.01)
        XCTAssertEqual(stairs[13].size.y, 102.2, accuracy: 0.01)
        // 24' wall at 16" o.c.: 3 plates + 19 studs, the last one flush with the end
        let wall = Model3D.framing(Values(raw: ["length.ft": "24"]))
        XCTAssertEqual(wall.count, 22)
        XCTAssertEqual(wall.last?.center.x ?? 0, 144 - 0.75, accuracy: 0.01)
        // a 12/12 roof slopes at 45°
        let roof = Model3D.roof(Values(raw: ["length.ft": "40", "width.ft": "30", "pitch": "12"]))
        XCTAssertEqual(roof[1].tilt, .pi / 4, accuracy: 0.0001)
    }

    func testNewFormulas() {
        // 24' span, 6/12, 1-1/2" ridge, 12" overhang: run 143.25", line 160.16", overhang 13.42"
        let r = Formulas.rafter(spanIn: 288, pitch: 6, overhangIn: 12, ridgeIn: 1.5)
        XCTAssertEqual(r?.runIn ?? 0, 143.25, accuracy: 1e-9)
        XCTAssertEqual(r?.riseIn ?? 0, 71.625, accuracy: 1e-9)
        XCTAssertEqual(r?.lineLengthIn ?? 0, 160.158, accuracy: 0.001)
        XCTAssertEqual(r?.totalIn ?? 0, 173.575, accuracy: 0.001)
        XCTAssertEqual(r?.angleDegrees ?? 0, 26.565, accuracy: 0.001)
        XCTAssertEqual(Formulas.rafter(spanIn: 240, pitch: 12, overhangIn: 0, ridgeIn: 0)?.totalIn ?? 0, 169.706, accuracy: 0.001)
        XCTAssertNil(Formulas.rafter(spanIn: 1, pitch: 6, overhangIn: 0, ridgeIn: 2))

        // 20' × 10' slab, 18" grid, 3" clear: 7 bars of 19' 6" and 14 bars of 9' 6" = 269.5 ft
        let bars = Formulas.rebar(lengthIn: 240, widthIn: 120, spacingIn: 18, clearanceIn: 3)
        XCTAssertEqual(bars, Formulas.Rebar(lengthwiseBars: 7, lengthwiseBarIn: 234, crosswiseBars: 14, crosswiseBarIn: 114))
        XCTAssertEqual((bars?.totalIn ?? 0) / 12, 269.5, accuracy: 1e-9)
        XCTAssertNil(Formulas.rebar(lengthIn: 5, widthIn: 120, spacingIn: 18, clearanceIn: 3))

        // 3 steps, 4' wide, 7" rise, 11" run: 48 × 11 × 7 × (1+2+3) = 22,176 cu in = 12.83 cu ft
        XCTAssertEqual(Formulas.stepsCubicFeet(widthIn: 48, riseIn: 7, runIn: 11, steps: 3), 12.8333, accuracy: 0.0001)

        // unit definitions
        XCTAssertEqual(Formulas.lengthUnits.first { $0.name == "m" }!.inches, 39.3701, accuracy: 0.0001)
        XCTAssertEqual(Formulas.volumeUnits.first { $0.name == "gallons" }!.cuFt * 7.48052, 1, accuracy: 0.0001)
        XCTAssertEqual(Formulas.areaUnits.first { $0.name == "sq m" }!.sqFt, 10.7639, accuracy: 0.0001)
    }

    func testNewCalculators() {
        func rows(_ c: Calculator, _ extra: [String: String]) -> [String: String] {
            Dictionary(uniqueKeysWithValues: c.compute(Values(raw: c.defaults.merging(extra) { $1 })).map { ($0.label, $0.value) })
        }
        // 40' × 6' of 16 × 8 block: 34,560 / 128 = 270, +5% = 284 blocks, 9 courses, 22 bags
        let block = rows(Catalog.block, ["length.ft": "40", "height.ft": "6"])
        XCTAssertEqual(block["Blocks"], "284")
        XCTAssertEqual(block["Courses"], "9")
        XCTAssertEqual(block["Mortar, 80 lb bags (approx.)"], "22")
        XCTAssertNil(rows(Catalog.block, ["length.ft": "40", "height.ft": "6", "size": "1"])["Mortar, 80 lb bags (approx.)"])

        let rebar = rows(Catalog.rebar, ["length.ft": "20", "width.ft": "10"])
        XCTAssertEqual(rebar["Total rebar"], "269.5 ft")
        XCTAssertEqual(rebar["Bars lengthwise"], "7 × 19' 6\"")
        XCTAssertEqual(rebar["20 ft sticks"], "14")

        let rafters = rows(Catalog.rafters, ["span.ft": "24"])
        XCTAssertEqual(rafters["Rafter length"], "14' 5-9/16\"")
        XCTAssertEqual(rafters["Roof angle (plumb cut)"], "26.6°")
        XCTAssertEqual(rafters["Level (seat) cut"], "63.4°")

        // round slab 10' across, 4" thick: π × 25 × 0.333 = 26.18 cu ft, +10% = 1.07 cu yd
        XCTAssertEqual(rows(Catalog.concrete, ["shape": "2", "slabDiameter.ft": "10"])["Cubic yards"], "1.07")
        // steps: 12.83 cu ft + 10% = 14.1 cu ft
        XCTAssertEqual(rows(Catalog.concrete, ["shape": "3", "stepWidth.ft": "4", "steps": "3"])["Cubic feet"], "14.1")
        // asphalt, 20' × 10' × 3": 1.85 cu yd + 10% = 2.04 cu yd × 1.96 = 3.99 tons
        XCTAssertEqual(rows(Catalog.gravel, ["material": "4", "length.ft": "20", "width.ft": "10"])["Tons (approx.)"], "3.99")

        let length = rows(Catalog.convert, ["value": "12 1/2"])
        XCTAssertEqual(length["Feet and inches"], "12' 6\"")
        XCTAssertEqual(length["m"], "3.81")
        XCTAssertEqual(rows(Catalog.convert, ["kind": "2", "value": "1", "volumeUnit": "1"])["cu ft"], "27")
        XCTAssertEqual(rows(Catalog.convert, ["kind": "1", "value": "1", "areaUnit": "4"])["sq ft"], "43,560")
    }

    func testFractionPrecisionSetting() {
        XCTAssertEqual(FtIn.format(inches: 7.2, denom: 8), "7-1/4\"")
        XCTAssertEqual(FtIn.format(inches: 7.2, denom: 32), "7-3/16\"")
        XCTAssertEqual(FtIn.format(inches: 7.22, denom: 32), "7-7/32\"")
        UserDefaults.standard.set(32, forKey: FtIn.precisionKey)
        XCTAssertEqual(FtIn.format(inches: 7.22), "7-7/32\"")
        UserDefaults.standard.set(5, forKey: FtIn.precisionKey)         // junk falls back to 1/16
        XCTAssertEqual(FtIn.precision, 16)
        UserDefaults.standard.removeObject(forKey: FtIn.precisionKey)
        XCTAssertEqual(FtIn.format(inches: 7.22), "7-1/4\"")
    }

    /// Every unit-bearing default has a metric default, so metric forms never start with a US number.
    func testMetricDefaultsExist() {
        for calc in Catalog.all {
            for f in calc.fields where !f.def.isEmpty {
                var needsMetric = false
                switch f.kind {
                case .feetInches, .inches, .money: needsMetric = true
                case .number(_, let metricUnit): needsMetric = metricUnit != nil
                default: break
                }
                if needsMetric { XCTAssertNotNil(f.mdef, "\(calc.id).\(f.id)") }
            }
            // a US default for a long measurement goes into its feet box
            for f in calc.fields where f.kind == .feetInches && !f.def.isEmpty {
                XCTAssertEqual(calc.defaults(metric: false)[f.id + ".ft"], f.def, "\(calc.id).\(f.id)")
                XCTAssertEqual(calc.defaults(metric: true)[f.id], f.mdef, "\(calc.id).\(f.id)")
            }
        }
    }

    func testMetricCalculators() {
        func rows(_ c: Calculator, _ extra: [String: String]) -> [String: String] {
            let raw = c.defaults(metric: true).merging(extra) { $1 }
            return Dictionary(uniqueKeysWithValues: c.compute(Values(raw: raw, metric: true)).map { ($0.label, $0.value) })
        }
        // 3.6 × 3 m slab, 10 cm: 1.08 m³ + 10% = 1.19 m³; cement at 350 kg/m³ = 16.6 → 17 bags of 25 kg
        let c = rows(Catalog.concrete, ["length": "3.6", "width": "3"])
        XCTAssertEqual(c["Cubic metres"], "1.19")
        XCTAssertEqual(c["Cement, 25 kg bags (mix it yourself)"], "17")
        XCTAssertEqual(c["Sand (approx.)"], "0.48 m³")
        XCTAssertEqual(rows(Catalog.concrete, ["length": "3,6", "width": "3"])["Cubic metres"], "1.19")   // decimal comma
        XCTAssertEqual(rows(Catalog.concrete, ["length": "٣٫٦", "width": "٣"])["Cubic metres"], "1.19")  // Arabic digits

        // 10 × 4 m of gravel, 5 cm: 2 m³ + 10% = 2.2 m³ at 1.66 t/m³ = 3.65 t
        let g = rows(Catalog.gravel, ["length": "10", "width": "4"])
        XCTAssertEqual(g["Cubic metres"], "2.2")
        XCTAssertEqual(g["Tonnes (approx.)"], "3.65")
        XCTAssertEqual(g["Area"], "40 m²")

        // 2.8 m rise, 18 cm max, 27 cm tread: 16 risers of 17.5 cm, 15 treads, 4.05 m run, 2R + T = 62 cm
        let s = rows(Catalog.stairs, ["rise": "2.8"])
        XCTAssertEqual(s["Risers"], "16")
        XCTAssertEqual(s["Riser height"], "17.5 cm")
        XCTAssertEqual(s["Treads"], "15")
        XCTAssertEqual(s["Total run"], "4.05 m")
        XCTAssertEqual(s["Step comfort (2 risers + tread)"], "62 cm · comfortable")
        // stringer 4.92 m + one 27 cm tread = 5.19 m → 5.4 m boards; 90 cm wide at 40 cm max → 4
        XCTAssertEqual(s["Stringer boards"], "4 × 5.4 m")
        XCTAssertEqual(s["Stair angle"], "32.9°")
        XCTAssertEqual(s["Layout marks (rise × going)"], "17.5 cm × 27 cm")
        XCTAssertEqual(s["Cut stringer bottom by"], "3 cm")
        XCTAssertNil(s["IRC code check"])

        // 45° is 12 in 12
        XCTAssertEqual(Values(raw: ["p": "45"], metric: true).pitch("p") ?? 0, 12, accuracy: 1e-9)
        XCTAssertNil(Values(raw: ["p": "85"], metric: true).pitch("p"))

        // 45 × 145 mm, 4.2 m, 24 pieces = 0.658 m³, 100.8 m
        let t = rows(Catalog.lumber, ["thickness": "45", "width": "145", "length": "4.2", "quantity": "24"])
        XCTAssertEqual(t["Cubic metres"], "0.658")
        XCTAssertEqual(t["Linear metres"], "100.8 m")

        // 16 m × 2.5 m less 2 doors and 2 windows = 33.31 m²; 2 coats at 10 m²/L = 6.7 L
        let p = rows(Catalog.paint, ["length": "16", "doors": "2", "windows": "2"])
        XCTAssertEqual(p["Litres needed"], "6.7 L")
        XCTAssertEqual(p["2.5 L cans"], "3")

        // 12 × 2 m of 50 × 20 block = 240 + 5% = 252 blocks; mortar 252 × 3.4 kg = 857 kg = 35 bags of 25 kg
        let b = rows(Catalog.block, ["length": "12", "height": "2"])
        XCTAssertEqual(b["Blocks"], "252")
        XCTAssertEqual(b["Courses"], "10")
        XCTAssertEqual(b["Mortar, 25 kg bags (approx.)"], "35")

        // studs at 60 cm on a 6 m wall: 600 / 60 = 10 spaces + 1 = 11
        XCTAssertEqual(rows(Catalog.framing, ["length": "6", "spacing": "1"])["Studs"], "11")
        // rebar 6 × 3 m at 20 cm, 5 cm clear: 15 bars of 5.9 m and 30 bars of 2.9 m = 175.5 m → 30 bars of 6 m
        let r = rows(Catalog.rebar, ["length": "6", "width": "3"])
        XCTAssertEqual(r["Total rebar"], "175.5 m")
        XCTAssertEqual(r["6 m bars to buy"], "30")
        XCTAssertEqual(r["Bars lengthwise"], "15 × 5.9 m")
        // price in the chosen currency; the cost row is marked for the card
        let cost = Catalog.concrete.compute(Values(raw: Catalog.concrete.defaults(metric: true).merging(["length": "3.6", "width": "3", "price": "100"]) { $1 }, metric: true)).last
        XCTAssertEqual(cost?.isCost, true)
    }

    /// The language picked in Settings wins over the phone's, numbers follow it, and every
    /// shipped language has the main labels.
    func testLanguageSetting() {
        defer { UserDefaults.standard.removeObject(forKey: Prefs.languageKey) }
        UserDefaults.standard.set("fr", forKey: Prefs.languageKey)
        XCTAssertEqual(L("Save"), "Enregistrer")
        XCTAssertEqual(Fmt.num(2.85, 2), "2,85")
        XCTAssertEqual(LF("%ld kg bags of ready-mix", 25).contains("25"), true)
        UserDefaults.standard.set("ar", forKey: Prefs.languageKey)
        XCTAssertTrue(Prefs.isRTL)
        XCTAssertEqual(Fmt.num(4.05, 2), "4.05")                       // Western digits in Arabic
        for lang in AppLanguage.allCases where lang != .system && lang != .en {
            UserDefaults.standard.set(lang.rawValue, forKey: Prefs.languageKey)
            for key in ["Save", "Share", "Concrete", "Settings", "Cubic metres", "Estimated cost"] {
                XCTAssertNotEqual(L(key), key, "\(lang.rawValue): \(key)")
            }
        }
        UserDefaults.standard.set("en", forKey: Prefs.languageKey)
        XCTAssertEqual(L("Save"), "Save")
    }

    func testRoofingCalculator() {
        var raw = Catalog.roofing.defaults
        raw["length.ft"] = "40"; raw["width.ft"] = "30"
        let rows = Catalog.roofing.compute(Values(raw: raw))
        // 1,200 × 1.118 = 1,341.6 sq ft; +10% = 1,475.8 → 14.8 squares, 45 bundles, 4 rolls
        XCTAssertEqual(rows.map(\.value), ["14.8", "45", "4", "1,342 sq ft", "1.118"])
    }
}
