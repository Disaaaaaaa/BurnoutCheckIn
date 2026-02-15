import SwiftUI

struct CheckInView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var store: CheckInStore

    @State private var step: Int = 0

    @State private var subjective: [SubjectiveQuestion] = []
    @State private var cognitive: [CognitiveQuestion] = []

    @State private var subjectiveAnswers: [SubjectiveKey: Int] = [:]
    @State private var cogAnswers: [String?] = [nil, nil]
    @State private var cogStartTimes: [Date?] = [nil, nil]
    @State private var cogTimesMs: [Int] = [0, 0]

    @State private var cognitiveSkipped: Bool = false

    @State private var showResult: Bool = false
    @State private var savedCheckIn: DailyCheckIn?

    private var totalSteps: Int { 6 }
    private var canGoBack: Bool { step > 0 }
    private var isLast: Bool { step == totalSteps - 1 }
    private var onCognitive: Bool { step >= 4 }

    private var progress: Double {
        Double(step + 1) / Double(totalSteps)
    }

    private var progressText: String {
        "Question \(step + 1) of \(totalSteps)"
    }

    private var isCurrentAnswered: Bool {
        if step <= 3 {
            guard subjective.count == 4 else { return false }
            let q = subjective[step]
            return subjectiveAnswers[q.key] != nil
        } else {
            if cognitiveSkipped { return true }
            let idx = step - 4
            return idx >= 0 && idx < 2 && cogAnswers[idx] != nil
        }
    }

    private var canGoNext: Bool {
        step < totalSteps - 1 && isCurrentAnswered
    }

    private var allAnswered: Bool {
        guard subjective.count == 4, cognitive.count == 2 else { return false }
        let subjectiveOk = SubjectiveKey.allCases.allSatisfy { subjectiveAnswers[$0] != nil }
        let cognitiveOk = cognitiveSkipped || (cogAnswers[0] != nil && cogAnswers[1] != nil)
        return subjectiveOk && cognitiveOk
    }

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 14) {
                header
                progressBar
                animatedCard
                navigationBar
                Spacer(minLength: 10)
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showResult) {
            if let savedCheckIn { ResultView(checkIn: savedCheckIn) }
        }
        .onAppear {
            if let existing = store.get(for: Date()) {
                savedCheckIn = existing
                showResult = true
                return
            }

            subjective = SubjectiveQuestionService.dailyQuestions(userId: appState.userId, date: Date())
            cognitive = CognitiveQuestionService.dailyQuestions(
                userId: appState.userId,
                date: Date(),
                difficulty: appState.difficultyLevel
            )

            cogStartTimes = [nil, nil]
            cognitiveSkipped = false
            step = 0
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Morning check-in")
                .font(.largeTitle).bold()
                .foregroundStyle(Theme.text)

            Text("6 questions • about 60–90 seconds")
                .foregroundStyle(Theme.subtext)

            HStack {
                Text(progressText)
                    .font(.footnote).bold()
                    .foregroundStyle(Theme.subtext)

                Spacer()

                if onCognitive {
                    Button {
                        skipCognitive()
                    } label: {
                        Text("Skip cognitive")
                            .font(.footnote).bold()
                    }
                    .buttonStyle(.bordered)
                    .tint(Theme.accent)
                }
            }
        }
    }

    private var progressBar: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color.white.opacity(0.08))
                    .frame(height: 10)

                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Theme.accent.opacity(0.85))
                    .frame(width: max(10, geo.size.width * progress), height: 10)
            }
        }
        .frame(height: 10)
        .padding(.bottom, 2)
    }

    private var animatedCard: some View {
        ZStack {
            currentQuestionCard
                .id(step)
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .move(edge: .leading).combined(with: .opacity)
                ))
        }
        .animation(.easeInOut(duration: 0.22), value: step)
    }

    private var currentQuestionCard: some View {
        Group {
            if step <= 3 {
                subjectiveCard(questionIndex: step)
            } else {
                cognitiveCard(index: step - 4)
            }
        }
        .padding(16)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: Theme.corner, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }

    // MARK: - Subjective

    private func subjectiveCard(questionIndex: Int) -> some View {
        let q: SubjectiveQuestion = (subjective.count == 4)
            ? subjective[questionIndex]
            : SubjectiveQuestion(id: "loading", key: .sleep, prompt: "Loading…")

        let value = subjectiveAnswers[q.key]

        return VStack(alignment: .leading, spacing: 12) {
            Text("Rate 1 to 5")
                .font(.headline)
                .foregroundStyle(Theme.text)

            Text(q.prompt)
                .foregroundStyle(Theme.text)

            HStack(spacing: 8) {
                ForEach(1...5, id: \.self) { n in
                    Button {
                        subjectiveAnswers[q.key] = n
                    } label: {
                        Text("\(n)")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background((value == n) ? Theme.accent.opacity(0.25) : Color.white.opacity(0.06))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke((value == n) ? Theme.accent.opacity(0.6) : Color.white.opacity(0.08), lineWidth: 1)
                            )
                            .foregroundStyle(Theme.text)
                    }
                    .buttonStyle(.plain)
                }
            }

            Text(labelForSubjective(key: q.key))
                .font(.footnote)
                .foregroundStyle(Theme.subtext)
        }
    }

    private func labelForSubjective(key: SubjectiveKey) -> String {
        switch key {
        case .sleep: return "1 = very bad, 5 = great"
        case .energy: return "1 = exhausted, 5 = full energy"
        case .motivation: return "1 = no motivation, 5 = highly motivated"
        case .stress: return "1 = calm, 5 = very stressed"
        }
    }

    // MARK: - Cognitive

    private func cognitiveCard(index: Int) -> some View {
        let q = (cognitive.count == 2) ? cognitive[index] : nil
        let title = index == 0 ? "Quick task 1" : "Quick task 2"
        let subtitle = (q?.type == .arith) ? "Math" : "Logic"

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(Theme.text)
                Spacer()
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(Theme.subtext)
            }

            if cognitiveSkipped {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Cognitive tasks skipped.")
                        .foregroundStyle(Theme.text)
                        .font(.subheadline).bold()

                    Text("You can still finish the check-in. This may slightly reduce accuracy.")
                        .foregroundStyle(Theme.subtext)
                        .font(.footnote)
                }
                .padding(12)
                .background(Color.white.opacity(0.05))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Color.white.opacity(0.06), lineWidth: 1)
                )
            } else if let q {
                Text(q.prompt)
                    .foregroundStyle(Theme.text)

                VStack(spacing: 10) {
                    ForEach(Array(q.options.enumerated()), id: \.offset) { _, opt in
                        cognitiveOptionButton(questionIndex: index, optionText: opt)
                    }
                }

                Text("Answer as quickly as you can.")
                    .font(.footnote)
                    .foregroundStyle(Theme.subtext)
            } else {
                Text("Loading…")
                    .foregroundStyle(Theme.subtext)
            }
        }
        .onAppear {
            if !cognitiveSkipped, cogStartTimes[index] == nil {
                cogStartTimes[index] = Date()
            }
        }
    }

    private func cognitiveOptionButton(questionIndex: Int, optionText: String) -> some View {
        let selected = cogAnswers[questionIndex] == optionText

        return Button {
            if cogAnswers[questionIndex] == nil, let start = cogStartTimes[questionIndex] {
                cogTimesMs[questionIndex] = Int(Date().timeIntervalSince(start) * 1000.0)
            }
            cogAnswers[questionIndex] = optionText
        } label: {
            HStack {
                Text(optionText)
                    .foregroundStyle(Theme.text)
                Spacer()
                if selected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Theme.accent)
                }
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 12)
            .background(selected ? Theme.accent.opacity(0.20) : Color.white.opacity(0.06))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(selected ? Theme.accent.opacity(0.6) : Color.white.opacity(0.08), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Navigation

    private var navigationBar: some View {
        HStack(spacing: 10) {
            Button {
                goBack()
            } label: {
                Text("Back")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.bordered)
            .tint(Theme.accent)
            .opacity(canGoBack ? 1.0 : 0.4)
            .disabled(!canGoBack)

            if isLast {
                Button {
                    if allAnswered { save() }
                } label: {
                    Text("Finish")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.accent)
                .opacity(allAnswered ? 1.0 : 0.55)
                .disabled(!allAnswered)
            } else {
                Button {
                    goNext()
                } label: {
                    Text("Next")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.accent)
                .opacity(canGoNext ? 1.0 : 0.55)
                .disabled(!canGoNext)
            }
        }
    }

    private func goNext() {
        guard canGoNext else { return }
        step = min(totalSteps - 1, step + 1)
    }

    private func goBack() {
        guard canGoBack else { return }
        step = max(0, step - 1)
    }

    private func skipCognitive() {
        cognitiveSkipped = true
        cogAnswers = [nil, nil]
        cogTimesMs = [0, 0]
    }

    // MARK: - Save

    private func save() {
        guard subjective.count == 4, cognitive.count == 2 else { return }
        guard allAnswered else { return }

        let sleep = subjectiveAnswers[.sleep] ?? 3
        let energy = subjectiveAnswers[.energy] ?? 3
        let motivation = subjectiveAnswers[.motivation] ?? 3
        let stress = subjectiveAnswers[.stress] ?? 3

        let cogCorrect: Int
        let cogAvgMs: Double

        if cognitiveSkipped {
            cogCorrect = -1
            cogAvgMs = -1
        } else {
            guard let a0 = cogAnswers[0], let a1 = cogAnswers[1] else { return }

            let correctA0 = cognitive[0].options[cognitive[0].correctIndex]
            let correctA1 = cognitive[1].options[cognitive[1].correctIndex]

            let correct0 = (a0 == correctA0) ? 1 : 0
            let correct1 = (a1 == correctA1) ? 1 : 0
            cogCorrect = correct0 + correct1

            cogAvgMs = Double(cogTimesMs[0] + cogTimesMs[1]) / 2.0

            if appState.baselineCogMs <= 0 {
                appState.baselineCogMs = cogAvgMs
            } else {
                appState.baselineCogMs = 0.85 * appState.baselineCogMs + 0.15 * cogAvgMs
            }
        }

        let scoreRaw = ScoreService.score(
            sleep: sleep,
            energy: energy,
            motivation: motivation,
            stress: stress,
            cogCorrect: cogCorrect,
            cogAvgMs: cogAvgMs,
            baselineMs: appState.baselineCogMs
        )

        let prevFinal = store.items.first?.scoreFinal ?? scoreRaw
        let scoreFinal = 0.7 * prevFinal + 0.3 * scoreRaw

        let checkIn = DailyCheckIn(
            date: Date(),
            sleep: sleep,
            energy: energy,
            motivation: motivation,
            stress: stress,
            cogCorrect: cogCorrect,
            cogAvgMs: cogAvgMs,
            scoreRaw: scoreRaw,
            scoreFinal: scoreFinal
        )

        store.upsert(checkIn)
        NotificationService.cancelFollowUps(dayKey: DateUtils.dayKey(Date()))


        if !cognitiveSkipped {
            let newLevel = DifficultyService.updateDifficulty(
                current: appState.difficultyLevel,
                baselineMs: appState.baselineCogMs,
                recent: store.items
            )
            appState.difficultyLevel = newLevel
            appState.clampDifficulty()
        }

        savedCheckIn = checkIn
        showResult = true
    }
}
