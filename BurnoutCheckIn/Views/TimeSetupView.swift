import SwiftUI

struct TimeSetupView: View {
    @EnvironmentObject private var appState: AppState
    @State private var selectedTime: Date = Date()
    @State private var permissionDenied: Bool = false

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()

            LinearGradient(
                colors: [Theme.accent2.opacity(0.35), Theme.bg.opacity(0.0)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 16) {
                header
                card

                if permissionDenied {
                    Text("Notifications are disabled. You can enable them in Settings app.")
                        .foregroundStyle(.orange)
                        .font(.footnote)
                        .padding(.horizontal)
                }

                Spacer()

                Button {
                    Task { await saveAndContinue() }
                } label: {
                    Text("Save and continue")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.accent)
                .padding(.horizontal)
                .padding(.bottom, 8)
            }
            .padding(.top, 24)
        }
        .onAppear {
            selectedTime = appState.currentTimeDate()
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Check-in time")
                .font(.largeTitle).bold()
                .foregroundStyle(Theme.text)

            Text("Pick a time for your daily morning reminder.")
                .foregroundStyle(Theme.subtext)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal)
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Daily reminder")
                        .font(.headline)
                        .foregroundStyle(Theme.text)

                    Text("6 questions • 60–90 seconds")
                        .foregroundStyle(Theme.subtext)
                        .font(.subheadline)
                }

                Spacer()

                Image(systemName: "alarm")
                    .font(.title2)
                    .foregroundStyle(Theme.accent)
            }

            DatePicker("", selection: $selectedTime, displayedComponents: .hourAndMinute)
                .datePickerStyle(.wheel)
                .labelsHidden()
                .colorScheme(.dark)
                .frame(maxWidth: .infinity)
                .padding(.top, 6)
        }
        .padding(16)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: Theme.corner, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .padding(.horizontal)
    }

    private func saveAndContinue() async {
        appState.setCheckInTime(from: selectedTime)

        let granted = await NotificationService.requestPermission()
        if granted {
            appState.notificationsEnabled = true
            await appState.applyReminderSchedule()
            appState.hasCompletedOnboarding = true
        } else {
            appState.notificationsEnabled = false
            permissionDenied = true
            // всё равно можно продолжить без уведомлений
            appState.hasCompletedOnboarding = true
        }
    }
}
