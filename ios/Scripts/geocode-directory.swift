// Looks up map coordinates for the street addresses in Basirah/Directory/directory.json with
// Apple's geocoder and saves them in Scripts/coordinates.json, which export-directory.mjs then
// merges into the app's data. Addresses already in coordinates.json are not looked up again.
//
// Run from ios/:  swift Scripts/geocode-directory.swift

import CoreLocation
import Foundation

struct Coordinate: Codable {
    let latitude: Double
    let longitude: Double
}

struct Listing: Decodable {
    let name: String
    let address: String?
}

struct Directory: Decodable {
    let businesses: [Listing]
}

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let source = root.appendingPathComponent("Basirah/Directory/directory.json")
let target = root.appendingPathComponent("Scripts/coordinates.json")

// Greater Edmonton. A result outside it is a wrong match, not a listing.
let latitudes = 53.2...53.9
let longitudes = -114.1...(-113.0)

let directory = try JSONDecoder().decode(Directory.self, from: Data(contentsOf: source))
var known = (try? JSONDecoder().decode([String: Coordinate].self, from: Data(contentsOf: target))) ?? [:]
let addresses = Set(directory.businesses.compactMap(\.address))
known = known.filter { addresses.contains($0.key) }

let geocoder = CLGeocoder()
var skipped: [String] = []
for address in addresses.sorted() where known[address] == nil {
    guard address.contains(where: \.isNumber) else {
        skipped.append("no street address: \(address)")
        continue
    }
    do {
        let place = try await geocoder.geocodeAddressString(address).first?.location?.coordinate
        if let place, latitudes.contains(place.latitude), longitudes.contains(place.longitude) {
            known[address] = Coordinate(latitude: (place.latitude * 100_000).rounded() / 100_000,
                                        longitude: (place.longitude * 100_000).rounded() / 100_000)
            print("ok       \(address)")
        } else {
            skipped.append("outside Edmonton or no match: \(address)")
        }
    } catch {
        skipped.append("lookup failed (\(error.localizedDescription)): \(address)")
    }
    try await Task.sleep(for: .milliseconds(1300))
}

let encoder = JSONEncoder()
encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
try (encoder.encode(known) + Data("\n".utf8)).write(to: target)

skipped.forEach { print("skipped  \($0)") }
print("\(known.count) of \(addresses.count) addresses have coordinates -> \(target.path)")
