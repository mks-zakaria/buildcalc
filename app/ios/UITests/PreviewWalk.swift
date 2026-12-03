import XCTest

/// Drives the app at a person's pace for the App Store preview video. Not a correctness test:
/// tools/record_preview.sh records the simulator while this runs, and the "PREVIEW-MARK" lines
/// (wall-clock seconds) tell the video editor where each feature starts.
///   -only-testing:BuildCalcUITests/PreviewWalk/testPreview
final class PreviewWalk: XCTestCase {
    private var app: XCUIApplication!

    private func mark(_ name: String) {
        print(String(format: "PREVIEW-MARK %@ %.3f", name, Date().timeIntervalSince1970))
    }
    private func pause(_ s: Double) { usleep(useconds_t(s * 1_000_000)) }

    /// Taps the field (closing the keyboard first if it covers it) and types the value.
    private func slowType(_ text: String, into id: String) {
        let f = app.textFields[id]
        XCTAssertTrue(f.waitForExistence(timeout: 5), id)
        let kb = app.keyboards.firstMatch
        if kb.exists, f.frame.maxY > kb.frame.minY - 70, app.buttons["Done"].exists {
            app.buttons["Done"].tap(); pause(0.3)
        }
        f.tap(); pause(0.2)
        f.typeText(text); pause(0.3)
    }
    private func keys(_ ks: [String]) {
        for k in ks { app.buttons["key.\(k)"].tap(); pause(0.2) }
    }
    private func open(_ id: String) {
        let card = app.buttons["tool.\(id)"]
        XCTAssertTrue(card.waitForExistence(timeout: 5))
        for _ in 0..<4 where !(card.isHittable && card.frame.maxY < app.windows.firstMatch.frame.maxY - 140) {
            app.swipeUp(velocity: .slow)
        }
        card.tap()
        XCTAssertTrue(app.staticTexts["calc.primary"].waitForExistence(timeout: 5) ||
                      app.buttons["key.equals"].waitForExistence(timeout: 2))
    }
    private func back() {
        if app.buttons["Done"].exists { app.buttons["Done"].tap(); pause(0.2) }
        app.navigationBars.buttons.element(boundBy: 0).tap(); pause(0.5)
    }

    func testPreview() throws {
        continueAfterFailure = true
        app = XCUIApplication()
        app.launchArguments = ["-uitest", "-reset"]
        app.launch()
        XCTAssertTrue(app.buttons["tool.stairs"].waitForExistence(timeout: 8))
        pause(1.5)

        // 1. Stairs: total rise in, risers + stringer + 3D out
        open("stairs"); mark("stairs"); pause(0.6)
        slowType("9", into: "field.rise.ft")
        slowType("6", into: "field.rise.in")
        app.buttons["Done"].tap(); pause(2.8)
        app.swipeUp(velocity: .slow); pause(1.2)
        mark("out"); back()

        // 2. Concrete slab: yards and bags
        open("concrete"); mark("concrete"); pause(0.5)
        slowType("20", into: "field.length.ft")
        slowType("12", into: "field.width.ft")
        app.buttons["Done"].tap(); pause(2.6)
        mark("out"); back()

        // 3. Cut list: parts laid out on sheets
        open("cutlist"); mark("cutlist"); pause(0.5)
        slowType("30", into: "cut.part.0.length")
        slowType("20", into: "cut.part.0.width")
        app.buttons["Done"].tap(); pause(0.3)
        let add = app.buttons["cut.add"]
        for _ in 0..<3 where add.frame.maxY > app.windows.firstMatch.frame.maxY - 140 { app.swipeUp(velocity: .slow) }
        add.tap(); pause(0.3)
        slowType("72", into: "cut.part.1.length")
        slowType("16", into: "cut.part.1.width")
        app.buttons["Done"].tap(); pause(0.4)
        app.swipeUp(velocity: .slow); pause(2.4)
        mark("out"); back()

        // 4. Feet-inch-fraction keypad
        open("fraction"); mark("keypad"); pause(0.5)
        keys(["1", "2", "feet", "3", "space", "1", "slash", "2", "inches", "times", "1", "0", "feet", "6", "inches"])
        app.buttons["key.equals"].tap(); pause(2.6)
        mark("out"); back()

        mark("end"); pause(1.5)
    }
}
