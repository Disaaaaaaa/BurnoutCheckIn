import SwiftUI

struct HomeworkResultView: View {
    let session: HomeworkSession

    private var topicText: String {
        session.topic.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Custom topic" : session.topic
    }

    private var exitText: String {
        if session.questionsAnswered == 0 { return "No questions answered." }
        return "You stopped after question \(session.questionsAnswered)."
    }

    private var story: String {
        if session.questionsAnswered == 0 {
            return "Try a short session when you feel ready."
        }
        if session.fatigueDetected, session.fatigueAtIndex > 0 {
            return "Signs of fatigue appeared around question \(session.fatigueAtIndex)."
        }
        return "Focus stayed fairly stable during this session."
    }

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 14) {
                Text("Training result")
                    .font(.largeTitle).bold()
                    .foregroundStyle(Theme.text)

                Text(topicText)
                    .foregroundStyle(Theme.subtext)

                VStack(alignment: .leading, spacing: 10) {
                    Text(exitText)
                        .font(.headline)
                        .foregroundStyle(Theme.text)

                    Text(story)
                        .foregroundStyle(Theme.subtext)

                    HStack {
                        infoPill(title: "Correct", value: "\(session.correctCount)")
                        infoPill(title: "Avg speed", value: "\(Int(session.avgResponseMs)) ms")
                    }
                }
                .padding(16)
                .background(Theme.card)
                .clipShape(RoundedRectangle(cornerRadius: Theme.corner, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                )

                Spacer()
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private func infoPill(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.caption)
                .foregroundStyle(Theme.subtext)
            Text(value)
                .font(.headline)
                .foregroundStyle(Theme.text)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 12)
        .background(Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.white.opacity(0.06), lineWidth: 1)
        )
    }
}
