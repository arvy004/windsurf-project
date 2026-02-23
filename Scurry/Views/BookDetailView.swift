import SwiftUI

struct BookDetailView: View {
    let book: Book
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTab = 0
    
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 0) {
                    // Hero Header
                    heroHeader
                    
                    // Content Tabs
                    VStack(spacing: 0) {
                        // Tab Selector
                        tabSelector
                        
                        // Tab Content
                        TabView(selection: $selectedTab) {
                            overviewView.tag(0)
                            summaryView.tag(1)
                            keyIdeasView.tag(2)
                            timelineView.tag(3)
                            quizView.tag(4)
                        }
                        .frame(height: 400)
                    }
                }
            }
            .background(ScurryColor.background)
            .navigationTitle(book.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .scurryStyle()
                }
            }
        }
    }
    
    private var heroHeader: some View {
        ZStack {
            // Blurred gradient background
            LinearGradient(
                colors: book.coverGradient.compactMap { Color(hex: $0) },
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .frame(height: 250)
            .blur(radius: 20)
            
            VStack(spacing: Spacing.lg) {
                BookCoverPlaceholderView(
                    title: book.title,
                    gradientColors: book.coverGradient
                )
                .frame(width: 120, height: 180)
                
                VStack(spacing: Spacing.sm) {
                    Text(book.title)
                        .scurryTitle()
                        .foregroundColor(.white)
                    
                    Text("by \(book.author)")
                        .scurryBody()
                        .foregroundColor(.white.opacity(0.8))
                    
                    Text(book.category)
                        .scurryCaption()
                        .foregroundColor(ScurryColor.secondary)
                }
            }
            .padding(Spacing.xl)
        }
    }
    
    private var tabSelector: some View {
        HStack {
            ForEach(["Overview", "Summary", "Ideas", "Timeline", "Quiz"], id: \.self) { tab in
                Button(tab) {
                    selectedTab = ["Overview", "Summary", "Ideas", "Timeline", "Quiz"].firstIndex(of: tab) ?? 0
                }
                .scurryStyle()
                .foregroundColor(selectedTab == ["Overview", "Summary", "Ideas", "Timeline", "Quiz"].firstIndex(of: tab) ?? 0 == ["Overview", "Summary", "Ideas", "Timeline", "Quiz"].firstIndex(of: tab) ?? 0 ? .white : .white.opacity(0.6))
                .padding(.horizontal, Spacing.md)
                .padding(.vertical, Spacing.sm)
                .background(
                    selectedTab == ["Overview", "Summary", "Ideas", "Timeline", "Quiz"].firstIndex(of: tab) ?? 0 ?
                    ScurryColor.glass : Color.clear
                )
                .cornerRadius(Spacing.secondaryRadius)
            }
        }
        .padding(Spacing.lg)
    }
    
    private var overviewView: some View {
        ScrollView {
            GlassCard {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    Text("Overview")
                        .scurrySection()
                        .foregroundColor(.white)
                    
                    Text(book.overview)
                        .scurryBody()
                        .foregroundColor(.white.opacity(0.9))
                        .lineSpacing(4)
                }
                .padding(Spacing.lg)
            }
            .padding(Spacing.lg)
        }
    }
    
    private var summaryView: some View {
        ScrollView {
            LazyVStack(spacing: Spacing.lg) {
                ForEach(book.summarySections) { section in
                    GlassCard {
                        VStack(alignment: .leading, spacing: Spacing.md) {
                            Text(section.title)
                                .scurrySection()
                                .foregroundColor(.white)
                            
                            Text(section.body)
                                .scurryBody()
                                .foregroundColor(.white.opacity(0.9))
                                .lineSpacing(4)
                        }
                        .padding(Spacing.lg)
                    }
                }
            }
            .padding(Spacing.lg)
        }
    }
    
    private var keyIdeasView: some View {
        ScrollView {
            LazyVStack(spacing: Spacing.lg) {
                GlassCard {
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        Text("Key Themes")
                            .scurrySection()
                            .foregroundColor(.white)
                        
                        ForEach(book.keyThemes, id: \.self) { theme in
                            HStack {
                                Circle()
                                    .fill(ScurryColor.accent)
                                    .frame(width: 8, height: 8)
                                Text(theme)
                                    .scurryBody()
                                    .foregroundColor(.white.opacity(0.9))
                                Spacer()
                            }
                        }
                    }
                    .padding(Spacing.lg)
                }
                
                GlassCard {
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        Text("Important Concepts")
                            .scurrySection()
                            .foregroundColor(.white)
                        
                        ForEach(book.importantConcepts, id: \.self) { concept in
                            HStack {
                                Circle()
                                    .fill(ScurryColor.secondary)
                                    .frame(width: 8, height: 8)
                                Text(concept)
                                    .scurryBody()
                                    .foregroundColor(.white.opacity(0.9))
                                Spacer()
                            }
                        }
                    }
                    .padding(Spacing.lg)
                }
            }
            .padding(Spacing.lg)
        }
    }
    
    private var timelineView: some View {
        ScrollView {
            LazyVStack(spacing: Spacing.lg) {
                ForEach(book.timeline.sorted { $0.order < $1.order }) { event in
                    GlassCard {
                        HStack(spacing: Spacing.md) {
                            VStack {
                                Circle()
                                    .fill(ScurryColor.primary)
                                    .frame(width: 16, height: 16)
                                if event.order < book.timeline.count {
                                    Rectangle()
                                        .fill(ScurryColor.glass)
                                        .frame(width: 2)
                                }
                            }
                            
                            VStack(alignment: .leading, spacing: Spacing.sm) {
                                Text(event.label)
                                    .scurrySection()
                                    .foregroundColor(.white)
                                
                                Text(event.detail)
                                    .scurryBody()
                                    .foregroundColor(.white.opacity(0.9))
                            }
                            
                            Spacer()
                        }
                        .padding(Spacing.lg)
                    }
                }
            }
            .padding(Spacing.lg)
        }
    }
    
    private var quizView: some View {
        VStack(spacing: Spacing.lg) {
            if book.quiz.isEmpty {
                GlassCard {
                    VStack(spacing: Spacing.md) {
                        Image(systemName: "questionmark.circle")
                            .font(.system(size: 48))
                            .foregroundColor(ScurryColor.secondary)
                        
                        Text("Quiz Coming Soon")
                            .scurrySection()
                            .foregroundColor(.white)
                        
                        Text("Test your knowledge about this book")
                            .scurryBody()
                            .foregroundColor(.white.opacity(0.8))
                            .multilineTextAlignment(.center)
                    }
                    .padding(Spacing.xl)
                }
            } else {
                GlassCard {
                    VStack(spacing: Spacing.md) {
                        Image(systemName: "brain.head.profile")
                            .font(.system(size: 48))
                            .foregroundColor(ScurryColor.accent)
                        
                        Text("Ready to Test Your Knowledge?")
                            .scurrySection()
                            .foregroundColor(.white)
                        
                        Text("\(book.quiz.count) questions available")
                            .scurryBody()
                            .foregroundColor(.white.opacity(0.8))
                        
                        Button("Start Quiz") {
                            // Navigate to quiz
                        }
                        .scurryStyle()
                        .padding(.horizontal, Spacing.xl)
                        .padding(.vertical, Spacing.md)
                        .background(ScurryColor.gradient)
                        .foregroundColor(.white)
                        .cornerRadius(Spacing.secondaryRadius)
                    }
                    .padding(Spacing.xl)
                }
            }
        }
        .padding(Spacing.lg)
    }
}

struct BookDetailView_Previews: PreviewProvider {
    static var previews: some View {
        BookDetailView(book: MockContentService().createDemoBooks()[0])
    }
}
