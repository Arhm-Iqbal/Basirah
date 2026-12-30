import SwiftUI

enum Destination: String, Hashable {
    case resources = "Resources"
    case report = "Report"
    case login = "Log in"
    case signup = "Sign up"
    case privacy = "Privacy"

    static func menu(for features: AppFeatures) -> [Self] {
        [.resources] + (features.reporting ? [.report] : []) + (features.accounts ? [.login, .signup] : [])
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
                Text("This app works offline. Basirah doesn’t collect or receive any information about you.")
                if features.reporting || features.accounts {
                    Text("Reporting and accounts aren’t connected yet. What you type in those forms stays on that screen and is cleared when you leave it.")
                }
                Text("If you sort the directory by distance, your location is used on this device to work out how far each listing is. It isn’t saved or sent anywhere.")
                Text("What you search for isn’t recorded. Listings you save are kept on this device, aren’t sent to Basirah, and are included in your device’s backups.")
                Text("Website and email links open in other apps, which have their own privacy practices.")
            }
            .lineSpacing(5)
            .foregroundStyle(Brand.teal.opacity(0.8))
        }
    }
}
