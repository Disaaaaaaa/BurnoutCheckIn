import SwiftUI
import Charts

struct HistoryView: View {
    @EnvironmentObject private var store: CheckInStore

    @State private var range: Int = 14 // 7 / 14 / 30

    private var data: [DailyCheckIn] { store.forLastDays(range) }

    private var avgScore: Int {
        guard !data.isEmpty else { return 0 }
        let v = data.map { $0.scoreFinal }.reduce(0, +) / Double(data.count)
        return Int(v.rounded())
    }

    private var trendText: String {
        guard data.count >= 2 else { return "Not enough data yet" }
        let first = data.first!.scoreFinal
        let last = data.last!.scoreFinal
        let diff = last - first
        if abs(diff) < 3 { return "Stable" }
        return diff < 0 ? "Improving" : "Worsening"
    }

    private var streak: Int {
        // сколько дней подряд (включая сегодня), где есть чек-ин
        var count = 0
        var day = DateUtils.startOfDay(Date())
        while true {
            let key = DateUtils.dayKey(day)
            if store.items.contains(where: { $0.dateKey == key }) {
                count += 1
                guard let prev = Calendar.current.date(byAdding: .day, value: -1, to: day) else { break }
                day = prev
            } else {
                break
            }
        }
        return count
    }

    private var missedInRange: Int {
        // сколько пропущено дней в выбранном диапазоне (если нет записи)
        guard range > 0 else { return 0 }
        var missed = 0
        for i in 0..<range {
            if let day = Calendar.current.date(byAdding: .day, value: -i, to: DateUtils.startOfDay(Date())) {
                let key = DateUtils.dayKey(day)
                if !store.items.contains(where: { $0.dateKey == key }) {
                    missed += 1
                }
            }
        }
        return missed
    }

    // "Factors" — простая эвристика: какие ответы чаще совпадают с высоким риском в диапазоне
    private var factorSummary: [(String, Int)] {
        guard !data.isEmpty else { return [] }

        var sleepBad = 0
        var stressHigh = 0
        var energyLow = 0
        var motivationLow = 0
        var cogPoor = 0
        var cogSlow = 0

        // baseline берём из медианы по диапазону, чтобы не зависеть от AppState здесь
        let times = data.map { $0.cogAvgMs }.sorted()
        let baseline = times.isEmpty ? 4500.0 : times[times.count / 2]

        for d in data {
            if d.sleep <= 2 { sleepBad += 1 }
            if d.stress >= 4 { stressHigh += 1 }
            if d.energy <= 2 { energyLow += 1 }
            if d.motivation <= 2 { motivationLow += 1 }
            if d.cogCorrect <= 1 { cogPoor += 1 }
            if d.cogAvgMs > baseline * 1.2 { cogSlow += 1 }
        }

        let pairs: [(String, Int)] = [
            ("Poor sleep", sleepBad),
            ("High stress", stressHigh),
            ("Low energy", energyLow),
            ("Low motivation", motivationLow),
            ("Cognitive errors", cogPoor),
            ("Cognitive slow", cogSlow)
        ]

        return pairs.sorted { $0.1 > $1.1 }
    }

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    header

                    rangePicker

                    streakCard

                    summaryCard

                    factorsCard

                    chartCard

