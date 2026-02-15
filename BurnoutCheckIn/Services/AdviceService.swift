import Foundation

enum AdviceService {

    static func advice(for c: DailyCheckIn) -> [String] {
        var tips: [String] = []

        // Sleep
        if c.sleep <= 2 {
            tips.append(contentsOf: [
                "Try a fixed bedtime tonight (even 30 minutes earlier).",
                "Avoid heavy tasks in the first hour after school."
            ])
        } else if c.sleep == 3 {
            tips.append("If possible, plan a short nap (15–20 minutes) or a quiet break today.")
        }

        // Stress
        if c.stress >= 4 {
            tips.append(contentsOf: [
                "Do a 2-minute breathing break: inhale 4 • hold 4 • exhale 6.",
                "Pick 1 priority task only. Everything else is “bonus”."
            ])
        } else if c.stress == 3 {
            tips.append("Use a timer: 20 minutes focus, 5 minutes break.")
        }

        // Energy
        if c.energy <= 2 {
            tips.append(contentsOf: [
                "Start with the easiest task to build momentum.",
                "Drink water and take a 5-minute walk if you can."
            ])
        }

        // Motivation
        if c.motivation <= 2 {
            tips.append(contentsOf: [
                "Split study into 2 × 15-minute blocks.",
                "Prepare your workspace: phone away, one subject only."
            ])
        }

        // Cognitive fatigue
        if c.cogCorrect <= 1 || c.cogAvgMs > 6000 {
            tips.append(contentsOf: [
                "Do harder tasks later in the day when you feel more awake.",
                "After every 25 minutes, take a real break (no scrolling)."
            ])
        }

        // If nothing triggered
        if tips.isEmpty {
            tips = [
                "Keep your routine steady and take short breaks during study.",
                "Do one meaningful task today and stop on time."
            ]
        }

        // Make unique and take top 4
        let unique = Array(NSOrderedSet(array: tips)) as? [String] ?? tips
        return Array(unique.prefix(4))
    }
}
