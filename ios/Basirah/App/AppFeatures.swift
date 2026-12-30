import SwiftUI

// Reporting and accounts are not connected to the backend yet, so a release build leaves them
// out. A debug build shows them unless it is launched with -released-features.
struct AppFeatures: Equatable {
    static let releasedArgument = "-released-features"

    var reporting: Bool
    var accounts: Bool

    static let everything = AppFeatures(reporting: true, accounts: true)
    static let released = AppFeatures(reporting: false, accounts: false)

    static var current: AppFeatures {
        #if DEBUG
        ProcessInfo.processInfo.arguments.contains(releasedArgument) ? .released : .everything
        #else
        .released
        #endif
    }
}

private struct AppFeaturesKey: EnvironmentKey {
    static let defaultValue = AppFeatures.current
}

extension EnvironmentValues {
    var features: AppFeatures {
        get { self[AppFeaturesKey.self] }
        set { self[AppFeaturesKey.self] = newValue }
    }
}
