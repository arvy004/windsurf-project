import SwiftUI

@MainActor
class AppViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var selectedTab = 0
    
    // Dependency injection references will be set from environment
    var contentService: ContentService?
    var xpService: XPService?
    var leaderboardService: LeaderboardService?
    var authService: AuthService?
    
    init() {
        // Initialize with default values
    }
    
    func setupDependencies(
        contentService: ContentService,
        xpService: XPService,
        leaderboardService: LeaderboardService,
        authService: AuthService
    ) {
        self.contentService = contentService
        self.xpService = xpService
        self.leaderboardService = leaderboardService
        self.authService = authService
    }
}
