import CoreLocation
import Foundation

struct DirectoryBusiness: Decodable, Identifiable, Hashable {
    let name: String
    let category: String
    let address: String?
    let website: String?
    let basis: String
    let latitude: Double?
    let longitude: Double?

    var id: String { "\(name)|\(address ?? "")" }

    var location: CLLocation? {
        guard let latitude, let longitude else { return nil }
        return CLLocation(latitude: latitude, longitude: longitude)
    }

    // Only a listing that could be placed on the map has an address Maps can route to.
    var directionsURL: URL? {
        guard let address, location != nil else { return nil }
        var link = URLComponents(string: "https://maps.apple.com/")
        link?.queryItems = [URLQueryItem(name: "daddr", value: address)]
        return link?.url
    }

    // Categories are written "Type - Subtype" or "Type / Subtype"; people browse by the first part.
    var type: String {
        let end = category.range(of: #"\s+[-/]\s+"#, options: .regularExpression)?.lowerBound
        return category[..<(end ?? category.endIndex)].trimmingCharacters(in: .whitespaces)
    }
}

struct DirectoryProfessional: Decodable, Identifiable, Hashable {
    let name: String
    let role: String
    let specialty: String
    let organization: String?
    let website: String?
    let email: String?
    let basis: String
    let confidence: String

    var id: String { name }
}

enum DirectoryCategory: String, CaseIterable, Identifiable {
    case businesses = "Businesses"
    case health = "Health"
    case lawyers = "Lawyers"

    var id: Self { self }

    var label: String {
        self == .lawyers ? "Legal" : rawValue
    }

    var title: String {
        switch self {
        case .businesses: rawValue
        case .health: "Health services"
        case .lawyers: "Legal services"
        }
    }

    var filterLabel: String {
        switch self {
        case .businesses: "Business type"
        case .health: "Discipline"
        case .lawyers: "Practice area"
        }
    }
}

struct DirectoryOption: Identifiable, Hashable {
    let label: String
    let count: Int

    var id: String { label }
    var title: String { "\(label) (\(count))" }
}

struct DirectoryMatches {
    var businesses: [DirectoryBusiness] = []
    var health: [DirectoryProfessional] = []
    var lawyers: [DirectoryProfessional] = []

    var total: Int { businesses.count + health.count + lawyers.count }
}

// Roles and practice areas are free text, so a professional is matched to facets by keyword
// and can carry several.
private struct Facet {
    let label: String
    let pattern: String

    func matches(_ person: DirectoryProfessional) -> Bool {
        "\(person.role) \(person.specialty)"
            .range(of: pattern, options: [.regularExpression, .caseInsensitive]) != nil
    }
}

private let healthFacets = [
    Facet(label: "Psychology", pattern: "psycholog"),
    Facet(label: "Counselling", pattern: "counsell|therapist|psychotherap"),
    Facet(label: "Social work", pattern: "social worker"),
    Facet(label: "Medical & dental", pattern: "dentist|dental|physician|surgeon|optometrist"),
    Facet(label: "Nutrition", pattern: "dietitian|nutrition"),
    Facet(label: "Hijama", pattern: "hijama|cupping"),
    Facet(label: "Organizations", pattern: "organization"),
]

private let lawFacets = [
    Facet(label: "Wills & estates", pattern: "will|estate"),
    Facet(label: "Family", pattern: "family|matrimonial|divorce|nikah"),
    Facet(label: "Immigration", pattern: "immigration|refugee"),
    Facet(label: "Personal injury", pattern: "personal injury"),
    Facet(label: "Real estate", pattern: "real estate"),
    Facet(label: "Civil litigation", pattern: "litigation"),
    Facet(label: "Corporate & commercial", pattern: "corporate|commercial|business law|banking"),
    Facet(label: "Criminal", pattern: "criminal"),
    Facet(label: "Employment & rights", pattern: "employment|human rights|labour"),
    Facet(label: "Administrative", pattern: "administrative|regulatory|public law|aboriginal"),
    Facet(label: "Organizations", pattern: "organization"),
]

struct CommunityDirectory: Decodable {
    static let all = "All"

    let compiled: String
    let businessNotice: String
    let professionalNotice: String
    let businesses: [DirectoryBusiness]
    let healthProfessionals: [DirectoryProfessional]
    let lawyers: [DirectoryProfessional]

    static let bundled: CommunityDirectory? = Bundle.main
        .url(forResource: "directory", withExtension: "json")
        .flatMap { try? CommunityDirectory(contentsOf: $0) }

    init(contentsOf url: URL) throws {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        self = try decoder.decode(CommunityDirectory.self, from: Data(contentsOf: url))
    }

    func notice(for category: DirectoryCategory) -> String {
        category == .businesses ? businessNotice : professionalNotice
    }