                    listCard
                }
                .padding()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("History")
                .font(.largeTitle).bold()
                .foregroundStyle(Theme.text)

            Text("Track your daily trend over time.")
                .foregroundStyle(Theme.subtext)
        }
    }

    private var rangePicker: some View {
        HStack(spacing: 10) {
            rangeButton(title: "7 days", value: 7)
            rangeButton(title: "14 days", value: 14)
            rangeButton(title: "30 days", value: 30)
        }
    }

    private func rangeButton(title: String, value: Int) -> some View {
        Button {
            withAnimation { range = value }
        } label: {
            Text(title)
                .font(.footnote).bold()
                .foregroundStyle(Theme.text)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
                .background(range == value ? Theme.accent.opacity(0.25) : Theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(range == value ? Theme.accent.opacity(0.6) : Color.white.opacity(0.08), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }

    private var streakCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Consistency")
                .font(.headline)
                .foregroundStyle(Theme.text)

            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Current streak")
                        .foregroundStyle(Theme.subtext)
                        .font(.footnote)
                    Text("\(streak) day\(streak == 1 ? "" : "s")")
                        .font(.title3).bold()
                        .foregroundStyle(Theme.text)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text("Missed in range")
                        .foregroundStyle(Theme.subtext)
                        .font(.footnote)
                    Text("\(missedInRange)")
                        .font(.title3).bold()
                        .foregroundStyle(Theme.text)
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

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Summary")
                .font(.headline)
                .foregroundStyle(Theme.text)

            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Average score")
                        .foregroundStyle(Theme.subtext)
                        .font(.footnote)
                    Text("\(avgScore) / 100")
                        .font(.title3).bold()
                        .foregroundStyle(Theme.text)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text("Trend")
                        .foregroundStyle(Theme.subtext)
                        .font(.footnote)
                    Text(trendText)
                        .font(.title3).bold()
                        .foregroundStyle(Theme.text)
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

    private var factorsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Most common factors (in this range)")
                .font(.headline)
                .foregroundStyle(Theme.text)

            if data.isEmpty {
                Text("Complete a few check-ins to see factor patterns.")
                    .foregroundStyle(Theme.subtext)
                    .font(.footnote)
                    .padding(.vertical, 8)
            } else {
                let top = factorSummary.prefix(3)
                ForEach(Array(top.enumerated()), id: \.offset) { _, item in
                    HStack {
                        Text(item.0)
                            .foregroundStyle(Theme.text)
                        Spacer()
                        Text("\(item.1)x")
                            .foregroundStyle(Theme.subtext)
                    }
                    .font(.subheadline)
                    .padding(.vertical, 4)
                }
                Text("Note: this is a simple heuristic, not a diagnosis.")
                    .foregroundStyle(Theme.subtext)
                    .font(.caption)
                    .padding(.top, 6)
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

    private var chartCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Score chart")
                .font(.headline)
                .foregroundStyle(Theme.text)

            if data.isEmpty {
                Text("No check-ins yet.")
                    .foregroundStyle(Theme.subtext)
                    .font(.footnote)
                    .padding(.vertical, 8)
            } else {
                Chart {
                    ForEach(data) { item in
                        if let d = DateUtils.dateFromDayKey(item.dateKey) {
                            LineMark(
                                x: .value("Day", d),
                                y: .value("Score", item.scoreFinal)
                            )
                            PointMark(
                                x: .value("Day", d),
                                y: .value("Score", item.scoreFinal)
                            )
                        }
                    }
                }
                .frame(height: 180)
                .chartYScale(domain: 0...100)
                .chartXAxis {
                    AxisMarks(values: .automatic(desiredCount: min(6, max(2, data.count)))) { val in
                        if let d = val.as(Date.self) {
                            AxisValueLabel {
                                Text(DateUtils.weekdayShort(d))
                                    .foregroundStyle(Theme.subtext)
                                    .font(.caption2)
                            }
                        }
                        AxisGridLine().foregroundStyle(Color.white.opacity(0.06))
                        AxisTick().foregroundStyle(Color.white.opacity(0.08))
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading) { _ in
                        AxisValueLabel()
                            .foregroundStyle(Theme.subtext)
                            .font(.caption2)
                        AxisGridLine().foregroundStyle(Color.white.opacity(0.06))
                        AxisTick().foregroundStyle(Color.white.opacity(0.08))
                    }
                }
                .padding(.top, 6)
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

    private var listCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Daily entries")
                .font(.headline)
                .foregroundStyle(Theme.text)

            if data.isEmpty {
                Text("Complete your first check-in to see history.")
                    .foregroundStyle(Theme.subtext)
                    .font(.footnote)
                    .padding(.vertical, 8)
            } else {
                VStack(spacing: 10) {
                    ForEach(data.reversed()) { item in
                        row(item)
                    }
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

    private func row(_ item: DailyCheckIn) -> some View {
        let date = DateUtils.dateFromDayKey(item.dateKey) ?? Date()
        let score = Int(item.scoreFinal.rounded())
        let tag: String = {
            switch item.scoreFinal {
            case 0..<34: return "Low"
            case 34..<67: return "Medium"
            default: return "High"
            }
        }()

        return HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text(DateUtils.shortDate(date))
                    .foregroundStyle(Theme.text)
                    .font(.subheadline).bold()

                Text("Cognitive: \(item.cogCorrect)/2 • \(Int(item.cogAvgMs)) ms")
                    .foregroundStyle(Theme.subtext)
                    .font(.caption)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(score)")
                    .foregroundStyle(Theme.text)
                    .font(.title3).bold()
                Text(tag)
                    .foregroundStyle(Theme.subtext)
                    .font(.caption)
            }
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
