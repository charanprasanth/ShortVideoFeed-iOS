import SwiftUI

@main
struct ShortVideoFeedApp: App {

    // MARK: - Dependencies (manual DI container)
    private let dependencies = DependencyContainer.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(dependencies)
                .preferredColorScheme(.dark)
        }
    }
}
