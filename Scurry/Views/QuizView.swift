import SwiftUI

struct QuizView: View {
    let book: Book
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: QuizViewModel
    @EnvironmentObject private var xpService: XPService
    @EnvironmentObject private var authService: AuthService
    
    init(book: Book) {
        self.book = book
        self._viewModel = StateObject(wrappedValue: QuizViewModel(xpService: MockXPService(), authService: MockAuthService()))
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Progress Bar
                progressBar
                
                // Quiz Content
                if viewModel.isComplete {
                    quizCompleteView
                } else if let question = viewModel.currentQuestion {
                    questionView(question)
                } else {
                    ProgressView()
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .background(ScurryColor.background)
            .navigationTitle("Quiz")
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
                viewModel.startQuiz(with: book)
            }
        }
    }
    
    private var progressBar: some View {
        VStack(spacing: Spacing.sm) {
            HStack {
                Text("Question \(viewModel.currentQuestionIndex + 1) of \(viewModel.questions.count)")
                    .scurryCaption()
                    .foregroundColor(.white.opacity(0.8))
                
                Spacer()
                
                Text("Score: \(viewModel.score)")
                    .scurryCaption()
                    .foregroundColor(ScurryColor.accent)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(ScurryColor.glass)
                        .frame(height: 4)
                    
                    Rectangle()
                        .fill(ScurryColor.gradient)
                        .frame(width: geometry.size.width * viewModel.progress, height: 4)
                }
            }
            .frame(height: 4)
        }
        .padding(Spacing.lg)
    }
    
    private func questionView(_ question: QuizQuestion) -> some View {
        ScrollView {
            LazyVStack(spacing: Spacing.xl) {
                // Question
                GlassCard {
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        HStack {
                            Text(question.difficulty.rawValue.capitalized)
                                .scurryCaption()
                                .padding(.horizontal, Spacing.sm)
                                .padding(.vertical, 2)
                                .background(difficultyColor(question.difficulty))
                                .cornerRadius(4)
                            
                            Spacer()
                            
                            Text("\(question.xpReward) XP")
                                .scurryCaption()
                                .foregroundColor(ScurryColor.accent)
                        }
                        
                        Text(question.question)
                            .scurrySection()
                            .foregroundColor(.white)
                    }
                    .padding(Spacing.lg)
                }
                
                // Answers
                VStack(spacing: Spacing.md) {
                    ForEach(0..<question.answers.count, id: \.self) { index in
                        AnswerButton(
                            answer: question.answers[index],
                            isSelected: viewModel.selectedAnswerIndex == index,
                            isCorrect: viewModel.showFeedback && index == question.correctAnswerIndex,
                            isWrong: viewModel.showFeedback && viewModel.selectedAnswerIndex == index && index != question.correctAnswerIndex
                        ) {
                            if !viewModel.showFeedback {
                                viewModel.selectedAnswerIndex = index
                            }
                        }
                    }
                }
                
                // Feedback
                if viewModel.showFeedback {
                    GlassCard {
                        VStack(alignment: .leading, spacing: Spacing.sm) {
                            HStack {
                                Image(systemName: viewModel.selectedAnswerIndex == question.correctAnswerIndex ? "checkmark.circle.fill" : "xmark.circle.fill")
                                    .foregroundColor(viewModel.selectedAnswerIndex == question.correctAnswerIndex ? .green : .red)
                                
                                Text(viewModel.selectedAnswerIndex == question.correctAnswerIndex ? "Correct!" : "Incorrect")
                                    .scurryBody()
                                    .fontWeight(.semibold)
                                    .foregroundColor(viewModel.selectedAnswerIndex == question.correctAnswerIndex ? .green : .red)
                            }
                            
                            Text(question.explanation)
                                .scurryBody()
                                .foregroundColor(.white.opacity(0.9))
                                .lineSpacing(4)
                        }
                        .padding(Spacing.lg)
                    }
                }
                
                // Submit/Next Button
                Button(viewModel.showFeedback ? "Next Question" : "Submit Answer") {
                    if viewModel.showFeedback {
                        viewModel.nextQuestion()
                    } else {
                        viewModel.submitAnswer()
                    }
                }
                .scurryStyle()
                .disabled(viewModel.selectedAnswerIndex == nil && !viewModel.showFeedback)
                .padding(.horizontal, Spacing.xl)
                .padding(.vertical, Spacing.md)
                .background(
                    (viewModel.selectedAnswerIndex == nil && !viewModel.showFeedback) ?
                    ScurryColor.glass :
                    ScurryColor.gradient
                )
                .foregroundColor(.white)
                .cornerRadius(Spacing.secondaryRadius)
            }
            .padding(Spacing.lg)
        }
    }
    
    private var quizCompleteView: some View {
        VStack(spacing: Spacing.xl) {
            GlassCard {
                VStack(spacing: Spacing.lg) {
                    Image(systemName: "trophy.fill")
                        .font(.system(size: 64))
                        .foregroundColor(ScurryColor.accent)
                    
                    VStack(spacing: Spacing.sm) {
                        Text("Quiz Complete!")
                            .scurryTitle()
                            .foregroundColor(.white)
                        
                        Text("You scored \(viewModel.score) out of \(viewModel.questions.count)")
                            .scurrySection()
                            .foregroundColor(.white.opacity(0.9))
                    }
                    
                    VStack(spacing: Spacing.sm) {
                        HStack {
                            Text("Base XP:")
                                .scurryBody()
                                .foregroundColor(.white.opacity(0.8))
                            
                            Spacer()
                            
                            Text("\(viewModel.earnedXP - (viewModel.score == viewModel.questions.count ? 50 : 0))")
                                .scurryBody()
                                .foregroundColor(.white)
                        }
                        
                        if viewModel.score == viewModel.questions.count {
                            HStack {
                                Text("Perfect Bonus:")
                                    .scurryBody()
                                    .foregroundColor(.white.opacity(0.8))
                                
                                Spacer()
                                
                                Text("+50")
                                    .scurryBody()
                                    .foregroundColor(ScurryColor.accent)
                            }
                        }
                        
                        Divider()
                            .background(ScurryColor.glassStroke)
                        
                        HStack {
                            Text("Total XP:")
                                .scurrySection()
                                .foregroundColor(.white)
                            
                            Spacer()
                            
                            Text("\(viewModel.earnedXP)")
                                .scurrySection()
                                .fontWeight(.bold)
                                .foregroundColor(ScurryColor.accent)
                        }
                    }
                }
                .padding(Spacing.xl)
            }
            
            Button("Done") {
                dismiss()
            }
            .scurryStyle()
            .padding(.horizontal, Spacing.xl)
            .padding(.vertical, Spacing.md)
            .background(ScurryColor.gradient)
            .foregroundColor(.white)
            .cornerRadius(Spacing.secondaryRadius)
        }
        .padding(Spacing.lg)
        .overlay(
            Group {
                if viewModel.score == viewModel.questions.count {
                    ConfettiView()
                        .allowsHitTesting(false)
                }
            }
        )
    }
    
    private func difficultyColor(_ difficulty: QuizDifficulty) -> Color {
        switch difficulty {
        case .easy: return .green
        case .medium: return .orange
        case .hard: return .red
        }
    }
}

