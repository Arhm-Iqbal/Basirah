import SwiftUI

enum Destination: String, Hashable {
    case resources = "Resources"
    case report = "Report"
    case login = "Log in"
    case signup = "Sign up"
    case privacy = "Privacy"

    static let menu: [Self] = [.resources, .report, .login, .signup]
    static let footer: [Self] = [.resources, .report, .privacy]

    var title: String {
        switch self {
        case .report: "Report an incident"
        case .resources: "Community directory"
        case .signup: "Create an account"
        case .login, .privacy: rawValue
        }
    }
}

struct PrivacyView: View {
    var body: some View {
        Page {
            Wordmark(height: 44)
            PageTitle(text: Destination.privacy.title)
            Group {
                Text("This preview works offline and sends nothing.")
                Text("What you type in a report or an account form stays on that screen and is cleared when you leave it.")
                Text("It doesn’t use your location or record what you search for in the directory. Listings you save stay on this device.")
                Text("Website and email links open in other apps.")
            }
            .lineSpacing(5)
            .foregroundStyle(Brand.teal.opacity(0.8))
        }
    }
}
