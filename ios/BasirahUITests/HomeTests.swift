import XCTest

@MainActor
final class HomeTests: XCTestCase {
    private let app = XCUIApplication()

    override func setUp() {
        continueAfterFailure = false
        app.launch()
    }

    func testMenuAndPreviewRoutes() {
        XCTAssertTrue(app.staticTexts["Report. Connect. Protect."].waitForExistence(timeout: 5))
        capture("Home")
        openMenu()
        XCTAssertFalse(app.buttons["Show report and support options"].exists)
        app.buttons["Close menu"].tap()
        for (link, heading) in [
            ("Resources", "Community directory"),
            ("Report", "Report an incident"),
            ("Log in", "Log in"),
            ("Sign up", "Create an account"),
            ("Report an incident", "Report an incident")
        ] {
            openMenu()
            XCTAssertFalse(app.buttons["Community"].exists)
            if link == "Resources" { capture("Menu") }
            app.buttons[link].tap()
            XCTAssertTrue(app.staticTexts[heading].waitForExistence(timeout: 3))
            XCTAssertFalse(app.textFields.firstMatch.exists)
            XCTAssertFalse(app.secureTextFields.firstMatch.exists)
            app.navigationBars.buttons.firstMatch.tap()
            XCTAssertTrue(app.buttons["Open menu"].waitForExistence(timeout: 3))
        }
    }

    func testCardsFooterAndReturnHome() {
        app.buttons["Show report and support options"].tap()
        XCTAssertTrue(app.buttons["Show report and support options"].wait(
            for: \.isHittable, toEqual: false, timeout: 3
        ))
        XCTAssertTrue(app.buttons["Find Support"].wait(for: \.isHittable, toEqual: true, timeout: 3))
        XCTAssertFalse(app.buttons["Make a report"].exists)
        capture("Actions")
        app.buttons["Report an Incident"].tap()
        XCTAssertTrue(app.staticTexts["Report an incident"].waitForExistence(timeout: 3))
        app.navigationBars.buttons.firstMatch.tap()
        app.buttons["Find Support"].tap()
        XCTAssertTrue(app.staticTexts["Community directory"].waitForExistence(timeout: 3))
        capture("Directory preview")
        app.navigationBars.buttons.firstMatch.tap()
        app.swipeUp()
        capture("Footer")
        XCTAssertFalse(app.buttons["Explore mosques"].exists)
        app.buttons["Privacy"].tap()
        XCTAssertTrue(app.staticTexts["Privacy"].waitForExistence(timeout: 3))
        app.navigationBars.buttons.firstMatch.tap()
        app.buttons.matching(identifier: "Basirah home").firstMatch.tap()
        XCTAssertTrue(app.buttons["Show report and support options"].wait(
            for: \.isHittable, toEqual: true, timeout: 3
        ))
    }

    func testAccessibilityAudit() throws {
        continueAfterFailure = true
        XCTAssertTrue(app.staticTexts["Report. Connect. Protect."].waitForExistence(timeout: 5))
        try audit("Home")
        openMenu()
        try audit("Menu")
        app.buttons["Close menu"].tap()
        XCTAssertTrue(app.buttons["Open menu"].wait(for: \.isHittable, toEqual: true, timeout: 3))
        app.buttons["Show report and support options"].tap()
        XCTAssertTrue(app.buttons["Find Support"].wait(for: \.isHittable, toEqual: true, timeout: 3))
        try audit("Cards")
        app.buttons["Find Support"].tap()
        XCTAssertTrue(app.staticTexts["Community directory"].waitForExistence(timeout: 3))
        try audit("Directory placeholder")
    }

    private func audit(_ screen: String) throws {
        var issues: [String] = []
        try app.performAccessibilityAudit { issue in
            issues.append("\(issue.compactDescription) [\(issue.element?.description ?? "no element")]")
            return true
        }
        XCTAssertTrue(issues.isEmpty, "\(screen): \(issues.joined(separator: "; "))")
    }

    private func openMenu() {
        let open = app.buttons["Open menu"]
        XCTAssertTrue(open.wait(for: \.isHittable, toEqual: true, timeout: 3))
        open.tap()
        XCTAssertTrue(app.buttons["Close menu"].wait(for: \.isHittable, toEqual: true, timeout: 3))
    }

    private func capture(_ name: String) {
        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = name
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }
}
