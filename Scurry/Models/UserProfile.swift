import SwiftUI

struct UserProfile: Codable, Identifiable {
    let id: UUID
    var username: String
    var avatarSymbol: String
    var totalXP: Int
    var currentStreak: Int
    var lastActiveDate: Date?
    var booksCompleted: Int
    var averageQuizScore: Double
    var badges: [Badge]
    var isPremium: Bool
    
    var level: Int {
        let calculatedLevel = Int(sqrt(Double(totalXP) / 50.0))
        return max(1, calculatedLevel)
    }
    
    var xpProgressToNextLevel: Double {
        let currentLevelXP = Double(level * level * 50)
        let nextLevelXP = Double((level + 1) * (level + 1) * 50)
        let progress = Double(totalXP) - currentLevelXP
        let totalNeeded = nextLevelXP - currentLevelXP
        return min(1.0, max(0.0, progress / totalNeeded))
    }
    
    var rankPosition: Int? {
        return nil // Will be set by LeaderboardService
    }
}

struct Badge: Codable, Identifiable, Hashable {
    let id: UUID
    let title: String
    let description: String
    let symbol: String
    var isUnlocked: Bool
    var unlockedDate: Date?
}

struct LeaderboardEntry: Codable, Identifiable {
    let id: UUID
    let username: String
    let avatarSymbol: String
    let weeklyXP: Int
    let totalXP: Int
    let rank: Int
}
