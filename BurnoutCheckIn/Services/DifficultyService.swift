import Foundation

enum DifficultyService {
    // Обновляет difficultyLevel на основе последних дней.
    // Логика:
    // - если 3 дня подряд 2/2 и достаточно быстро → +1
    // - если 2 дня подряд <=1/2 или сильно медленно → -1
    static func updateDifficulty(
        current: Int,
        baselineMs: Double,
        recent: [DailyCheckIn]
    ) -> Int {
        let d0 = current

        guard recent.count >= 2 else { return clamp(d0) }

        let last2 = Array(recent.prefix(2))
        let last3 = Array(recent.prefix(3))

        let slowThreshold = baselineMs > 0 ? baselineMs * 1.25 : 6000

        let last2Bad = last2.allSatisfy { $0.cogCorrect <= 1 || $0.cogAvgMs > slowThreshold }
        if last2Bad {
            return clamp(d0 - 1)
        }

        if last3.count == 3 {
            let fastThreshold = baselineMs > 0 ? baselineMs * 0.95 : 4500
            let last3Great = last3.allSatisfy { $0.cogCorrect == 2 && $0.cogAvgMs < fastThreshold }
            if last3Great {
                return clamp(d0 + 1)
            }
        }

        return clamp(d0)
    }

    private static func clamp(_ v: Int) -> Int {
        min(max(v, 1), 5)
    }
}
