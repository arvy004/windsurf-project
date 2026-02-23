import Foundation

protocol AuthService {
    func currentUserProfile() async -> UserProfile
    func updateProfile(_ profile: UserProfile) async
}

class MockAuthService: AuthService, ObservableObject {
    @Published var userProfile: UserProfile
    
    @AppStorage("isPremium") private var isPremium: Bool = false
    @AppStorage("totalXP") private var totalXP: Int = 0
    @AppStorage("currentStreak") private var currentStreak: Int = 0
    @AppStorage("lastActiveDate") private var lastActiveDate: Double = 0
    @AppStorage("username") private var username: String = "Arvy"
    @AppStorage("avatarSymbol") private var avatarSymbol: String = "person.crop.circle.fill"
    
    init() {
        self.userProfile = UserProfile(
            id: UUID(),
            username: username,
            avatarSymbol: avatarSymbol,
            totalXP: totalXP,
            currentStreak: currentStreak,
            lastActiveDate: Date(timeIntervalSince1970: lastActiveDate),
            booksCompleted: 0,
            averageQuizScore: 0.0,
            badges: Self.createInitialBadges(),
            isPremium: isPremium
        )
    }
    
    func currentUserProfile() async -> UserProfile {
        // Update from AppStorage
        userProfile.username = username
        userProfile.avatarSymbol = avatarSymbol
        userProfile.totalXP = totalXP
        userProfile.currentStreak = currentStreak
        userProfile.lastActiveDate = Date(timeIntervalSince1970: lastActiveDate)
        userProfile.isPremium = isPremium
        
        return userProfile
    }
    
    func updateProfile(_ profile: UserProfile) async {
        userProfile = profile
        
        // Update AppStorage
        username = profile.username
        avatarSymbol = profile.avatarSymbol
        totalXP = profile.totalXP
        currentStreak = profile.currentStreak
        isPremium = profile.isPremium
        
        if let lastActive = profile.lastActiveDate {
            lastActiveDate = lastActive.timeIntervalSince1970
        }
    }
    
    private static func createInitialBadges() -> [Badge] {
        return [
            Badge(id: UUID(), title: "First Book", description: "Complete your first book", symbol: "book.fill", isUnlocked: false, unlockedDate: nil),
            Badge(id: UUID(), title: "7 Day Streak", description: "Maintain a 7-day reading streak", symbol: "flame.fill", isUnlocked: false, unlockedDate: nil),
            Badge(id: UUID(), title: "1000 XP", description: "Earn 1000 total XP", symbol: "star.fill", isUnlocked: false, unlockedDate: nil),
            Badge(id: UUID(), title: "Top 10 Weekly", description: "Reach top 10 in weekly leaderboard", symbol: "trophy.fill", isUnlocked: false, unlockedDate: nil),
            Badge(id: UUID(), title: "Quiz Master", description: "Score 100% on 5 quizzes", symbol: "brain.head.profile", isUnlocked: false, unlockedDate: nil),
            Badge(id: UUID(), title: "Speed Reader", description: "Complete a summary in under 2 minutes", symbol: "timer", isUnlocked: false, unlockedDate: nil)
        ]
    }
}
