import SwiftUI
import UserNotifications

struct SettingsView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var store: CheckInStore

    @State private var selectedTime: Date = Date()
    @State private var enabled: Bool = false
    @State private var style: ReminderStyle = .gentle

    @State private var followUpsEnabled: Bool = true
    @State private var followUpCount: Int = 3
    @State private var followUpIntervalMin: Int = 2

    @State private var savedToast: Bool = false

    @State private var showResetConfirm: Bool = false
    @State private var showResetDone: Bool = false

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Settings")
                        .font(.largeTitle).bold()
                        .foregroundStyle(Theme.text)
                        .padding(.top, 10)

                    reminderCard

                    Button {
                        Task { await save() }
                    } label: {
                        Text("Save")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.accent)

                    if savedToast {
                        Text("Saved ✓")
                            .foregroundStyle(Theme.subtext)
                            .font(.footnote)
                    }

                    dangerZoneCard

                    if showResetDone {
                        Text("All data cleared.")
                            .foregroundStyle(Theme.subtext)
                            .font(.footnote)
                    }

                    Spacer(minLength: 12)
                }
                .padding()
            }
        }
        .onAppear {
            enabled = appState.notificationsEnabled
            selectedTime = appState.currentTimeDate()
            style = appState.reminderStyle

            followUpsEnabled = appState.followUpsEnabled
            followUpCount = appState.followUpCount
            followUpIntervalMin = appState.followUpIntervalMin
        }
        .alert("Reset all data?", isPresented: $showResetConfirm) {
            Button("Cancel", role: .cancel) {}
            Button("Reset", role: .destructive) { resetAll() }
        } message: {
            Text("This will delete your check-in history and reset your baseline and difficulty.")
        }
    }

    private var reminderCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Alarm-like reminder")
                .font(.headline)
                .foregroundStyle(Theme.text)

            Toggle(isOn: $enabled) {
                Text("Daily reminder")
                    .foregroundStyle(Theme.text)
            }
            .tint(Theme.accent)

            if enabled {
                DatePicker("Time", selection: $selectedTime, displayedComponents: .hourAndMinute)
                    .datePickerStyle(.compact)
                    .foregroundStyle(Theme.text)

                Picker("Style", selection: $style) {
                    ForEach(ReminderStyle.allCases, id: \.self) { s in
                        Text(s.title).tag(s)
                    }
                }
                .pickerStyle(.segmented)

                Toggle(isOn: $followUpsEnabled) {
                    Text("Follow-up reminders")
                        .foregroundStyle(Theme.text)
                }
                .tint(Theme.accent)

                if followUpsEnabled {
                    Stepper(value: $followUpCount, in: 1...5) {
                        Text("Count: \(followUpCount)")
                            .foregroundStyle(Theme.subtext)
                    }

                    Stepper(value: $followUpIntervalMin, in: 1...10) {
                        Text("Interval: \(followUpIntervalMin) min")
                            .foregroundStyle(Theme.subtext)
                    }

                    Text("Follow-ups are scheduled for today when the app runs. They stop after you complete check-in.")
                        .foregroundStyle(Theme.subtext)
                        .font(.footnote)
                }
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

    private var dangerZoneCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Danger zone")
                .font(.headline)
                .foregroundStyle(Theme.text)

            Text("Reset removes all saved check-ins from this device.")
                .foregroundStyle(Theme.subtext)
                .font(.footnote)

            Button(role: .destructive) {
                showResetConfirm = true
            } label: {
                Text("Reset data")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.bordered)
            .tint(.red)
        }
        .padding(16)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: Theme.corner, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }

    private func save() async {
        savedToast = false

        appState.setCheckInTime(from: selectedTime)
        appState.reminderStyle = style

        appState.followUpsEnabled = followUpsEnabled
        appState.followUpCount = followUpCount
        appState.followUpIntervalMin = followUpIntervalMin
        appState.clampFollowUps()

        if enabled {
            let granted = await NotificationService.requestPermission()
            if granted {
                appState.notificationsEnabled = true
                await appState.applyReminderSchedule()

                let hasToday = store.get(for: Date()) != nil

                await NotificationService.refreshFollowUpsForTodayIfNeeded(
                    notificationsEnabled: appState.notificationsEnabled,
                    followUpsEnabled: appState.followUpsEnabled,
                    hour: appState.checkInHour,
                    minute: appState.checkInMinute,
                    count: appState.followUpCount,
                    intervalMin: appState.followUpIntervalMin,
                    style: appState.reminderStyle,
                    storeHasTodayCheckIn: hasToday
                )
            } else {
                appState.notificationsEnabled = false
                enabled = false
            }
        } else {
            appState.notificationsEnabled = false
            await UNUserNotificationCenter.current()
                .removePendingNotificationRequests(withIdentifiers: [NotificationService.checkInRequestId])

            NotificationService.cancelFollowUps(dayKey: DateUtils.dayKey(Date()))
        }

        withAnimation { savedToast = true }
    }

    private func resetAll() {
        store.resetAll()
        appState.baselineCogMs = 4500
        appState.difficultyLevel = 2
        showResetDone = true
    }
}
