import SwiftUI

struct WeekHeatmapView: View {
    @EnvironmentObject private var store: CheckInStore

    private let daysCount = 7

    @State private var selected: DailyCheckIn? = nil
    @State private var showResultSheet: Bool = false

    private enum DayState: String {
        case calm
        case tense
        case overloaded
        case stable
        case noData

        var title: String {
            switch self {
            case .calm: return "Calm"
            case .tense: return "Tense"
            case .overloaded: return "Overloaded"
            case .stable: return "Stable"
            case .noData: return "No data"
            }
        }

        var color: Color {
            switch self {
            case .calm:
                return Color.green.opacity(0.55)
            case .tense:
                return Color.yellow.opacity(0.55)
            case .overloaded:
                return Color.orange.opacity(0.72)
            case .stable:
                return Color.blue.opacity(0.60)
            case .noData:
                return Color.white.opacity(0.10)
            }
        }

        var border: Color {
            switch self {
            case .noData:
                return Color.white.opacity(0.10)
            default:
                return Color.white.opacity(0.14)
            }
        }
    }

    var body: some View {
        let days = lastNDates(daysCount)
        let story = weeklyStory(for: days)

        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Weekly heatmap")
                    .font(.headline)
                    .foregroundStyle(Theme.text)
                Spacer()
                Text("Last 7 days")
                    .font(.footnote)
                    .foregroundStyle(Theme.subtext)
            }

            HStack(spacing: 10) {
                ForEach(days, id: \.self) { date in
                    let key = DateUtils.dayKey(date)
                    let state = stateForDay(date)
                    let checkIn = store.get(for: date)
                    let tappable = (checkIn != nil)

                    Button {
                        if let checkIn {
                            selected = checkIn
                            showResultSheet = true
                        }
                    } label: {
                        VStack(spacing: 6) {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(state.color)
                                .frame(width: 38, height: 28)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .stroke(state.border, lineWidth: 1)
                                )
                                .overlay(
                                    // subtle tap affordance
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .stroke(Color.white.opacity(tappable ? 0.16 : 0.0), lineWidth: 1)
                                )
                                .accessibilityLabel("\(weekdayShort(date)) \(state.title)")

                            Text(weekdayShort(date))
                                .font(.caption2)
                                .foregroundStyle(Theme.subtext)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                                .accessibilityHidden(true)
                        }
                        .opacity(tappable ? 1.0 : 0.55)
                    }
                    .buttonStyle(.plain)
                    .disabled(!tappable)
                    .id(key)
                }
            }

            Text(story)
                .font(.footnote)
                .foregroundStyle(Theme.subtext)
                .padding(.top, 2)

            legend
        }
        .padding(16)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: Theme.corner, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .sheet(isPresented: $showResultSheet) {
            NavigationStack {
                if let selected {
                    ResultView(checkIn: selected)
                        .toolbar {
                            ToolbarItem(placement: .topBarTrailing) {
                                Button("Done") { showResultSheet = false }
                            }
                        }
                } else {
                    VStack(spacing: 10) {
                        Text("No data")
                            .font(.headline)
                        Button("Close") { showResultSheet = false }
                    }
                    .padding()
                }
            }
        }
    }

    private var legend: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("States")
                .font(.footnote).bold()
                .foregroundStyle(Theme.subtext)

            HStack(spacing: 10) {
                legendItem(.calm)
                legendItem(.tense)
                legendItem(.overloaded)
                legendItem(.stable)
            }
        }
    }

    private func legendItem(_ state: DayState) -> some View {
        HStack(spacing: 6) {
            Circle()
                .fill(state.color)
                .frame(width: 10, height: 10)
                .overlay(Circle().stroke(state.border, lineWidth: 1))
            Text(state.title)
                .font(.footnote)
                .foregroundStyle(Theme.subtext)
        }
    }

    private func stateForDay(_ date: Date) -> DayState {
        guard let day = store.get(for: date) else { return .noData }

        let score = day.scoreFinal

        let base: DayState
        if score >= 67 { base = .overloaded }
        else if score >= 34 { base = .tense }
        else { base = .calm }

        if base != .overloaded, isStableAround(date: date, tolerance: 6.0) {
            return .stable
        }

        return base
    }

    private func isStableAround(date: Date, tolerance: Double) -> Bool {
        let dates = [
            date,
            Calendar.current.date(byAdding: .day, value: -1, to: date),
            Calendar.current.date(byAdding: .day, value: -2, to: date)
        ].compactMap { $0 }

        let scores = dates.compactMap { d in
            store.get(for: d)?.scoreFinal
        }

        guard scores.count == 3 else { return false }

        let avg = scores.reduce(0, +) / Double(scores.count)
        let maxDev = scores.map { abs($0 - avg) }.max() ?? 999
        return maxDev <= tolerance
    }

    // MARK: - Weekly story (no numbers)

    private func weeklyStory(for days: [Date]) -> String {
        let states: [DayState] = days.map { stateForDay($0) }.filter { $0 != .noData }

        if states.isEmpty {
            return "No check-ins yet. Start tomorrow morning to build your weekly view."
        }

        let calm = states.filter { $0 == .calm }.count
        let tense = states.filter { $0 == .tense }.count
        let overloaded = states.filter { $0 == .overloaded }.count
        let stable = states.filter { $0 == .stable }.count

        // Dominant mood (excluding stable because it's an overlay)
        let dominantBase: DayState = dominantBaseState(calm: calm, tense: tense, overloaded: overloaded)

        var parts: [String] = []
        parts.append("Mostly \(dominantBase.title.lowercased()).")

        if overloaded > 0 {
            parts.append("Some days felt overloaded.")
        } else if tense > 0 {
            parts.append("A few days felt tense.")
        } else {
            parts.append("Overall calm mood.")
        }

        if stable >= 3 {
            parts.append("Stable overall.")
        } else if stable > 0 {
            parts.append("Some stability.")
        } else {
            parts.append("Mixed pattern.")
        }

        return parts.joined(separator: " ")
    }

    private func dominantBaseState(calm: Int, tense: Int, overloaded: Int) -> DayState {
        // pick max among base states
        if overloaded >= tense && overloaded >= calm { return .overloaded }
        if tense >= calm { return .tense }
        return .calm
    }

    // MARK: - Dates / labels

    private func lastNDates(_ n: Int) -> [Date] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        return (0..<n).reversed().compactMap { i in
            cal.date(byAdding: .day, value: -i, to: today)
        }
    }

    private func weekdayShort(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "EEE"
        return f.string(from: date)
    }
}
