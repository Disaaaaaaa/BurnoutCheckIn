import SwiftUI
import UserNotifications

@main
struct BurnoutCheckInApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var store = CheckInStore()
    @StateObject private var homeworkStore = HomeworkStore()


    private let router: NotificationRouter

    init() {
        let state = AppState()
        _appState = StateObject(wrappedValue: state)
        _store = StateObject(wrappedValue: CheckInStore())

        router = NotificationRouter {
            DispatchQueue.main.async {
                state.navigateToCheckIn = true
            }
        }

        UNUserNotificationCenter.current().delegate = router
    }

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(appState)
                .environmentObject(store)
                .environmentObject(homeworkStore)
        }
    }
}
