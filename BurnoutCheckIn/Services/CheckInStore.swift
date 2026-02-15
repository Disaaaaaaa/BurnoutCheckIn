import Foundation

@MainActor
final class CheckInStore: ObservableObject {
    @Published private(set) var items: [DailyCheckIn] = []

    private let key = "daily_checkins_v1"

    init() {
        load()
    }

    func load() {
        guard let data = UserDefaults.standard.data(forKey: key) else {
            items = []
            return
        }
        do {
            items = try JSONDecoder().decode([DailyCheckIn].self, from: data)
        } catch {
            items = []
        }
        sortItems()
    }

    private func save() {
        do {
            let data = try JSONEncoder().encode(items)
            UserDefaults.standard.set(data, forKey: key)
        } catch {
            // ignore
        }
    }

    private func sortItems() {
        items.sort { $0.dateKey > $1.dateKey } // newest first
    }

    func get(for date: Date) -> DailyCheckIn? {
        let k = DateUtils.dayKey(date)
        return items.first { $0.dateKey == k }
    }

    func upsert(_ checkIn: DailyCheckIn) {
        if let idx = items.firstIndex(where: { $0.dateKey == checkIn.dateKey }) {
            items[idx] = checkIn
        } else {
            items.append(checkIn)
        }
        sortItems()
        save()
    }

    func recentDays(_ n: Int) -> [DailyCheckIn] {
        Array(items.prefix(n))
    }

    func forLastDays(_ n: Int) -> [DailyCheckIn] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -(n - 1), to: DateUtils.startOfDay(Date())) ?? Date()
        return items.filter { item in
            guard let d = DateUtils.dateFromDayKey(item.dateKey) else { return false }
            return d >= cutoff
        }
        .sorted { $0.dateKey < $1.dateKey } // old → new for charts
    }

    // MARK: - Reset

    func resetAll() {
        items = []
        UserDefaults.standard.removeObject(forKey: key)
    }
}
