import Foundation

struct HomeworkSession: Identifiable, Codable, Equatable {
    let id: UUID
    let startedAt: Date
    let endedAt: Date

    let topic: String
    let difficulty: Int

    let questionsAnswered: Int
    let correctCount: Int
    let avgResponseMs: Double

    let fatigueDetected: Bool
    let fatigueAtIndex: Int

    init(
        topic: String,
        difficulty: Int,
        startedAt: Date,
        endedAt: Date,
        questionsAnswered: Int,
        correctCount: Int,
        avgResponseMs: Double,
        fatigueDetected: Bool,
        fatigueAtIndex: Int
    ) {
        self.id = UUID()
        self.topic = topic
        self.difficulty = difficulty
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.questionsAnswered = questionsAnswered
        self.correctCount = correctCount
        self.avgResponseMs = avgResponseMs
        self.fatigueDetected = fatigueDetected
        self.fatigueAtIndex = fatigueAtIndex
    }
}
