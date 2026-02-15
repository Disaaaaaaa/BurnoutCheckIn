import Foundation

enum HomeworkQuestionType: String, Codable {
    case arithmetic
    case logic
}

struct HomeworkQuestion: Identifiable, Codable, Equatable {
    let id: UUID
    let index: Int
    let type: HomeworkQuestionType
    let prompt: String
    let options: [String]
    let correctIndex: Int

    init(index: Int, type: HomeworkQuestionType, prompt: String, options: [String], correctIndex: Int) {
        self.id = UUID()
        self.index = index
        self.type = type
        self.prompt = prompt
        self.options = options
        self.correctIndex = correctIndex
    }
}
