import Foundation
import SwiftUI

enum ReminderStyle: String, CaseIterable, Codable {
    case gentle
    case strong

    var title: String {
        switch self {
        case .gentle: return "Gentle"
        case .strong: return "Strong"
        }
    }
}

@MainActor
final class AppState: ObservableObject {
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding: Bool = false

    @AppStorage("checkInHour") var checkInHour: Int = 8
    @AppStorage("checkInMinute") var checkInMinute: Int = 30

    @AppStorage("notificationsEnabled") var notificationsEnabled: Bool = false

    @AppStorage("userId") var userId: String = UUID().uuidString
    @AppStorage("difficultyLevel") var difficultyLevel: Int = 2
    @AppStorage("baselineCogMs") var baselineCogMs: Double = 4500

    @AppStorage("reminderStyle") private var reminderStyleRaw: String = ReminderStyle.gentle.rawValue
    var reminderStyle: ReminderStyle {
        get { ReminderStyle(rawValue: reminderStyleRaw) ?? .gentle }
        set { reminderStyleRaw = newValue.rawValue }
    }

    @AppStorage("followUpsEnabled") var followUpsEnabled: Bool = true
    @AppStorage("followUpCount") var followUpCount: Int = 3
    @AppStorage("followUpIntervalMin") var followUpIntervalMin: Int = 2

    @Published var navigateToCheckIn: Bool = false

    // NEW: used to return to Home from Result screen
    @Published var goHomeFromResult: Bool = false

    func setCheckInTime(from date: Date) {
        let cal = Calendar.current
        checkInHour = cal.component(.hour, from: date)
        checkInMinute = cal.component(.minute, from: date)
    }

    func currentTimeDate() -> Date {
        var comps = DateComponents()
        comps.hour = checkInHour
        comps.minute = checkInMinute
        return Calendar.current.date(from: comps) ?? Date()
    }

    func clampDifficulty() {
        difficultyLevel = min(max(difficultyLevel, 1), 5)
    }

    func clampFollowUps() {
        followUpCount = min(max(followUpCount, 1), 5)
        followUpIntervalMin = min(max(followUpIntervalMin, 1), 10)
    }

    func applyReminderSchedule() async {
        clampFollowUps()
        guard notificationsEnabled else { return }
        await NotificationService.scheduleDailyReminder(
            hour: checkInHour,
            minute: checkInMinute,
            style: reminderStyle
        )
    }
}
