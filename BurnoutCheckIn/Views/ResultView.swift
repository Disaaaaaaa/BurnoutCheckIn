import SwiftUI

struct ResultView: View {
    @EnvironmentObject private var appState: AppState

    let checkIn: DailyCheckIn

    @State private var copiedToast: Bool = false

    private var levelText: String { InsightService.levelText(score: checkIn.scoreFinal) }
    private var scoreInt: Int { Int(checkIn.scoreFinal.rounded()) }
    private var drivers: [InsightService.Driver] { InsightService.topDrivers(for: checkIn) }
    private var tips: [String] { AdviceService.advice(for: checkIn) }

    private var cognitiveLine: String {
        if checkIn.cogCorrect < 0 || checkIn.cogAvgMs < 0 {
            return "Cognitive: skipped"
        }
        return "Cognitive: \(checkIn.cogCorrect)/2 • \(Int(checkIn.cogAvgMs)) ms avg"
    }

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    header
                    scoreCard
                    driversCard
                    tipsCard
                    shareCard
                    homeButtonCard
                    Spacer(minLength: 12)
                }
                .padding()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Today’s result")
                .font(.largeTitle).bold()
                .foregroundStyle(Theme.text)

            Text("A simple risk estimate based on your check-in.")
                .foregroundStyle(Theme.subtext)
        }
    }

    private var scoreCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(levelText)
                    .font(.headline)
                    .foregroundStyle(Theme.text)

                Spacer()

                Text("\(scoreInt)/100")
                    .font(.headline)
                    .foregroundStyle(Theme.text)
            }

            ProgressView(value: checkIn.scoreFinal, total: 100)
                .tint(Theme.accent)

            Text(cognitiveLine)
                .foregroundStyle(Theme.subtext)
                .font(.footnote)

            Text("Not a medical diagnosis.")
                .foregroundStyle(Theme.subtext)
                .font(.caption)
        }
        .padding(16)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: Theme.corner, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }

    private var driversCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Top drivers")
                .font(.headline)
                .foregroundStyle(Theme.text)

            ForEach(drivers) { d in
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(d.title)
                            .foregroundStyle(Theme.text)
                            .font(.subheadline).bold()
                        Spacer()
                        bars(d.weight)
                    }

                    Text(d.detail)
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

    private func bars(_ weight: Int) -> some View {
        HStack(spacing: 4) {
            ForEach(1...5, id: \.self) { i in
                RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .frame(width: 10, height: 6)
                    .foregroundStyle(i <= weight ? Theme.accent : Color.white.opacity(0.12))
            }
        }
    }

    private var tipsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Quick tips")
                .font(.headline)
                .foregroundStyle(Theme.text)

            ForEach(tips, id: \.self) { tip in
                Text("• \(tip)")
                    .foregroundStyle(Theme.subtext)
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

    private var shareCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Share")
                .font(.headline)
                .foregroundStyle(Theme.text)

            Text("Copy a short summary to share with a mentor or counselor.")
                .foregroundStyle(Theme.subtext)
                .font(.footnote)

            Button {
                UIPasteboard.general.string = InsightService.summaryText(for: checkIn)
                withAnimation { copiedToast = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                    withAnimation { copiedToast = false }
                }
            } label: {
                Text("Copy summary")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .tint(Theme.accent)

            if copiedToast {
                Text("Copied ✓")
                    .foregroundStyle(Theme.subtext)
                    .font(.footnote)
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

    private var homeButtonCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Done")
                .font(.headline)
                .foregroundStyle(Theme.text)

            Button {
                appState.goHomeFromResult = true
            } label: {
                Text("Go to Home")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .tint(Theme.accent)
        }
        .padding(16)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: Theme.corner, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }
}
