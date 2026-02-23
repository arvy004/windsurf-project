import SwiftUI

@MainActor
class HomeViewModel: ObservableObject {
    @Published var greeting: String = ""
    @Published var dailyFeaturedBook: Book?
    @Published var recommendedBooks: [Book] = []
    @Published var isLoading = false
    @Published var streakBonusAwarded = false
    
    private let contentService: ContentService
    private let xpService: XPService
    private let authService: AuthService
    
    init(contentService: ContentService, xpService: XPService, authService: AuthService) {
        self.contentService = contentService
        self.xpService = xpService
        self.authService = authService
        
        updateGreeting()
        loadContent()
    }
    
    func updateGreeting() {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12:
            greeting = "Good morning"
        case 12..<18:
            greeting = "Good afternoon"
        default:
            greeting = "Good evening"
        }
    }
    
    func loadContent() async {
        isLoading = true
        
        async let featuredBook = contentService.fetchFeaturedBook()
        async let allBooks = contentService.fetchAllBooks()
        
        let (featured, books) = await (featuredBook, allBooks)
        
        await MainActor.run {
            self.dailyFeaturedBook = featured
            self.recommendedBooks = Array(books.shuffled().prefix(3))
            self.isLoading = false
        }
    }
    
    func completeDailySummary() async {
        guard !streakBonusAwarded else { return }
        
        await xpService.awardXP(25, reason: "Daily streak bonus")
        streakBonusAwarded = true
        
        // Update user profile
        var profile = await authService.currentUserProfile()
        profile.currentStreak += 1
        profile.lastActiveDate = Date()
        await authService.updateProfile(profile)
    }
    
    func refreshContent() {
        Task {
            await loadContent()
        }
    }
}
