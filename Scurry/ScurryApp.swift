import SwiftUI

@main
struct ScurryApp: App {
    @StateObject private var appViewModel = AppViewModel()
    @StateObject private var contentService = MockContentService()
    @StateObject private var xpService = MockXPService()
    @StateObject private var leaderboardService = MockLeaderboardService()
    @StateObject private var authService = MockAuthService()
    
    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(appViewModel)
                .environmentObject(contentService)
                .environmentObject(xpService)
                .environmentObject(leaderboardService)
                .environmentObject(authService)
        }
    }
}
