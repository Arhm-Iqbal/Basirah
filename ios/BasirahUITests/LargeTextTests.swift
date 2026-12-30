import XCTest

final class LargeTextTests: AppTestCase {
    override var launchArguments: [String] {
        ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
    }

    func testEveryScreenWorksAtTheLargestTextSize() {
        XCTAssertTrue(app.staticTexts["Report. Connect. Protect."].waitForExistence(timeout: 5))
        capture("Largest home")
        openMenu()
        capture("Largest menu")
        app.buttons["Resources"].tap()

        XCTAssertTrue(app.staticTexts["Community directory"].waitForExistence(timeout: 3))
        capture("Largest directory")
        app.buttons["Legal"].tap()
        XCTAssertTrue(app.staticTexts["Legal services"].waitForExistence(timeout: 3))
        app.buttons["Businesses"].tap()
        app.buttons["Forno Flatbread Co."].tap()
        XCTAssertTrue(app.staticTexts["Why it’s listed"].waitForExistence(timeout: 3))
        capture("Largest listing")
        app.buttons["Save listing"].tap()
        XCTAssertTrue(app.buttons["Remove from saved"].waitForExistence(timeout: 3))
        app.navigationBars.buttons.firstMatch.tap()
        app.navigationBars.buttons.firstMatch.tap()

        openMenu()
        app.buttons["Report"].tap()
        XCTAssertTrue(app.staticTexts["Report an incident"].waitForExistence(timeout: 3))
        capture("Largest report start")
        app.buttons["Online"].tap()
        press("Start this report")
        XCTAssertTrue(app.staticTexts["Online details"].waitForExistence(timeout: 3))
        capture("Largest online details")
        app.buttons["Reddit"].tap()
        app.buttons["A threat of harm"].tap()
        press("Next")
        XCTAssertTrue(app.staticTexts["What happened"].waitForExistence(timeout: 3))
        let description = app.textViews.firstMatch
        description.tap()
        description.typeText("Someone posted a threat.")
        press("Next")
        XCTAssertTrue(app.staticTexts["Review"].waitForExistence(timeout: 3))
        capture("Largest review")
        press("Close without sending")

        openMenu()
        app.buttons["Log in"].tap()
        XCTAssertTrue(app.staticTexts["Log in"].waitForExistence(timeout: 3))
        capture("Largest log in")
        press("Log in")
        XCTAssertTrue(text(containing: "Enter your email address").waitForExistence(timeout: 3))
    }
}
