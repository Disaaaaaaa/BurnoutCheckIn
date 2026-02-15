import Foundation

enum HomeworkAnalysisService {
    struct Analysis {
        let answered: Int
        let correct: Int
        let avgMs: Double
        let fatigueDetected: Bool
        let fatigueAtIndex: Int
        let story: String
    }

    static func analyze(topic: String, answers: [HomeworkAnswer]) -> Analysis {
        let answered = answers.count
        let correct = answers.filter { $0.correct }.count
        let avgMs = answered == 0 ? 0 : Double(answers.map { $0.responseMs }.reduce(0, +)) / Double(answered)

        let baselineCount = min(5, answered)
        let baselineMs: Double = baselineCount == 0 ? 0 : Double(answers.prefix(baselineCount).map { $0.responseMs }.reduce(0, +)) / Double(baselineCount)

        var fatigueDetected = false
        var fatigueAt = -1

        if answered >= 8, baselineMs > 0 {
            for i in 7..<answered {
                let window = answers[(i-2)...i]
                let wAvg = Double(window.map { $0.responseMs }.reduce(0, +)) / 3.0
                if wAvg >= baselineMs * 1.6 {
                    fatigueDetected = true
                    fatigueAt = answers[i].index
                    break
                }
            }
        }

        let story = buildStory(topic: topic, answered: answered, fatigueDetected: fatigueDetected)
        return Analysis(
            answered: answered,
            correct: correct,
            avgMs: avgMs,
            fatigueDetected: fatigueDetected,
            fatigueAtIndex: fatigueAt,
            story: story
        )
    }

    private static func buildStory(topic: String, answered: Int, fatigueDetected: Bool) -> String {
        let base: String
        if answered == 0 {
            base = "No attempts yet."
        } else if answered < 6 {
            base = "Short session."
        } else if answered < 15 {
            base = "Solid effort."
        } else {
            base = "Strong focus streak."
        }

        let fatigue: String
        if fatigueDetected {
            fatigue = "Signs of fatigue appeared during the session."
        } else {
            fatigue = "Focus stayed fairly stable."
        }

        let cleanTopic = topic.trimmingCharacters(in: .whitespacesAndNewlines)
        let topicPart = cleanTopic.isEmpty ? "your topic" : "“\(cleanTopic)”"
        return "\(base) Homework on \(topicPart). \(fatigue)"
    }
}
