import Foundation

enum CognitiveQuestionType: String, Codable {
    case arith
    case logic
}

struct CognitiveQuestion: Codable, Identifiable, Equatable {
    let id: String                 // stable id for this day
    let type: CognitiveQuestionType
    let difficulty: Int            // 1...5
    let prompt: String
    let options: [String]          // 4 options
    let correctIndex: Int          // 0...3
}
