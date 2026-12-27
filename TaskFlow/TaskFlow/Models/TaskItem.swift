import Foundation

enum TaskPriority: String, Codable, CaseIterable, Identifiable {
    case low
    case medium
    case high

    var id: String { rawValue }

    var title: String {
        switch self {
        case .low: return "低"
        case .medium: return "中"
        case .high: return "高"
        }
    }
}

enum TaskFilter: String, CaseIterable, Identifiable {
    case all
    case active
    case done

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: return "全部"
        case .active: return "進行中"
        case .done: return "已完成"
        }
    }

    var accessibilityID: String {
        switch self {
        case .all: return AccessibilityID.Tasks.filterAll
        case .active: return AccessibilityID.Tasks.filterActive
        case .done: return AccessibilityID.Tasks.filterDone
        }
    }
}

struct TaskItem: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var notes: String
    var priority: TaskPriority
    var isDone: Bool
    var createdAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        notes: String = "",
        priority: TaskPriority = .medium,
        isDone: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.notes = notes
        self.priority = priority
        self.isDone = isDone
        self.createdAt = createdAt
    }
}
