import SwiftUI

enum Brand {
    static let rust = Color(red: 148/255, green: 33/255, blue: 6/255)
    static let teal = Color(red: 4/255, green: 51/255, blue: 52/255)
    static let cream = Color(red: 236/255, green: 232/255, blue: 217/255)
    static let cyan = Color(red: 208/255, green: 250/255, blue: 251/255)
    // 7.5:1 on the cream background. Small text any lighter fails the accessibility audit.
    static let muted = teal.opacity(0.85)

    // Scaled like a large title, the gentlest of the text styles. Scaled like a smaller style,
    // a heading at the biggest accessibility sizes is wider than an iPhone and breaks mid-word.
    static func display(_ size: CGFloat) -> Font {
        .custom("CreatoDisplay-Bold", size: size, relativeTo: .largeTitle)
    }
}

struct Wordmark: View {
    let height: CGFloat
    var color: Color = Brand.rust

    var body: some View {
        Image(.wordmark)
            .resizable()
            .scaledToFit()
            .frame(maxWidth: height * 928 / 380, maxHeight: height)
            .foregroundStyle(color)
            .accessibilityLabel("Basirah")
    }
}

struct PageBackground: View {
    var body: some View {
        Brand.cream
            .overlay(alignment: .bottom) {
                Image(.skyline)
                    .resizable()
                    .scaledToFit()
                    .mask(LinearGradient(colors: [.clear, .black.opacity(0.9)],
                                         startPoint: .top, endPoint: .bottom))
                    .opacity(0.46)
                    .blendMode(.screen)
                    .accessibilityHidden(true)
            }
            .clipped()
            .compositingGroup()
    }
}

extension View {
    func primaryAction() -> some View {
        font(.headline)
            .foregroundStyle(.white)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 48)
            .background(Brand.rust, in: RoundedRectangle(cornerRadius: 6))
    }
}
