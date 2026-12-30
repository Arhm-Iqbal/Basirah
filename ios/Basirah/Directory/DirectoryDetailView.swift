import SwiftUI

struct DirectoryDetailView: View {
    let entry: DirectoryEntry

    @Environment(SavedListings.self) private var saved
    @Environment(\.dynamicTypeSize) private var typeSize

    private let directory = CommunityDirectory.bundled

    var body: some View {
        Page {
            VStack(alignment: .leading, spacing: 8) {
                Text(entry.name)
                    .font(Brand.display(28))
                    .tracking(-0.7)
                    .accessibilityAddTraits(.isHeader)
                Text(entry.summary)
                    .foregroundStyle(Brand.muted)
                if case .professional(let person, _) = entry {
                    EvidenceBadge(text: person.confidence)
                }
            }
            actions
            contact.surface()
            evidence.surface()
            CorrectionLink()
        }
    }

    private var actions: some View {
        let row = typeSize > .xLarge ? AnyLayout(VStackLayout(spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
        let isSaved = saved.contains(entry)
        return row {
            Button { saved.toggle(entry) } label: {
                Label(isSaved ? "Saved" : "Save listing", systemImage: isSaved ? "bookmark.fill" : "bookmark")
                    .choice(selected: isSaved, minHeight: 48)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isSaved ? "Remove from saved" : "Save listing")
            ShareLink(item: entry.shareText) {
                Label("Share", systemImage: "square.and.arrow.up")
                    .choice(selected: false, minHeight: 48)
            }
            .buttonStyle(.plain)
        }
    }

    private var contact: some View {
        VStack(alignment: .leading, spacing: 12) {
            switch entry {
            case .business(let business):
                if let address = business.address {
                    field("Address", address)
                }
                if let directions = business.directionsURL {
                    ContactLink(text: "Directions", address: directions.absoluteString)
                        .accessibilityLabel("Directions to \(business.name)")
                }
                if let website = business.website {
                    link("Website", text: website.strippingScheme, address: website)
                }
                if business.address == nil, business.website == nil {
                    Text("No contact details are listed.")
                        .foregroundStyle(Brand.muted)
                }
            case .professional(let person, _):
                field("Specialty", person.specialty)
                if let organization = person.organization {
                    field("Organization", organization)
                }
                if let website = person.website {
                    link("Website", text: website.strippingScheme, address: website)
                }
                if let email = person.email {
                    link("Email", text: email, address: "mailto:\(email)")
                }
            }
        }
    }

    private var evidence: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Why it’s listed")
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            Text(entry.basis)
            if let directory {
                Group {
                    Text(directory.notice(for: entry.category))
                    Text("Compiled \(directory.compiled) from public sources.")
                }
                .font(.footnote)
                .foregroundStyle(Brand.muted)
            }
        }
    }

    private func field(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.footnote)
                .foregroundStyle(Brand.muted)
            Text(value)
                .textSelection(.enabled)
        }
        .accessibilityElement(children: .combine)
    }

    private func link(_ label: String, text: String, address: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(label)
                .font(.footnote)
                .foregroundStyle(Brand.muted)
                .accessibilityHidden(true)
            ContactLink(text: text, address: address)
                .accessibilityLabel("\(label), \(text)")
        }
    }
}
