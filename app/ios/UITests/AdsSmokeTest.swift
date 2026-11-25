import XCTest

/// Ads really load (Google demo units). Runs WITHOUT -uitest so the ad SDK starts. Needs network.
final class AdsSmokeTest: XCTestCase {

    func testBannerLoadsAfterConsent() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-reset"]
        app.launch()

        // Google's demo App ID ships an "IDFA explainer" message, then the system tracking alert.
        // (This app's real App ID must NOT publish that message: APP-STORE-REVIEW.md ⛔1.)
        passConsent(app)

        // The banner is a web view pinned under the home grid.
        XCTAssertTrue(app.webViews.firstMatch.waitForExistence(timeout: 30), "banner did not load")
        XCTAssertTrue(app.buttons["tool.concrete"].isHittable, "home screen is covered")
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shot.name = "banner"; shot.lifetime = .keepAlways; add(shot)
    }

    private func passConsent(_ app: XCUIApplication) {
        let cont = app.webViews.buttons["Continue"].firstMatch
        if cont.waitForExistence(timeout: 15) { cont.tap() }
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let deny = springboard.buttons["Ask App Not to Track"]
        if deny.waitForExistence(timeout: 8) { deny.tap() }
    }

    private func snap(_ name: String) {
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shot.name = name; shot.lifetime = .keepAlways; add(shot)
    }

    /// With the banner showing, nothing the user needs sits behind it: the last controls of a
    /// calculator, the keypad's bottom row and the last tool on the home screen all end above it.
    func testBannerCoversNothing() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-reset", "-screen", "concrete", "-demo"]
        app.launch()
        passConsent(app)
        let banner = app.webViews.firstMatch
        XCTAssertTrue(banner.waitForExistence(timeout: 30), "banner did not load")
        let top = banner.frame.minY

        let save = app.buttons["calc.save"]
        for _ in 0..<5 { app.swipeUp() }                       // to the very end of the form
        snap("banner-calculator-end")
        XCTAssertTrue(save.isHittable, "Save is not reachable")
        XCTAssertLessThanOrEqual(save.frame.maxY, top, "Save is behind the banner")
        let note = app.staticTexts.containing(NSPredicate(format: "label BEGINSWITH 'Bag counts'")).firstMatch
        XCTAssertLessThanOrEqual(note.frame.maxY, top + 1, "the note under the form is behind the banner")

        app.navigationBars.buttons.element(boundBy: 0).tap()
        for _ in 0..<4 { app.swipeUp() }
        snap("banner-home-end")
        let last = app.buttons["tool.fraction"]
        XCTAssertLessThanOrEqual(last.frame.maxY, top, "the last tool is behind the banner")
        last.tap()
        snap("banner-keypad")
        XCTAssertLessThanOrEqual(app.buttons["key.equals"].frame.maxY, top, "the = key is behind the banner")
        XCTAssertLessThanOrEqual(app.buttons["key.delete"].frame.maxY, top, "the delete key is behind the banner")
    }
}
