import Foundation

enum AccessibilityID {
    enum Tasks {
        static let screen = "tasks.screen"
        static let title = "tasks.title"
        static let summary = "tasks.summary"
        static let add = "tasks.add"
        static let grok = "tasks.grok"
        static let settings = "tasks.settings"
        static let empty = "tasks.empty"
        static let list = "tasks.list"
        static let filterAll = "tasks.filter.all"
        static let filterActive = "tasks.filter.active"
        static let filterDone = "tasks.filter.done"
        static let sort = "tasks.sort"
        static let reorderDone = "tasks.reorderDone"
        static let reorder = "tasks.reorder"
        static let autoSortStatus = "tasks.autoSortStatus"
        static let autoSortError = "tasks.autoSortError"
        static let tagFilter = "tasks.tagFilter"
        static let tagFilterClear = "tasks.tagFilter.clear"
        static let tagFilterEmpty = "tasks.tagFilter.empty"

        static func tagFilterOption(_ tag: String) -> String { "tasks.tagFilter.\(tag)" }

        static func row(_ id: UUID) -> String { "tasks.row.\(id.uuidString)" }
        static func title(_ id: UUID) -> String { "tasks.row.\(id.uuidString).title" }
        static func toggle(_ id: UUID) -> String { "tasks.row.\(id.uuidString).toggle" }
        static func priority(_ id: UUID) -> String { "tasks.row.\(id.uuidString).priority" }
        static func dueDate(_ id: UUID) -> String { "tasks.row.\(id.uuidString).dueDate" }
        static func delete(_ id: UUID) -> String { "tasks.row.\(id.uuidString).delete" }
        static func swipeToggle(_ id: UUID) -> String { "tasks.row.\(id.uuidString).swipeToggle" }
        static func tags(_ id: UUID) -> String { "tasks.row.\(id.uuidString).tags" }
        static func subtasks(_ id: UUID) -> String { "tasks.row.\(id.uuidString).subtasks" }
    }

    enum AddTask {
        static let screen = "addTask.screen"
        static let title = "addTask.title"
        static let notes = "addTask.notes"
        static let tags = "addTask.tags"
        static let priority = "addTask.priority"
        static let save = "addTask.save"
        static let cancel = "addTask.cancel"
        static let error = "addTask.error"
        static let grok = "addTask.grok"
        static let hasDueDate = "addTask.hasDueDate"
        static let dueDate = "addTask.dueDate"
        static let dueDateLabel = "addTask.dueDateLabel"
    }

    enum Detail {
        static let screen = "detail.screen"
        static let title = "detail.title"
        static let notes = "detail.notes"
        static let tags = "detail.tags"
        static let status = "detail.status"
        static let toggle = "detail.toggle"
        static let delete = "detail.delete"
        static let confirmDelete = "detail.confirmDelete"
        static let cancelDelete = "detail.cancelDelete"
        static let back = "detail.back"
        static let grok = "detail.grok"
        static let grokReply = "detail.grokReply"
        static let grokAdd = "detail.grokAdd"
        static let hasDueDate = "detail.hasDueDate"
        static let dueDate = "detail.dueDate"
        static let dueDatePicker = "detail.dueDatePicker"
        static let subtasks = "detail.subtasks"
        static let subtaskTitle = "detail.subtaskTitle"
        static let addSubtask = "detail.addSubtask"
        static let subtaskError = "detail.subtaskError"
        static let subtaskProgress = "detail.subtaskProgress"
        static let reorderSubtasks = "detail.reorderSubtasks"
        static let keyboardDone = "detail.keyboardDone"

        static func subtaskTitle(_ id: UUID) -> String { "detail.subtask.\(id.uuidString).title" }
        static func subtaskToggle(_ id: UUID) -> String { "detail.subtask.\(id.uuidString).toggle" }
        static func subtaskDelete(_ id: UUID) -> String { "detail.subtask.\(id.uuidString).delete" }
    }

    enum Settings {
        static let screen = "settings.screen"
        static let taskCount = "settings.taskCount"
        static let close = "settings.close"
        static let about = "settings.about"
        static let apiKey = "settings.apiKey"
        static let saveKey = "settings.saveKey"
        static let clearKey = "settings.clearKey"
        static let keyStatus = "settings.keyStatus"
        static let exportMarkdown = "settings.exportMarkdown"
        static let providerGrok = "settings.provider.grok"
        static let providerGemini = "settings.provider.gemini"
        static let providerOpenAI = "settings.provider.openai"
        static let providerClaude = "settings.provider.claude"
        static let geminiKeyStatus = "settings.geminiKeyStatus"
        static let geminiApiKey = "settings.geminiApiKey"
        static let saveGeminiKey = "settings.saveGeminiKey"
        static let clearGeminiKey = "settings.clearGeminiKey"
        static let openAIKeyStatus = "settings.openAIKeyStatus"
        static let openAIApiKey = "settings.openAIApiKey"
        static let saveOpenAIKey = "settings.saveOpenAIKey"
        static let clearOpenAIKey = "settings.clearOpenAIKey"
        static let claudeKeyStatus = "settings.claudeKeyStatus"
        static let claudeApiKey = "settings.claudeApiKey"
        static let saveClaudeKey = "settings.saveClaudeKey"
        static let clearClaudeKey = "settings.clearClaudeKey"
    }

    enum Export {
        static let screen = "export.screen"
        static let preview = "export.preview"
        static let copy = "export.copy"
        static let share = "export.share"
        static let close = "export.close"
        static let copied = "export.copied"
    }

    enum Grok {
        static let screen = "grok.screen"
        static let close = "grok.close"
        static let prompt = "grok.prompt"
        static let send = "grok.send"
        static let reply = "grok.reply"
        static let error = "grok.error"
        static let loading = "grok.loading"
        static let missingKey = "grok.missingKey"
        static let suggestions = "grok.suggestions"
        static let suggestionsList = "grok.suggestionsList"
        static let addAll = "grok.addAll"
        static let actions = "grok.actions"
        static let applyActions = "grok.applyActions"
        static let applyResult = "grok.applyResult"
        static let testingHint = "grok.testingHint"
    }
}
