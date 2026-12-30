import XCTest
@testable import Basirah

final class AppFeaturesTests: XCTestCase {
    func testReleasedBuildLeavesOutUnconnectedScreens() {
        XCTAssertEqual(Destination.menu(for: .released), [.resources, .privacy])
        XCTAssertEqual(Destination.footer(for: .released), [.resources, .privacy])
    }

    func testEverythingShowsReportingAndAccounts() {
        XCTAssertEqual(Destination.menu(for: .everything), [.resources, .report, .login, .signup, .privacy])
        XCTAssertEqual(Destination.footer(for: .everything), [.resources, .report, .privacy])
    }
}
