import SwiftUI

struct DirectoryView: View {
    @State private var query = ""
    @State private var category = DirectoryCategory.businesses
    @State private var filter = CommunityDirectory.all
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(LocationProvider.self) private var location

    private let directory = CommunityDirectory.bundled

    var body: some View {
        Page {
            Wordmark(height: 44)
            PageTitle(text: Destination.resources.title)
            Text("Muslim-owned and halal businesses, and health and legal services in Edmonton.")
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
        .task { location.resume() }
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
                Text(item.label)
                    .choice(selected: selected)
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(selected ? .isSelected : [])
        }
    }

    private func filterMenu(_ directory: CommunityDirectory) -> some View {
        let options = directory.options(for: category)
        let current = options.first { $0.label == filter }?.title ?? filter
        return VStack(alignment: .leading, spacing: 6) {
            Text(category.filterLabel)
                .font(.footnote)
                .foregroundStyle(Brand.muted)
                .accessibilityHidden(true)
            Menu {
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
    }

    private var nearby: some View {
        let on = location.isOn
        return VStack(alignment: .leading, spacing: 6) {
            Button {
                if on {
                    location.stop()
                } else {
                    location.locate()
                }
            } label: {
                Label(on ? "Nearest first" : "Sort by distance from me",
                      systemImage: on ? "location.fill" : "location")
                    .choice(selected: on)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Sort by distance from me")
            .accessibilityInputLabels(["Sort by distance from me", "Nearest first"])
            .accessibilityAddTraits(on ? .isSelected : [])

            Group {
                switch location.status {
                case .off:
                    Text("Uses your location on this device only. It is never sent anywhere.")
                case .asking, .locating:
                    Text("Finding your location…")
                case .located:
                    Text("Distances are in a straight line from where you are. Listings without a street address come last.")
                case .denied:
                    Text("Location is turned off for Basirah. You can allow it in Settings.")
                case .failed:
                    Text("Your location couldn’t be found. Try again in a moment.")
                }
            }
            .font(.footnote)
            .foregroundStyle(Brand.muted)
            if location.status == .denied {
                ContactLink(text: "Open Settings", address: UIApplication.openSettingsURLString)
            }
        }
    }

    private func nearestFirst(_ businesses: [DirectoryBusiness]) -> [DirectoryBusiness] {
        location.place.map { businesses.nearest(to: $0) } ?? businesses
    }

    @ViewBuilder
    private func browse(_ directory: CommunityDirectory) -> some View {
        let row = typeSize > .large ? AnyLayout(VStackLayout(spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
        row { categoryButtons }
        filterMenu(directory)
        if category == .businesses {
            nearby
        }

        let entries: [DirectoryEntry] = category == .businesses
            ? nearestFirst(directory.businesses(ofType: filter)).map(DirectoryEntry.business)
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
