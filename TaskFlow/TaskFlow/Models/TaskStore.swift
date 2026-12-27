import Foundation
import Observation

@Observable
final class TaskStore {
    static let storageKeyPrefix = "taskflow.tasks."

    private(set) var tasks: [TaskItem] = []
    var filter: TaskFilter = .all

    private var username: String?

    var visibleTasks: [TaskItem] {
        switch filter {
        case .all:
            return tasks
        case .active:
            return tasks.filter { !$0.isDone }
        case .done:
            return tasks.filter(\.isDone)
        }
    }

    var activeCount: Int {
        tasks.filter { !$0.isDone }.count
    }

    var doneCount: Int {
        tasks.filter(\.isDone).count
    }

    func load(for username: String, seedIfEmpty: Bool) {
        self.username = username
        filter = .all

        if let data = UserDefaults.standard.data(forKey: storageKey(for: username)),
           let decoded = try? JSONDecoder().decode([TaskItem].self, from: data) {
            tasks = decoded.sorted { $0.createdAt > $1.createdAt }
        } else {
            tasks = []
        }

        if tasks.isEmpty && seedIfEmpty {
            tasks = Self.sampleTasks
            persist()
        }
    }

    func add(title: String, notes: String, priority: TaskPriority) -> TaskItem? {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        let item = TaskItem(
            title: trimmed,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
            priority: priority
        )
        tasks.insert(item, at: 0)
        persist()
        return item
    }

    func toggle(_ id: UUID) {
        guard let index = tasks.firstIndex(where: { $0.id == id }) else { return }
        tasks[index].isDone.toggle()
        persist()
    }

    func delete(_ id: UUID) {
        tasks.removeAll { $0.id == id }
        persist()
    }

    func task(id: UUID) -> TaskItem? {
        tasks.first { $0.id == id }
    }

    func resetMemory() {
        tasks = []
        filter = .all
        username = nil
    }

    private func persist() {
        guard let username else { return }
        if let data = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(data, forKey: storageKey(for: username))
        }
    }

    private func storageKey(for username: String) -> String {
        Self.storageKeyPrefix + username
    }

    private static let sampleTasks: [TaskItem] = [
        TaskItem(title: "整理本週待辦", notes: "把重要事項排進行事曆", priority: .high),
        TaskItem(title: "回覆設計稿意見", notes: "確認首頁與登入流程", priority: .medium),
        TaskItem(title: "預約牙醫", notes: "", priority: .low, isDone: true)
    ]
}
