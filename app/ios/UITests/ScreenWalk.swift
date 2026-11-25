import XCTest

/// Walks every screen and attaches a picture of each to the test result, so layout can be
/// checked by eye on any device (tools/shots.sh exports them as PNG files).
final class ScreenWalk: XCTestCase {
    private var app: XCUIApplication!

    private func snap(_ name: String) {
        usleep(600_000)
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shot.name = name; shot.lifetime = .keepAlways
        add(shot)
    }

    private func launch(_ args: [String]) {
        app = XCUIApplication()
        app.launchArguments = ["-uitest"] + args
        app.launch()
    }

    func testWalk() throws {
        continueAfterFailure = true
        launch(["-reset"])
        snap("01-home")
        app.swipeUp(); snap("02-home-bottom")

        let tools = ["concrete", "gravel", "block", "rebar", "drywall", "roofing", "rafters", "framing", "stairs", "cutlist", "lumber", "tile", "paint", "convert"]
        for (i, id) in tools.enumerated() {
            launch(["-screen", id, "-demo"])
            XCTAssertTrue(app.staticTexts["calc.primary"].waitForExistence(timeout: 8))
            snap("\(10 + i)-\(id)")
        }

        // keyboard up: feet box, then an inches box (fraction bar), then the last field
        launch(["-screen", "concrete"])
        app.textFields["field.length.ft"].tap(); app.textFields["field.length.ft"].typeText("24"); snap("30-keyboard-feet")
        app.textFields["field.length.in"].tap(); app.textFields["field.length.in"].typeText("6"); snap("31-keyboard-inches")
        app.buttons["frac.3/4"].tap()
        snap("32-fraction-chip")
        app.textFields["field.price"].tap(); snap("33-keyboard-last-field")

        launch(["-screen", "concrete"])
        app.buttons["field.shape"].tap(); snap("34-picker")

        launch(["-screen", "fraction"])
        snap("40-fraction-empty")
        for key in ["1", "2", "feet", "3", "space", "1", "slash", "2", "inches", "times", "1", "0", "feet", "6", "inches"] {
            app.buttons["key.\(key)"].tap()
        }
        snap("41-fraction-area")
        app.buttons["key.equals"].tap(); snap("42-fraction-equals")
        for key in ["clear", "8", "feet", "minus", "3", "space", "1", "slash", "2", "inches", "equals", "plus", "1", "feet", "equals"] {
            app.buttons["key.\(key)"].tap()
        }
        snap("43-fraction-tape")

        launch(["-screen", "stairs", "-demo"])
        app.buttons["calc.save"].tap(); snap("50-saved")
        launch(["-screen", "history"]); snap("51-history")
        launch(["-screen", "about"]); snap("52-about")
    }

    /// Saves a result card for several calculators (kept in the app's cards folder), so the
    /// card design can be checked by eye.
    func testCards() throws {
        launch(["-reset"])
        for id in ["concrete", "stairs", "roofing", "rebar", "block", "lumber", "convert"] {
            launch(["-screen", id, "-demo"])
            let save = app.buttons["calc.save"]
            for _ in 0..<4 where !(save.exists && save.isHittable) { app.swipeUp() }
            save.tap()
            sleep(2)                                  // the card is drawn and written
        }
        launch(["-screen", "history"]); snap("60-history-cards")
    }
}
