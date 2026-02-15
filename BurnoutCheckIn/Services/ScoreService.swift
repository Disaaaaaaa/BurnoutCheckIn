import Foundation

enum ScoreService {
    // returns 0...100 (higher = worse)
    static func score(
        sleep: Int,
        energy: Int,
        motivation: Int,
        stress: Int,
        cogCorrect: Int,            // -1 skipped OR 0..2
        cogAvgMs: Double,           // -1 skipped OR ms
        baselineMs: Double
    ) -> Double {

        let sleepBad = Double(5 - sleep) / 4.0
        let energyBad = Double(5 - energy) / 4.0
        let motivationBad = Double(5 - motivation) / 4.0
        let stressBad = Double(stress - 1) / 4.0

        var raw01 =
            0.35 * sleepBad +
            0.30 * stressBad +
            0.20 * energyBad +
            0.15 * motivationBad

        // Cognitive handling
        if cogCorrect == -1 || cogAvgMs < 0 {
            // skipped → small uncertainty penalty (чтобы не “читерили”)
            raw01 += 0.04
        } else {
            // correctness penalty
            if cogCorrect == 0 { raw01 += 0.15 }
            else if cogCorrect == 1 { raw01 += 0.08 }

            // slow vs baseline
            if baselineMs > 0 {
                let ratio = cogAvgMs / baselineMs
                if ratio > 1.2 { raw01 += 0.07 }
                else if ratio > 1.05 { raw01 += 0.03 }
            }
        }

        let clamped = min(max(raw01, 0.0), 1.0)
        return clamped * 100.0
    }
}
