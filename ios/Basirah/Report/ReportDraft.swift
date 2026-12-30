import Foundation

struct Choice: Identifiable, Hashable {
    let value: String
    let label: String

    var id: String { value }
}

enum IncidentRoute: String, CaseIterable, Identifiable {
    case inPerson = "in_person"
    case online

    var id: Self { self }

    var title: String {
        self == .online ? "Online" : "In person"
    }

    var detail: String {
        self == .online ? "Social media, messages, email, or a site." : "A mosque, public, work, or school."
    }
}

enum ReportStep: Hashable {
    case onlineDetails, location, peopleAndTiming, whatHappened, review

    var title: String {
        switch self {
        case .onlineDetails: "Online details"
        case .location: "Location"
        case .peopleAndTiming: "People & timing"
        case .whatHappened: "What happened"
        case .review: "Review"
        }
    }

    // Reports from the app are anonymous, so the web form's "About you" step has no place here.
    static func steps(for route: IncidentRoute) -> [ReportStep] {
        route == .online
            ? [.onlineDetails, .whatHappened, .review]
            : [.location, .peopleAndTiming, .whatHappened, .review]
    }
}

// In the order the questions appear, so the first error on a step is the first one listed.
enum ReportField: Hashable, CaseIterable {
    case route, onlinePlatform, onlineHarm, onlineURL, locationKind, description
}

struct ReviewRow: Identifiable, Hashable {
    let label: String
    let value: String

    var id: String { label }
}

struct ReportDraft: Equatable {
    var route: IncidentRoute?
    var onlinePlatform = ""
    var onlineHarms: Set<String> = []
    var onlineURL = ""
    var onlineAccount = ""
    var locationKind = ""
    var locationName = ""
    var locationAddress = ""
    var target = ""
    var responsibleParty = ""
    var occurredOn: Date?
    var occurredAt: Date?
    var stillHappening = ""
    var witnesses = ""
    var threats = ""
    var weapon = ""
    var description = ""
    var otherDetails = ""

    var hasAnswers: Bool {
        var blank = ReportDraft()
        blank.route = route
        return self != blank
    }

    // Deliberately permissive. Someone reporting a hate incident may not have a date, a link
    // or any idea who was responsible, and turning them away over a missing field is worse
    // than an incomplete report.
    func errors(for step: ReportStep) -> [ReportField: String] {
        var errors: [ReportField: String] = [:]
        switch step {
        case .onlineDetails:
            if onlinePlatform.isEmpty {
                errors[.onlinePlatform] = "Which site or app was this on?"
            }
            if onlineHarms.isEmpty {
                errors[.onlineHarm] = "Choose what happened, or select “I am not sure”."
            }
            if !onlineURL.isBlank, Self.normalizedURL(onlineURL) == nil {
                errors[.onlineURL] = "Enter a valid link, such as x.com/account/status/123."
            }
        case .location:
            if locationKind.isEmpty, locationAddress.isBlank {
                errors[.locationKind] = "A neighbourhood, street, or building is enough."
            }
        case .whatHappened:
            if description.trimmingCharacters(in: .whitespacesAndNewlines).count < 10 {
                errors[.description] = "Write what you saw or heard, even a few sentences."
            }
        case .peopleAndTiming, .review:
            break
        }
        return errors
    }

