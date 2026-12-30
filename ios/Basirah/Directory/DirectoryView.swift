import SwiftUI

struct DirectoryView: View {
    @State private var query = ""
    @State private var category = DirectoryCategory.businesses
    @State private var filter = CommunityDirectory.all
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(LocationProvider.self) private var location

    private let directory = CommunityDirectory.bundled

    // A filter over a handful of listings is more to read than the listings themselves.
    private static let fewestListingsWorthFiltering = 8

    private var row: AnyLayout {
        typeSize > .large ? AnyLayout(VStackLayout(spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
    }

    var body: some View {
        Page {
            Wordmark(height: 44)
            PageTitle(text: Destination.resources.title)
            if let directory {
                searchBox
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
        .task { location.resume() }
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
                Text(item.label)
                    .choice(selected: selected)
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(selected ? .isSelected : [])
        }
    }

    private func filterMenu(_ options: [DirectoryOption]) -> some View {
        let current = filter == CommunityDirectory.all ? "All types" : filter
        return Menu {
            Picker(category.filterLabel, selection: $filter) {
                ForEach(options) { option in
                    Text(option.title).tag(option.label)
                }
            }
        } label: {
            HStack(spacing: 8) {
                Text(current)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Image(systemName: "chevron.up.chevron.down")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Brand.muted)
                    .accessibilityHidden(true)
            }
            .foregroundStyle(Brand.teal)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            .background(.white, in: RoundedRectangle(cornerRadius: 6))
            .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(Brand.teal.opacity(0.3)))
            .contentShape(Rectangle())
        }
        .accessibilityLabel(category.filterLabel)
        .accessibilityValue(current)
    }

    private var nearestButton: some View {
        let on = location.isOn
        return Button {
            if on {
                location.stop()
            } else {
                location.locate()
            }
        } label: {
            Label("Nearest", systemImage: on ? "location.fill" : "location")
                .padding(.horizontal, 8)
                .choice(selected: on, minHeight: 48)
                .fixedSize(horizontal: typeSize <= .large, vertical: false)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Sort by distance from me")
        .accessibilityInputLabels(["Nearest", "Sort by distance from me"])
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    @ViewBuilder private var locationNote: some View {
        switch location.status {
        case .off, .located:
            EmptyView()
        case .asking, .locating:
            note("Finding your location…")
        case .denied:
            VStack(alignment: .leading, spacing: 0) {
                note("Location is off for Basirah.")
                ContactLink(text: "Open Settings", address: UIApplication.openSettingsURLString)
            }
        case .failed:
            note("Couldn’t find your location. Try again.")
        }
    }

    private func note(_ text: String) -> some View {
        Text(text)
            .font(.footnote)
            .foregroundStyle(Brand.muted)
    }

    private func nearestFirst(_ businesses: [DirectoryBusiness]) -> [DirectoryBusiness] {
        location.place.map { businesses.nearest(to: $0) } ?? businesses
    }

    @ViewBuilder
    private func browse(_ directory: CommunityDirectory) -> some View {
        row { categoryButtons }

        let options = directory.options(for: category)
        let filterable = (options.first?.count ?? 0) >= Self.fewestListingsWorthFiltering
        let sortable = category == .businesses
        if filterable || sortable {
            row {
                if filterable {
                    filterMenu(options)
                }
                if sortable {
                    nearestButton
                }
            }
        }
        if sortable {
            locationNote
        }

        let entries: [DirectoryEntry] = category == .businesses
            ? nearestFirst(directory.businesses(ofType: filter)).map(DirectoryEntry.business)
            : directory.professionals(in: category, facet: filter).map { .professional($0, category) }
        let total = entries.count

        note("\(total) \(total == 1 ? "listing" : "listings")")
            .padding(.top, 8)
            .accessibilityAddTraits(.isHeader)

        ForEach(entries) { EntryCard(entry: $0) }
    }

    @ViewBuilder
    private func results(_ matches: DirectoryMatches) -> some View {
        note("\(matches.total) \(matches.total == 1 ? "match" : "matches")")
            .padding(.top, 8)
            .accessibilityAddTraits(.isHeader)

        if matches.total == 0 {
            Text("Try a service, business type or neighbourhood.")
                .surface()
        }
        group(.businesses, count: matches.businesses.count)
        ForEach(nearestFirst(matches.businesses)) { EntryCard(entry: .business($0)) }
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
