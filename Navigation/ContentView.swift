import SwiftUI

struct ContentView: View {

    @EnvironmentObject private var deps: DependencyContainer
    @State private var selectedTab: Tab = .feed

    enum Tab { case feed, profile }

    var body: some View {
        TabView(selection: $selectedTab) {
            // MARK: Feed tab
            FeedView()
                .tabItem {
                    Label("Feed", systemImage: selectedTab == .feed
                          ? "house.fill" : "house")
                }
                .tag(Tab.feed)

            // MARK: Profile tab
            NavigationStack {
                ProfileView(username: "@me")
            }
            .tabItem {
                Label("Profile", systemImage: selectedTab == .profile
                      ? "person.fill" : "person")
            }
            .tag(Tab.profile)
        }
        .tint(.white)
        .onAppear { styleTabBar() }
        // Pause all players when app backgrounds
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didEnterBackgroundNotification)) { _ in
            deps.playerPool.pauseAll()
        }
    }

    private func styleTabBar() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor.black
        appearance.stackedLayoutAppearance.normal.iconColor    = .gray
        appearance.stackedLayoutAppearance.normal.titleTextAttributes   = [.foregroundColor: UIColor.gray]
        appearance.stackedLayoutAppearance.selected.iconColor  = .white
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor.white]
        UITabBar.appearance().standardAppearance   = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}
