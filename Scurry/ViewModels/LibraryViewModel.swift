import SwiftUI

@MainActor
class LibraryViewModel: ObservableObject {
    @Published var books: [Book] = []
    @Published var searchQuery: String = ""
    @Published var selectedCategory: String = "All"
    @Published var isLoading = false
    
    private let contentService: ContentService
    
    init(contentService: ContentService) {
        self.contentService = contentService
        loadBooks()
    }
    
    var filteredBooks: [Book] {
        var filtered = books
        
        // Filter by category
        if selectedCategory != "All" {
            filtered = filtered.filter { $0.category == selectedCategory }
        }
        
        // Filter by search query
        if !searchQuery.isEmpty {
            filtered = filtered.filter { book in
                book.title.localizedCaseInsensitiveContains(searchQuery) ||
                book.author.localizedCaseInsensitiveContains(searchQuery) ||
                book.category.localizedCaseInsensitiveContains(searchQuery)
            }
        }
        
        return filtered
    }
    
    var categories: [String] {
        let allCategories = Set(books.map { $0.category })
        return ["All"] + Array(allCategories).sorted()
    }
    
    func loadBooks() {
        Task {
            isLoading = true
            books = await contentService.fetchAllBooks()
            isLoading = false
        }
    }
    
    func selectCategory(_ category: String) {
        selectedCategory = category
    }
}
