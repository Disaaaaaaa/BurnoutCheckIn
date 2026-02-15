import Foundation

enum InsightService {

    struct Driver: Identifiable {
        let id = UUID()
        let title: String
        let detail: String
        let weight: Int   // 1..5 for UI bars
    }

    // Простая объяснимость (не “настоящий AI”, но выглядит умно и честно)
    static func topDrivers(for c: DailyCheckIn) -> [Driver] {
        var drivers: [Driver] = []

        // Sleep
        if c.sleep <= 2 {
            drivers.append(Driver(
                title: "Poor sleep",
                detail: "You rated sleep \(c.sleep)/5.",
                weight: 5
            ))
        } else if c.sleep == 3 {
            drivers.append(Driver(
                title: "Sleep could be better",
                detail: "You rated sleep 3/5.",
                weight: 3
            ))
        }

        // Stress
        if c.stress >= 4 {
            drivers.append(Driver(
                title: "High stress",
                detail: "You rated stress \(c.stress)/5.",
                weight: 5
            ))
        } else if c.stress == 3 {
            drivers.append(Driver(
                title: "Moderate stress",
                detail: "You rated stress 3/5.",
                weight: 3
            ))
        }

        // Energy
        if c.energy <= 2 {
            drivers.append(Driver(
                title: "Low energy",
                detail: "You rated energy \(c.energy)/5.",
                weight: 4
            ))
        }

        // Motivation
        if c.motivation <= 2 {
            drivers.append(Driver(
                title: "Low motivation",
                detail: "You rated motivation \(c.motivation)/5.",
                weight: 3
            ))
        }

        // Cognitive
        if c.cogCorrect == 0 {
            drivers.append(Driver(
                title: "Cognitive overload (errors)",
                detail: "0/2 correct in quick tasks.",
                weight: 4
            ))
        } else if c.cogCorrect == 1 {
            drivers.append(Driver(
                title: "Cognitive fatigue (1 mistake)",
                detail: "1/2 correct in quick tasks.",
                weight: 3
            ))
        }

        if c.cogAvgMs >= 6500 {
            drivers.append(Driver(
                title: "Slower thinking speed",
                detail: "\(Int(c.cogAvgMs)) ms average response time.",
                weight: 3
            ))
        }

        // If still empty — positive drivers
        if drivers.isEmpty {
            drivers.append(Driver(
                title: "Stable day",
                detail: "Your ratings are balanced and cognitive tasks were ok.",
                weight: 2
            ))
        }

        // Sort by weight desc and take top 3
        drivers.sort { $0.weight > $1.weight }
        return Array(drivers.prefix(3))
    }

    static func levelText(score: Double) -> String {
        switch score {
        case 0..<34: return "Low risk"
        case 34..<67: return "Medium risk"
        default: return "High risk"
        }
    }

    static func summaryText(for c: DailyCheckIn) -> String {
        let level = levelText(score: c.scoreFinal)
        let score = Int(c.scoreFinal.rounded())
        let cog = "\(c.cogCorrect)/2, \(Int(c.cogAvgMs)) ms"
        return """
        Burnout Check-in summary
        Date: \(c.dateKey)
        Result: \(level)
        Score: \(score)/100
        Cognitive: \(cog)
        """
    }
}
