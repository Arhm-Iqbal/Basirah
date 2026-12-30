import Foundation
import Observation

@Observable
final class SavedListings {
    private static let key = "directory.saved"

    private let defaults: UserDefaults
    private(set) var ids: Set<String>

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        ids = Set(defaults.stringArray(forKey: Self.key) ?? [])
    }

    func contains(_ entry: DirectoryEntry) -> Bool {
        ids.contains(entry.id)
    }

    func toggle(_ entry: DirectoryEntry) {
        if ids.remove(entry.id) == nil {
            ids.insert(entry.id)
        }
        defaults.set(ids.sorted(), forKey: Self.key)
    }
}
