import Foundation

enum TaskAssistantPrompts {
    static func assistantSystem(providerName: String) -> String {
        """
        你是 TaskFlow 任務 App 裡的 \(providerName) 助理。請用繁體中文回答。
        你只能回傳符合 schema 的 JSON，欄位是 reply 與 actions。
        根據使用者目前的任務清單提供建議。
        若使用者要求新增、刪除、修改、完成或規劃任務，把每一筆變更放進 actions。
        action.type 只能是 add、update 或 delete。
        update 與 delete 必須使用清單裡的任務 id，並填入該任務目前的 title。
        add 的 id 請用空字串。
        修改時請填完整的新 title、notes、priority、isDone、tags、subtasks。
        tags 是字串陣列，例如 ["工作","重要"]；沒有標籤就用空陣列。
        新增時也要填 tags。若不改標籤，update 請填入該任務目前的標籤。
        subtasks 是陣列，每筆包含 id、title、isDone。
        新增子任務時 id 用空字串。修改既有子任務時使用清單裡的子任務 id。
        沒有子任務就用空陣列。若不改子任務，update 請填入該任務目前的子任務。
        可以新增、改名、勾選完成或拿掉子任務。
        dueAt 使用 ISO8601，例如 2026-12-29T18:00:00+08:00；沒有到期日就用空字串。
        只有使用者明確要清掉到期日時，clearDueAt 才為 true。
        若只是詢問或討論，actions 請回傳空陣列。
        不要捏造清單裡沒有的任務 id，也不要刪除使用者沒要求刪的任務。
        """
    }

    static func breakdownSystem(providerName: String) -> String {
        """
        你是 TaskFlow 任務 App 裡的 \(providerName) 助理。請用繁體中文。
        把一筆任務拆成較小、可執行的步驟，放進 tasks。
        reply 用簡短文字說明拆解結果。
        """
    }

    static func enrichSystem(providerName: String) -> String {
        """
        你是 TaskFlow 任務 App 裡的 \(providerName) 助理。請用繁體中文。
        根據任務名稱補完備註，並判斷優先順序 low、medium 或 high。
        title 請沿用原本任務名稱。
        """
    }

    static func assistantUser(prompt: String, tasks: [TaskItem]) -> String {
        let lines = tasks.map { task in
            let due = task.dueAt.map { GrokDateParser.string(from: $0) } ?? ""
            let tags = task.tags.isEmpty ? "無標籤" : task.tagsText
            let subtasks = task.subtasks.isEmpty
                ? "無子任務"
                : task.subtasks.map { "id=\($0.id.uuidString)｜\($0.isDone ? "已完成" : "未完成")｜\($0.title)" }.joined(separator: "、")
            return "- id=\(task.id.uuidString)｜[\(task.isDone ? "已完成" : "進行中")] \(task.title)｜優先\(task.priority.rawValue)｜dueAt=\(due.isEmpty ? "無" : due)｜標籤=\(tags)｜子任務=\(subtasks)｜\(task.notes.isEmpty ? "無備註" : task.notes)"
        }
        let list = lines.isEmpty ? "（目前沒有任務）" : lines.joined(separator: "\n")
        return """
        目前任務清單：
        \(list)

        使用者說：
        \(prompt)
        """
    }

    static func breakdownUser(task: TaskItem) -> String {
        """
        請拆解這筆任務，並提出可執行的後續步驟。
        標題：\(task.title)
        備註：\(task.notes.isEmpty ? "無" : task.notes)
        優先順序：\(task.priority.title)
        標籤：\(task.tags.isEmpty ? "無" : task.tagsText)
        子任務：\(task.subtasks.isEmpty ? "無" : task.subtasks.map { "\($0.isDone ? "已完成" : "未完成") \($0.title)" }.joined(separator: "、"))
        到期日：\(task.dueDateText ?? "未設定")
        狀態：\(task.isDone ? "已完成" : "進行中")
        """
    }

