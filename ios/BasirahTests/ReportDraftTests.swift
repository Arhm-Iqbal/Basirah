import XCTest
@testable import Basirah

final class ReportDraftTests: XCTestCase {
    func testOnlineDetailsNeedPlatformAndHarm() {
        var draft = ReportDraft()
        draft.route = .online
        XCTAssertEqual(Set(draft.errors(for: .onlineDetails).keys), [.onlinePlatform, .onlineHarm])

        draft.onlinePlatform = "reddit"
        draft.onlineHarms = ["threats"]
        XCTAssertTrue(draft.errors(for: .onlineDetails).isEmpty)
    }

    func testLinkIsOptionalButMustBeAWebLink() {
        var draft = ReportDraft()
        draft.onlinePlatform = "reddit"
        draft.onlineHarms = ["unsure"]
        for bad in ["not a link", "ftp://x.com", "https://"] {
            draft.onlineURL = bad
            XCTAssertEqual(Set(draft.errors(for: .onlineDetails).keys), [.onlineURL], bad)
        }
        for blank in ["", "   "] {
            draft.onlineURL = blank
            XCTAssertTrue(draft.errors(for: .onlineDetails).isEmpty)
        }
    }

    func testNormalizedURL() {
        XCTAssertEqual(ReportDraft.normalizedURL("x.com/a/status/1"), "https://x.com/a/status/1")
        XCTAssertEqual(ReportDraft.normalizedURL(" http://a.b "), "http://a.b")
        XCTAssertEqual(ReportDraft.normalizedURL("HTTPS://Example.com/p?q=1"), "HTTPS://Example.com/p?q=1")
        XCTAssertNil(ReportDraft.normalizedURL("two words"))
        XCTAssertNil(ReportDraft.normalizedURL("mailto://someone"))
    }

    func testLocationNeedsAKindOrAnAddress() {
        var draft = ReportDraft()
        XCTAssertNotNil(draft.errors(for: .location)[.locationKind])
        draft.locationAddress = "118 Ave and 82 St"
        XCTAssertTrue(draft.errors(for: .location).isEmpty)
        draft.locationAddress = "  "
        draft.locationKind = "transit"
        XCTAssertTrue(draft.errors(for: .location).isEmpty)
    }

    func testDescriptionNeedsTenCharacters() {
        var draft = ReportDraft()
        draft.description = "   short   "
        XCTAssertNotNil(draft.errors(for: .whatHappened)[.description])
        draft.description = "Ten chars."
        XCTAssertTrue(draft.errors(for: .whatHappened).isEmpty)
    }

    func testOptionalStepsNeverBlock() {
        XCTAssertTrue(ReportDraft().errors(for: .peopleAndTiming).isEmpty)
        XCTAssertTrue(ReportDraft().errors(for: .review).isEmpty)
    }

    func testStepsForEachRoute() {
        XCTAssertEqual(ReportStep.steps(for: .online), [.onlineDetails, .whatHappened, .review])
        XCTAssertEqual(ReportStep.steps(for: .inPerson), [.location, .peopleAndTiming, .whatHappened, .review])
    }

    func testReviewShowsOnlyAnswersForTheChosenRoute() {
        var draft = ReportDraft()
        draft.locationKind = "mosque"
        draft.route = .online
        draft.onlinePlatform = "x"
        draft.onlineHarms = ["threats", "harassment"]
        draft.onlineURL = "x.com/a"
        draft.description = "Someone posted a threat."
        XCTAssertEqual(draft.reviewRows.map(\.label),
                       ["Where it happened", "Site or app", "What happened online", "Link", "What happened"])
        XCTAssertEqual(draft.reviewRows[1].value, "X / Twitter")
        XCTAssertEqual(draft.reviewRows[2].value, "Harassment or repeated targeting, A threat of harm")
        XCTAssertEqual(draft.reviewRows[3].value, "https://x.com/a")

        draft.route = .inPerson
        draft.weapon = "unsure"
        XCTAssertEqual(draft.reviewRows.map(\.label),
                       ["Where it happened", "Kind of place", "Weapon", "What happened"])
        XCTAssertEqual(draft.reviewRows[2].value, "Not sure")
    }

    func testChoosingWhereItHappenedIsNotYetAnAnswer() {
        var draft = ReportDraft()
        XCTAssertFalse(draft.hasAnswers)
        draft.route = .online
        XCTAssertFalse(draft.hasAnswers)
        draft.onlineHarms = ["unsure"]
        XCTAssertTrue(draft.hasAnswers)
    }

    func testReviewRowLabelsAreUnique() {
        var draft = ReportDraft()
        draft.route = .inPerson
        draft.locationKind = "mosque"
        draft.locationName = "a"
        draft.locationAddress = "b"
        draft.target = "c"
        draft.responsibleParty = "d"
        draft.occurredOn = .now
        draft.occurredAt = .now
        draft.stillHappening = "yes"
        draft.witnesses = "no"
        draft.threats = "unsure"
        draft.weapon = "no"
        draft.description = "e"
        draft.otherDetails = "f"
        let labels = draft.reviewRows.map(\.label)
        XCTAssertEqual(labels.count, 14)
        XCTAssertEqual(Set(labels).count, labels.count)
    }
}
