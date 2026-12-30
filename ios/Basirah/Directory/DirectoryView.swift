import SwiftUI

struct DirectoryView: View {
    @State private var query = ""
    @State private var category = DirectoryCategory.businesses
    @State private var filter = CommunityDirectory.all
    @Environment(\.dynamicTypeSize) private var typeSize

    private let directory = CommunityDirectory.bundled

    var body: some View {
        ScrollView {
            // Not lazy: a lazy stack drops cards from the accessibility tree when larger text
            // pushes them off screen.
            VStack(alignment: .leading, spacing: 16) {
                Wordmark(height: 44)
                Text(Destination.resources.title)
                    .font(Brand.display(30))
                    .tracking(-0.8)
                    .accessibilityAddTraits(.isHeader)
                Text(Destination.resources.message)
                    .lineSpacing(5)
                    .foregroundStyle(Brand.muted)
                if let directory {
                    searchField
                    if query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        browse(directory)
                    } else {
                        results(directory.search(query))
                    }
                    correction
                } else {
                    Text("The directory couldn’t be loaded.")
                        .surface()
                }
            }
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

    private var searchField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Search by name, service or area")
                .font(.footnote)
                .foregroundStyle(Brand.muted)
                .accessibilityHidden(true)
            searchBox
        }
    }

    private var searchBox: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Brand.muted)
                .accessibilityHidden(true)
            TextField("Search", text: $query, prompt: Text("Search").foregroundStyle(Brand.muted))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .accessibilityLabel("Search by name, service or area")
            if !query.isEmpty {
                Button { query = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                        .accessibilityHidden(true)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .foregroundStyle(Brand.muted)
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.leading, 12)
        .padding(.trailing, query.isEmpty ? 12 : 0)
        .frame(minHeight: 48)
        .background(.white, in: RoundedRectangle(cornerRadius: 6))
        .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(Brand.teal.opacity(0.3)))
    }

    private var categoryButtons: some View {
        ForEach(DirectoryCategory.allCases) { item in
            let selected = item == category
            Button {
                category = item
                filter = CommunityDirectory.all
            } label: {
                Text(item.rawValue)
                    .font(.subheadline.weight(.semibold))
                    .padding(8)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .foregroundStyle(selected ? Color.white : Brand.teal)
                    .background(selected ? Brand.teal : Color.white, in: RoundedRectangle(cornerRadius: 6))
                    .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(Brand.teal.opacity(0.3)))
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(selected ? .isSelected : [])
        }
    }

    @ViewBuilder
    private func browse(_ directory: CommunityDirectory) -> some View {
        let row = typeSize > .xLarge ? AnyLayout(VStackLayout(spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
        row { categoryButtons }

        VStack(alignment: .leading, spacing: 6) {
            Text(category.filterLabel)
                .font(.footnote)
                .foregroundStyle(Brand.muted)
                .accessibilityHidden(true)
            Picker(category.filterLabel, selection: $filter) {
                ForEach(directory.options(for: category)) { option in
                    Text("\(option.label) (\(option.count))").tag(option.label)
                }
            }
            .pickerStyle(.menu)
            .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            .padding(.horizontal, 4)
            .background(.white, in: RoundedRectangle(cornerRadius: 6))
            .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(Brand.teal.opacity(0.2)))
        }

        let businesses = category == .businesses ? directory.businesses(ofType: filter) : []
        let people = category == .businesses ? [] : directory.professionals(in: category, facet: filter)
        let total = businesses.count + people.count

        VStack(alignment: .leading, spacing: 8) {
            Text(category.title)
                .font(Brand.display(22))
                .tracking(-0.5)
                .foregroundStyle(Brand.teal)
                .accessibilityAddTraits(.isHeader)
            Text("\(total) \(total == 1 ? "entry" : "entries"), compiled \(directory.compiled) from public sources.")
            Text(directory.notice(for: category))
        }
        .font(.footnote)
        .foregroundStyle(Brand.muted)
        .padding(.top, 8)

        ForEach(businesses) { BusinessCard(business: $0) }
        ForEach(people) { ProfessionalCard(person: $0) }
    }

    @ViewBuilder
    private func results(_ matches: DirectoryMatches) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Search results")
                .font(Brand.display(22))
                .tracking(-0.5)
                .accessibilityAddTraits(.isHeader)
            Text("\(matches.total) \(matches.total == 1 ? "match" : "matches") across the full directory")
                .font(.footnote)
                .foregroundStyle(Brand.muted)
        }
        .padding(.top, 8)

        if matches.total == 0 {
            VStack(alignment: .leading, spacing: 6) {
                Text("No resources match that search.")
                    .font(.headline)
                Text("Try a broader service, profession, business type, or neighbourhood.")
                    .font(.subheadline)
                    .foregroundStyle(Brand.muted)
            }
            .surface()
        }
        group(.businesses, count: matches.businesses.count)
        ForEach(matches.businesses) { BusinessCard(business: $0) }
        group(.health, count: matches.health.count)
        ForEach(matches.health) { ProfessionalCard(person: $0) }
        group(.lawyers, count: matches.lawyers.count)
        ForEach(matches.lawyers) { ProfessionalCard(person: $0) }
    }

    @ViewBuilder
    private func group(_ category: DirectoryCategory, count: Int) -> some View {
        if count > 0 {
            Text("\(category.title) (\(count))")
                .font(.headline)
                .padding(.top, 8)
                .accessibilityAddTraits(.isHeader)
        }
    }

    private var correction: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Spotted a listing that needs correcting?")
                .font(.subheadline)
                .foregroundStyle(Brand.muted)
            if let url = URL(string: "mailto:contact@basirah.ca") {
                Link("Email a correction", destination: url)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Brand.rust)
                    .frame(minHeight: 44)
            }
        }
        .padding(.top, 8)
    }
}

