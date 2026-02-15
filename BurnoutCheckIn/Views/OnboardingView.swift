import SwiftUI

struct OnboardingView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                Theme.bg.ignoresSafeArea()

                LinearGradient(
                    colors: [Theme.accent.opacity(0.25), Theme.bg.opacity(0.0)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 18) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Burnout Check-in")
                            .font(.largeTitle).bold()
                            .foregroundStyle(Theme.text)

                        Text("A 60–90 second morning check-in to notice overload early.")
                            .foregroundStyle(Theme.subtext)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    .padding(.top, 18)

                    VStack(alignment: .leading, spacing: 12) {
                        Label("Not a medical diagnosis", systemImage: "shield.lefthalf.filled")
                        Label("6 quick questions every morning", systemImage: "checklist")
                        Label("History & trends over time", systemImage: "chart.line.uptrend.xyaxis")

                        Text("If you feel really bad, talk to someone you trust or a school counselor.")
                            .foregroundStyle(Theme.subtext)
                            .font(.footnote)
                            .padding(.top, 4)
                    }
                    .foregroundStyle(Theme.text)
                    .padding(16)
                    .background(Theme.card)
                    .clipShape(RoundedRectangle(cornerRadius: Theme.corner, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    )
                    .padding(.horizontal)

                    Spacer()

                    NavigationLink {
                        TimeSetupView()
                    } label: {
                        Text("Continue")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.accent)
                    .padding(.horizontal)
                    .padding(.bottom, 8)
                }
            }
        }
    }
}
