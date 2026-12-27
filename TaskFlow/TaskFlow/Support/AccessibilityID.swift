import Foundation

enum AccessibilityID {
    enum Login {
        static let screen = "login.screen"
        static let title = "login.title"
        static let username = "login.username"
        static let password = "login.password"
        static let submit = "login.submit"
        static let error = "login.error"
        static let hint = "login.hint"
    }

    enum Tasks {
        static let screen = "tasks.screen"
        static let title = "tasks.title"
        static let summary = "tasks.summary"
        static let add = "tasks.add"
        static let settings = "tasks.settings"
        static let empty = "tasks.empty"
        static let list = "tasks.list"
        static let filterAll = "tasks.filter.all"
        static let filterActive = "tasks.filter.active"
        static let filterDone = "tasks.filter.done"

        static func row(_ id: UUID) -> String { "tasks.row.\(id.uuidString)" }
        static func title(_ id: UUID) -> String { "tasks.row.\(id.uuidString).title" }
        static func toggle(_ id: UUID) -> String { "tasks.row.\(id.uuidString).toggle" }
        static func priority(_ id: UUID) -> String { "tasks.row.\(id.uuidString).priority" }
    }

    enum AddTask {
        static let screen = "addTask.screen"
        static let title = "addTask.title"
        static let notes = "addTask.notes"
        static let priority = "addTask.priority"
        static let save = "addTask.save"
        static let cancel = "addTask.cancel"
        static let error = "addTask.error"
    }

    enum Detail {
        static let screen = "detail.screen"
        static let title = "detail.title"
        static let notes = "detail.notes"
        static let status = "detail.status"
        static let toggle = "detail.toggle"
        static let delete = "detail.delete"
        static let confirmDelete = "detail.confirmDelete"
        static let cancelDelete = "detail.cancelDelete"
        static let back = "detail.back"
    }

    enum Settings {
        static let screen = "settings.screen"
        static let username = "settings.username"
        static let taskCount = "settings.taskCount"
        static let logout = "settings.logout"
        static let close = "settings.close"
        static let about = "settings.about"
    }
}
