import Foundation

enum SubjectiveQuestionService {

    static func dailyQuestions(userId: String, date: Date) -> [SubjectiveQuestion] {
        let dayKey = DateUtils.dayKey(date)
        let seed = stableSeed(userId: userId, dayKey: dayKey)

        var rng = SeededRandom(seed: seed &+ 0xA5A5A5A5) // другой seed, чтобы не совпадало с cognitive

        // Варианты формулировок (рандомим ежедневно)
        let sleepVariants = [
            "How was your sleep?",
            "How well did you sleep last night?",
            "Sleep quality this night?"
        ]

        let energyVariants = [
            "Energy right now?",
            "How energized do you feel?",
            "Your energy level right now?"
        ]

        let motivationVariants = [
            "Motivation today?",
            "How motivated do you feel today?",
            "Motivation to study today?"
        ]

        let stressVariants = [
            "Stress level?",
            "How stressed do you feel?",
            "Stress level right now?"
        ]

        func pick(_ arr: [String]) -> String {
            arr[rng.nextInt(0...(arr.count - 1))]
        }

        var questions: [SubjectiveQuestion] = [
            SubjectiveQuestion(id: "\(dayKey)-sleep", key: .sleep, prompt: pick(sleepVariants)),
            SubjectiveQuestion(id: "\(dayKey)-energy", key: .energy, prompt: pick(energyVariants)),
            SubjectiveQuestion(id: "\(dayKey)-motivation", key: .motivation, prompt: pick(motivationVariants)),
            SubjectiveQuestion(id: "\(dayKey)-stress", key: .stress, prompt: pick(stressVariants))
        ]

        // Рандомим порядок вопросов (но стабильно на один день)
        rng.shuffle(&questions)
        return questions
    }

    private static func stableSeed(userId: String, dayKey: String) -> UInt64 {
        let s = "\(userId)|\(dayKey)"
        var h: UInt64 = 1469598103934665603
        for b in s.utf8 {
            h ^= UInt64(b)
            h &*= 1099511628211
        }
        return h
    }
}
