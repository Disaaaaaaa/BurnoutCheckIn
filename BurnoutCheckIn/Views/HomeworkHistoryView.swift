import SwiftUI

struct HomeworkHistoryView: View {
    @EnvironmentObject private var homeworkStore: HomeworkStore

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 14) {
                Text("Homework history")
                    .font(.largeTitle).bold()
                    .foregroundStyle(Theme.text)

                if homeworkStore.sessions.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        VStack(spacing: 12) {
                            ForEach(homeworkStore.sessions) { session in
                                NavigationLink {
                                    HomeworkResultView(session: session)
                                } label: {
                                    sessionRow(session)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.top, 4)
                    }
                }

                Spacer()
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Text("No homework yet")
                .font(.headline)
                .foregroundStyle(Theme.text)

            Text("Homework sessions will appear here.\nStart one anytime — no pressure.")
                .font(.footnote)
                .foregroundStyle(Theme.subtext)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: Theme.corner, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }

    private func sessionRow(_ s: HomeworkSession) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(topicText(s.topic))
                    .font(.headline)
                    .foregroundStyle(Theme.text)

                Spacer()

                Text(dayText(s.startedAt))
                    .font(.caption)
                    .foregroundStyle(Theme.subtext)
            }

            Text(effortText(s.questionsAnswered))
                .font(.footnote)
                .foregroundStyle(Theme.subtext)

            HStack(spacing: 10) {
                tagPill(
                    s.fatigueDetected ? "Fatigue detected" : "Stable focus",
                    accent: s.fatigueDetected ? .orange : .green
                )

                tagPill("Exited at Q\(s.questionsAnswered)", accent: .blue)
            }
        }
        .padding(14)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: Theme.corner, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }

    // MARK: - Helpers

    private func topicText(_ topic: String) -> String {
        let t = topic.trimmingCharacters(in: .whitespacesAndNewlines)
        return t.isEmpty ? "Custom topic" : t
    }

    private func effortText(_ answered: Int) -> String {
        switch answered {
        case 0:
            return "No attempts"
        case 1..<6:
            return "Short session"
        case 6..<15:
            return "Solid effort"
        default:
            return "Strong focus"
        }
    }

    private func dayText(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "MMM d"
        return f.string(from: date)
    }

    private func tagPill(_ text: String, accent: Color) -> some View {
        Text(text)
            .font(.caption).bold()
            .foregroundStyle(accent)
            .padding(.vertical, 6)
            .padding(.horizontal, 8)
            .background(accent.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(accent.opacity(0.4), lineWidth: 1)
            )
    }
}