private struct BusinessCard: View {
    let business: DirectoryBusiness

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(business.name)
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            Text(business.category)
                .font(.subheadline)
                .foregroundStyle(Brand.muted)
            if let address = business.address {
                Text(address)
                    .font(.subheadline)
            }
            if let website = business.website {
                ContactLink(text: website.strippingScheme, address: website)
            }
            Text(business.basis)
                .font(.footnote)
                .foregroundStyle(Brand.muted)
        }
        .surface()
    }
}

private struct ProfessionalCard: View {
    let person: DirectoryProfessional

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(person.name)
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            Text(person.confidence)
                .font(.caption.weight(.medium))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Brand.cream, in: Capsule())
                .accessibilityLabel("Evidence: \(person.confidence)")
            Text(person.role)
                .font(.subheadline.weight(.medium))
            Text(person.specialty)
                .font(.subheadline)
                .foregroundStyle(Brand.muted)
            if let organization = person.organization {
                Text(organization)
                    .font(.subheadline)
            }
            if let website = person.website {
                ContactLink(text: website.strippingScheme, address: website)
            }
            if let email = person.email {
                ContactLink(text: email, address: "mailto:\(email)")
            }
            Text(person.basis)
                .font(.footnote)
                .foregroundStyle(Brand.muted)
        }
        .surface()
    }
}

private struct ContactLink: View {
    let text: String
    let address: String

    var body: some View {
        if let url = URL(string: address) {
            Link(destination: url) {
                Text(text)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Brand.rust)
                    .multilineTextAlignment(.leading)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
        } else {
            Text(text)
                .font(.subheadline)
        }
    }
}

private extension String {
    var strippingScheme: String {
        replacingOccurrences(of: #"^https?://|/$"#, with: "", options: .regularExpression)
    }
}

private extension View {
    func surface() -> some View {
        frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(.white, in: RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Brand.teal.opacity(0.2)))
    }
}
