import SwiftUI

struct HomeView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var menuOpen = false
    @AccessibilityFocusState private var focus: HomeFocus?

    private enum Anchor { case top, cards }

    var body: some View {
        ZStack(alignment: .trailing) {
            ScrollViewReader { scroll in
                VStack(spacing: 0) {
                    HStack {
                        homeButton(height: 36, color: Brand.rust, scroll: scroll)
                        Spacer()
                        Button { toggleMenu() } label: {
                            // Once the page has been hidden behind the menu and shown again, SwiftUI
                            // exposes any unhidden image inside a labelled button as its own element.
                            Image(systemName: "line.3.horizontal")
                                .accessibilityHidden(true)
                                .font(.system(size: 21, weight: .medium))
                                .frame(width: 44, height: 44)
                                .contentShape(Rectangle())
                        }
                        .accessibilityLabel("Open menu")
                        .accessibilityFocused($focus, equals: .menuButton)
                    }
                    .padding(.leading, 16)
                    .padding(.trailing, 12)
                    .frame(height: 58)
                    .background(.white)

                    GeometryReader { bounds in
                        ScrollView {
                            VStack(spacing: 0) {
                                Hero {
                                    move(to: .cards, scroll: scroll)
                                }
                                .frame(minHeight: bounds.size.height - 12)
                                .background(FlowerBackdrop())
                                .id(Anchor.top)

                                HomeActions()
                                    .id(Anchor.cards)

                                HomeFooter {
                                    homeButton(height: 64, color: .white, scroll: scroll)
                                }
                            }
                        }
                        .scrollIndicators(.hidden)
                        .ignoresSafeArea(edges: .bottom)
                    }
                }
            }
            .accessibilityHidden(menuOpen)
            .allowsHitTesting(!menuOpen)

            if menuOpen {
                Brand.teal.opacity(0.4)
                    .ignoresSafeArea()
                    .onTapGesture { toggleMenu() }
                    .accessibilityHidden(true)
                    .transition(.opacity)
                    .zIndex(1)

                // Without an explicit order SwiftUI drops a view behind its siblings while it is
                // being removed, so the menu would vanish instead of sliding out.
                HomeMenu(focus: $focus, close: toggleMenu)
                    .transition(reduceMotion ? .opacity : .move(edge: .trailing))
                    .zIndex(2)
            }
        }
        .background(Brand.cream.ignoresSafeArea())
        .foregroundStyle(Brand.teal)
        .buttonStyle(.plain)
        .toolbar(.hidden, for: .navigationBar)
        .onDisappear { menuOpen = false }
    }

    private func toggleMenu() {
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.24)) {
            menuOpen.toggle()
        }
        let target: HomeFocus = menuOpen ? .closeMenu : .menuButton
        // VoiceOver ignores a focus request for an element that is still hidden or mid-transition,
        // so the move waits until the menu has finished sliding.
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(reduceMotion ? 100 : 320))
            guard menuOpen == (target == .closeMenu) else { return }
            focus = target
        }
    }

    private func move(to anchor: Anchor, scroll: ScrollViewProxy) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.4)) {
            scroll.scrollTo(anchor, anchor: .top)
        }
    }

    private func homeButton(height: CGFloat, color: Color, scroll: ScrollViewProxy) -> some View {
        Button { move(to: .top, scroll: scroll) } label: {
            Wordmark(height: height, color: color)
                .accessibilityHidden(true)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("Basirah home")
    }
}

private struct Hero: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.features) private var features
    @State private var visible = false
    let showActions: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 56)
            VStack(spacing: 24) {
                Wordmark(height: 208, color: .white)
                    .shadow(color: .black.opacity(0.58), radius: 18, y: 10)
                Text("Report. Connect. Protect.")
                    .font(Brand.display(30))
                    .tracking(-0.9)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Brand.cream)
                    .accessibilityAddTraits(.isHeader)
            }
            .padding(.horizontal, 20)
            .opacity(visible ? 1 : 0)
            .offset(y: visible ? 0 : 20)
            .onAppear {
                withAnimation(reduceMotion ? nil : .timingCurve(0.33, 0.08, 0.25, 1, duration: 0.7)) {
                    visible = true
                }
            }
            Spacer(minLength: 0)
            Button(action: showActions) {
                Image(systemName: "chevron.down")
                    .accessibilityHidden(true)
                    .font(.headline)
                    .foregroundStyle(Brand.cream.opacity(0.85))
                    .frame(width: 52, height: 44)
                    .contentShape(Rectangle())
            }
            .padding(.bottom, 12)
            .accessibilityLabel(features.reporting ? "Show directory and report options" : "Show the directory card")
        }
        .frame(maxWidth: .infinity)
    }
}

private struct FlowerBackdrop: View {
    var body: some View {
        GeometryReader { bounds in
            let size = bounds.size
            ZStack {
                Brand.teal
                Image(.flower)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size.width, height: size.height)
                    .scaleEffect(1.15)
                    .opacity(0.35)
                    .blendMode(.screen)
                Brand.teal.opacity(0.45)
                RadialGradient(colors: [Brand.teal.opacity(0), Brand.teal.opacity(0.55)],
                               center: UnitPoint(x: 0.5, y: 0.42),
                               startRadius: 0, endRadius: hypot(size.width / 2, size.height * 0.58))
            }
            .compositingGroup()
            .clipped()
        }
        .accessibilityHidden(true)
    }
}
