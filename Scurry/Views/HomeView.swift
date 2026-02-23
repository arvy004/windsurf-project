import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel: HomeViewModel
    @EnvironmentObject private var authService: AuthService
    
    init() {
        // Will be injected from environment
        self._viewModel = StateObject(wrappedValue: HomeViewModel(
            contentService: MockContentService(),
            xpService: MockXPService(),
            authService: MockAuthService()
        ))
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: Spacing.lg) {
                    // Greeting Section
                    greetingSection
                    
                    // XP Ring Section
                    xpSection
                    
                    // Daily Summary Card
                    dailySummaryCard
                    
                    // Streak Tracker
                    streakSection
                    
                    // Recommended Books
                    recommendedBooksSection
                    
                    // Weekly Challenge Banner
                    weeklyChallengeBanner
                }
                .padding(Spacing.lg)
            }
            .background(
                LinearGradient(
                    colors: [ScurryColor.background, ScurryColor.background.opacity(0.8)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .navigationTitle("Scurry")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        viewModel.refreshContent()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .scurryStyle()
                }
            }
        }
        .onAppear {
            Task {
                await viewModel.loadContent()
            }
        }
    }
    
    private var greetingSection: some View {
        HStack {
            VStack(alignment: .leading) {
                Text("\(viewModel.greeting),")
                    .scurrySection()
                    .foregroundColor(.white.opacity(0.8))
                
                Text("Arvy")
                    .scurryTitle()
                    .foregroundColor(.white)
            }
            
            Spacer()
            
            XPRingView(
                progress: 0.6,
                totalXP: 2850,
                level: 7
            )
        }
    }
    
    private var xpSection: some View {
        GlassCard {
            HStack {
                VStack(alignment: .leading) {
                    Text("Total XP")
                        .scurryCaption()
                        .foregroundColor(.white.opacity(0.8))
                    Text("2,850")
                        .scurrySection()
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text("Next Level")
                        .scurryCaption()
                        .foregroundColor(.white.opacity(0.8))
                    Text("150 XP")
                        .scurrySection()
                        .foregroundColor(ScurryColor.accent)
                }
            }
        }
    }
    
    private var dailySummaryCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: Spacing.md) {
                HStack {
                    VStack(alignment: .leading) {
                        Text("Daily Summary")
                            .scurrySection()
                            .foregroundColor(.white)
                        
                        if let book = viewModel.dailyFeaturedBook {
                            Text(book.title)
                                .scurryTitle()
                                .foregroundColor(.white)
                            
                            Text("by \(book.author)")
                                .scurryBody()
                                .foregroundColor(.white.opacity(0.8))
                        }
                    }
                    
                    Spacer()
                    
                    if let book = viewModel.dailyFeaturedBook {
                        BookCoverPlaceholderView(
                            title: book.title,
                            gradientColors: book.coverGradient
                        )
                        .frame(width: 80, height: 120)
                    }
                }
                
                HStack {
                    Image(systemName: "clock.fill")
                        .foregroundColor(ScurryColor.secondary)
                    Text("2 minute read")
                        .scurryBody()
                        .foregroundColor(.white.opacity(0.8))
                    
                    Spacer()
                    
                    Button("Read Now") {
                        // Navigate to summary
                    }
                    .scurryStyle()
                    .padding(.horizontal, Spacing.lg)
                    .padding(.vertical, Spacing.sm)
                    .background(ScurryColor.gradient)
                    .foregroundColor(.white)
                    .cornerRadius(Spacing.secondaryRadius)
                }
            }
        }
    }
    
    private var streakSection: some View {
        GlassCard {
            HStack {
                StreakFlameView(streak: 7)
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text("Current Streak")
                        .scurryCaption()
                        .foregroundColor(.white.opacity(0.8))
                    Text("7 days")
                        .scurryBody()
                        .foregroundColor(.white)
                }
            }
        }
    }
    
    private var recommendedBooksSection: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("Continue Reading")
                .scurrySection()
                .foregroundColor(.white)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Spacing.md) {
                    ForEach(viewModel.recommendedBooks) { book in
                        BookCoverPlaceholderView(
                            title: book.title,
                            gradientColors: book.coverGradient
                        )
                        .frame(width: 100, height: 150)
                        .onTapGesture {
                            // Navigate to book detail
                        }
                    }
                }
                .padding(.horizontal, Spacing.sm)
            }
        }
    }
    
    private var weeklyChallengeBanner: some View {
        GlassCard {
            HStack {
                VStack(alignment: .leading) {
                    Text("Weekly Challenge")
                        .scurrySection()
                        .foregroundColor(.white)
                    
                    Text("Complete 5 summaries this week")
                        .scurryBody()
                        .foregroundColor(.white.opacity(0.8))
                    
                    Text("3/5 completed")
                        .scurryCaption()
                        .foregroundColor(ScurryColor.accent)
                }
                
                Spacer()
                
                Image(systemName: "trophy.fill")
                    .font(.system(size: 32))
                    .foregroundColor(ScurryColor.accent)
            }
        }
    }
}

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
            .environmentObject(MockContentService())
            .environmentObject(MockXPService())
            .environmentObject(MockLeaderboardService())
            .environmentObject(MockAuthService())
    }
}
