import XCTest

final class ReleasedTests: AppTestCase {
    override var launchArguments: [String] { ["-released-features"] }

    func testOnlyConnectedScreensAreOffered() throws {
        XCTAssertTrue(app.staticTexts["Report. Connect. Protect."].waitForExistence(timeout: 5))
        openMenu()
        XCTAssertTrue(app.buttons["Directory"].exists)
        XCTAssertTrue(app.buttons["Privacy"].exists)
        for hidden in ["Report", "Log in", "Sign up"] {
            XCTAssertFalse(app.buttons[hidden].exists, hidden)
        }
        capture("Released menu")
        app.buttons["Close menu"].tap()
        XCTAssertTrue(app.buttons["Open menu"].wait(for: \.isHittable, toEqual: true, timeout: 3))

        app.buttons["Show the directory card"].tap()
        XCTAssertTrue(app.buttons["Community Directory"].wait(for: \.isHittable, toEqual: true, timeout: 3))
        XCTAssertFalse(app.buttons["Report an Incident"].exists)
        capture("Released cards")
        try audit("Released cards")

        app.swipeUp()
        XCTAssertFalse(app.buttons["Report"].exists)
        app.buttons["Privacy"].tap()
        XCTAssertTrue(text(containing: "works offline").waitForExistence(timeout: 3))
        XCTAssertFalse(element(containing: "preview").exists)
        XCTAssertFalse(element(containing: "aren’t connected").exists)
        capture("Privacy")
        try audit("Privacy")
    }
}
