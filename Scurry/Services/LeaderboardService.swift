import Foundation

protocol LeaderboardService {
    func fetchGlobalLeaderboard() async throws -> [LeaderboardEntry]
    func fetchFriendsLeaderboard() async throws -> [LeaderboardEntry]
    func fetchWeeklyLeaderboard() async throws -> [LeaderboardEntry]
}

class MockLeaderboardService: LeaderboardService, ObservableObject {
    @Published var globalEntries: [LeaderboardEntry] = []
    @Published var friendsEntries: [LeaderboardEntry] = []
    @Published var weeklyEntries: [LeaderboardEntry] = []
    
    private let mockEntries: [LeaderboardEntry] = [
        LeaderboardEntry(id: UUID(), username: "Arvy", avatarSymbol: "person.crop.circle.fill", weeklyXP: 450, totalXP: 2850, rank: 3),
        LeaderboardEntry(id: UUID(), username: "Bookworm92", avatarSymbol: "book.fill", weeklyXP: 620, totalXP: 3420, rank: 1),
        LeaderboardEntry(id: UUID(), username: "QuizMaster", avatarSymbol: "gamecontroller.fill", weeklyXP: 580, totalXP: 3100, rank: 2),
        LeaderboardEntry(id: UUID(), username: "ReaderPro", avatarSymbol: "graduationcap.fill", weeklyXP: 410, totalXP: 2650, rank: 4),
        LeaderboardEntry(id: UUID(), username: "KnowledgeSeeker", avatarSymbol: "lightbulb.fill", weeklyXP: 380, totalXP: 2400, rank: 5),
        LeaderboardEntry(id: UUID(), username: "PageTurner", avatarSymbol: "book.closed.fill", weeklyXP: 350, totalXP: 2200, rank: 6),
        LeaderboardEntry(id: UUID(), username: "StudyBuddy", avatarSymbol: "person.2.fill", weeklyXP: 320, totalXP: 1980, rank: 7),
        LeaderboardEntry(id: UUID(), username: "SmartCookie", avatarSymbol: "star.fill", weeklyXP: 290, totalXP: 1750, rank: 8),
        LeaderboardEntry(id: UUID(), username: "BrainPower", avatarSymbol: "brain.head.profile", weeklyXP: 260, totalXP: 1520, rank: 9),
        LeaderboardEntry(id: UUID(), username: "LearnFast", avatarSymbol: "speedometer", weeklyXP: 230, totalXP: 1300, rank: 10)
    ]
    
    func fetchGlobalLeaderboard() async throws -> [LeaderboardEntry] {
        try await Task.sleep(nanoseconds: 800_000_000) // 0.8s delay
        globalEntries = mockEntries
        return globalEntries
    }
    
    func fetchFriendsLeaderboard() async throws -> [LeaderboardEntry] {
        try await Task.sleep(nanoseconds: 600_000_000) // 0.6s delay
        friendsEntries = Array(mockEntries.prefix(5))
        return friendsEntries
    }
    
    func fetchWeeklyLeaderboard() async throws -> [LeaderboardEntry] {
        try await Task.sleep(nanoseconds: 700_000_000) // 0.7s delay
        weeklyEntries = mockEntries.shuffled()
        return weeklyEntries
    }
}
