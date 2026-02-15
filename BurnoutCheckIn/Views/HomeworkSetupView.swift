import SwiftUI

struct HomeworkSetupView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var homeworkStore: HomeworkStore

    @State private var topic: String = ""
    @State private var difficulty: Double = 2

    @State private var goFlow: Bool = false

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 14) {
                Text("Training")
                    .font(.largeTitle).bold()
                    .foregroundStyle(Theme.text)

                Text("Infinite practice. Stop anytime.")
                    .foregroundStyle(Theme.subtext)

                VStack(alignment: .leading, spacing: 10) {
                    Text("Give us a random word")
                        .font(.headline)
                        .foregroundStyle(Theme.text)

                    TextField("anything you want, for example: banana", text: $topic)
                        .textInputAutocapitalization(.sentences)
                        .padding(12)
                        .background(Color.white.opacity(0.06))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(Color.white.opacity(0.10), lineWidth: 1)
                        )

                    Text("Difficulty")
                        .font(.headline)
                        .foregroundStyle(Theme.text)
                        .padding(.top, 4)

                    HStack {
                        Text("Easy")
                            .foregroundStyle(Theme.subtext)
                            .font(.footnote)
                        Slider(value: $difficulty, in: 1...5, step: 1)
                            .tint(Theme.accent)
                        Text("Hard")
                            .foregroundStyle(Theme.subtext)
                            .font(.footnote)
                    }

                    Text("Your morning difficulty is \(appState.difficultyLevel)/5. Homework is separate.")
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

                NavigationLink(isActive: $goFlow) {
                    HomeworkFlowView(topic: topic, difficulty: Int(difficulty))
                } label: { EmptyView() }

                Button {
                    goFlow = true
                } label: {
                    Text("Start homework")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.accent)

                Spacer()
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}
