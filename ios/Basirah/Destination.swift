import SwiftUI

enum Destination: String, Hashable {
    case report = "Report"
    case resources = "Resources"
    case login = "Log in"
    case signup = "Sign up"
    case privacy = "Privacy"

    static let menu: [Self] = [.report, .resources, .login, .signup]
    static let footer: [Self] = [.report, .resources, .privacy]

    var title: String {
        switch self {
        case .report: "Report an incident"
        case .resources: "Community directory"
        case .signup: "Create an account"
        case .login, .privacy: rawValue
        }
    }

    var message: String {
        switch self {
        case .resources:
            "Muslim-owned and halal businesses, health professionals, and lawyers in Edmonton."
        case .report:
            "This preview can’t take or submit a report. If you are in immediate danger, contact your local emergency services."
        case .login:
            "Sign-in is unavailable in this preview."
        case .signup:
            "Account creation is unavailable in this preview."
        case .privacy:
            "This preview works offline. It doesn’t collect incident details, credentials, your location, or what you search for in the directory. Listings you save stay on this device. Website and email links open in other apps."
        }
    }
}

struct DestinationPreview: View {
    let destination: Destination

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Wordmark(height: 44)
                    .padding(.bottom, 16)
                Text(destination.title)
                    .font(Brand.display(30))
                    .tracking(-0.8)
                    .accessibilityAddTraits(.isHeader)
                Text(destination.message)
                    .lineSpacing(5)
                    .foregroundStyle(Brand.teal.opacity(0.8))
            }
            .frame(maxWidth: 560, alignment: .leading)
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .center)
        }
        .background(PageBackground().ignoresSafeArea())
        .foregroundStyle(Brand.teal)
        .navigationBarTitleDisplayMode(.inline)
    }
}
