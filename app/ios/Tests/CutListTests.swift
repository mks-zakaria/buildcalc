import XCTest
@testable import BuildCalc

final class CutListTests: XCTestCase {
    private func need(_ name: String, _ l: Double, _ w: Double, _ q: Int) -> CutList.Need {
        CutList.Need(name: name, length: l, width: w, qty: q)
    }

    /// Every part inside its sheet, and no two parts closer than one kerf.
    private func assertValid(_ plan: CutList.Plan, kerf: Double, file: StaticString = #filePath, line: UInt = #line) {
        for parts in plan.stock {
            for p in parts {
                XCTAssertGreaterThanOrEqual(p.x, -1e-9, file: file, line: line)
                XCTAssertGreaterThanOrEqual(p.y, -1e-9, file: file, line: line)
                XCTAssertLessThanOrEqual(p.x + p.length, plan.stockLength + 1e-9, file: file, line: line)
                XCTAssertLessThanOrEqual(p.y + p.width, plan.stockWidth + 1e-9, file: file, line: line)
            }
            for i in parts.indices {
                for j in parts.indices where j > i {
                    let a = parts[i], b = parts[j]
                    let apart = a.x + a.length + kerf <= b.x + 1e-9 || b.x + b.length + kerf <= a.x + 1e-9
                        || a.y + a.width + kerf <= b.y + 1e-9 || b.y + b.width + kerf <= a.y + 1e-9
                    XCTAssertTrue(apart, "\(a) overlaps \(b)", file: file, line: line)
                }
            }
        }
    }

    func testExactFitWithoutKerf() {
        // four 48 × 24 quarters fill one 96 × 48 sheet exactly
        let plan = CutList.sheets([need("A", 48, 24, 4)], stockL: 96, stockW: 48, kerf: 0, canRotate: true)
        XCTAssertEqual(plan.count, 1)
        XCTAssertEqual(plan.wastePercent, 0, accuracy: 1e-9)
        assertValid(plan, kerf: 0)
    }

    func testKerfIsLeftBetweenParts() {
        // with a 1/8" blade, two 48" pieces no longer come out of one 96" length
        let plan = CutList.sheets([need("A", 48, 48, 2)], stockL: 96, stockW: 48, kerf: 0.125, canRotate: true)
        XCTAssertEqual(plan.count, 2)
        assertValid(plan, kerf: 0.125)
        let fits = CutList.sheets([need("A", 47.9, 48, 2)], stockL: 96, stockW: 48, kerf: 0.125, canRotate: true)
        XCTAssertEqual(fits.count, 1)
        assertValid(fits, kerf: 0.125)
    }

    func testGrainLockAndTooBig() {
        // 30 × 60 fits a 96 × 48 sheet only turned; with the grain locked it is too big
        let turned = CutList.sheets([need("P", 30, 60, 1)], stockL: 96, stockW: 48, kerf: 0.125, canRotate: true)
        XCTAssertEqual(turned.count, 1)
        XCTAssertTrue(turned.stock[0][0].rotated)
        XCTAssertEqual(turned.stock[0][0].length, 60)
        let locked = CutList.sheets([need("P", 30, 60, 1)], stockL: 96, stockW: 48, kerf: 0.125, canRotate: false)
        XCTAssertEqual(locked.count, 0)
        XCTAssertEqual(locked.tooBig, ["P"])
    }

    func testRandomListsStayValid() {
        var rng = SystemRandomNumberGenerator.Seeded(seed: 42)
        for round in 0..<40 {
            let needs = (0..<Int.random(in: 1...8, using: &rng)).map { i in
                need("P\(i)", Double(Int.random(in: 4...90, using: &rng)), Double(Int.random(in: 3...46, using: &rng)),
                     Int.random(in: 1...4, using: &rng))
            }
            let rotate = round % 2 == 0
            let plan = CutList.sheets(needs, stockL: 96, stockW: 48, kerf: 0.125, canRotate: rotate)
            assertValid(plan, kerf: 0.125)
            let pieces = plan.stock.reduce(0) { $0 + $1.count } + plan.tooBig.count
            XCTAssertEqual(pieces, needs.reduce(0) { $0 + $1.qty })
            // never fewer sheets than the parts' area allows
            let area = needs.reduce(0.0) { $0 + $1.length * $1.width * Double($1.qty) }
            XCTAssertGreaterThanOrEqual(Double(plan.count), (area / (96 * 48)).rounded(.down))
        }
    }

