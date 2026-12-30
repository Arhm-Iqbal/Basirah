import SwiftUI

enum Destination: String, Hashable {
    case resources = "Directory"
    case report = "Report"
    case login = "Log in"
    case signup = "Sign up"
    case privacy = "Privacy"

    static func menu(for features: AppFeatures) -> [Self] {
        [.resources] + (features.reporting ? [.report] : []) + (features.accounts ? [.login, .signup] : []) + [.privacy]
    }

    static func footer(for features: AppFeatures) -> [Self] {
        [.resources] + (features.reporting ? [.report] : []) + [.privacy]
    }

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
    @Environment(\.features) private var features

    var body: some View {
        Page {
            Wordmark(height: 44)
            PageTitle(text: Destination.privacy.title)
            Group {
                Text("Basirah works offline and collects nothing about you.")
                if features.reporting || features.accounts {
                    Text("Reporting and accounts aren’t connected. What you type is cleared when you leave the screen.")
                }
                Text("Your location is used only on this device, to sort by distance. It isn’t stored or sent.")
                Text("Saved listings stay on this device and in its backups. Searches aren’t recorded.")
                Text("Links open in other apps, which have their own privacy practices.")
            }
            .lineSpacing(5)
            .foregroundStyle(Brand.teal.opacity(0.8))
        }
    }
}
