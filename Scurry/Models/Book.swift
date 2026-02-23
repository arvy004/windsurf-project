import SwiftUI

struct Book: Codable, Identifiable, Hashable {
    let id: UUID
    let title: String
    let author: String
    let category: String
    let estimatedMinutes: Int
    let coverGradient: [String]
    let overview: String
    let summarySections: [SummarySection]
    let keyThemes: [String]
    let timeline: [TimelineEvent]
    let importantConcepts: [String]
    let quiz: [QuizQuestion]
}

struct SummarySection: Codable, Identifiable, Hashable {
    let id: UUID
    let title: String
    let body: String
}

struct TimelineEvent: Codable, Identifiable, Hashable {
    let id: UUID
    let label: String
    let detail: String
    let order: Int
}

struct QuizQuestion: Codable, Identifiable, Hashable {
    let id: UUID
    let question: String
    let answers: [String]
    let correctAnswerIndex: Int
    let explanation: String
    let difficulty: QuizDifficulty
    let xpReward: Int
}

enum QuizDifficulty: String, Codable, CaseIterable {
    case easy, medium, hard
    
    var baseXP: Int {
        switch self {
        case .easy: return 10
        case .medium: return 20
        case .hard: return 40
        }
    }
}
