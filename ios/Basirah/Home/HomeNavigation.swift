import SwiftUI

enum HomeFocus: Hashable {
    case menuButton, closeMenu
}

struct HomeMenu: View {
    let focus: AccessibilityFocusState<HomeFocus?>.Binding
    let close: () -> Void

    @Environment(\.features) private var features
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        ScrollView {
            VStack(spacing: 4) {
                HStack {
                    Wordmark(height: 40)
                    Spacer()
                    Button(action: close) {
                        Image(systemName: "xmark")
                            .accessibilityHidden(true)
                            .font(.headline)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel("Close menu")
                    .accessibilityFocused(focus, equals: .closeMenu)
                }
                .padding(.bottom, 16)
                ForEach(Destination.menu(for: features), id: \.self) { item in
                    NavigationLink(value: item) {
                        Text(item.rawValue)
                            .font(.headline)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                }
                NavigationLink(value: Destination.resources) {
                    Text("Find support").primaryAction()
                }
                .padding(.top, 12)
            }
            .padding(20)
        }
        .frame(maxWidth: typeSize.isAccessibilitySize ? .infinity : 288)
        .background {
            Color.white.ignoresSafeArea()
                .shadow(color: .black.opacity(0.12), radius: 14, x: -5)
        }
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape, close)
    }
}

struct HomeActions: View {
    @Environment(\.features) private var features

    var body: some View {
        VStack(spacing: 24) {
            card(.resources, icon: "lifepreserver", title: "Find Support",
                 description: "Browse the Edmonton directory of Muslim-owned and halal businesses, and health and legal services.",
                 action: "Find support")
            if features.reporting {
                card(.report, icon: "exclamationmark.shield", title: "Report an Incident",
                     description: "Document online or in-person Islamophobia, threats, discrimination, harassment, or other safety concerns.",
                     action: "Make a report")
            }
        }
        .frame(maxWidth: 560)
        .padding(.horizontal, 16)
        .padding(.vertical, 64)
        .frame(maxWidth: .infinity)
        .background(PageBackground())
    }

    private func card(_ destination: Destination, icon: String, title: String,
                      description: String, action: String) -> some View {
        NavigationLink(value: destination) {
            VStack(alignment: .leading, spacing: 0) {
                Image(systemName: icon)
                    .font(.system(size: 36, weight: .medium))
                    .foregroundStyle(Brand.rust)
                    .frame(height: 40)
                    .accessibilityHidden(true)
                Text(title)
                    .font(Brand.display(24))
                    .tracking(-0.72)
                    .padding(.top, 24)
                Text(description)
                    .font(.body)
                    .foregroundStyle(Brand.teal.opacity(0.8))
                    .lineSpacing(5)
                    .padding(.top, 12)
                HStack(spacing: 8) {
                    Text(action)
                    Image(systemName: "arrow.right").accessibilityHidden(true)
                }
                .primaryAction()
                .padding(.top, 32)
            }
            .padding(28)
            .background(.white, in: RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Brand.teal.opacity(0.2)))
        }
        .accessibilityLabel(title)
        .accessibilityHint(description)
        .accessibilityInputLabels([title, action])
    }
}

struct HomeFooter<Logo: View>: View {
    @ViewBuilder let logo: () -> Logo

    @Environment(\.features) private var features
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let row = typeSize > .xLarge
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
            : AnyLayout(HStackLayout(spacing: 20))
        VStack(alignment: .leading, spacing: 32) {
            logo()
            row { links }
            Divider().overlay(.white.opacity(0.1))
            Text("Basirah does not replace emergency services. If you are in immediate danger, contact your local emergency services.")
                .font(.subheadline)
                .lineSpacing(5)
                .foregroundStyle(Brand.cream.opacity(0.75))
        }
        .frame(maxWidth: 560, alignment: .leading)
        .padding(.horizontal, 24)
        .padding(.vertical, 64)
        .frame(maxWidth: .infinity)
        .background(Brand.teal)
    }

    private var links: some View {
        ForEach(Destination.footer(for: features), id: \.self) { item in
            NavigationLink(value: item) {
                Text(item.rawValue)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Brand.cream.opacity(0.85))
                    .padding(.trailing, 12)
                    .frame(minWidth: 44, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
        }
    }
}
