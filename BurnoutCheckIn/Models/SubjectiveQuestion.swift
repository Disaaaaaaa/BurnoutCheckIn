import Foundation

enum SubjectiveKey: String, Codable, CaseIterable {
    case sleep
    case energy
    case motivation
    case stress
}

struct SubjectiveQuestion: Identifiable, Equatable {
    let id: String               // stable per day
    let key: SubjectiveKey
    let prompt: String
}