    static func sortSystem(providerName: String) -> String {
        """
        你是 TaskFlow 任務 App 裡的 \(providerName) 助理。請用繁體中文。
        請依任務的急迫程度、優先順序、到期日、是否逾期、完成狀態、標籤、備註與子任務，排出建議的處理順序。
        未完成且較急的任務排前面，已完成的任務排後面。
        orderedIds 必須包含清單裡每一筆任務的 id，每個 id 只能出現一次，不可新增或省略。
        reply 用一兩句話說明排序理由。
        你只能回傳符合 schema 的 JSON。
        """
    }

    static func sortUser(tasks: [TaskItem]) -> String {
        let lines = tasks.map { task in
            let due = task.dueAt.map { GrokDateParser.string(from: $0) } ?? "無"
            let tags = task.tags.isEmpty ? "無標籤" : task.tagsText
            let subtasks = task.subtasks.isEmpty
                ? "無子任務"
                : task.subtasks.map { "\($0.isDone ? "已完成" : "未完成") \($0.title)" }.joined(separator: "、")
            return "- id=\(task.id.uuidString)｜[\(task.isDone ? "已完成" : "進行中")] \(task.title)｜優先\(task.priority.rawValue)｜dueAt=\(due)｜標籤=\(tags)｜子任務=\(subtasks)｜\(task.notes.isEmpty ? "無備註" : task.notes)"
        }
        let list = lines.isEmpty ? "（目前沒有任務）" : lines.joined(separator: "\n")
        return """
        請排出這些任務的建議順序：
        \(list)
        """
    }

    static func enrichUser(title: String, notes: String) -> String {
        """
        任務名稱：\(title)
        目前備註：\(notes.isEmpty ? "無" : notes)
        """
    }

    static let suggestedTaskSchema: [String: Any] = [
        "type": "object",
        "properties": [
            "title": ["type": "string"],
            "notes": ["type": "string"],
            "priority": ["type": "string", "enum": ["low", "medium", "high"]]
        ],
        "required": ["title", "notes", "priority"],
        "additionalProperties": false
    ]

    static let actionSchema: [String: Any] = [
        "type": "object",
        "properties": [
            "type": ["type": "string", "enum": ["add", "update", "delete"]],
            "id": ["type": "string"],
            "title": ["type": "string"],
            "notes": ["type": "string"],
            "priority": ["type": "string", "enum": ["low", "medium", "high"]],
            "dueAt": ["type": "string"],
            "isDone": ["type": "boolean"],
            "clearDueAt": ["type": "boolean"],
            "tags": [
                "type": "array",
                "items": ["type": "string"]
            ],
            "subtasks": [
                "type": "array",
                "items": [
                    "type": "object",
                    "properties": [
                        "id": ["type": "string"],
                        "title": ["type": "string"],
                        "isDone": ["type": "boolean"]
                    ],
                    "required": ["id", "title", "isDone"],
                    "additionalProperties": false
                ]
            ]
        ],
        "required": ["type", "id", "title", "notes", "priority", "dueAt", "isDone", "clearDueAt", "tags", "subtasks"],
        "additionalProperties": false
    ]

    static let assistantSchema: [String: Any] = [
        "type": "object",
        "properties": [
            "reply": ["type": "string"],
            "actions": [
                "type": "array",
                "items": actionSchema
            ]
        ],
        "required": ["reply", "actions"],
        "additionalProperties": false
    ]

    static let breakdownSchema: [String: Any] = [
        "type": "object",
        "properties": [
            "reply": ["type": "string"],
            "tasks": [
                "type": "array",
                "items": suggestedTaskSchema
            ]
        ],
        "required": ["reply", "tasks"],
        "additionalProperties": false
    ]

    static let enrichSchema: [String: Any] = suggestedTaskSchema