    func testBoards() {
        // 96" boards, 1/8" kerf: 48 + 48 does not fit one board, 47.9 + 47.9 does
        XCTAssertEqual(CutList.boards([need("A", 48, 0, 2)], stockL: 96, boardWidth: 3.5, kerf: 0.125).count, 2)
        XCTAssertEqual(CutList.boards([need("A", 47.9, 0, 2)], stockL: 96, boardWidth: 3.5, kerf: 0.125).count, 1)
        // best fit: the 25" goes into the 26" left beside the 70", not beside the 60"
        let plan = CutList.boards([need("L", 60, 0, 1), need("M", 70, 0, 1), need("S", 25, 0, 1)], stockL: 96, boardWidth: 3.5, kerf: 0.125)
        XCTAssertEqual(plan.count, 2)
        XCTAssertEqual(plan.tooBig, [])
        let tooLong = CutList.boards([need("X", 100, 0, 1)], stockL: 96, boardWidth: 3.5, kerf: 0)
        XCTAssertEqual(tooLong.tooBig, ["X"])
        assertValid(plan, kerf: 0.125)
    }

    func testDemoCabinetNeedsTwoSheets() throws {
        // 6,454 sq in of parts on 4,608 sq in sheets: at least 2, and the packer should get 2
        let state = try XCTUnwrap(CutListState.decode(DebugDemo.cutList(metric: false)))
        let plan = try XCTUnwrap(state.plan(metric: false))
        XCTAssertEqual(plan.count, 2)
        XCTAssertEqual(plan.tooBig, [])
        assertValid(plan, kerf: 0.125)
        let rows = CutListScreen.rows(plan, state: state, metric: false)
        XCTAssertEqual(rows.first?.value, "2")
        XCTAssertEqual(rows.first { $0.isCost == true }?.value, Fmt.money(124))
    }

    func testStateRoundTripAndMetric() throws {
        var s = CutListState.fresh(metric: true)
        s.parts = [CutList.Part(name: "A", length: "1220", width: "610", qty: "4")]
        let back = try XCTUnwrap(CutListState.decode(s.json))
        XCTAssertEqual(back, s)
        // 2440 × 1220 mm with 3 mm kerf: four 1220 × 610 quarters need a second sheet
        let plan = try XCTUnwrap(back.plan(metric: true))
        XCTAssertEqual(plan.count, 2)
        XCTAssertEqual(plan.stockLength, 2440 / 25.4, accuracy: 1e-9)
    }

    func testNextName() {
        XCTAssertEqual(CutList.inchText(34.5), "34 1/2")
        XCTAssertEqual(CutList.inchText(17.4375), "17 7/16")
        XCTAssertEqual(CutList.inchText(0.125), "1/8")
        XCTAssertEqual(CutList.inchText(48), "48")
        XCTAssertEqual(CutListScreen.nextName([]), "A")
        let parts = ["A", "B"].map { CutList.Part(name: $0, length: "", width: "", qty: "1") }
        XCTAssertEqual(CutListScreen.nextName(parts), "C")
    }
}

extension SystemRandomNumberGenerator {
    /// A small fixed-seed generator so the random test is the same on every run.
    struct Seeded: RandomNumberGenerator {
        var state: UInt64
        init(seed: UInt64) { state = seed }
        mutating func next() -> UInt64 {
            state &+= 0x9E3779B97F4A7C15
            var z = state
            z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
            z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
            return z ^ (z >> 31)
        }
    }
}
