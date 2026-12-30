import SwiftUI

@main
struct BasirahApp: App {
    @State private var saved = SavedListings()

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                HomeView()
                    .navigationDestination(for: Destination.self) { destination in
                        if destination == .resources {
                            DirectoryView()
                        } else {
                            DestinationPreview(destination: destination)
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
            .tint(Brand.teal)
            .preferredColorScheme(.light)
        }
    }
}
