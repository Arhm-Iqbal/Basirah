import SwiftUI

@main
struct BasirahApp: App {
    @State private var saved = SavedListings()
    @State private var location = LocationProvider()

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                HomeView()
                    .navigationDestination(for: Destination.self) { destination in
                        switch destination {
                        case .resources: DirectoryView()
                        case .report: ReportView()
                        case .login: AuthView(mode: .login)
                        case .signup: AuthView(mode: .signup)
                        case .privacy: PrivacyView()
                        }
                    }
                    .navigationDestination(for: DirectoryRoute.self) { route in
                        switch route {
                        case .entry(let entry): DirectoryDetailView(entry: entry)
                        case .saved: SavedListingsView()
                        }
                    }
            }
            .environment(saved)
            .environment(location)
            .tint(Brand.teal)
            .preferredColorScheme(.light)
        }
    }
}
