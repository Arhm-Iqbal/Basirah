import CoreLocation
import XCTest

final class LocationTests: AppTestCase {
    private let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")

    private var measuredCards: XCUIElementQuery {
        app.buttons.matching(NSPredicate(format: "value CONTAINS %@", "away"))
    }

    override func setUp() {
        // Sir Winston Churchill Square, downtown Edmonton.
        XCUIDevice.shared.location = XCUILocation(location: CLLocation(latitude: 53.5444, longitude: -113.4909))
        super.setUp()
    }

    func testDirectionsOpenMaps() {
        openDirectory()
        app.buttons["Forno Flatbread Co."].tap()
        element(containing: "Directions to Forno Flatbread Co.").tap()
        XCTAssertTrue(XCUIApplication(bundleIdentifier: "com.apple.Maps").wait(for: .runningForeground, timeout: 15))
    }

    func testSortingByDistanceAsksThenShowsNearestFirst() throws {
        openDirectory()
        let sort = app.buttons["Sort by distance from me"]
        XCTAssertFalse(sort.isSelected)
        XCTAssertFalse(measuredCards.firstMatch.exists)

        sort.tap()
        let allow = springboard.buttons["Allow While Using App"]
        XCTAssertTrue(allow.waitForExistence(timeout: 5))
        allow.tap()

        let nearest = measuredCards.firstMatch
        XCTAssertTrue(nearest.waitForExistence(timeout: 15))
        XCTAssertEqual(nearest.label, "Berjak Law")
        XCTAssertTrue(sort.isSelected)
        capture("Nearest first")
        try audit("Directory nearest first")

        sort.tap()
        XCTAssertTrue(measuredCards.firstMatch.waitForNonExistence(timeout: 3))
        XCTAssertFalse(sort.isSelected)
    }

    func testDecliningLocationExplainsHowToTurnItOn() {
        openDirectory()
        app.buttons["Sort by distance from me"].tap()
        let decline = springboard.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Don")).firstMatch
        XCTAssertTrue(decline.waitForExistence(timeout: 5))
        decline.tap()

        XCTAssertTrue(text(containing: "Location is off").waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Open Settings"].exists)
        XCTAssertFalse(app.buttons["Sort by distance from me"].isSelected)
        XCTAssertFalse(measuredCards.firstMatch.exists)
        capture("Location declined")
    }
}
