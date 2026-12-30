import SwiftUI

@main
struct BasirahApp: App {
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
            }
            .tint(Brand.teal)
            .preferredColorScheme(.light)
        }
    }
}
