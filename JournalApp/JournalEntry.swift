import Foundation
import SwiftData

/// The mood a user can attach to a journal entry.
enum Mood: String, Codable, CaseIterable, Identifiable {
    case great
    case good
    case okay
    case bad
    case awful

    var id: String { rawValue }

    var displayName: String {
        rawValue.capitalized
    }

    var emoji: String {
        switch self {
        case .great: "😄"
        case .good: "🙂"
        case .okay: "😐"
        case .bad: "🙁"
        case .awful: "😢"
        }
    }
}

/// A single journal entry persisted with SwiftData.
@Model
final class JournalEntry {
    var title: String
    var body: String
    var dateCreated: Date
    var mood: Mood

    init(title: String, body: String, mood: Mood, dateCreated: Date = .now) {
        self.title = title
        self.body = body
        self.mood = mood
        self.dateCreated = dateCreated
    }
}
