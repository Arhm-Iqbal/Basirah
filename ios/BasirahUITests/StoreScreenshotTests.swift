import CoreLocation
import XCTest

// Walks through what a release build offers and keeps the App Store screenshots.
// Scripts/store-screenshots.mjs runs this and saves the pictures.
final class StoreScreenshotTests: AppTestCase {
    override var launchArguments: [String] { ["-released-features"] }

    override func setUp() {
        // Sir Winston Churchill Square, downtown Edmonton.
        XCUIDevice.shared.location = XCUILocation(location: CLLocation(latitude: 53.5444, longitude: -113.4909))
        super.setUp()
    }

    func testReleasedJourney() {
        XCTAssertTrue(app.staticTexts["Report. Connect. Protect."].waitForExistence(timeout: 5))
        capture("Store 1 Home")

        openDirectory()
        capture("Store 2 Directory")
        app.buttons["Save Sunbake Pita Bakery"].tap()
        app.buttons["Save Cedar Sweets (North)"].tap()

        app.buttons["Forno Flatbread Co."].tap()
        XCTAssertTrue(app.staticTexts["Why it’s listed"].waitForExistence(timeout: 3))
        app.buttons["Save listing"].tap()
        XCTAssertTrue(app.buttons["Remove from saved"].waitForExistence(timeout: 3))
        capture("Store 4 Listing")
        app.navigationBars.buttons.firstMatch.tap()

        app.navigationBars.buttons["Saved"].tap()
        XCTAssertTrue(app.staticTexts["Saved listings"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.buttons["Cedar Sweets (North)"].exists)
        capture("Store 5 Saved")
        app.navigationBars.buttons.firstMatch.tap()

        app.buttons["Sort by distance from me"].tap()
        let allow = XCUIApplication(bundleIdentifier: "com.apple.springboard").buttons["Allow While Using App"]
        XCTAssertTrue(allow.waitForExistence(timeout: 5))
        allow.tap()
        let measured = app.buttons.matching(NSPredicate(format: "value CONTAINS %@", "away")).firstMatch
        XCTAssertTrue(measured.waitForExistence(timeout: 15))
        capture("Store 3 Nearest")
    }
}
