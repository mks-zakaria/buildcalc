import XCTest
@testable import BuildCalc

/// The rating prompt only fires after real use: saves on 3 different days and 5 in all, once per version.
@MainActor
final class ReviewGateTests: XCTestCase {
    func testAsksOnlyAfterThreeDaysAndFiveSaves() {
        let defaults = UserDefaults(suiteName: "ReviewGateTests-\(UUID().uuidString)")!
        let store = HistoryStore(url: FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID()).json"))
        let day: TimeInterval = 86_400
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        // 4 saves on 2 days: too early
        for d in [0, 0, 1, 1] {
            XCTAssertFalse(store.noteSaveAndCheckReview(now: start + Double(d) * day, defaults: defaults))
        }
        // 5th save, on a 3rd day: ask
        XCTAssertTrue(store.noteSaveAndCheckReview(now: start + 2 * day, defaults: defaults))
        // never twice for the same version
        XCTAssertFalse(store.noteSaveAndCheckReview(now: start + 3 * day, defaults: defaults))
        XCTAssertFalse(store.noteSaveAndCheckReview(now: start + 9 * day, defaults: defaults))
    }

    func testManySavesOnOneDayNeverAsk() {
        let defaults = UserDefaults(suiteName: "ReviewGateTests-\(UUID().uuidString)")!
        let store = HistoryStore(url: FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID()).json"))
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        for _ in 0..<20 { XCTAssertFalse(store.noteSaveAndCheckReview(now: now, defaults: defaults)) }
    }
}
