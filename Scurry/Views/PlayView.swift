import SwiftUI

struct PlayView: View {
    @EnvironmentObject private var contentService: ContentService
    @EnvironmentObject private var xpService: XPService
    @State private var books: [Book] = []
    @State private var selectedGame: PlayMode?
    @State private var showingGame = false
    @State private var showingBookSelection = false
    
    enum PlayMode: String, CaseIterable {
        case quickQuiz = "Quick Quiz"
        case timedChallenge = "Timed Challenge"
        case flashcard = "Flashcard Mode"
        case memoryMatch = "Memory Match"
        case speedRound = "Concept Speed Round"
        
        var icon: String {
            switch self {
            case .quickQuiz: return "questionmark.circle.fill"
            case .timedChallenge: return "timer.fill"
            case .flashcard: return "rectangle.stack.fill"
            case .memoryMatch: return "square.grid.3x3.fill"
            case .speedRound: return "bolt.fill"
            }
        }
        
        var description: String {
            switch self {
            case .quickQuiz: return "Test your knowledge with quick quizzes"
            case .timedChallenge: return "Race against the clock"
            case .flashcard: return "Review key concepts with flashcards"
            case .memoryMatch: return "Match events with themes"
            case .speedRound: return "Rapid-fire multiple choice"
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: Spacing.lg) {
                    // Game Modes Grid
                    gameModesGrid
                    
                    // Recent Activity
                    recentActivitySection
                }
                .padding(Spacing.lg)
            }
            .background(ScurryColor.background)
            .navigationTitle("Play")
            .onAppear {
                loadBooks()
            }
            .sheet(isPresented: $showingGame) {
                if let game = selectedGame {
                    gameView(for: game)
                }
            }
            .sheet(isPresented: $showingBookSelection) {
                BookSelectionView(books: books) { selectedBook in
                    showingBookSelection = false
                    startGame(with: selectedBook)
                }
            }
        }
    }
    
    private var gameModesGrid: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: Spacing.lg) {
            ForEach(PlayMode.allCases, id: \.self) { mode in
                GameModeCard(mode: mode) {
                    selectedGame = mode
                    if mode == .memoryMatch {
                        // Memory Match doesn't need book selection
                        startGame(with: nil)
                    } else {
                        showingBookSelection = true
                    }
                }
            }
        }
    }
    
    private var recentActivitySection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: Spacing.md) {
                Text("Recent Activity")
                    .scurrySection()
                    .foregroundColor(.white)
                
                VStack(spacing: Spacing.sm) {
                    HStack {
                        Image(systemName: "trophy.fill")
                            .foregroundColor(ScurryColor.accent)
                        Text("Completed Night quiz")
                            .scurryBody()
                            .foregroundColor(.white.opacity(0.9))
                        Spacer()
                        Text("+40 XP")
                            .scurryCaption()
                            .foregroundColor(ScurryColor.accent)
                    }
                    
                    HStack {
                        Image(systemName: "flame.fill")
                            .foregroundColor(ScurryColor.accent)
                        Text("7 day streak maintained")
                            .scurryBody()
                            .foregroundColor(.white.opacity(0.9))
                        Spacer()
                        Text("+25 XP")
                            .scurryCaption()
                            .foregroundColor(ScurryColor.accent)
                    }
                }
            }
            .padding(Spacing.lg)
        }
    }
    
    private func loadBooks() {
        Task {
            books = await contentService.fetchAllBooks()
        }
    }
    
    private func startGame(with book: Book?) {
        showingGame = true
    }
    
    @ViewBuilder
    private func gameView(for mode: PlayMode) -> some View {
        switch mode {
        case .quickQuiz:
            Text("Quick Quiz Game")
        case .timedChallenge:
            Text("Timed Challenge Game")
        case .flashcard:
            Text("Flashcard Game")
        case .memoryMatch:
            MemoryMatchGameView()
        case .speedRound:
            Text("Speed Round Game")
        }
    }
}

struct GameModeCard: View {
    let mode: PlayView.PlayMode
    let onTap: () -> Void
    
    var body: some View {
        GlassCard {
            VStack(spacing: Spacing.md) {
                Image(systemName: mode.icon)
                    .font(.system(size: 32))
                    .foregroundColor(ScurryColor.primary)
                
                Text(mode.rawValue)
                    .scurrySection()
                    .foregroundColor(.white)
                
                Text(mode.description)
                    .scurryBody()
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .padding(Spacing.lg)
        }
        .onTapGesture {
            onTap()
        }
    }
}

struct BookSelectionView: View {
    let books: [Book]
    let onBookSelected: (Book) -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            List(books) { book in
                HStack {
                    BookCoverPlaceholderView(
                        title: book.title,
                        gradientColors: book.coverGradient
                    )
                    .frame(width: 60, height: 90)
                    
                    VStack(alignment: .leading) {
                        Text(book.title)
                            .scurryBody()
                            .foregroundColor(.white)
                        
                        Text(book.author)
                            .scurryCaption()
                            .foregroundColor(.white.opacity(0.8))
                        
                        Text("\(book.quiz.count) questions")
                            .scurryCaption()
                            .foregroundColor(ScurryColor.secondary)
                    }
                    
                    Spacer()
                }
                .listRowBackground(ScurryColor.background)
                .onTapGesture {
                    onBookSelected(book)
                }
            }
            .background(ScurryColor.background)
            .navigationTitle("Select Book")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .scurryStyle()
                }
            }
        }
    }
}

struct PlayView_Previews: PreviewProvider {
    static var previews: some View {
        PlayView()
            .environmentObject(MockContentService())
            .environmentObject(MockXPService())
            .environmentObject(MockLeaderboardService())
            .environmentObject(MockAuthService())
    }
}
