import SwiftUI

struct HomeworkFlowView: View {
    @EnvironmentObject private var homeworkStore: HomeworkStore

    let topic: String
    let difficulty: Int

    @State private var seed: Int = Int.random(in: 1000...999999)
    @State private var index: Int = 1

    @State private var current: HomeworkQuestion = HomeworkQuestion(index: 1, type: .logic, prompt: "Loading…", options: ["…"], correctIndex: 0)

    @State private var startTime: Date = Date()
    @State private var questionStart: Date = Date()

    @State private var answers: [HomeworkAnswer] = []

    @State private var showStopConfirm: Bool = false
    @State private var showResult: Bool = false
    @State private var session: HomeworkSession? = nil

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 14) {
                header

                questionCard

                stopRow

                Spacer(minLength: 10)

                NavigationLink(isActive: $showResult) {
                    if let session {
                        HomeworkResultView(session: session)
                    }
                } label: { EmptyView() }
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            startTime = Date()
            loadQuestion()
        }
        .alert("Stop homework?", isPresented: $showStopConfirm) {
            Button("Cancel", role: .cancel) {}
            Button("Stop", role: .destructive) { finish() }
        } message: {
            Text("You can stop anytime. The session will be saved.")
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Homework")
                .font(.largeTitle).bold()
                .foregroundStyle(Theme.text)

            Text(topic.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Custom topic" : topic)
                .foregroundStyle(Theme.subtext)

            HStack {
                Text("Question \(index)")
                    .font(.footnote).bold()
                    .foregroundStyle(Theme.subtext)
                Spacer()
                Text(current.type == .arithmetic ? "Math" : "Logic")
                    .font(.footnote).bold()
                    .foregroundStyle(Theme.subtext)
            }
        }
    }

    private var questionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(current.prompt)
                .foregroundStyle(Theme.text)
                .font(.headline)

            VStack(spacing: 10) {
                ForEach(Array(current.options.enumerated()), id: \.offset) { i, opt in
                    Button {
                        answer(selectedIndex: i)
                    } label: {
                        HStack {
                            Text(opt)
                                .foregroundStyle(Theme.text)
                            Spacer()
                        }
                        .padding(.vertical, 12)
                        .padding(.horizontal, 12)
                        .background(Color.white.opacity(0.06))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(Color.white.opacity(0.08), lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            Text("Stop anytime. No grades.")
                .foregroundStyle(Theme.subtext)
                .font(.footnote)
        }
        .padding(16)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: Theme.corner, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }

    private var stopRow: some View {
        HStack(spacing: 10) {
            Button {
                showStopConfirm = true
            } label: {
                Text("Stop")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.bordered)
            .tint(Theme.accent)

            Button {
                finish()
            } label: {
                Text("Finish & save")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .tint(Theme.accent)
        }
    }

    private func loadQuestion() {
        current = HomeworkQuestionService.next(topic: topic, difficulty: difficulty, index: index, seed: seed)
        questionStart = Date()
    }

    private func answer(selectedIndex: Int) {
        let ms = Int(Date().timeIntervalSince(questionStart) * 1000.0)
        let isCorrect = selectedIndex == current.correctIndex
        let a = HomeworkAnswer(index: index, questionId: current.id, selectedIndex: selectedIndex, correct: isCorrect, responseMs: ms)
        answers.append(a)

        index += 1
        loadQuestion()
    }

    private func finish() {
        let analysis = HomeworkAnalysisService.analyze(topic: topic, answers: answers)

        let s = HomeworkSession(
            topic: topic,
            difficulty: difficulty,
            startedAt: startTime,
            endedAt: Date(),
            questionsAnswered: analysis.answered,
            correctCount: analysis.correct,
            avgResponseMs: analysis.avgMs,
            fatigueDetected: analysis.fatigueDetected,
            fatigueAtIndex: analysis.fatigueAtIndex
        )

        homeworkStore.add(s)
        session = s
        showResult = true
    }
}
