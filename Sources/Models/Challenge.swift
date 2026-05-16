import Foundation
import SwiftData

@Model
final class Challenge {
    var id: UUID
    var name: String
    var emoji: String
    var goalCount: Int
    var currentCount: Int
    var createdAt: Date
    var deadline: Date?
    var isReversed: Bool  // true = less is better (e.g., smoking)
    var category: ChallengeCategory
    var isActive: Bool
    var healthKitActivityType: String?
    var serverId: String?

    @Relationship(deleteRule: .cascade) var entries: [ChallengeEntry]

    init(
        name: String,
        emoji: String = "🎯",
        goalCount: Int = 100,
        isReversed: Bool = false,
        category: ChallengeCategory = .fitness,
        deadline: Date? = nil,
        healthKitActivityType: String? = nil
    ) {
        self.id = UUID()
        self.name = name
        self.emoji = emoji
        self.goalCount = goalCount
        self.currentCount = 0
        self.createdAt = Date()
        self.deadline = deadline
        self.isReversed = isReversed
        self.category = category
        self.isActive = true
        self.healthKitActivityType = healthKitActivityType
        self.entries = []
    }

    var progress: Double {
        guard goalCount > 0 else { return 0 }
        return min(Double(currentCount) / Double(goalCount), 1.0)
    }

    var isCompleted: Bool {
        currentCount >= goalCount
    }

    var todayCount: Int {
        let calendar = Calendar.current
        return entries.filter { calendar.isDateInToday($0.timestamp) }.count
    }
}

enum ChallengeCategory: String, Codable, CaseIterable {
    case fitness = "Fitness"
    case health = "Health"
    case mindfulness = "Mindfulness"
    case productivity = "Productivity"
    case habit = "Habit"
    case quit = "Quit"
    case custom = "Custom"

    var icon: String {
        switch self {
        case .fitness: return "figure.run"
        case .health: return "heart.fill"
        case .mindfulness: return "brain.head.profile"
        case .productivity: return "checkmark.circle.fill"
        case .habit: return "repeat"
        case .quit: return "xmark.circle.fill"
        case .custom: return "star.fill"
        }
    }
}

@Model
final class ChallengeEntry {
    var id: UUID
    var timestamp: Date
    var note: String?

    @Relationship(inverse: \Challenge.entries) var challenge: Challenge?

    init(note: String? = nil) {
        self.id = UUID()
        self.timestamp = Date()
        self.note = note
    }
}

@Model
final class Club {
    var id: UUID
    var name: String
    var emoji: String
    var memberCount: Int
    var challengeName: String
    var createdAt: Date

    init(name: String, emoji: String = "👥", challengeName: String) {
        self.id = UUID()
        self.name = name
        self.emoji = emoji
        self.memberCount = 1
        self.challengeName = challengeName
        self.createdAt = Date()
    }
}
