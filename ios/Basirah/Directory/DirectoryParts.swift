import SwiftUI

struct DirectoryPage<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        ScrollView {
            // Not lazy: a lazy stack drops cards from the accessibility tree when larger text
            // pushes them off screen.
            VStack(alignment: .leading, spacing: 16, content: content)
                .frame(maxWidth: 560, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.vertical, 24)
                .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.immediately)
        .background(PageBackground().ignoresSafeArea())
        .foregroundStyle(Brand.teal)
        .tint(Brand.rust)
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct EntryCard: View {
    let entry: DirectoryEntry

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            NavigationLink(value: DirectoryRoute.entry(entry)) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(entry.name)
                        .font(.headline)
                    switch entry {
                    case .business(let business):
                        Text(business.category)
                            .font(.subheadline)
                            .foregroundStyle(Brand.muted)
                        if let address = business.address {
                            Text(address)
                                .font(.subheadline)
                        }
                    case .professional(let person, _):
                        EvidenceBadge(text: person.confidence)
                        Text(person.role)
                            .font(.subheadline.weight(.medium))
                        Text(person.specialty)
                            .font(.subheadline)
                            .foregroundStyle(Brand.muted)
                        if let organization = person.organization {
                            Text(organization)
                                .font(.subheadline)
                        }
                    }
                    Text(entry.basis)
                        .font(.footnote)
                        .foregroundStyle(Brand.muted)
                    HStack(spacing: 4) {
                        Text("Details")
                        Image(systemName: "chevron.right")
                            .imageScale(.small)
                            .accessibilityHidden(true)
                    }
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Brand.rust)
                    .padding(.top, 4)
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(entry.name)
            .accessibilityValue(entry.summary)
            .accessibilityHint("Shows details")

            SaveButton(entry: entry)
                .padding(.top, -10)
                .padding(.trailing, -10)
        }
        .surface()
    }
}

struct SaveButton: View {
    @Environment(SavedListings.self) private var saved
    let entry: DirectoryEntry

    var body: some View {
        let isSaved = saved.contains(entry)
        Button { saved.toggle(entry) } label: {
            Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                .accessibilityHidden(true)
                .font(.body.weight(.medium))
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(isSaved ? Brand.rust : Brand.muted)
        .accessibilityLabel(isSaved ? "Remove \(entry.name) from saved" : "Save \(entry.name)")
    }
}

struct EvidenceBadge: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.caption.weight(.medium))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Brand.cream, in: Capsule())
            .accessibilityLabel("Evidence: \(text)")
    }
}

struct ContactLink: View {
    let text: String
    let address: String

    var body: some View {
        if let url = URL(string: address) {
            Link(destination: url) {
                Text(text)
                    .font(.body.weight(.medium))
                    .foregroundStyle(Brand.rust)
                    .multilineTextAlignment(.leading)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
        } else {
            Text(text)
        }
    }
}

struct CorrectionLink: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Spotted a listing that needs correcting?")
                .font(.subheadline)
                .foregroundStyle(Brand.muted)
            ContactLink(text: "Email a correction", address: "mailto:contact@basirah.ca")
        }
        .padding(.top, 8)
    }
}

extension String {
    var strippingScheme: String {
        replacingOccurrences(of: #"^https?://|/$"#, with: "", options: .regularExpression)
    }
}

extension View {
    func surface() -> some View {
        frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(.white, in: RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Brand.teal.opacity(0.2)))
    }

    func choice(selected: Bool, minHeight: CGFloat = 44) -> some View {
        font(.subheadline.weight(.semibold))
            .padding(8)
            .frame(maxWidth: .infinity, minHeight: minHeight)
            .foregroundStyle(selected ? Color.white : Brand.teal)
            .background(selected ? Brand.teal : Color.white, in: RoundedRectangle(cornerRadius: 6))
            .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(Brand.teal.opacity(0.3)))
    }
}
