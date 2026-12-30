import CoreLocation
import XCTest
@testable import Basirah

final class DirectoryTests: XCTestCase {
    private var directory: CommunityDirectory!

    override func setUpWithError() throws {
        directory = try XCTUnwrap(CommunityDirectory.bundled)
    }

    func testBundledDataLoads() {
        XCTAssertFalse(directory.businesses.isEmpty)
        XCTAssertFalse(directory.healthProfessionals.isEmpty)
        XCTAssertFalse(directory.lawyers.isEmpty)
        XCTAssertFalse(directory.compiled.isEmpty)
        XCTAssertFalse(directory.businessNotice.isEmpty)
        XCTAssertFalse(directory.professionalNotice.isEmpty)
    }

    // Saved listings, list rows and navigation all key on these.
    func testEntryIdsAreUnique() {
        let ids = directory.entries.map(\.id)
        XCTAssertEqual(Set(ids).count, ids.count)
    }

    func testBusinessTypeIsTheFirstPartOfTheCategory() throws {
        let business = try decode(#"{"name":"A","category":"Restaurant - Lebanese","basis":"b"}"#)
        XCTAssertEqual(business.type, "Restaurant")
        XCTAssertEqual(try decode(#"{"name":"A","category":"Grocery / Butcher","basis":"b"}"#).type, "Grocery")
        XCTAssertEqual(try decode(#"{"name":"A","category":"Halal-certified bakery","basis":"b"}"#).type,
                       "Halal-certified bakery")
    }

    func testDirectionsNeedAPlacedStreetAddress() throws {
        let placed = try decode(
            #"{"name":"A","category":"Bakery","basis":"b","address":"3418 99 St NW, Edmonton, AB","latitude":53.46,"longitude":-113.48}"#
        )
        XCTAssertEqual(placed.directionsURL?.absoluteString,
                       "https://maps.apple.com/?daddr=3418%2099%20St%20NW,%20Edmonton,%20AB")
        XCTAssertNil(try decode(#"{"name":"A","category":"Bakery","basis":"b","address":"Edmonton, AB"}"#).directionsURL)
        XCTAssertNil(try decode(#"{"name":"A","category":"Bakery","basis":"b"}"#).directionsURL)
    }

    func testOptionsStartWithAllAndAddUpForBusinesses() {
        for category in DirectoryCategory.allCases {
            let options = directory.options(for: category)
            XCTAssertEqual(options.first?.label, CommunityDirectory.all)
            XCTAssertFalse(options.contains { $0.count == 0 })
            XCTAssertEqual(Set(options.map(\.label)).count, options.count)
        }
        let business = directory.options(for: .businesses)
        XCTAssertEqual(business[0].count, directory.businesses.count)
        XCTAssertEqual(business.dropFirst().map(\.count).reduce(0, +), directory.businesses.count)
    }

    func testEveryOptionFiltersToItsCount() {
        for option in directory.options(for: .businesses) {
            XCTAssertEqual(directory.businesses(ofType: option.label).count, option.count, option.label)
        }
        for category in [DirectoryCategory.health, .lawyers] {
            for option in directory.options(for: category) {
                XCTAssertEqual(directory.professionals(in: category, facet: option.label).count,
                               option.count, option.label)
            }
        }
    }

    func testSearch() throws {
        XCTAssertEqual(directory.search("   ").total, 0)
        XCTAssertEqual(directory.search("zzzzqq").total, 0)

        let name = try XCTUnwrap(directory.businesses.first?.name)
        XCTAssertTrue(directory.search(name.uppercased()).businesses.contains { $0.name == name })

        XCTAssertEqual(directory.search("lawyer").lawyers.count, directory.lawyers.count)
        XCTAssertEqual(directory.search("healthcare").health.count, directory.healthProfessionals.count)
        XCTAssertEqual(directory.search("businesses").businesses.count, directory.businesses.count)
    }

    func testSharedTextLeavesOutWhyAnEntryIsListed() throws {
        let person = try XCTUnwrap(directory.lawyers.first)
        let text = DirectoryEntry.professional(person, .lawyers).shareText
        XCTAssertTrue(text.contains(person.name))
        XCTAssertFalse(text.contains(person.basis))
    }

    func testNearestFirstPutsUnlocatedListingsLastInTheirUsualOrder() throws {
        let listings = try [
            decode(#"{"name":"Far","category":"c","basis":"b","latitude":53.60,"longitude":-113.49}"#),
            decode(#"{"name":"Nowhere 1","category":"c","basis":"b"}"#),
            decode(#"{"name":"Near","category":"c","basis":"b","latitude":53.545,"longitude":-113.49}"#),
            decode(#"{"name":"Nowhere 2","category":"c","basis":"b"}"#),
        ]
        let downtown = CLLocation(latitude: 53.5444, longitude: -113.4909)
        XCTAssertEqual(listings.nearest(to: downtown).map(\.name), ["Near", "Far", "Nowhere 1", "Nowhere 2"])
    }

    func testMostBusinessesHaveCoordinatesInGreaterEdmonton() {
        let located = directory.businesses.compactMap(\.location)
        XCTAssertGreaterThan(located.count, directory.businesses.count * 9 / 10)
        for place in located {
            XCTAssertTrue((53.2...53.9).contains(place.coordinate.latitude))
            XCTAssertTrue((-114.1...(-113.0)).contains(place.coordinate.longitude))
        }
    }

    private func decode(_ json: String) throws -> DirectoryBusiness {
        try JSONDecoder().decode(DirectoryBusiness.self, from: Data(json.utf8))
    }
}
