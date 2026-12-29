import Foundation
import Observation

@Observable
final class TaskStore {
    static let storageKey = "taskflow.tasks"
    static let sortKey = "taskflow.sort"
    static let tagFilterKey = "taskflow.tagFilter"

    private(set) var tasks: [TaskItem] = []
    var filter: TaskFilter = .all
    private(set) var sort: TaskSort = .newest
    private(set) var selectedTags: [String] = []

    var availableTags: [String] {
        var seen = Set<String>()
        var result: [String] = []
        for task in tasks {
            for tag in task.tags where seen.insert(tag).inserted {
                result.append(tag)
            }
        }
        return result
    }

    var visibleTasks: [TaskItem] {
        let filtered: [TaskItem]
        switch filter {
        case .all:
            filtered = tasks
        case .active:
            filtered = tasks.filter { !$0.isDone }
        case .done:
            filtered = tasks.filter(\.isDone)
        }

        let tagged: [TaskItem]
        if selectedTags.isEmpty {
            tagged = filtered
        } else {
            tagged = filtered.filter { task in
                task.tags.contains { selectedTags.contains($0) }
            }
        }
        return tagged.sorted(by: sort.areInOrder)
    }

    func setSort(_ sort: TaskSort) {
        self.sort = sort
        UserDefaults.standard.set(sort.rawValue, forKey: Self.sortKey)
    }

    func isTagSelected(_ tag: String) -> Bool {
        selectedTags.contains(tag)
    }

    func toggleTagFilter(_ tag: String) {
        if let index = selectedTags.firstIndex(of: tag) {
            selectedTags.remove(at: index)
        } else {
            selectedTags.append(tag)
        }
        persistTagFilter()
    }

    func clearTagFilter() {
        selectedTags = []
        persistTagFilter()
    }

    var activeCount: Int {
        tasks.filter { !$0.isDone }.count
    }

    var doneCount: Int {
        tasks.filter(\.isDone).count
    }

    func load(seedIfEmpty: Bool) {
        filter = .all
        if let rawSort = UserDefaults.standard.string(forKey: Self.sortKey),
           let savedSort = TaskSort(rawValue: rawSort) {
            sort = savedSort
        } else {
            sort = .newest
        }

        selectedTags = UserDefaults.standard.stringArray(forKey: Self.tagFilterKey) ?? []

        if let data = UserDefaults.standard.data(forKey: Self.storageKey),
           let decoded = try? JSONDecoder().decode([TaskItem].self, from: data) {
            tasks = decoded.sorted { $0.createdAt > $1.createdAt }
        } else {
            tasks = []
        }

        if tasks.isEmpty && seedIfEmpty {
            tasks = Self.sampleTasks
            persist()
        }

        pruneTagFilter()
    }

    func add(title: String, notes: String, priority: TaskPriority, dueAt: Date? = nil, tags: [String] = []) -> TaskItem? {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        let item = TaskItem(
            title: trimmed,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
            priority: priority,
            dueAt: dueAt,
            tags: tags
        )
        tasks.insert(item, at: 0)
        persist()
        return item
    }

    func setDueDate(_ id: UUID, dueAt: Date?) {
        guard let index = tasks.firstIndex(where: { $0.id == id }) else { return }
        tasks[index].dueAt = dueAt
        persist()
    }

    func setTags(_ id: UUID, tags: [String]) {
        guard let index = tasks.firstIndex(where: { $0.id == id }) else { return }
        tasks[index].tags = TaskTags.normalized(tags)
        persist()
        pruneTagFilter()
    }

    @discardableResult
    func apply(_ actions: [GrokTaskAction]) -> String {
        var added = 0
        var updated = 0
        var deleted = 0
        var skipped = 0

        for action in actions {
            switch action.type {
            case "add":
                if add(
                    title: action.title,
                    notes: action.notes,
                    priority: action.taskPriority,
                    dueAt: action.parsedDueAt
                ) != nil {
                    if action.isDone, let created = tasks.first {
                        toggle(created.id)
                    }
                    added += 1
                } else {
                    skipped += 1
                }
            case "update":
                guard let index = indexForAction(action) else {
                    skipped += 1
                    continue
                }
                let title = action.title.trimmingCharacters(in: .whitespacesAndNewlines)
                if !title.isEmpty {
                    tasks[index].title = title
                }
                tasks[index].notes = action.notes.trimmingCharacters(in: .whitespacesAndNewlines)
                tasks[index].priority = action.taskPriority
                tasks[index].isDone = action.isDone
                if action.clearDueAt {
                    tasks[index].dueAt = nil
                } else if let dueAt = action.parsedDueAt {
                    tasks[index].dueAt = dueAt
                }
                updated += 1
            case "delete":
                guard let index = indexForAction(action) else {
                    skipped += 1
                    continue
                }
                tasks.remove(at: index)
                deleted += 1
            default:
                skipped += 1
            }
        }

        persist()
        pruneTagFilter()
        var parts: [String] = []
        if added > 0 { parts.append("新增 \(added) 筆") }
        if updated > 0 { parts.append("修改 \(updated) 筆") }
        if deleted > 0 { parts.append("刪除 \(deleted) 筆") }
        if skipped > 0 { parts.append("略過 \(skipped) 筆") }
        return parts.isEmpty ? "沒有可套用的變更。" : "已套用：" + parts.joined(separator: "、")
    }

    private func indexForAction(_ action: GrokTaskAction) -> Int? {
        if let id = UUID(uuidString: action.taskID),
           let index = tasks.firstIndex(where: { $0.id == id }) {
            return index
        }
        let title = action.title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return nil }
        return tasks.firstIndex { $0.title == title }
    }

    func toggle(_ id: UUID) {
        guard let index = tasks.firstIndex(where: { $0.id == id }) else { return }
        tasks[index].isDone.toggle()
        persist()
    }

    func delete(_ id: UUID) {
        tasks.removeAll { $0.id == id }
        persist()
        pruneTagFilter()
    }

    func task(id: UUID) -> TaskItem? {
        tasks.first { $0.id == id }
    }

    func resetMemory() {
        tasks = []
        filter = .all
        sort = .newest
        selectedTags = []
    }

    private static func sampleDueDate(daysFromNow: Int, hour: Int) -> Date {
        let calendar = Calendar.current
        let day = calendar.date(byAdding: .day, value: daysFromNow, to: Date()) ?? Date()
        return calendar.date(bySettingHour: hour, minute: 0, second: 0, of: day) ?? day
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(data, forKey: Self.storageKey)
        }
    }

    private func persistTagFilter() {
        UserDefaults.standard.set(selectedTags, forKey: Self.tagFilterKey)
    }

    private func pruneTagFilter() {
        let available = Set(availableTags)
        let next = selectedTags.filter { available.contains($0) }
        guard next != selectedTags else { return }
        selectedTags = next
        persistTagFilter()
    }

    private static let sampleTasks: [TaskItem] = [
        TaskItem(
            title: "整理本週待辦",
            notes: "把重要事項排進行事曆",
            priority: .high,
            dueAt: sampleDueDate(daysFromNow: 1, hour: 18),
            tags: ["工作"]
        ),
        TaskItem(
            title: "回覆設計稿意見",
            notes: "確認首頁與任務流程",
            priority: .medium,
            dueAt: sampleDueDate(daysFromNow: 2, hour: 12),
            tags: ["設計"]
        ),
        TaskItem(
            title: "預約牙醫",
            notes: "",
            priority: .low,
            isDone: true,
            dueAt: sampleDueDate(daysFromNow: 3, hour: 10),
            tags: ["生活"]
        )
    ]
}
