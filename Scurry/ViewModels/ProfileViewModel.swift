import SwiftUI

@MainActor
class ProfileViewModel: ObservableObject {
    @Published var userProfile: UserProfile
    @Published var availableAvatars: [String] = []
    @Published var isLoading = false
    
    private let authService: AuthService
    
    init(authService: AuthService) {
        self.authService = authService
        self.userProfile = UserProfile(
            id: UUID(),
            username: "Arvy",
            avatarSymbol: "person.crop.circle.fill",
            totalXP: 0,
            currentStreak: 0,
            lastActiveDate: nil,
            booksCompleted: 0,
            averageQuizScore: 0.0,
            badges: [],
            isPremium: false
        )
        
        loadProfile()
        setupAvatars()
    }
    
    func loadProfile() {
        Task {
            userProfile = await authService.currentUserProfile()
            updateBadges()
        }
    }
    
    private func setupAvatars() {
        availableAvatars = [
            "person.crop.circle.fill",
            "person.crop.circle.badge.checkmark",
            "person.crop.circle.badge.plus",
            "star.circle.fill",
            "heart.circle.fill",
            "bolt.circle.fill",
            "leaf.circle.fill",
            "flame.circle.fill",
            "moon.circle.fill",
            "sun.max.circle.fill",
            "cloud.circle.fill",
            "rainbow.circle.fill"
        ]
    }
    
    func updateUsername(_ newUsername: String) {
        userProfile.username = newUsername
        saveProfile()
    }
    
    func updateAvatar(_ avatar: String) {
        userProfile.avatarSymbol = avatar
        saveProfile()
    }
    
    func togglePremium() {
        userProfile.isPremium.toggle()
        saveProfile()
    }
    
    private func saveProfile() {
        Task {
            await authService.updateProfile(userProfile)
        }
    }
    
    private func updateBadges() {
        var updatedBadges = userProfile.badges
        
        // First Book Completed
        if userProfile.booksCompleted >= 1 {
            if let index = updatedBadges.firstIndex(where: { $0.title == "First Book" }) {
                updatedBadges[index].isUnlocked = true
                updatedBadges[index].unlockedDate = Date()
            }
        }
        
        // 7 Day Streak
        if userProfile.currentStreak >= 7 {
            if let index = updatedBadges.firstIndex(where: { $0.title == "7 Day Streak" }) {
                updatedBadges[index].isUnlocked = true
                updatedBadges[index].unlockedDate = Date()
            }
        }
        
        // 1000 XP
        if userProfile.totalXP >= 1000 {
            if let index = updatedBadges.firstIndex(where: { $0.title == "1000 XP" }) {
                updatedBadges[index].isUnlocked = true
                updatedBadges[index].unlockedDate = Date()
            }
        }
        
        userProfile.badges = updatedBadges
    }
}
