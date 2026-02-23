import SwiftUI

struct MemoryMatchGameView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var xpService: XPService
    
    @State private var cards: [MemoryCard] = []
    @State private var selectedCards: [MemoryCard] = []
    @State private var matchedPairs = 0
    @State private var moves = 0
    @State private var gameComplete = false
    @State private var showConfetti = false
    
    private let themes = ["Faith", "Family", "Survival", "Memory", "Justice"]
    private let events = ["Deportation", "Auschwitz", "Death March", "Liberation", "Testimony"]
    
    var body: some View {
        NavigationStack {
            VStack(spacing: Spacing.lg) {
                // Game Stats
                gameStats
                
                // Game Board
                gameBoard
                
                // Action Buttons
                actionButtons
            }
            .padding(Spacing.lg)
            .background(ScurryColor.background)
            .navigationTitle("Memory Match")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                    .scurryStyle()
                }
            }
            .onAppear {
                setupGame()
            }
            .overlay(
                Group {
                    if gameComplete {
                        ConfettiView()
                            .allowsHitTesting(false)
                    }
                }
            )
        }
    }
    
    private var gameStats: some View {
        GlassCard {
            HStack {
                VStack {
                    Text("Moves")
                        .scurryCaption()
                        .foregroundColor(.white.opacity(0.8))
                    Text("\(moves)")
                        .scurrySection()
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                VStack {
                    Text("Pairs")
                        .scurryCaption()
                        .foregroundColor(.white.opacity(0.8))
                    Text("\(matchedPairs)/\(themes.count)")
                        .scurrySection()
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                VStack {
                    Text("Score")
                        .scurryCaption()
                        .foregroundColor(.white.opacity(0.8))
                    Text("\(max(0, 100 - moves * 2))")
                        .scurrySection()
                        .foregroundColor(ScurryColor.accent)
                }
            }
        }
    }
    
    private var gameBoard: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible()),
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: Spacing.sm) {
            ForEach(cards) { card in
                CardView(card: card) {
                    cardTapped(card)
                }
            }
        }
    }
    
    private var actionButtons: some View {
        VStack(spacing: Spacing.md) {
            if gameComplete {
                VStack(spacing: Spacing.md) {
                    Text("Game Complete!")
                        .scurrySection()
                        .foregroundColor(.white)
                    
                    Text("Score: \(max(0, 100 - moves * 2))")
                        .scurryBody()
                        .foregroundColor(ScurryColor.accent)
                    
                    Button("Play Again") {
                        setupGame()
                    }
                    .scurryStyle()
                    .padding(.horizontal, Spacing.xl)
                    .padding(.vertical, Spacing.md)
                    .background(ScurryColor.gradient)
                    .foregroundColor(.white)
                    .cornerRadius(Spacing.secondaryRadius)
                }
            } else {
                Button("New Game") {
                    setupGame()
                }
                .scurryStyle()
                .padding(.horizontal, Spacing.xl)
                .padding(.vertical, Spacing.md)
                .background(ScurryColor.glass)
                .foregroundColor(.white)
                .cornerRadius(Spacing.secondaryRadius)
            }
        }
    }
    
    private func setupGame() {
        let allItems = themes + events
        cards = allItems.enumerated().map { index, item in
            MemoryCard(
                id: UUID(),
                content: item,
                isFlipped: false,
                isMatched: false,
                type: index < themes.count ? .theme : .event
            )
        }.shuffled()
        
        selectedCards = []
        matchedPairs = 0
        moves = 0
        gameComplete = false
        showConfetti = false
    }
    
    private func cardTapped(_ card: MemoryCard) {
        guard !card.isFlipped && !card.isMatched && selectedCards.count < 2 else { return }
        
        if let index = cards.firstIndex(where: { $0.id == card.id }) {
            cards[index].isFlipped = true
            selectedCards.append(cards[index])
            
            if selectedCards.count == 2 {
                moves += 1
                checkForMatch()
            }
        }
    }
    
    private func checkForMatch() {
        guard selectedCards.count == 2 else { return }
        
        let card1 = selectedCards[0]
        let card2 = selectedCards[1]
        
        // Check if they match (theme with corresponding event)
        let isMatch = (card1.type == .theme && card2.type == .event) ||
                     (card1.type == .event && card2.type == .theme)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            if isMatch {
                // Mark as matched
                if let index1 = cards.firstIndex(where: { $0.id == card1.id }) {
                    cards[index1].isMatched = true
                }
                if let index2 = cards.firstIndex(where: { $0.id == card2.id }) {
                    cards[index2].isMatched = true
                }
                
                matchedPairs += 1
                
                if matchedPairs == themes.count {
                    gameComplete = true
                    showConfetti = true
                    awardXP()
                }
            } else {
                // Flip back
                if let index1 = cards.firstIndex(where: { $0.id == card1.id }) {
                    cards[index1].isFlipped = false
                }
                if let index2 = cards.firstIndex(where: { $0.id == card2.id }) {
                    cards[index2].isFlipped = false
                }
            }
            
            selectedCards = []
        }
    }
    
    private func awardXP() {
        Task {
            let score = max(0, 100 - moves * 2)
            await xpService.awardXP(score, reason: "Memory Match game completed")
        }
    }
}

struct MemoryCard: Identifiable {
    let id: UUID
    let content: String
    var isFlipped: Bool
    var isMatched: Bool
    let type: CardType
    
    enum CardType {
        case theme, event
    }
}

struct CardView: View {
    let card: MemoryCard
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            ZStack {
                if card.isFlipped || card.isMatched {
                    // Front of card
                    GlassCard {
                        VStack {
                            Image(systemName: card.type == .theme ? "brain.head.profile" : "calendar")
                                .font(.system(size: 20))
                                .foregroundColor(card.isMatched ? ScurryColor.accent : ScurryColor.primary)
                            
                            Text(card.content)
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                        }
                        .frame(height: 80)
                    }
                } else {
                    // Back of card
                    RoundedRectangle(cornerRadius: Spacing.secondaryRadius)
                        .fill(ScurryColor.glass)
                        .overlay(
                            RoundedRectangle(cornerRadius: Spacing.secondaryRadius)
                                .stroke(ScurryColor.glassStroke, lineWidth: 1)
                        )
                        .frame(height: 80)
                        .overlay(
                            Image(systemName: "questionmark")
                                .foregroundColor(.white.opacity(0.6))
                        )
                }
            }
        }
        .scurryStyle()
        .disabled(card.isMatched)
        .opacity(card.isMatched ? 0.7 : 1.0)
    }
}

struct MemoryMatchGameView_Previews: PreviewProvider {
    static var previews: some View {
        MemoryMatchGameView()
            .environmentObject(MockXPService())
    }
}
