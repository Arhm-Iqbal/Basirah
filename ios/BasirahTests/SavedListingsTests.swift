import XCTest
@testable import Basirah

final class SavedListingsTests: XCTestCase {
    private let suite = "SavedListingsTests"
    private var defaults: UserDefaults!

    override func setUpWithError() throws {
        defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
    }

    func testToggleSavesAndRemovesAcrossLaunches() throws {
        let entry = try XCTUnwrap(CommunityDirectory.bundled?.entries.first)
        let saved = SavedListings(defaults: defaults)
        XCTAssertFalse(saved.contains(entry))

        saved.toggle(entry)
        XCTAssertTrue(saved.contains(entry))
        XCTAssertTrue(SavedListings(defaults: defaults).contains(entry))

        saved.toggle(entry)
        XCTAssertFalse(saved.contains(entry))
        XCTAssertFalse(SavedListings(defaults: defaults).contains(entry))
    }
}
