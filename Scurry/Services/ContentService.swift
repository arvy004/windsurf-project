import Foundation

protocol ContentService {
    func fetchFeaturedBook() async -> Book
    func fetchAllBooks() async -> [Book]
    func fetchDailySummaryBook(for date: Date) async -> Book
}

class MockContentService: ContentService, ObservableObject {
    private let books: [Book]
    
    init() {
        self.books = Self.createDemoBooks()
    }
    
    func fetchFeaturedBook() async -> Book {
        try? await Task.sleep(nanoseconds: 500_000_000) // 0.5s delay
        return books[0] // Night by Elie Wiesel
    }
    
    func fetchAllBooks() async -> [Book] {
        try? await Task.sleep(nanoseconds: 300_000_000) // 0.3s delay
        return books
    }
    
    func fetchDailySummaryBook(for date: Date) async -> Book {
        try? await Task.sleep(nanoseconds: 200_000_000) // 0.2s delay
        let dayIndex = Calendar.current.component(.day, from: date) % books.count
        return books[dayIndex]
    }
    
    private static func createDemoBooks() -> [Book] {
        // Night by Elie Wiesel - Full content
        let nightBook = Book(
            id: UUID(),
            title: "Night",
            author: "Elie Wiesel",
            category: "Memoir",
            estimatedMinutes: 2,
            coverGradient: ["#5A4DFF", "#2ED3FF"],
            overview: "A powerful memoir of survival during the Holocaust, chronicling the author's experiences in Nazi concentration camps.",
            summarySections: [
                SummarySection(
                    id: UUID(),
                    title: "Context",
                    body: "Written in 1956, this memoir emerged from Elie Wiesel's need to bear witness to the atrocities he witnessed as a teenager. The book became a foundational text for Holocaust literature and education worldwide."
                ),
                SummarySection(
                    id: UUID(),
                    title: "Core Events",
                    body: "Wiesel recounts his deportation from Romania to Auschwitz, where he was separated from his mother and sister. He and his father endured forced labor, starvation, and the death march to Buchenwald. His father's death shortly before liberation marked a profound turning point."
                ),
                SummarySection(
                    id: UUID(),
                    title: "Themes",
                    body: "The memoir explores the loss of faith in the face of extreme suffering, the persistence of humanity amid dehumanization, and the moral responsibility to remember and testify. Wiesel questions how God could allow such suffering to exist."
                ),
                SummarySection(
                    id: UUID(),
                    title: "Why It Matters",
                    body: "Night serves as both historical testimony and philosophical reflection on human nature. It reminds readers that genocide begins with dehumanization and that bearing witness is essential to preventing future atrocities."
                )
            ],
            keyThemes: ["Loss of Faith", "Father-Son Bond", "Survival", "Memory", "Dehumanization"],
            timeline: [
                TimelineEvent(id: UUID(), label: "1941", detail: "Wiesel's family deported to ghetto", order: 1),
                TimelineEvent(id: UUID(), label: "1944", detail: "Arrival at Auschwitz", order: 2),
                TimelineEvent(id: UUID(), label: "1945", detail: "Death march to Buchenwald", order: 3),
                TimelineEvent(id: UUID(), label: "1945", detail: "Father's death", order: 4),
                TimelineEvent(id: UUID(), label: "1945", detail: "Liberation", order: 5)
            ],
            importantConcepts: ["Holocaust", "Concentration Camp", "Ghetto", "Death March", "Survivor's Guilt", "Testimony"],
            quiz: [
                QuizQuestion(
                    id: UUID(),
                    question: "In which year was Wiesel's family deported to the ghetto?",
                    answers: ["1939", "1941", "1943", "1945"],
                    correctAnswerIndex: 1,
                    explanation: "Wiesel's family was deported to the ghetto in 1941, several years before their deportation to concentration camps.",
                    difficulty: .easy,
                    xpReward: 10
                ),
                QuizQuestion(
                    id: UUID(),
                    question: "What was the first concentration camp Wiesel was sent to?",
                    answers: ["Buchenwald", "Dachau", "Auschwitz", "Treblinka"],
                    correctAnswerIndex: 2,
                    explanation: "Wiesel and his family were first sent to Auschwitz, where he was separated from his mother and sister.",
                    difficulty: .easy,
                    xpReward: 10
                ),
                QuizQuestion(
                    id: UUID(),
                    question: "What central theme does Wiesel explore throughout the memoir?",
                    answers: ["Revenge", "Loss of Faith", "Forgiveness", "Hope"],
                    correctAnswerIndex: 1,
                    explanation: "The loss of faith is a central theme as Wiesel questions how God could allow such suffering to exist.",
                    difficulty: .medium,
                    xpReward: 20
                ),
                QuizQuestion(
                    id: UUID(),
                    question: "Who accompanied Wiesel through most of his imprisonment?",
                    answers: ["His mother", "His sister", "His father", "His friend"],
                    correctAnswerIndex: 2,
                    explanation: "Wiesel's father was his constant companion through most of the ordeal until his death shortly before liberation.",
                    difficulty: .medium,
                    xpReward: 20
                ),
                QuizQuestion(
                    id: UUID(),
                    question: "What event marked Wiesel's final liberation?",
                    answers: ["Escape", "Allied Victory", "Camp Liberation", "Exchange"],
                    correctAnswerIndex: 2,
                    explanation: "Wiesel was liberated when Buchenwald was freed by Allied forces in April 1945.",
                    difficulty: .easy,
                    xpReward: 10
                ),
                QuizQuestion(
                    id: UUID(),
                    question: "What philosophical question does Wiesel grapple with?",
                    answers: ["Free will vs determinism", "Existence of evil", "Meaning of suffering", "All of the above"],
                    correctAnswerIndex: 3,
                    explanation: "Wiesel grapples with multiple philosophical questions including the existence of evil and the meaning of suffering.",
                    difficulty: .hard,
                    xpReward: 40
                ),
                QuizQuestion(
                    id: UUID(),
                    question: "What does the title 'Night' symbolize?",
                    answers: ["Time of day", "Darkness of the soul", "Sleep", "Dreams"],
                    correctAnswerIndex: 1,
                    explanation: "Night symbolizes the darkness of the human soul and the moral darkness of the Holocaust.",
                    difficulty: .medium,
                    xpReward: 20
                ),
                QuizQuestion(
                    id: UUID(),
                    question: "What responsibility does Wiesel believe survivors have?",
                    answers: ["Rebuild", "Forget", "Bear witness", "Seek revenge"],
                    correctAnswerIndex: 2,
                    explanation: "Wiesel believes survivors have a moral responsibility to bear witness and testify to prevent future atrocities.",
                    difficulty: .medium,
                    xpReward: 20
                )
            ]
        )
        
        // Stub books
        let briefHistory = Book(
            id: UUID(),
            title: "A Brief History of Time",
            author: "Stephen Hawking",
            category: "Science",
            estimatedMinutes: 2,
            coverGradient: ["#B7FF3C", "#5A4DFF"],
            overview: "An exploration of cosmology for the general reader, covering the nature of the universe from the Big Bang to black holes.",
            summarySections: [],
            keyThemes: ["Cosmology", "Physics", "Time"],
            timeline: [],
            importantConcepts: [],
            quiz: []
        )
        
        let immortalLife = Book(
            id: UUID(),
            title: "The Immortal Life of Henrietta Lacks",
            author: "Rebecca Skloot",
            category: "Science",
            estimatedMinutes: 2,
            coverGradient: ["#2ED3FF", "#B7FF3C"],
            overview: "The story of Henrietta Lacks, whose cancer cells became one of the most important tools in medical research.",
            summarySections: [],
            keyThemes: ["Medical Ethics", "Race", "Science"],
            timeline: [],
            importantConcepts: [],
            quiz: []
        )
        
        let sapiens = Book(
            id: UUID(),
            title: "Sapiens",
            author: "Yuval Noah Harari",
            category: "History",
            estimatedMinutes: 2,
            coverGradient: ["#5A4DFF", "#B7FF3C"],
            overview: "A brief history of humankind, exploring how Homo sapiens came to dominate the world.",
            summarySections: [],
            keyThemes: ["Evolution", "Civilization", "Anthropology"],
            timeline: [],
            importantConcepts: [],
            quiz: []
        )
        
        return [nightBook, briefHistory, immortalLife, sapiens]
    }
}
