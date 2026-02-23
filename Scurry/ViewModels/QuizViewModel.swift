import SwiftUI

@MainActor
class QuizViewModel: ObservableObject {
    @Published var questions: [QuizQuestion] = []
    @Published var currentQuestionIndex = 0
    @Published var selectedAnswerIndex: Int? = nil
    @Published var score = 0
    @Published var isComplete = false
    @Published var showFeedback = false
    @Published var earnedXP = 0
    @Published var isLoading = false
    
    private let xpService: XPService
    private let authService: AuthService
    
    init(xpService: XPService, authService: AuthService) {
        self.xpService = xpService
        self.authService = authService
    }
    
    var currentQuestion: QuizQuestion? {
        guard currentQuestionIndex < questions.count else { return nil }
        return questions[currentQuestionIndex]
    }
    
    var progress: Double {
        guard !questions.isEmpty else { return 0 }
        return Double(currentQuestionIndex) / Double(questions.count)
    }
    
    func startQuiz(with book: Book) {
        questions = book.quiz
        currentQuestionIndex = 0
        selectedAnswerIndex = nil
        score = 0
        isComplete = false
        showFeedback = false
        earnedXP = 0
    }
    
    func submitAnswer() {
        guard let question = currentQuestion,
              let selectedIndex = selectedAnswerIndex else { return }
        
        showFeedback = true
        
        if selectedIndex == question.correctAnswerIndex {
            score += 1
            earnedXP += question.xpReward
        }
    }
    
    func nextQuestion() {
        currentQuestionIndex += 1
        selectedAnswerIndex = nil
        showFeedback = false
        
        if currentQuestionIndex >= questions.count {
            finishQuiz()
        }
    }
    
    private func finishQuiz() {
        isComplete = true
        
        Task {
            // Award XP for correct answers
            await xpService.awardXP(earnedXP, reason: "Quiz completion")
            
            // Perfect score bonus
            if score == questions.count {
                await xpService.awardXP(50, reason: "Perfect quiz score")
                earnedXP += 50
            }
            
            // Update user profile
            var profile = await authService.currentUserProfile()
            profile.booksCompleted += 1
            let newAverage = (profile.averageQuizScore * Double(profile.booksCompleted - 1) + Double(score)) / Double(profile.booksCompleted)
            profile.averageQuizScore = newAverage
            await authService.updateProfile(profile)
        }
    }
}
