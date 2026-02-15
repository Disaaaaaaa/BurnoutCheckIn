import Foundation
import UserNotifications

final class NotificationRouter: NSObject, UNUserNotificationCenterDelegate {
    private let onStart: () -> Void

    init(onStart: @escaping () -> Void) {
        self.onStart = onStart
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        let id = response.actionIdentifier

        if id == NotificationService.Action.startNow || id == UNNotificationDefaultActionIdentifier {
            onStart()
            return
        }

        if id == NotificationService.Action.snooze5 {
            await NotificationService.scheduleSnooze(minutes: 5)
            return
        }

        if id == NotificationService.Action.dismiss {
            return
        }
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
}
