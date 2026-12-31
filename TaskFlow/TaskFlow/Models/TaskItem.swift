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

    var rank: Int {
        switch self {
        case .low: return 0
        case .medium: return 1
        case .high: return 2
        }
    }
}

enum TaskSort: String, CaseIterable, Identifiable {
    case newest
    case manual
    case auto
    case priorityHigh
    case priorityLow
    case dueSoon
    case dueLate

    var id: String { rawValue }

    var title: String {
        switch self {
        case .newest: return "最新建立"
        case .manual: return "手動排序"
        case .auto: return "AI自動排序"
        case .priorityHigh: return "優先：高到低"
        case .priorityLow: return "優先：低到高"
        case .dueSoon: return "到期日：近到遠"
        case .dueLate: return "到期日：遠到近"
        }
    }

    var accessibilityID: String {
        "tasks.sort.\(rawValue)"
    }

    var keepsStoredOrder: Bool {
        self == .manual || self == .auto
    }

    func areInOrder(_ lhs: TaskItem, _ rhs: TaskItem) -> Bool {
        switch self {
        case .newest:
            return lhs.createdAt > rhs.createdAt
        case .manual, .auto:
            return false
        case .priorityHigh:
            if lhs.priority.rank != rhs.priority.rank {
                return lhs.priority.rank > rhs.priority.rank
            }
            return lhs.createdAt > rhs.createdAt
        case .priorityLow:
            if lhs.priority.rank != rhs.priority.rank {
                return lhs.priority.rank < rhs.priority.rank
            }
            return lhs.createdAt > rhs.createdAt
        case .dueSoon:
            return Self.dueOrder(lhs, rhs, soonestFirst: true)
        case .dueLate:
            return Self.dueOrder(lhs, rhs, soonestFirst: false)
        }
    }

    private static func dueOrder(_ lhs: TaskItem, _ rhs: TaskItem, soonestFirst: Bool) -> Bool {
        switch (lhs.dueAt, rhs.dueAt) {
        case let (left?, right?):
            if left != right {
                return soonestFirst ? left < right : left > right
            }
            return lhs.createdAt > rhs.createdAt
        case (_?, nil):
            return true
        case (nil, _?):
            return false
        case (nil, nil):
            return lhs.createdAt > rhs.createdAt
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

struct Subtask: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var isDone: Bool

    init(id: UUID = UUID(), title: String, isDone: Bool = false) {
        self.id = id
        self.title = title
        self.isDone = isDone
    }
}

struct TaskItem: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var notes: String
    var priority: TaskPriority
    var isDone: Bool
    var createdAt: Date
    var dueAt: Date?
    var tags: [String]
    var subtasks: [Subtask]

    init(
        id: UUID = UUID(),
        title: String,
        notes: String = "",
        priority: TaskPriority = .medium,
        isDone: Bool = false,
        createdAt: Date = Date(),
        dueAt: Date? = nil,
        tags: [String] = [],
        subtasks: [Subtask] = []
    ) {
        self.id = id
        self.title = title
        self.notes = notes
        self.priority = priority
        self.isDone = isDone
        self.createdAt = createdAt
        self.dueAt = dueAt
        self.tags = TaskTags.normalized(tags)
        self.subtasks = subtasks
    }

    var tagsText: String {
        TaskTags.display(tags)
    }

    var doneSubtaskCount: Int {
        subtasks.filter(\.isDone).count
    }

    var subtaskProgressText: String? {
        guard !subtasks.isEmpty else { return nil }
        return "子任務 \(doneSubtaskCount)/\(subtasks.count)"
    }

    var dueDateText: String? {
        guard let dueAt else { return nil }
        return "到期 " + TaskDateFormat.due.string(from: dueAt)
    }

    var isOverdue: Bool {
        guard let dueAt, !isDone else { return false }
        return dueAt < Date()
    }

    static var defaultDueDate: Date {
        let calendar = Calendar.current
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: Date()) ?? Date().addingTimeInterval(86_400)
        return calendar.date(bySettingHour: 18, minute: 0, second: 0, of: tomorrow) ?? tomorrow
    }

    enum CodingKeys: String, CodingKey {
        case id, title, notes, priority, isDone, createdAt, dueAt, tags, subtasks
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        notes = try container.decode(String.self, forKey: .notes)
        priority = try container.decode(TaskPriority.self, forKey: .priority)
        isDone = try container.decode(Bool.self, forKey: .isDone)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        dueAt = try container.decodeIfPresent(Date.self, forKey: .dueAt)
        tags = TaskTags.normalized(try container.decodeIfPresent([String].self, forKey: .tags) ?? [])
        subtasks = try container.decodeIfPresent([Subtask].self, forKey: .subtasks) ?? []
    }
}

enum TaskTags {
    static func parse(_ text: String) -> [String] {
        let separators = CharacterSet(charactersIn: ",，、")
        return normalized(
            text.components(separatedBy: separators)
        )
    }

    static func normalized(_ tags: [String]) -> [String] {
        var result: [String] = []
        for tag in tags {
            let trimmed = tag.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty && !result.contains(trimmed) {
                result.append(trimmed)
            }
        }
        return result
    }

    static func display(_ tags: [String]) -> String {
        tags.joined(separator: "、")
    }
}

enum TaskDateFormat {
    static let due: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_TW")
        formatter.dateFormat = "M月d日 HH:mm"
        return formatter
    }()
}
