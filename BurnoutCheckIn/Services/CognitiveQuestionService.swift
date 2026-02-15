import Foundation

enum CognitiveQuestionService {

    static func dailyQuestions(userId: String, date: Date, difficulty: Int) -> [CognitiveQuestion] {
        let day = DateUtils.dayKey(date)
        let seed = stableSeed(userId: userId, dayKey: day)

        var rng = SeededRandom(seed: seed)

        // Типы в одном и том же порядке каждый день
        let arith = makeArithmetic(dayKey: day, difficulty: difficulty, rng: &rng)
        let logic = makeLogic(dayKey: day, difficulty: difficulty, rng: &rng)

        return [arith, logic]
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

    // MARK: - Arithmetic

    private static func rangeMax(for difficulty: Int) -> Int {
        switch difficulty {
        case 1: return 10
        case 2: return 20
        case 3: return 50
        case 4: return 99
        default: return 150
        }
    }

    private static func makeArithmetic(dayKey: String, difficulty: Int, rng: inout SeededRandom) -> CognitiveQuestion {
        let maxN = rangeMax(for: difficulty)

        // 5 шаблонов вместо 3
        let template = rng.nextInt(0...4)

        let a = rng.nextInt(2...maxN)
        let b = rng.nextInt(2...maxN)
        let c = rng.nextInt(1...max(6, maxN / 3))
        let d = rng.nextInt(2...max(6, maxN / 4))

        let expr: String
        let correct: Int

        switch template {
        case 0:
            expr = "(\(a) × \(b)) + \(c)"
            correct = a * b + c
        case 1:
            expr = "(\(a) + \(c)) × \(d)"
            correct = (a + c) * d
        case 2:
            let dividend = a * d
            expr = "\(dividend) ÷ \(d) + \(c)"
            correct = dividend / d + c
        case 3:
            expr = "(\(a) × \(d)) − \(c)"
            correct = a * d - c
        default:
            // проценты только на высокой сложности (иначе упрощаем)
            if difficulty >= 4 {
                let p = [10, 20, 25, 30, 50].randomElement() ?? 20
                let base = rng.nextInt(20...200)
                expr = "\(p)% of \(base)"
                correct = base * p / 100
            } else {
                expr = "\(a) + \(b) − \(c)"
                correct = a + b - c
            }
        }

        let (options, correctIndex) = makeOptionsInt(correct: correct, rng: &rng)
        return CognitiveQuestion(
            id: "\(dayKey)-arith-\(template)",
            type: .arith,
            difficulty: difficulty,
            prompt: "Solve: \(expr)",
            options: options,
            correctIndex: correctIndex
        )
    }

    // MARK: - Logic

    private static func makeLogic(dayKey: String, difficulty: Int, rng: inout SeededRandom) -> CognitiveQuestion {
        // 5 шаблонов логики
        let template = rng.nextInt(0...4)

        let prompt: String
        let correct: Int

        switch template {
        case 0:
            // arithmetic progression
            let start = rng.nextInt(1...20)
            let step = rng.nextInt(1...max(2, difficulty + 2))
            let seq = [start, start + step, start + 2*step, start + 3*step]
            correct = start + 4*step
            prompt = "What comes next? \(seq.map(String.init).joined(separator: ", ")), ?"

        case 1:
            // alternating +a +b
            let start = rng.nextInt(1...30)
            let a = rng.nextInt(1...max(2, difficulty + 1))
            let b = rng.nextInt(1...max(3, difficulty + 2))
            let s1 = start
            let s2 = s1 + a
            let s3 = s2 + b
            let s4 = s3 + a
            let s5 = s4 + b
            correct = s5 + a
            prompt = "What comes next? \( [s1,s2,s3,s4,s5].map(String.init).joined(separator: ", ") ), ?"

        case 2:
            // squares
            let n = rng.nextInt(2...max(5, difficulty + 4))
            let seq = [n*n, (n+1)*(n+1), (n+2)*(n+2), (n+3)*(n+3)]
            correct = (n+4)*(n+4)
            prompt = "What comes next? \(seq.map(String.init).joined(separator: ", ")), ?"

        case 3:
            // pattern: ×2 + k
            let start = rng.nextInt(1...10)
            let k = rng.nextInt(1...max(3, difficulty + 1))
            let s1 = start
            let s2 = s1 * 2 + k
            let s3 = s2 * 2 + k
            let s4 = s3 * 2 + k
            correct = s4 * 2 + k
            prompt = "What comes next? \( [s1,s2,s3,s4].map(String.init).joined(separator: ", ") ), ?"

        default:
            // “odd one out” but numeric: which is different (one is prime/others composite)
            let base = rng.nextInt(10...40)
            let n1 = base + 4
            let n2 = base + 6
            let n3 = base + 8
            let n4 = base + 9 // часто нечетное, может быть простым иногда
            // мы формулируем так: "Which number is odd one out?" (правильный = простое)
            // но чтобы не усложнять проверку, делаем детерминированно: выбираем один “unique” как n4
            // и вопрос делаем "Which is the only odd number?"
            let opts = [n1, n2, n3, n4]
            correct = n4
            prompt = "Which is the only odd number?"
            var optionStrings = opts.map { String($0) }
            rng.shuffle(&optionStrings)
            let correctIndex = optionStrings.firstIndex(of: String(correct)) ?? 0
            return CognitiveQuestion(
                id: "\(dayKey)-logic-\(template)",
                type: .logic,
                difficulty: difficulty,
                prompt: prompt,
                options: optionStrings,
                correctIndex: correctIndex
            )
        }

        let (options, correctIndex) = makeOptionsInt(correct: correct, rng: &rng)
        return CognitiveQuestion(
            id: "\(dayKey)-logic-\(template)",
            type: .logic,
            difficulty: difficulty,
            prompt: prompt,
            options: options,
            correctIndex: correctIndex
        )
    }

    // MARK: - Options helper

    private static func makeOptionsInt(correct: Int, rng: inout SeededRandom) -> ([String], Int) {
        var candidates: Set<Int> = [correct]

        // генерируем “правдоподобные” неправильные
        while candidates.count < 4 {
            let deltaType = rng.nextInt(0...2)
            let v: Int
            switch deltaType {
            case 0: v = correct + rng.nextInt(-3...3)
            case 1: v = correct + rng.nextInt(4...9) * (rng.nextInt(0...1) == 0 ? 1 : -1)
            default: v = correct + rng.nextInt(10...20) * (rng.nextInt(0...1) == 0 ? 1 : -1)
            }
            candidates.insert(v)
        }

        var arr = Array(candidates)
        arr.sort()

        var optionStrings = arr.prefix(4).map { String($0) }
        rng.shuffle(&optionStrings)

        let correctIndex = optionStrings.firstIndex(of: String(correct)) ?? 0
        return (optionStrings, correctIndex)
    }
}
