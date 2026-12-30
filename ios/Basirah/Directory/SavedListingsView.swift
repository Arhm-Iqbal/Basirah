import SwiftUI

struct SavedListingsView: View {
    @Environment(SavedListings.self) private var saved

    private let directory = CommunityDirectory.bundled

    var body: some View {
        let entries = directory?.entries.filter(saved.contains) ?? []
        Page {
            Text("Saved listings")
                .font(Brand.display(30))
                .tracking(-0.8)
                .accessibilityAddTraits(.isHeader)
            Text("Kept on this device and not sent to Basirah.")
                .foregroundStyle(Brand.muted)
            if entries.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Nothing saved yet.")
                        .font(.headline)
                    Text("Tap the bookmark on a listing to keep it here.")
                        .font(.subheadline)
                        .foregroundStyle(Brand.muted)
                }
                .surface()
            }
            ForEach(entries) { EntryCard(entry: $0) }
        }
    }
}
