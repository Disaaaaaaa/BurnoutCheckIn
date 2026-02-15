import Foundation
import UserNotifications

enum NotificationService {
    static let checkInRequestId = "daily_checkin_reminder_v3"
    static let categoryId = "burnout_checkin_category"

    enum Action {
        static let startNow = "ACTION_START_NOW"
        static let snooze5 = "ACTION_SNOOZE_5"
        static let dismiss = "ACTION_DISMISS"
    }

    private static func followUpId(dayKey: String, index: Int) -> String {
        "followup_\(dayKey)_\(index)"
    }

    static func requestPermission() async -> Bool {
        do {
            let center = UNUserNotificationCenter.current()
            let ok = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            if ok { await registerCategory() }
            return ok
        } catch {
            return false
        }
    }

    static func registerCategory() async {
        let start = UNNotificationAction(
            identifier: Action.startNow,
            title: "Start now",
            options: [.foreground]
        )

        let snooze = UNNotificationAction(
            identifier: Action.snooze5,
            title: "Snooze 5 min",
            options: []
        )

        let dismiss = UNNotificationAction(
            identifier: Action.dismiss,
            title: "Dismiss",
            options: []
        )

        let category = UNNotificationCategory(
            identifier: categoryId,
            actions: [start, snooze, dismiss],
            intentIdentifiers: [],
            options: []
        )

        UNUserNotificationCenter.current().setNotificationCategories([category])
    }

    static func scheduleDailyReminder(hour: Int, minute: Int, style: ReminderStyle) async {
        let center = UNUserNotificationCenter.current()
        await registerCategory()

        center.removePendingNotificationRequests(withIdentifiers: [checkInRequestId])

        var comps = DateComponents()
        comps.hour = hour
        comps.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)

        let content = UNMutableNotificationContent()
        content.title = "Morning check-in"
        content.body = (style == .strong)
            ? "Time to check in. 60 seconds."
            : "Good morning. A quick 60-second check-in."
        content.categoryIdentifier = categoryId
        content.sound = sound(for: style)

        let request = UNNotificationRequest(
            identifier: checkInRequestId,
            content: content,
            trigger: trigger
        )

        do { try await center.add(request) } catch { }
    }

    static func scheduleSnooze(minutes: Int) async {
        let center = UNUserNotificationCenter.current()
        await registerCategory()

        let id = "snooze_\(UUID().uuidString)"

        let content = UNMutableNotificationContent()
        content.title = "Morning check-in"
        content.body = "Quick reminder after snooze."
        content.categoryIdentifier = categoryId
        content.sound = UNNotificationSound.default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(minutes * 60), repeats: false)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)

        do { try await center.add(request) } catch { }
    }

    // MARK: - Alarm-like follow-ups (today only)

    static func refreshFollowUpsForTodayIfNeeded(
        notificationsEnabled: Bool,
        followUpsEnabled: Bool,
        hour: Int,
        minute: Int,
        count: Int,
        intervalMin: Int,
        style: ReminderStyle,
        storeHasTodayCheckIn: Bool
    ) async {
        let dayKey = DateUtils.dayKey(Date())

        if storeHasTodayCheckIn || !notificationsEnabled || !followUpsEnabled {
            cancelFollowUps(dayKey: dayKey)
            return
        }

        let fireDate = todayReminderDate(hour: hour, minute: minute)
        let now = Date()

        // если прошло больше 30 минут — не спамим
        if now.timeIntervalSince(fireDate) > 30 * 60 {
            cancelFollowUps(dayKey: dayKey)
            return
        }

        await scheduleFollowUps(
            dayKey: dayKey,
            baseDate: fireDate,
            count: count,
            intervalMin: intervalMin,
            style: style
        )
    }

    static func cancelFollowUps(dayKey: String) {
        let center = UNUserNotificationCenter.current()
        let ids = (1...5).map { followUpId(dayKey: dayKey, index: $0) }
        center.removePendingNotificationRequests(withIdentifiers: ids)
    }

    private static func scheduleFollowUps(
        dayKey: String,
        baseDate: Date,
        count: Int,
        intervalMin: Int,
        style: ReminderStyle
    ) async {
        await registerCategory()

        let center = UNUserNotificationCenter.current()

        cancelFollowUps(dayKey: dayKey)

        let safeCount = min(max(count, 1), 5)
        let safeInterval = min(max(intervalMin, 1), 10)

        for i in 1...safeCount {
            guard let d = Calendar.current.date(byAdding: .minute, value: i * safeInterval, to: baseDate) else { continue }
            if d <= Date() { continue }

            let content = UNMutableNotificationContent()
            content.title = "Morning check-in"
            content.body = (i == 1) ? "Reminder: 60 seconds for yourself." : "Reminder \(i): quick check-in."
            content.categoryIdentifier = categoryId
            content.sound = sound(for: style)

            let comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: d)
            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)

            let request = UNNotificationRequest(
                identifier: followUpId(dayKey: dayKey, index: i),
                content: content,
                trigger: trigger
            )

            do { try await center.add(request) } catch { }
        }
    }

    private static func todayReminderDate(hour: Int, minute: Int) -> Date {
        let cal = Calendar.current
        let start = cal.startOfDay(for: Date())
        var comps = DateComponents()
        comps.hour = hour
        comps.minute = minute
        return cal.date(byAdding: comps, to: start) ?? Date()
    }

    private static func sound(for style: ReminderStyle) -> UNNotificationSound {
        // if style == .strong { return UNNotificationSound(named: UNNotificationSoundName("alarm.caf")) }
        return UNNotificationSound.default
    }
}