struct AnswerButton: View {
    let answer: String
    let isSelected: Bool
    let isCorrect: Bool
    let isWrong: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                Text(answer)
                    .scurryBody()
                    .foregroundColor(.white)
                    .multilineTextAlignment(.leading)
                
                Spacer()
                
                if isCorrect {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                } else if isWrong {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.red)
                }
            }
            .padding(Spacing.lg)
            .background(
                isCorrect ? .green.opacity(0.2) :
                isWrong ? .red.opacity(0.2) :
                isSelected ? ScurryColor.glass.opacity(0.3) :
                ScurryColor.glass
            )
            .overlay(
                RoundedRectangle(cornerRadius: Spacing.cardRadius)
                    .stroke(
                        isCorrect ? .green :
                        isWrong ? .red :
                        isSelected ? ScurryColor.primary :
                        ScurryColor.glassStroke,
                        lineWidth: 2
                    )
            )
            .cornerRadius(Spacing.cardRadius)
        }
        .scurryStyle()
        .disabled(isCorrect || isWrong)
    }
}

struct QuizView_Previews: PreviewProvider {
    static var previews: some View {
        QuizView(book: MockContentService().createDemoBooks()[0])
            .environmentObject(MockXPService())
            .environmentObject(MockAuthService())
    }
}
