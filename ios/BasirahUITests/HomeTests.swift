import XCTest

@MainActor
final class HomeTests: XCTestCase {
    private let app = XCUIApplication()

    override func setUp() {
        continueAfterFailure = false
        app.launchArguments = ["-directory.saved", "()"]
        app.launch()
    }

    func testMenuRoutes() {
        XCTAssertTrue(app.staticTexts["Report. Connect. Protect."].waitForExistence(timeout: 5))
        capture("Home")
        openMenu()
        XCTAssertFalse(app.buttons["Find Support"].exists)
        app.buttons["Close menu"].tap()
        for (link, heading) in [
            ("Resources", "Community directory"),
            ("Report", "Report an incident"),
            ("Log in", "Log in"),
            ("Sign up", "Create an account"),
            ("Find support", "Community directory")
        ] {
            openMenu()
            XCTAssertFalse(app.buttons["Community"].exists)
            if link == "Resources" { capture("Menu") }
            app.buttons[link].tap()
            XCTAssertTrue(app.staticTexts[heading].waitForExistence(timeout: 3))
            app.navigationBars.buttons.firstMatch.tap()
            XCTAssertTrue(app.buttons["Open menu"].waitForExistence(timeout: 3))
        }
    }

    func testCardsFooterAndReturnHome() {
        app.buttons["Show support and report options"].tap()
        XCTAssertTrue(app.buttons["Show support and report options"].wait(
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
        capture("Directory")
        app.navigationBars.buttons.firstMatch.tap()
        app.swipeUp()
        capture("Footer")
        XCTAssertFalse(app.buttons["Explore mosques"].exists)
        app.buttons["Privacy"].tap()
        XCTAssertTrue(app.staticTexts["Privacy"].waitForExistence(timeout: 3))
        app.navigationBars.buttons.firstMatch.tap()
        app.buttons.matching(identifier: "Basirah home").firstMatch.tap()
        XCTAssertTrue(app.buttons["Show support and report options"].wait(
            for: \.isHittable, toEqual: true, timeout: 3
        ))
    }

    func testDirectoryBrowseAndSearch() {
        openCards()
        app.buttons["Find Support"].tap()
        XCTAssertTrue(app.staticTexts["Businesses"].waitForExistence(timeout: 3))
        XCTAssertTrue(text(containing: "entries, compiled").exists)
        XCTAssertTrue(text(containing: "not the same as confirmed Muslim ownership").exists)
        XCTAssertFalse(app.buttons["Explore mosques"].exists)

        app.buttons["Lawyers"].tap()
        XCTAssertTrue(app.staticTexts["Lawyers"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.buttons["Lawyers"].isSelected)
        XCTAssertTrue(text(containing: "No entry was inferred from a person").exists)
        capture("Directory lawyers")

        let search = app.textFields.firstMatch
        search.tap()
        search.typeText("cedar")
        XCTAssertTrue(app.staticTexts["Search results"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.buttons["Cedar Sweets (North)"].exists)
        XCTAssertFalse(app.buttons["Lawyers"].exists)
        capture("Directory search")

        app.buttons["Clear search"].tap()
        search.tap()
        search.typeText("zzzz")
        XCTAssertTrue(app.staticTexts["No resources match that search."].waitForExistence(timeout: 3))
    }

    func testListingDetailAndSaved() {
        openCards()
        app.buttons["Find Support"].tap()
        XCTAssertTrue(app.buttons["Forno Flatbread Co."].waitForExistence(timeout: 3))
        XCTAssertTrue(app.buttons["Save Forno Flatbread Co."].exists)

        app.buttons["Forno Flatbread Co."].tap()
        XCTAssertTrue(app.staticTexts["Why it’s listed"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.buttons["Share"].exists)
        app.buttons["Save listing"].tap()
        XCTAssertTrue(app.buttons["Remove from saved"].waitForExistence(timeout: 3))
        capture("Listing detail")
        app.navigationBars.buttons.firstMatch.tap()

        XCTAssertTrue(app.buttons["Remove Forno Flatbread Co. from saved"].waitForExistence(timeout: 3))
        app.navigationBars.buttons["Saved"].tap()
        XCTAssertTrue(app.staticTexts["Saved listings"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.buttons["Forno Flatbread Co."].exists)
        capture("Saved")
        app.buttons["Remove Forno Flatbread Co. from saved"].tap()
        XCTAssertTrue(app.staticTexts["Nothing saved yet."].waitForExistence(timeout: 3))
    }

    func testAccessibilityAudit() throws {
        continueAfterFailure = true
        XCTAssertTrue(app.staticTexts["Report. Connect. Protect."].waitForExistence(timeout: 5))
        try audit("Home")
        openMenu()
        try audit("Menu")
        app.buttons["Close menu"].tap()
        XCTAssertTrue(app.buttons["Open menu"].wait(for: \.isHittable, toEqual: true, timeout: 3))
        app.buttons["Show support and report options"].tap()
        XCTAssertTrue(app.buttons["Find Support"].wait(for: \.isHittable, toEqual: true, timeout: 3))
        try audit("Cards")
        app.buttons["Find Support"].tap()
        XCTAssertTrue(app.staticTexts["Community directory"].waitForExistence(timeout: 3))
        try audit("Directory")
        app.buttons["Forno Flatbread Co."].tap()
        XCTAssertTrue(app.staticTexts["Why it’s listed"].waitForExistence(timeout: 3))
        try audit("Listing detail")
        app.navigationBars.buttons.firstMatch.tap()
        app.navigationBars.buttons["Saved"].tap()
        XCTAssertTrue(app.staticTexts["Saved listings"].waitForExistence(timeout: 3))
        try audit("Saved listings")
        app.navigationBars.buttons.firstMatch.tap()
        app.navigationBars.buttons.firstMatch.tap()

        XCTAssertTrue(app.buttons["Report an Incident"].waitForExistence(timeout: 3))
        app.buttons["Report an Incident"].tap()
        XCTAssertTrue(app.staticTexts["Report an incident"].waitForExistence(timeout: 3))
        try audit("Report start")
        app.buttons["In person"].tap()
        press("Start this report")
        XCTAssertTrue(app.staticTexts["Location"].waitForExistence(timeout: 3))
        press("Next")
        XCTAssertTrue(text(containing: "A neighbourhood, street, or building").waitForExistence(timeout: 3))
        try audit("Report location")
        app.buttons["Mosque"].tap()
        press("Next")
        XCTAssertTrue(app.staticTexts["People & timing"].waitForExistence(timeout: 3))
        app.buttons["Add a date"].tap()
        app.buttons["Add a time"].tap()
        capture("Report people and timing")
        try audit("Report people and timing")
        press("Next")
        XCTAssertTrue(app.staticTexts["What happened"].waitForExistence(timeout: 3))
        let description = app.textViews.firstMatch
        description.tap()
        description.typeText("A person shouted at people leaving.")
        press("Next")
        XCTAssertTrue(app.staticTexts["Review"].waitForExistence(timeout: 3))
        try audit("Report review")
        press("Close without sending")

        openMenu()
        app.buttons["Log in"].tap()
        XCTAssertTrue(app.staticTexts["Log in"].waitForExistence(timeout: 3))
        try audit("Log in")
    }

    func testReportFormStopsAtReview() {
        openCards()
        app.buttons["Report an Incident"].tap()
        XCTAssertTrue(app.staticTexts["Report an incident"].waitForExistence(timeout: 3))
        XCTAssertTrue(text(containing: "Call 911").exists)
        capture("Report start")
        press("Start this report")
        XCTAssertTrue(text(containing: "Choose where this happened").waitForExistence(timeout: 3))
        app.buttons["Online"].tap()
        press("Start this report")
        XCTAssertTrue(app.staticTexts["Online details"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["Step 1 of 3"].exists)

        press("Next")
        XCTAssertTrue(text(containing: "Which site or app").waitForExistence(timeout: 3))
        XCTAssertTrue(text(containing: "Choose what happened").exists)
        capture("Report errors")
        app.buttons["Reddit"].tap()
        app.buttons["A threat of harm"].tap()
        XCTAssertFalse(text(containing: "Which site or app").exists)
        let link = app.textFields.element(boundBy: 0)
        link.tap()
        link.typeText("ftp://x.com")
        press("Next")
        XCTAssertTrue(text(containing: "Enter a valid link").waitForExistence(timeout: 3))
        link.tap()
        link.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 12) + "x.com/a/status/1")
        XCTAssertEqual(link.label, "Link to the post or message (optional)")
        press("Next")

        XCTAssertTrue(app.staticTexts["What happened"].waitForExistence(timeout: 3))
        press("Next")
        XCTAssertTrue(text(containing: "Write what you saw or heard").waitForExistence(timeout: 3))
        let description = app.textViews.firstMatch
        XCTAssertEqual(description.label, "What happened?")
        description.tap()
        description.typeText("Someone posted a threat against the mosque.")
        press("Next")

        XCTAssertTrue(app.staticTexts["Review"].waitForExistence(timeout: 3))
        XCTAssertTrue(text(containing: "Sending isn’t available").exists)
        for value in ["Reddit", "A threat of harm", "https://x.com/a/status/1", "posted a threat"] {
            XCTAssertTrue(element(containing: value).exists, value)
        }
        XCTAssertFalse(app.buttons["Submit report"].exists)
        capture("Report review")
        press("Back")
        XCTAssertTrue(app.staticTexts["What happened"].waitForExistence(timeout: 3))
        press("Next")
        press("Close without sending")
        XCTAssertTrue(app.buttons["Open menu"].waitForExistence(timeout: 3))
    }

    func testAccountFormsCheckWithoutSending() {
        openMenu()
        app.buttons["Log in"].tap()
        XCTAssertTrue(app.staticTexts["Log in"].waitForExistence(timeout: 3))
        XCTAssertTrue(text(containing: "Accounts aren’t connected").exists)
        press("Log in")
        XCTAssertTrue(text(containing: "Enter your email address").waitForExistence(timeout: 3))
        XCTAssertTrue(text(containing: "Enter your password").exists)

        let email = app.textFields.firstMatch
        XCTAssertEqual(email.label, "Email")
        XCTAssertEqual(app.secureTextFields.firstMatch.label, "Password")
        email.tap()
        email.typeText("someone@example.com")
        press("Log in")
        XCTAssertTrue(text(containing: "Enter your password").waitForExistence(timeout: 3))
        XCTAssertFalse(text(containing: "Enter your email address").exists)
        app.secureTextFields.firstMatch.tap()
        app.secureTextFields.firstMatch.typeText("password")
        press("Log in")
        XCTAssertTrue(text(containing: "you haven’t been signed in").waitForExistence(timeout: 3))
        capture("Log in")

        press("Don’t have an account? Sign up")
        XCTAssertTrue(app.staticTexts["Create an account"].waitForExistence(timeout: 3))
        app.secureTextFields.firstMatch.tap()
        app.secureTextFields.firstMatch.typeText("short")
        press("Create account")
        XCTAssertTrue(text(containing: "Use at least 8 characters").waitForExistence(timeout: 3))
        capture("Sign up")
        press("File a report without an account")
        XCTAssertTrue(app.staticTexts["Report an incident"].waitForExistence(timeout: 3))
    }

    private func audit(_ screen: String) throws {
        var issues: [String] = []
        try app.performAccessibilityAudit { issue in
            issues.append("\(issue.compactDescription) [\(issue.element?.description ?? "no element")]")
            return true
        }
        XCTAssertTrue(issues.isEmpty, "\(screen): \(issues.joined(separator: "; "))")
    }

    private func text(containing fragment: String) -> XCUIElement {
        app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", fragment)).firstMatch
    }

    private func element(containing fragment: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", fragment)).firstMatch
    }

    private func openCards() {
        app.buttons["Show support and report options"].tap()
        XCTAssertTrue(app.buttons["Find Support"].wait(for: \.isHittable, toEqual: true, timeout: 3))
    }

    // Scrolling first also puts the keyboard away, which can otherwise sit over the button.
    private func press(_ label: String) {
        let button = app.buttons[label]
        if !button.isHittable { app.swipeUp() }
        button.tap()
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
