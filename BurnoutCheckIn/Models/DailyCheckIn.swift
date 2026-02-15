import Foundation

struct DailyCheckIn: Codable, Identifiable, Equatable {
    let id: UUID
    let dateKey: String
    let createdAt: Date

    let sleep: Int
    let energy: Int
    let motivation: Int
    let stress: Int

    // Cognitive:
    // -1 = skipped, otherwise 0..2
    let cogCorrect: Int
    // -1 = skipped, otherwise ms avg
    let cogAvgMs: Double

    let scoreRaw: Double
    let scoreFinal: Double

    init(
        date: Date,
        sleep: Int, energy: Int, motivation: Int, stress: Int,
        cogCorrect: Int, cogAvgMs: Double,
        scoreRaw: Double, scoreFinal: Double
    ) {
        self.id = UUID()
        self.dateKey = DateUtils.dayKey(date)
        self.createdAt = Date()
        self.sleep = sleep
        self.energy = energy
        self.motivation = motivation
        self.stress = stress
        self.cogCorrect = cogCorrect
        self.cogAvgMs = cogAvgMs
        self.scoreRaw = scoreRaw
        self.scoreFinal = scoreFinal
    }
}
