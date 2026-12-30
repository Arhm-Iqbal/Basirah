import SwiftUI

struct DirectoryView: View {
    @State private var query = ""
    @State private var category = DirectoryCategory.businesses
    @State private var filter = CommunityDirectory.all
    @Environment(\.dynamicTypeSize) private var typeSize

    private let directory = CommunityDirectory.bundled

    var body: some View {
        Page {
            Wordmark(height: 44)
            Text(Destination.resources.title)
                .font(Brand.display(30))
                .tracking(-0.8)
                .accessibilityAddTraits(.isHeader)
            Text("Muslim-owned and halal businesses, health professionals, and lawyers in Edmonton.")
                .lineSpacing(5)
                .foregroundStyle(Brand.muted)
            if let directory {
                searchField
                if query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    browse(directory)
                } else {
                    results(directory.search(query))
                }
                CorrectionLink()
            } else {
                Text("The directory couldn’t be loaded.")
                    .surface()
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink(value: DirectoryRoute.saved) {
                    Label("Saved", systemImage: "bookmark")
                        .labelStyle(.titleAndIcon)
                }
            }
        }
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
                    .choice(selected: selected)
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

        let entries: [DirectoryEntry] = category == .businesses
            ? directory.businesses(ofType: filter).map(DirectoryEntry.business)
            : directory.professionals(in: category, facet: filter).map { .professional($0, category) }
        let total = entries.count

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

        ForEach(entries) { EntryCard(entry: $0) }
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
        ForEach(matches.businesses) { EntryCard(entry: .business($0)) }
        group(.health, count: matches.health.count)
        ForEach(matches.health) { EntryCard(entry: .professional($0, .health)) }
        group(.lawyers, count: matches.lawyers.count)
        ForEach(matches.lawyers) { EntryCard(entry: .professional($0, .lawyers)) }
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
}
