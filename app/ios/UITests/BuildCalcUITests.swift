import XCTest

/// Runs with `-uitest` so no consent form, tracking alert or ad covers the screen.
final class BuildCalcUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-uitest", "-reset"]
        app.launch()
    }

    private func type(_ text: String, into id: String) {
        let field = app.textFields[id]
        XCTAssertTrue(field.waitForExistence(timeout: 5), "\(id) missing")
        // A field under the keyboard (or its fraction chips) would send the tap to a chip
        // instead, so close the keyboard first, as a person would.
        let keyboard = app.keyboards.firstMatch
        if keyboard.exists, field.frame.maxY > keyboard.frame.minY - 70, app.buttons["Done"].exists {
            app.buttons["Done"].tap()
        }
        field.tap()
        field.typeText(text)
    }

    /// Scrolls until `element` sits fully between the navigation bar and the ad strip. A card
    /// scrolled up under the bar still counts as hittable, and the tap then lands on the bar.
    private func reveal(_ element: XCUIElement) {
        let window = app.windows.firstMatch.frame
        for _ in 0..<8 {
            let f = element.frame
            if f.minY < window.minY + 120 { app.swipeDown(velocity: .slow) }
            else if f.maxY > window.maxY - 140 { app.swipeUp(velocity: .slow) }
            else { return }
        }
    }

    /// Every tool on the home screen opens, shows its form and comes back.
    func testEveryToolOpens() {
        let tools = ["concrete", "gravel", "block", "rebar", "drywall", "roofing", "rafters", "framing", "stairs", "cutlist", "lumber", "tile", "paint", "convert"]
        for id in tools {
            let card = app.buttons["tool.\(id)"]
            XCTAssertTrue(card.waitForExistence(timeout: 5), "\(id) card missing")
            reveal(card)
            card.tap()
            XCTAssertTrue(app.staticTexts["calc.primary"].waitForExistence(timeout: 5), "\(id) did not open")
            XCTAssertTrue(app.buttons["calc.clear"].exists)
            app.navigationBars.buttons.element(boundBy: 0).tap()
            XCTAssertTrue(app.buttons["tool.concrete"].waitForExistence(timeout: 5))
        }
    }

    /// 10' × 10' × 4" slab with 10% waste = 1.36 cu yd; saving puts it in History, and
    /// opening the saved entry restores the form.
    func testConcreteSaveAndRestore() {
        app.buttons["tool.concrete"].tap()
        XCTAssertEqual(app.staticTexts["calc.primary"].label, "Enter dimensions")
        type("10", into: "field.length.ft")
        type("10", into: "field.width.ft")
        XCTAssertEqual(app.staticTexts["calc.primary"].label, "1.36")
        app.buttons["Done"].tap()
        app.buttons["calc.save"].tap()
        app.navigationBars.buttons.element(boundBy: 0).tap()

        app.buttons["home.history"].tap()
        let saved = app.staticTexts["1.36"]
        XCTAssertTrue(saved.waitForExistence(timeout: 5), "saved calculation not in history")
        saved.tap()
        XCTAssertTrue(app.staticTexts["calc.primary"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["calc.primary"].label, "1.36")
        XCTAssertEqual(app.textFields["field.length.ft"].value as? String, "10")
    }

    /// Cut list: one 30 × 20 part fits one 96 × 48 sheet; adding a 90 × 46 part needs a second
    /// sheet; a part bigger than the sheet is flagged; the plan saves and reopens from History.
    func testCutList() {
        let card = app.buttons["tool.cutlist"]
        XCTAssertTrue(card.waitForExistence(timeout: 5))
        reveal(card)
        card.tap()
        XCTAssertEqual(app.staticTexts["calc.primary"].label, "Enter parts")
        type("30", into: "cut.part.0.length")
        type("20", into: "cut.part.0.width")
        XCTAssertEqual(app.staticTexts["calc.primary"].label, "1")

        app.buttons["Done"].tap()
        reveal(app.buttons["cut.add"])   // below the fold on a 6.1" phone
        app.buttons["cut.add"].tap()
        type("90", into: "cut.part.1.length")
        type("46", into: "cut.part.1.width")
        XCTAssertEqual(app.staticTexts["calc.primary"].label, "2")

        app.buttons["Done"].tap()
        reveal(app.buttons["cut.add"])   // below the fold on a 6.1" phone
        app.buttons["cut.add"].tap()
        type("100", into: "cut.part.2.length")
        type("50", into: "cut.part.2.width")
        app.buttons["Done"].tap()
        let warning = app.staticTexts["cut.tooBig"]
        for _ in 0..<4 where !warning.exists { app.swipeUp() }
        XCTAssertTrue(warning.exists, "too-big part not flagged")
        XCTAssertEqual(app.staticTexts["calc.primary"].label, "2")

        let save = app.buttons["calc.save"]
        for _ in 0..<4 where !(save.exists && save.isHittable) { app.swipeUp() }
        save.tap()
        app.navigationBars.buttons.element(boundBy: 0).tap()
        app.buttons["home.history"].tap()
        let saved = app.staticTexts["Cut List"].firstMatch
        XCTAssertTrue(saved.waitForExistence(timeout: 5), "cut list not in history")
        saved.tap()
        XCTAssertTrue(app.staticTexts["calc.primary"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["calc.primary"].label, "2")
        XCTAssertEqual(app.textFields["cut.part.1.length"].value as? String, "90")
    }

    /// 8' − 3 1/2" on the keypad = 7' 8-1/2".
    func testFractionKeypad() {
        let card = app.buttons["tool.fraction"]
        for _ in 0..<3 where !(card.exists && card.isHittable) { app.swipeUp() }
        card.tap()
        for key in ["8", "feet", "minus", "3", "space", "1", "slash", "2", "inches"] {
            app.buttons["key.\(key)"].tap()
        }
        XCTAssertEqual(app.staticTexts["fraction.result"].label, "7' 8-1/2\"")
        app.buttons["key.equals"].tap()
        XCTAssertEqual(app.staticTexts["fraction.result"].label, "7' 8-1/2\"")
    }

    /// The fraction bar above the keyboard adds to the inches already typed, and the answer
    /// stays pinned on screen while the keyboard is up.
    func testFractionBarAndPinnedResult() {
        app.buttons["tool.concrete"].tap()
        type("10", into: "field.length.ft")
        type("6", into: "field.length.in")
        app.buttons["frac.1/2"].tap()
        XCTAssertEqual(app.textFields["field.length.in"].value as? String, "6 1/2")
        app.buttons["frac.3/4"].tap()
        XCTAssertEqual(app.textFields["field.length.in"].value as? String, "6 3/4")
        type("10", into: "field.width.ft")
        // scroll the form up from above the keyboard, as a thumb would, until the last field clears it
        let keyboardTop = app.keyboards.firstMatch.frame.minY
        for _ in 0..<5 where app.textFields["field.price"].frame.maxY > keyboardTop - 50 {
            let from = app.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.45))
            from.press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.25)))
        }
        type("150", into: "field.price")                  // keyboard still up
        // 10' 6-3/4" × 10' × 4" + 10% = 1.43 cu yd
        XCTAssertEqual(app.staticTexts["calc.primary"].label, "1.43")
        XCTAssertTrue(app.staticTexts["calc.primary"].isHittable, "result is hidden while typing")
    }

    /// A finished sum lands on the tape and in History, and reopens from History.
    func testFractionTapeAndHistory() {
        let card = app.buttons["tool.fraction"]
        for _ in 0..<3 where !(card.exists && card.isHittable) { app.swipeUp() }
        card.tap()
        for key in ["8", "feet", "minus", "3", "space", "1", "slash", "2", "inches", "equals", "equals"] {
            app.buttons["key.\(key)"].tap()
        }
        XCTAssertTrue(app.buttons["tape.0"].exists)
        XCTAssertFalse(app.buttons["tape.1"].exists, "pressing = twice saved the sum twice")
        app.buttons["key.plus"].tap(); app.buttons["key.1"].tap(); app.buttons["key.feet"].tap()
        XCTAssertEqual(app.staticTexts["fraction.result"].label, "8' 8-1/2\"")
        app.navigationBars.buttons.element(boundBy: 0).tap()
        app.buttons["home.history"].tap()
        let saved = app.staticTexts["7' 8-1/2\""]
        XCTAssertTrue(saved.waitForExistence(timeout: 5))
        saved.tap()
        XCTAssertTrue(app.staticTexts["fraction.result"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["fraction.result"].label, "7' 8-1/2\"")
    }

    /// Saving makes a result card; History shows it, opens it full size and can share it.
    /// Share on the calculator opens the share sheet too.
    func testResultCard() {
        app.terminate()
        app.launchArguments = ["-uitest", "-reset", "-screen", "concrete", "-demo"]
        app.launch()
        XCTAssertTrue(app.staticTexts["calc.primary"].waitForExistence(timeout: 8))
        app.swipeUp()
        app.buttons["calc.save"].tap()
        app.buttons["calc.share"].tap()
        let sheet = app.otherElements["ActivityListView"]
        XCTAssertTrue(sheet.waitForExistence(timeout: 25), "share sheet did not open")
        // tap above the sheet to dismiss it
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.08)).tap()
        XCTAssertTrue(app.buttons["calc.share"].waitForExistence(timeout: 5))
        for _ in 0..<3 where sheet.exists { app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.08)).tap(); sleep(1) }

        app.navigationBars.buttons.element(boundBy: 0).tap()
        app.buttons["home.history"].tap()
        let thumb = app.buttons["history.card"]
        XCTAssertTrue(thumb.waitForExistence(timeout: 5), "saved entry has no card")
        thumb.tap()
        XCTAssertTrue(app.images["card.image"].waitForExistence(timeout: 5))
        app.buttons["card.share"].tap()
        XCTAssertTrue(sheet.waitForExistence(timeout: 25), "share sheet did not open from the card")
    }

    /// Units are the user's choice in Settings: switching to metric changes the forms, hides the
    /// feet-inch keypad, and a metric save reopens in metric.
    func testSettingsSwitchToMetric() {
        app.buttons["home.about"].tap()
        app.buttons["settings.units"].tap()
        app.buttons["Metric (m, cm)"].tap()
        app.navigationBars.buttons.element(boundBy: 0).tap()

        XCTAssertTrue(app.buttons["tool.concrete"].waitForExistence(timeout: 5))
        for _ in 0..<3 { app.swipeUp() }
        XCTAssertFalse(app.buttons["tool.fraction"].exists, "feet-inch keypad still shown in metric")
        for _ in 0..<3 { app.swipeDown() }

        app.buttons["tool.concrete"].tap()
        XCTAssertFalse(app.textFields["field.length.ft"].exists)
        type("3.6", into: "field.length")
        type("3", into: "field.width")
        XCTAssertEqual(app.textFields["field.thickness"].value as? String, "10")
        XCTAssertEqual(app.staticTexts["calc.primary"].label, "1.19")      // m³
        app.buttons["Done"].tap()
        app.swipeUp()
        app.buttons["calc.save"].tap()
        app.navigationBars.buttons.element(boundBy: 0).tap()

        app.buttons["home.history"].tap()
        let saved = app.staticTexts["1.19"]
        XCTAssertTrue(saved.waitForExistence(timeout: 5))
        saved.tap()
        XCTAssertEqual(app.textFields["field.length"].value as? String, "3.6")
    }

    func testAboutAndEmptyHistory() {
        app.buttons["home.history"].tap()
        XCTAssertTrue(app.staticTexts["No saved calculations"].waitForExistence(timeout: 5))
        app.navigationBars.buttons.element(boundBy: 0).tap()
        app.buttons["home.about"].tap()
        XCTAssertTrue(app.buttons["settings.units"].waitForExistence(timeout: 5))
        app.swipeUp(); app.swipeUp()                          // Version is the last row
        XCTAssertTrue(app.staticTexts["Version"].waitForExistence(timeout: 5))
    }
}