    var reviewRows: [ReviewRow] {
        guard let route else { return [] }
        var rows = [("Where it happened", route.title)]
        switch route {
        case .online:
            rows += [
                ("Site or app", Self.label(onlinePlatform, in: Self.platforms)),
                ("What happened online", Self.onlineHarmOptions.filter { onlineHarms.contains($0.value) }.map(\.label).joined(separator: ", ")),
                ("Link", Self.normalizedURL(onlineURL) ?? ""),
                ("Account or handle", onlineAccount),
            ]
        case .inPerson:
            rows += [
                ("Kind of place", Self.label(locationKind, in: Self.placeKinds)),
                ("Place name", locationName),
                ("Address or intersection", locationAddress),
                ("Who or what was targeted", target),
                ("What they did", responsibleParty),
                ("Date", occurredOn?.formatted(date: .long, time: .omitted) ?? ""),
                ("Time", occurredAt?.formatted(date: .omitted, time: .shortened) ?? ""),
                ("Still happening", Self.label(stillHappening, in: Self.yesNo)),
                ("Witnesses", Self.label(witnesses, in: Self.yesNo)),
                ("Threats", Self.label(threats, in: Self.yesNo)),
                ("Weapon", Self.label(weapon, in: Self.yesNo)),
            ]
        }
        rows += [("What happened", description), ("Anything else", otherDetails)]
        return rows
            .map { ReviewRow(label: $0.0, value: $0.1.trimmingCharacters(in: .whitespacesAndNewlines)) }
            .filter { !$0.value.isEmpty }
    }

    static func normalizedURL(_ text: String) -> String? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.rangeOfCharacter(from: .whitespacesAndNewlines) == nil else {
            return nil
        }
        let hasScheme = trimmed.range(of: "^https?://", options: [.regularExpression, .caseInsensitive]) != nil
        guard hasScheme || !trimmed.contains("://"),
              let parts = URLComponents(string: hasScheme ? trimmed : "https://\(trimmed)"),
              let scheme = parts.scheme?.lowercased(), ["http", "https"].contains(scheme),
              let host = parts.host, !host.isEmpty
        else { return nil }
        return parts.string
    }

    private static func label(_ value: String, in options: [Choice]) -> String {
        options.first { $0.value == value }?.label ?? value
    }

    static let yesNo = [
        Choice(value: "yes", label: "Yes"),
        Choice(value: "no", label: "No"),
        Choice(value: "unsure", label: "Not sure"),
    ]

    static let placeKinds = [
        Choice(value: "mosque", label: "Mosque"),
        Choice(value: "street", label: "Street or public space"),
        Choice(value: "school", label: "School or campus"),
        Choice(value: "workplace", label: "Workplace"),
        Choice(value: "shop", label: "Shop or business"),
        Choice(value: "transit", label: "Transit"),
        Choice(value: "home", label: "Home"),
        Choice(value: "other", label: "Somewhere else"),
    ]

    static let onlineHarmOptions = [
        Choice(value: "hateful_content", label: "Hate speech or anti-Muslim content"),
        Choice(value: "harassment", label: "Harassment or repeated targeting"),
        Choice(value: "threats", label: "A threat of harm"),
        Choice(value: "doxxing", label: "Private information was exposed"),
        Choice(value: "impersonation", label: "Impersonation or a fake account"),
        Choice(value: "coordinated_abuse", label: "Several accounts were involved"),
        Choice(value: "unsure", label: "I am not sure how to classify it"),
    ]

    static let platforms = [
        Choice(value: "facebook", label: "Facebook"),
        Choice(value: "instagram", label: "Instagram"),
        Choice(value: "threads", label: "Threads"),
        Choice(value: "x", label: "X / Twitter"),
        Choice(value: "tiktok", label: "TikTok"),
        Choice(value: "youtube", label: "YouTube"),
        Choice(value: "reddit", label: "Reddit"),
        Choice(value: "linkedin", label: "LinkedIn"),
        Choice(value: "snapchat", label: "Snapchat"),
        Choice(value: "discord", label: "Discord"),
        Choice(value: "telegram", label: "Telegram"),
        Choice(value: "twitch", label: "Twitch"),
        Choice(value: "bluesky", label: "Bluesky"),
        Choice(value: "whatsapp", label: "WhatsApp"),
        Choice(value: "email", label: "Email"),
        Choice(value: "website", label: "A website or forum"),
        Choice(value: "other", label: "Somewhere else"),
    ]
}

extension String {
    var isBlank: Bool {
        trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
