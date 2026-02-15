import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var store: CheckInStore
    @EnvironmentObject private var homeworkStore: HomeworkStore

    @State private var goCheckIn: Bool = false
    @State private var goHomework: Bool = false

    private var timeText: String {
        let h = String(format: "%02d", appState.checkInHour)
        let m = String(format: "%02d", appState.checkInMinute)
        return "\(h):\(m)"
    }

    private var today: DailyCheckIn? { store.get(for: Date()) }

    private var todayTag: String {
        guard let t = today else { return "—" }
        switch t.scoreFinal {
        case 0..<34: return "Calm"
        case 34..<67: return "Tense"
        default: return "Overloaded"
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.bg.ignoresSafeArea()

                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Text("Home")
                            .font(.largeTitle).bold()
                            .foregroundStyle(Theme.text)

                        Spacer()

                        NavigationLink {
                            SettingsView()
                        } label: {
                            Image(systemName: "gearshape")
                                .font(.title3)
                                .foregroundStyle(Theme.text)
                                .padding(10)
                                .background(Theme.card)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                    }

                    HStack(spacing: 12) {
                        infoCard(title: "Check-in time", value: timeText, icon: "alarm")
                        infoCard(title: "Level", value: "\(appState.difficultyLevel)/5", icon: "bolt.fill")
                    }

                    if let today {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Today")
                                .foregroundStyle(Theme.subtext)

                            HStack {
                                Text("\(Int(today.scoreFinal)) / 100")
                                    .font(.title2).bold()
                                    .foregroundStyle(Theme.text)
                                Spacer()
                                tagPill(todayTag)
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

                    WeekHeatmapView()
                        .environmentObject(store)

                    NavigationLink(isActive: $goCheckIn) {
                        CheckInView()
                    } label: { EmptyView() }

                    NavigationLink(isActive: $goHomework) {
                        HomeworkSetupView()
                    } label: { EmptyView() }

                    Button {
                        goCheckIn = true
                    } label: {
                        Text(today == nil ? "Start morning check-in" : "View / redo (demo)")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.accent)

                    Button {
                        goHomework = true
                    } label: {
                        Text("Training")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.bordered)
                    .tint(Theme.accent)
                    NavigationLink {
                        HomeworkHistoryView()
                    } label: {
                        Text("Training history")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.bordered)
                    .tint(Theme.accent)
                    NavigationLink {
                        HistoryView()
                    } label: {
                        Text("History")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.bordered)
                    .tint(Theme.accent)

                    Spacer()
                }
                .padding()
            }
            .task {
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
            }
            .onReceive(appState.$navigateToCheckIn) { value in
                if value {
                    goCheckIn = true
                    appState.navigateToCheckIn = false
                }
            }
            .onReceive(appState.$goHomeFromResult) { value in
                if value {
                    goCheckIn = false
                    appState.goHomeFromResult = false
                }
            }
        }
    }

    private func infoCard(title: String, value: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(Theme.accent)
                Spacer()
            }
            Text(title)
                .foregroundStyle(Theme.subtext)
                .font(.footnote)
            Text(value)
                .font(.title3).bold()
                .foregroundStyle(Theme.text)
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: Theme.corner, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }

    private func tagPill(_ text: String) -> some View {
        Text(text)
            .font(.footnote).bold()
            .foregroundStyle(Theme.text)
            .padding(.vertical, 8)
            .padding(.horizontal, 10)
            .background(Theme.accent.opacity(0.18))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Theme.accent.opacity(0.5), lineWidth: 1)
            )
    }
}
