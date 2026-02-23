import SwiftUI

@MainActor
class LeaderboardViewModel: ObservableObject {
    enum LeaderboardType: String, CaseIterable {
        case global = "Global"
        case friends = "Friends"
        case weekly = "Weekly XP"
    }
    
    @Published var selectedType: LeaderboardType = .global
    @Published var entries: [LeaderboardEntry] = []
    @Published var isLoading = false
    @Published var error: String?
    
    private let leaderboardService: LeaderboardService
    
    init(leaderboardService: LeaderboardService) {
        self.leaderboardService = leaderboardService
        fetchLeaderboard()
    }
    
    func fetchLeaderboard() {
        Task {
            isLoading = true
            error = nil
            
            do {
                switch selectedType {
                case .global:
                    entries = try await leaderboardService.fetchGlobalLeaderboard()
                case .friends:
                    entries = try await leaderboardService.fetchFriendsLeaderboard()
                case .weekly:
                    entries = try await leaderboardService.fetchWeeklyLeaderboard()
                }
            } catch {
                self.error = "Failed to load leaderboard"
            }
            
            isLoading = false
        }
    }
    
    func selectType(_ type: LeaderboardType) {
        selectedType = type
        fetchLeaderboard()
    }
    
    func refreshLeaderboard() {
        fetchLeaderboard()
    }
}
