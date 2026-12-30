import SwiftUI

struct ScrollRequest: Equatable {
    static let top: AnyHashable = "page.top"

    var target: AnyHashable
    var count = 0
}

struct Page<Content: View>: View {
    var scroll: ScrollRequest? = nil
    @ViewBuilder let content: () -> Content

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                // Not lazy: a lazy stack drops rows from the accessibility tree when larger text
                // pushes them off screen.
                VStack(alignment: .leading, spacing: 16, content: content)
                    .frame(maxWidth: 560, alignment: .leading)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 24)
                    .frame(maxWidth: .infinity)
                    // Solid behind the content, fading out through the bottom padding, so that
                    // text is never drawn over the skyline in the page background.
                    .background {
                        VStack(spacing: 0) {
                            Brand.cream
                            LinearGradient(colors: [Brand.cream, Brand.cream.opacity(0)],
                                           startPoint: .top, endPoint: .bottom)
                                .frame(height: 24)
                        }
                    }
                    .overlay(alignment: .top) {
                        Color.clear.frame(height: 1).id(ScrollRequest.top)
                    }
            }
            .onChange(of: scroll) { _, request in
                guard let request else { return }
                withAnimation(reduceMotion ? nil : .easeOut(duration: 0.25)) {
                    proxy.scrollTo(request.target, anchor: .top)
                }
            }
        }
        .scrollDismissesKeyboard(.immediately)
        .background(PageBackground().ignoresSafeArea())
        .foregroundStyle(Brand.teal)
        .tint(Brand.rust)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Brand.cream, for: .navigationBar)
    }
}

struct PageTitle: View {
    let text: String

    var body: some View {
        Text(text)
            .font(Brand.display(30))
            .tracking(-0.8)
            .accessibilityAddTraits(.isHeader)
    }
}

struct Notice: View {
    enum Kind { case info, urgent }

    let text: String
    var kind = Kind.info

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Image(systemName: kind == .urgent ? "exclamationmark.triangle.fill" : "info.circle.fill")
                .foregroundStyle(kind == .urgent ? Brand.rust : Brand.teal)
                .accessibilityHidden(true)
            Text(text)
        }
        .font(.subheadline)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(kind == .urgent ? Color.white : Brand.cyan, in: RoundedRectangle(cornerRadius: 6))
        .overlay(
            RoundedRectangle(cornerRadius: 6)
                .strokeBorder(kind == .urgent ? Brand.rust : Brand.teal.opacity(0.2))
        )
    }
}

// A text input hides the visible label from assistive technology and carries it on the field
// itself. A group of choices keeps the label as a heading.
struct FormField<Content: View>: View {
    let label: String
    var hint: String?
    var error: String?
    var isGroup = false
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.subheadline.weight(.semibold))
                .accessibilityAddTraits(isGroup ? .isHeader : [])
                .accessibilityHidden(!isGroup)
            if let hint {
                Text(hint)
                    .font(.footnote)
                    .foregroundStyle(Brand.muted)
                    .accessibilityHidden(!isGroup)
            }
            content()
            if let error {
                Label(error, systemImage: "exclamationmark.circle.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Brand.rust)
            }
        }
    }
}

struct ChoiceGrid: View {
    let options: [Choice]
    var columns = 2
    let isSelected: (String) -> Bool
    let select: (String) -> Void

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Columns(count: typeSize > .xLarge ? 1 : columns) {
            ForEach(options) { option in
                let selected = isSelected(option.value)
                Button { select(option.value) } label: {
                    Text(option.label)
                        .choice(selected: selected, fill: true)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
    }
}

// Keeps every child in one flat container, so changing the column count as text grows does
// not replace the buttons.
struct Columns: Layout {
    var count: Int
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = min(proposal.width ?? 320, 10_000)
        let heights = rowHeights(width: width, subviews: subviews)
        let gaps = spacing * CGFloat(max(heights.count - 1, 0))
        return CGSize(width: width, height: heights.reduce(0, +) + gaps)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let column = columnWidth(bounds.width)
        var y = bounds.minY
        for (row, height) in rowHeights(width: bounds.width, subviews: subviews).enumerated() {
            for index in (row * count)..<min((row + 1) * count, subviews.count) {
                let x = bounds.minX + CGFloat(index - row * count) * (column + spacing)
                subviews[index].place(
                    at: CGPoint(x: x, y: y),
                    proposal: ProposedViewSize(width: column, height: height)
                )
            }
            y += height + spacing
        }
    }

    private func columnWidth(_ width: CGFloat) -> CGFloat {
        max(0, (width - spacing * CGFloat(count - 1)) / CGFloat(count))
    }

    private func rowHeights(width: CGFloat, subviews: Subviews) -> [CGFloat] {
        let column = columnWidth(width)
        return stride(from: 0, to: subviews.count, by: count).map { start in
            subviews[start..<min(start + count, subviews.count)]
                .map { $0.sizeThatFits(ProposedViewSize(width: column, height: nil)).height }
                .max() ?? 0
        }
    }
}

extension View {
    func surface() -> some View {
        frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(.white, in: RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Brand.teal.opacity(0.2)))
    }

    func choice(selected: Bool, minHeight: CGFloat = 44, fill: Bool = false) -> some View {
        font(.subheadline.weight(.semibold))
            .multilineTextAlignment(.center)
            .padding(8)
            .frame(maxWidth: .infinity, minHeight: minHeight, maxHeight: fill ? .infinity : nil)
            .foregroundStyle(selected ? Color.white : Brand.teal)
            .background(selected ? Brand.teal : Color.white, in: RoundedRectangle(cornerRadius: 6))
            .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(Brand.teal.opacity(0.3)))
    }

    func inputBox(invalid: Bool = false, padding: CGFloat = 12) -> some View {
        self.padding(padding)
            .frame(minHeight: 48)
            .background(.white, in: RoundedRectangle(cornerRadius: 6))
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .strokeBorder(invalid ? Brand.rust : Brand.teal.opacity(0.3), lineWidth: invalid ? 2 : 1)
            )
    }
}