    func professionals(in category: DirectoryCategory) -> [DirectoryProfessional] {
        category == .lawyers ? lawyers : healthProfessionals
    }

    // Counts cover the whole category so an option always says how much sits behind it.
    func options(for category: DirectoryCategory) -> [DirectoryOption] {
        switch category {
        case .businesses:
            let counts = Dictionary(grouping: businesses, by: \.type).mapValues(\.count)
            let types = counts.sorted { $0.value != $1.value ? $0.value > $1.value : $0.key < $1.key }
            return [DirectoryOption(label: Self.all, count: businesses.count)]
                + types.map { DirectoryOption(label: $0.key, count: $0.value) }
        case .health, .lawyers:
            let people = professionals(in: category)
            let options = facets(for: category).map { facet in
                DirectoryOption(label: facet.label, count: people.filter(facet.matches).count)
            }
            return [DirectoryOption(label: Self.all, count: people.count)]
                + options.filter { $0.count > 0 }
        }
    }

    func businesses(ofType type: String) -> [DirectoryBusiness] {
        type == Self.all ? businesses : businesses.filter { $0.type == type }
    }

    func professionals(in category: DirectoryCategory, facet label: String) -> [DirectoryProfessional] {
        let people = professionals(in: category)
        guard label != Self.all else { return people }
        let chosen = facets(for: category).filter { $0.label == label }
        return people.filter { person in chosen.contains { $0.matches(person) } }
    }

    func search(_ text: String) -> DirectoryMatches {
        let query = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return DirectoryMatches() }
        func found(_ fields: [String?]) -> Bool {
            fields.contains { $0?.lowercased().contains(query) == true }
        }
        func found(_ person: DirectoryProfessional, _ category: DirectoryCategory, _ words: String) -> Bool {
            let labels = facets(for: category).filter { $0.matches(person) }.map(\.label)
            return found([
                person.name, person.role, person.specialty, person.organization, person.website,
                person.email, person.basis, labels.joined(separator: " "), words,
            ])
        }
        return DirectoryMatches(
            businesses: businesses.filter {
                found([$0.name, $0.category, $0.address, $0.website, $0.basis, "business businesses"])
            },
            health: healthProfessionals.filter {
                found($0, .health, "health healthcare professional professionals")
            },
            lawyers: lawyers.filter {
                found($0, .lawyers, "lawyer lawyers legal professional professionals")
            }
        )
    }

    private func facets(for category: DirectoryCategory) -> [Facet] {
        category == .lawyers ? lawFacets : healthFacets
    }
}

enum DirectoryEntry: Hashable, Identifiable {
    case business(DirectoryBusiness)
    case professional(DirectoryProfessional, DirectoryCategory)

    var id: String {
        switch self {
        case .business(let business): "business:\(business.id)"
        case .professional(let person, let category): "\(category.rawValue.lowercased()):\(person.id)"
        }
    }

    var category: DirectoryCategory {
        switch self {
        case .business: .businesses
        case .professional(_, let category): category
        }
    }

    var name: String {
        switch self {
        case .business(let business): business.name
        case .professional(let person, _): person.name
        }
    }

    var summary: String {
        switch self {
        case .business(let business): business.category
        case .professional(let person, _): person.role
        }
    }

    var basis: String {
        switch self {
        case .business(let business): business.basis
        case .professional(let person, _): person.basis
        }
    }

    // Leaves out the evidence for why someone is listed, so a shared listing carries only
    // their public contact details.
    var shareText: String {
        let lines: [String?] = switch self {
        case .business(let business):
            [business.name, business.category, business.address, business.website]
        case .professional(let person, _):
            [person.name, person.role, person.organization, person.website, person.email]
        }
        return lines.compactMap { $0 }.joined(separator: "\n") + "\n\nFrom the Basirah community directory."
    }
}

extension Array where Element == DirectoryBusiness {
    // Listings without a street address have no distance, so they go last in their usual order.
    func nearest(to place: CLLocation) -> [DirectoryBusiness] {
        enumerated()
            .map { (offset: $0.offset, business: $0.element, distance: $0.element.location?.distance(from: place)) }
            .sorted { first, second in
                switch (first.distance, second.distance) {
                case let (near?, far?) where near != far: near < far
                case (_?, nil): true
                case (nil, _?): false
                default: first.offset < second.offset
                }
            }
            .map(\.business)
    }
}

enum DirectoryRoute: Hashable {
    case entry(DirectoryEntry)
    case saved
}

extension CommunityDirectory {
    var entries: [DirectoryEntry] {
        businesses.map(DirectoryEntry.business)
            + healthProfessionals.map { .professional($0, .health) }
            + lawyers.map { .professional($0, .lawyers) }
    }
}
