import Foundation

@MainActor
final class HomeworkStore: ObservableObject {
    @Published private(set) var sessions: [HomeworkSession] = []

    private let key = "homework_sessions_v1"

    init() {
        load()
    }

    func add(_ session: HomeworkSession) {
        sessions.insert(session, at: 0)
        save()
    }

    func resetAll() {
        sessions = []
        save()
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key) else { return }
        if let decoded = try? JSONDecoder().decode([HomeworkSession].self, from: data) {
            sessions = decoded
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(sessions) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
