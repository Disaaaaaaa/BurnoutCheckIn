import Foundation

struct HomeworkAnswer: Identifiable, Codable, Equatable {
    let id: UUID
    let index: Int
    let questionId: UUID
    let selectedIndex: Int
    let correct: Bool
    let responseMs: Int
    let answeredAt: Date

    init(index: Int, questionId: UUID, selectedIndex: Int, correct: Bool, responseMs: Int) {
        self.id = UUID()
        self.index = index
        self.questionId = questionId
        self.selectedIndex = selectedIndex
        self.correct = correct
        self.responseMs = responseMs
        self.answeredAt = Date()
    }
}
