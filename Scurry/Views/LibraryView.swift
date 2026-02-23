import SwiftUI

struct LibraryView: View {
    @StateObject private var viewModel = LibraryViewModel(contentService: MockContentService())
    @State private var selectedBook: Book?
    @State private var showingBookDetail = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Search and Filter Section
                searchAndFilterSection
                
                // Books Grid
                if viewModel.isLoading {
                    ProgressView()
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: Spacing.lg) {
                            ForEach(viewModel.filteredBooks) { book in
                                BookCardView(book: book)
                                    .onTapGesture {
                                        selectedBook = book
                                        showingBookDetail = true
                                    }
                            }
                        }
                        .padding(Spacing.lg)
                    }
                }
            }
            .background(ScurryColor.background)
            .navigationTitle("Library")
            .searchable(text: $viewModel.searchQuery, prompt: "Search books...")
            .sheet(isPresented: $showingBookDetail) {
                if let book = selectedBook {
                    BookDetailView(book: book)
                }
            }
        }
    }
    
    private var searchAndFilterSection: some View {
        VStack(spacing: Spacing.md) {
            // Category Filter Chips
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Spacing.sm) {
                    ForEach(viewModel.categories, id: \.self) { category in
                        Button(category) {
                            viewModel.selectCategory(category)
                        }
                        .scurryStyle()
                        .padding(.horizontal, Spacing.md)
                        .padding(.vertical, Spacing.sm)
                        .background(
                            viewModel.selectedCategory == category ?
                            ScurryColor.gradient :
                            ScurryColor.glass
                        )
                        .foregroundColor(.white)
                        .cornerRadius(Spacing.secondaryRadius)
                    }
                }
                .padding(.horizontal, Spacing.lg)
            }
        }
        .padding(.vertical, Spacing.md)
        .background(ScurryColor.background)
    }
}

struct BookCardView: View {
    let book: Book
    
    var body: some View {
        GlassCard {
            VStack(spacing: Spacing.sm) {
                BookCoverPlaceholderView(
                    title: book.title,
                    gradientColors: book.coverGradient
                )
                .frame(height: 150)
                
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text(book.title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .lineLimit(2)
                    
                    Text(book.author)
                        .scurryCaption()
                        .foregroundColor(.white.opacity(0.8))
                    
                    Text(book.category)
                        .scurryCaption()
                        .foregroundColor(ScurryColor.secondary)
                    
                    HStack {
                        Image(systemName: "clock.fill")
                            .foregroundColor(ScurryColor.accent)
                        Text("\(book.estimatedMinutes) min")
                            .scurryCaption()
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
            }
        }
    }
}

struct LibraryView_Previews: PreviewProvider {
    static var previews: some View {
        LibraryView()
            .environmentObject(MockContentService())
            .environmentObject(MockXPService())
            .environmentObject(MockLeaderboardService())
            .environmentObject(MockAuthService())
    }
}
