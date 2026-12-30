import XCTest

final class HomeTests: AppTestCase {
    func testMenuRoutes() {
        XCTAssertTrue(app.staticTexts["Report. Connect. Protect."].waitForExistence(timeout: 5))
        capture("Home")
        openMenu()
        XCTAssertFalse(app.buttons["Community Directory"].exists)
        app.buttons["Close menu"].tap()
        for (link, heading) in [
            ("Directory", "Community directory"),
            ("Report", "Report an incident"),
            ("Log in", "Log in"),
            ("Sign up", "Create an account"),
            ("Privacy", "Privacy")
        ] {
            openMenu()
            XCTAssertFalse(app.buttons["Community"].exists)
            if link == "Directory" { capture("Menu") }
            app.buttons[link].tap()
            XCTAssertTrue(app.staticTexts[heading].waitForExistence(timeout: 3))
            app.navigationBars.buttons.firstMatch.tap()
            XCTAssertTrue(app.buttons["Open menu"].waitForExistence(timeout: 3))
        }
    }

    func testCardsFooterAndReturnHome() {
        app.buttons["Show directory and report options"].tap()
        XCTAssertTrue(app.buttons["Show directory and report options"].wait(
            for: \.isHittable, toEqual: false, timeout: 3
        ))
        XCTAssertTrue(app.buttons["Community Directory"].wait(for: \.isHittable, toEqual: true, timeout: 3))
        XCTAssertFalse(app.buttons["Make a report"].exists)
        capture("Actions")
        app.buttons["Report an Incident"].tap()
        XCTAssertTrue(app.staticTexts["Report an incident"].waitForExistence(timeout: 3))
        app.navigationBars.buttons.firstMatch.tap()
        app.buttons["Community Directory"].tap()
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
        XCTAssertTrue(app.buttons["Show directory and report options"].wait(
            for: \.isHittable, toEqual: true, timeout: 3
        ))
    }

    func testDirectoryBrowseAndSearch() {
        openCards()
        app.buttons["Community Directory"].tap()
        XCTAssertTrue(app.staticTexts["58 listings"].waitForExistence(timeout: 3))

        let filter = app.buttons["Business type"]
        XCTAssertEqual(filter.value as? String, "All types")
        filter.tap()
        app.buttons["Bakery (4)"].tap()
        XCTAssertTrue(app.staticTexts["4 listings"].waitForExistence(timeout: 3))
        XCTAssertEqual(filter.value as? String, "Bakery")
        XCTAssertFalse(app.buttons["Sort by distance from me"].isSelected)
        XCTAssertFalse(app.buttons["Explore mosques"].exists)

        app.buttons["Legal"].tap()
        XCTAssertTrue(app.staticTexts["3 listings"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.buttons["Legal"].isSelected)
        XCTAssertFalse(app.buttons["Practice area"].exists)
        XCTAssertFalse(app.buttons["Sort by distance from me"].exists)
        app.buttons.matching(NSPredicate(format: "label CONTAINS 'Lawyers Association'")).firstMatch.tap()
        XCTAssertTrue(text(containing: "only once they have agreed").waitForExistence(timeout: 3))
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(app.staticTexts["3 listings"].waitForExistence(timeout: 3))
        capture("Directory lawyers")

        let search = app.textFields.firstMatch
        search.tap()
        search.typeText("cedar")
        XCTAssertTrue(text(containing: "match").waitForExistence(timeout: 3))
        XCTAssertTrue(app.buttons["Cedar Sweets (North)"].exists)
        XCTAssertFalse(app.buttons["Legal"].exists)
        capture("Directory search")

        app.buttons["Clear search"].tap()
        search.tap()
        search.typeText("zzzz")
        XCTAssertTrue(app.staticTexts["0 matches"].waitForExistence(timeout: 3))
        XCTAssertTrue(text(containing: "Try a service").exists)
    }

    func testListingDetailAndSaved() {
        openCards()
        app.buttons["Community Directory"].tap()
        XCTAssertTrue(app.buttons["Forno Flatbread Co."].waitForExistence(timeout: 3))
        XCTAssertTrue(app.buttons["Save Forno Flatbread Co."].exists)

        app.buttons["Forno Flatbread Co."].tap()
        XCTAssertTrue(app.staticTexts["Why it’s listed"].waitForExistence(timeout: 3))
        XCTAssertTrue(text(containing: "not the same as confirmed Muslim ownership").exists)
        XCTAssertTrue(app.buttons["Share"].exists)
        XCTAssertTrue(element(containing: "Directions to Forno Flatbread Co.").exists)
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
        app.buttons["Show directory and report options"].tap()
        XCTAssertTrue(app.buttons["Community Directory"].wait(for: \.isHittable, toEqual: true, timeout: 3))
        try audit("Cards")
        app.buttons["Community Directory"].tap()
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
        capture("Report location")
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

        press("Back")
        XCTAssertTrue(app.staticTexts["Report an incident"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.buttons["Cancel"].exists)
        XCTAssertTrue(app.navigationBars.buttons.firstMatch.exists)
        press("Start this report")
        XCTAssertTrue(app.staticTexts["Online details"].waitForExistence(timeout: 3))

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
        XCTAssertTrue(text(containing: "Nothing was sent").exists)
        for value in ["Reddit", "A threat of harm", "https://x.com/a/status/1", "posted a threat"] {
            XCTAssertTrue(element(containing: value).exists, value)
        }
        XCTAssertFalse(app.buttons["Submit report"].exists)
        capture("Report review")
        press("Back")
        XCTAssertTrue(app.staticTexts["What happened"].waitForExistence(timeout: 3))

        app.buttons["Cancel"].tap()
        XCTAssertTrue(app.buttons["Keep writing"].waitForExistence(timeout: 3))
        app.buttons["Keep writing"].tap()
        XCTAssertTrue(app.staticTexts["What happened"].exists)
        app.buttons["Cancel"].tap()
        app.buttons["Discard report"].tap()
        XCTAssertTrue(app.buttons["Open menu"].waitForExistence(timeout: 3))
    }

    func testAccountFormsCheckWithoutSending() {
        openMenu()
        app.buttons["Log in"].tap()
        XCTAssertTrue(app.staticTexts["Log in"].waitForExistence(timeout: 3))
        XCTAssertTrue(text(containing: "Nothing you type is sent").exists)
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
}