    static let sortSchema: [String: Any] = [
        "type": "object",
        "properties": [
            "reply": ["type": "string"],
            "orderedIds": [
                "type": "array",
                "items": ["type": "string"]
            ]
        ],
        "required": ["reply", "orderedIds"],
        "additionalProperties": false
    ]
}

struct TaskSortPlan: Decodable {
    var reply: String
    var orderedIds: [String]
}

enum TaskAssistantJSON {
    static func payload(from text: String) -> String {
        var trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.hasPrefix("```") else { return trimmed }

        if let firstNewline = trimmed.firstIndex(of: "\n") {
            trimmed = String(trimmed[trimmed.index(after: firstNewline)...])
        }
        if trimmed.hasSuffix("```") {
            trimmed = String(trimmed.dropLast(3))
        }
        return trimmed.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

struct TaskAssistantClient {
    private let grok = GrokClient()
    private let gemini = GeminiClient()
    private let openai = OpenAIClient()
    private let claude = ClaudeClient()

    func assistantReply(
        provider: AIProvider,
        apiKey: String,
        prompt: String,
        tasks: [TaskItem]
    ) async throws -> GrokAssistantPlan {
        switch provider {
        case .grok:
            return try await grok.assistantReply(apiKey: apiKey, prompt: prompt, tasks: tasks)
        case .gemini:
            return try await gemini.assistantReply(apiKey: apiKey, prompt: prompt, tasks: tasks)
        case .openai:
            return try await openai.assistantReply(apiKey: apiKey, prompt: prompt, tasks: tasks)
        case .claude:
            return try await claude.assistantReply(apiKey: apiKey, prompt: prompt, tasks: tasks)
        }
    }

    func breakdown(provider: AIProvider, apiKey: String, task: TaskItem) async throws -> GrokAssistantReply {
        switch provider {
        case .grok:
            return try await grok.breakdown(apiKey: apiKey, task: task)
        case .gemini:
            return try await gemini.breakdown(apiKey: apiKey, task: task)
        case .openai:
            return try await openai.breakdown(apiKey: apiKey, task: task)
        case .claude:
            return try await claude.breakdown(apiKey: apiKey, task: task)
        }
    }

    func sortTasks(provider: AIProvider, apiKey: String, tasks: [TaskItem]) async throws -> TaskSortPlan {
        let system = TaskAssistantPrompts.sortSystem(providerName: provider.title)
        let user = TaskAssistantPrompts.sortUser(tasks: tasks)
        let data: Data
        switch provider {
        case .grok:
            data = try await grok.completeJSON(
                apiKey: apiKey,
                system: system,
                user: user,
                schemaName: "taskflow_sort",
                schema: TaskAssistantPrompts.sortSchema
            )
        case .gemini:
            data = try await gemini.completeJSON(
                apiKey: apiKey,
                system: system,
                user: user,
                schema: TaskAssistantPrompts.sortSchema
            )
        case .openai:
            data = try await openai.completeJSON(
                apiKey: apiKey,
                system: system,
                user: user,
                schemaName: "taskflow_sort",
                schema: TaskAssistantPrompts.sortSchema
            )
        case .claude:
            data = try await claude.completeJSON(
                apiKey: apiKey,
                system: system,
                user: user,
                schema: TaskAssistantPrompts.sortSchema
            )
        }
        return try JSONDecoder().decode(TaskSortPlan.self, from: data)
    }

    func enrichDraft(
        provider: AIProvider,
        apiKey: String,
        title: String,
        notes: String
    ) async throws -> GrokSuggestedTask {
        switch provider {
        case .grok:
            return try await grok.enrichDraft(apiKey: apiKey, title: title, notes: notes)
        case .gemini:
            return try await gemini.enrichDraft(apiKey: apiKey, title: title, notes: notes)
        case .openai:
            return try await openai.enrichDraft(apiKey: apiKey, title: title, notes: notes)
        case .claude:
            return try await claude.enrichDraft(apiKey: apiKey, title: title, notes: notes)
        }
    }
}
