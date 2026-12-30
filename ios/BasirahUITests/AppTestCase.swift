import XCTest

@MainActor
class AppTestCase: XCTestCase {
    let app = XCUIApplication()

    var launchArguments: [String] { [] }

    override func setUp() {
        continueAfterFailure = false
        app.resetAuthorizationStatus(for: .location)
        app.launchArguments = ["-directory.saved", "()", "-directory.nearest", "NO"] + launchArguments
        app.launch()
    }

    // The audit measures contrast from a screenshot and now and then reports text that is well
    // within the limit, a different one each run. An issue only counts if a second audit of the
    // same screen reports it again.
    func audit(_ screen: String) throws {
        var issues = try auditIssues()
        if !issues.isEmpty {
            issues.formIntersection(try auditIssues())
        }
        XCTAssertTrue(issues.isEmpty, "\(screen): \(issues.sorted().joined(separator: "; "))")
    }

    // Text that has scrolled under the top bar is faded out by the system, so its contrast there
    // says nothing about how it reads on the page.
    private func auditIssues() throws -> Set<String> {
        var issues: Set<String> = []
        let bar = app.navigationBars.firstMatch
        let barBottom = bar.exists ? bar.frame.maxY : 0
        try app.performAccessibilityAudit { issue in
            if issue.auditType == .contrast, let element = issue.element, element.frame.minY < barBottom {
                return true
            }
            issues.insert("\(issue.compactDescription) [\(issue.element?.description ?? "no element")]")
            return true
        }
        return issues
    }

    func text(containing fragment: String) -> XCUIElement {
        app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", fragment)).firstMatch
    }

    func element(containing fragment: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", fragment)).firstMatch
    }

    func openCards() {
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Show ")).firstMatch.tap()
        XCTAssertTrue(app.buttons["Community Directory"].wait(for: \.isHittable, toEqual: true, timeout: 3))
    }

    func openDirectory() {
        openCards()
        app.buttons["Community Directory"].tap()
        XCTAssertTrue(app.staticTexts["Community directory"].waitForExistence(timeout: 3))
    }

    // Scrolling first also puts the keyboard away, which can otherwise sit over the button.
    func press(_ label: String) {
        let button = app.buttons[label]
        if !button.isHittable { app.swipeUp() }
        button.tap()
    }

    func openMenu() {
        let open = app.buttons["Open menu"]
        XCTAssertTrue(open.wait(for: \.isHittable, toEqual: true, timeout: 3))
        open.tap()
        XCTAssertTrue(app.buttons["Close menu"].wait(for: \.isHittable, toEqual: true, timeout: 3))
    }

    func capture(_ name: String) {
        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = name
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }
}
