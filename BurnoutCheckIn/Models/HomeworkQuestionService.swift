import Foundation

enum HomeworkQuestionService {
    static func next(topic: String, difficulty: Int, index: Int, seed: Int) -> HomeworkQuestion {
        let rngSeed = stableSeed(topic: topic, difficulty: difficulty, index: index, seed: seed)
        var rng = SeededGenerator(seed: UInt64(rngSeed))

        let type = pickType(topic: topic, rng: &rng)
        switch type {
        case .arithmetic:
            return makeArithmetic(difficulty: difficulty, index: index, rng: &rng)
        case .logic:
            return makeLogic(difficulty: difficulty, index: index, rng: &rng)
        }
    }

    private static func pickType(topic: String, rng: inout SeededGenerator) -> HomeworkQuestionType {
        let t = topic.lowercased()
        let biasArithmetic = t.contains("math") || t.contains("ариф") || t.contains("алг") || t.contains("numbers") || t.contains("чис")
        let roll = Int.random(in: 0...99, using: &rng)
        if biasArithmetic {
            return roll < 70 ? .arithmetic : .logic
        } else {
            return roll < 55 ? .logic : .arithmetic
        }
    }

    private static func makeArithmetic(difficulty: Int, index: Int, rng: inout SeededGenerator) -> HomeworkQuestion {
        let base = min(max(difficulty, 1), 5)
        let growth = min(index / 10, 6)
        let level = min(base + growth, 10)

        let opRoll = Int.random(in: 0...99, using: &rng)
        let op: String = (opRoll < 50) ? "+" : (opRoll < 85 ? "−" : "×")

        let aMax = 10 + level * 6
        let bMax = 8 + level * 5
        var a = Int.random(in: 2...aMax, using: &rng)
        var b = Int.random(in: 2...bMax, using: &rng)

        if op == "×" {
            a = Int.random(in: 2...(6 + level), using: &rng)
            b = Int.random(in: 2...(6 + level), using: &rng)
        }

        let correct: Int
        if op == "+" { correct = a + b }
        else if op == "−" {
            if b > a { swap(&a, &b) }
            correct = a - b
        } else {
            correct = a * b
        }

        let options = makeOptions(correct: correct, spread: max(3, level), rng: &rng)
        let correctIndex = options.firstIndex(of: "\(correct)") ?? 0

        return HomeworkQuestion(
            index: index,
            type: .arithmetic,
            prompt: "\(a) \(op) \(b) = ?",
            options: options,
            correctIndex: correctIndex
        )
    }

    private static func makeLogic(difficulty: Int, index: Int, rng: inout SeededGenerator) -> HomeworkQuestion {
        let base = min(max(difficulty, 1), 5)
        let growth = min(index / 12, 5)
        let level = min(base + growth, 9)

        let patternRoll = Int.random(in: 0...2, using: &rng)

        if patternRoll == 0 {
            let start = Int.random(in: 1...(10 + level * 2), using: &rng)
            let step = Int.random(in: 2...(2 + level), using: &rng)
            let seq = [start, start + step, start + 2*step, start + 3*step]
            let correct = start + 4*step
            let prompt = "Find the next number: \(seq.map { "\($0)" }.joined(separator: ", ")), ?"
            let options = makeOptions(correct: correct, spread: max(4, level), rng: &rng)
            let correctIndex = options.firstIndex(of: "\(correct)") ?? 0
            return HomeworkQuestion(index: index, type: .logic, prompt: prompt, options: options, correctIndex: correctIndex)
        }

        if patternRoll == 1 {
            let a = Int.random(in: 1...9, using: &rng)
            let b = Int.random(in: 1...9, using: &rng)
            let c = Int.random(in: 1...9, using: &rng)
            let ruleRoll = Int.random(in: 0...1, using: &rng)
            let correct = (ruleRoll == 0) ? (a + b) : (a * b)
            let prompt = "If \(a) ? \(b) = \(correct), what is \(c) ? \(b)?"
            let correct2 = (ruleRoll == 0) ? (c + b) : (c * b)
            let options = makeOptions(correct: correct2, spread: max(4, level), rng: &rng)
            let correctIndex = options.firstIndex(of: "\(correct2)") ?? 0
            return HomeworkQuestion(index: index, type: .logic, prompt: prompt, options: options, correctIndex: correctIndex)
        }

        let w = Int.random(in: 2...(4 + level), using: &rng)
        let x = Int.random(in: 2...(4 + level), using: &rng)
        let y = Int.random(in: 2...(4 + level), using: &rng)
        let correct = w + x * y
        let prompt = "Which value is correct?\nA) \(w) + \(x) × \(y)\nB) (\(w) + \(x)) × \(y)\nC) \(w) × \(x) + \(y)\nD) \(w) + (\(x) + \(y))"
        let options = [
            "\(w + x * y)",
            "\((w + x) * y)",
            "\(w * x + y)",
            "\(w + (x + y))"
        ].shuffled(using: &rng)
        let correctIndex = options.firstIndex(of: "\(correct)") ?? 0
        return HomeworkQuestion(index: index, type: .logic, prompt: prompt, options: options, correctIndex: correctIndex)
    }

    private static func makeOptions(correct: Int, spread: Int, rng: inout SeededGenerator) -> [String] {
        var set = Set<Int>()
        set.insert(correct)
        while set.count < 4 {
            let delta = Int.random(in: -spread...spread, using: &rng)
            let candidate = correct + (delta == 0 ? spread : delta)
            set.insert(candidate)
        }
        return set.map { "\($0)" }.shuffled(using: &rng)
    }

    private static func stableSeed(topic: String, difficulty: Int, index: Int, seed: Int) -> Int {
        var h = 5381
        for u in topic.unicodeScalars {
            h = ((h << 5) &+ h) &+ Int(u.value)
        }
        h = h &+ difficulty * 101
        h = h &+ index * 1009
        h = h &+ seed * 7919
        return abs(h)
    }
}

struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { self.state = seed == 0 ? 0xdeadbeef : seed }
    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}
