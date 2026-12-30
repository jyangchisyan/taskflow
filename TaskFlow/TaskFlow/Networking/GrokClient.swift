import Foundation

struct GrokSuggestedTask: Codable, Equatable, Identifiable {
    var id: String { title + notes + priority }
    var title: String
    var notes: String
    var priority: String

    var taskPriority: TaskPriority {
        TaskPriority(rawValue: priority) ?? .medium
    }
}

struct GrokAssistantReply: Codable, Equatable {
    var reply: String
    var tasks: [GrokSuggestedTask]
}

struct GrokTaskSubtask: Codable, Equatable {
    var id: String
    var title: String
    var isDone: Bool

    init(id: String = "", title: String, isDone: Bool = false) {
        self.id = id
        self.title = title
        self.isDone = isDone
    }
}

struct GrokTaskAction: Codable, Equatable, Identifiable {
    var id: String {
        let subtaskText = subtasks.map { "\($0.id):\($0.title):\($0.isDone)" }.joined(separator: ",")
        return [type, taskID, title, notes, priority, dueAt, String(isDone), String(clearDueAt), TaskTags.display(tags), subtaskText].joined(separator: "|")
    }

    var type: String
    var taskID: String
    var title: String
    var notes: String
    var priority: String
    var dueAt: String
    var isDone: Bool
    var clearDueAt: Bool
    var tags: [String]
    var subtasks: [GrokTaskSubtask]

    enum CodingKeys: String, CodingKey {
        case type
        case taskID = "id"
        case title
        case notes
        case priority
        case dueAt
        case isDone
        case clearDueAt
        case tags
        case subtasks
    }

    init(
        type: String,
        taskID: String,
        title: String,
        notes: String,
        priority: String,
        dueAt: String,
        isDone: Bool,
        clearDueAt: Bool,
        tags: [String] = [],
        subtasks: [GrokTaskSubtask] = []
    ) {
        self.type = type
        self.taskID = taskID
        self.title = title
        self.notes = notes
        self.priority = priority
        self.dueAt = dueAt
        self.isDone = isDone
        self.clearDueAt = clearDueAt
        self.tags = TaskTags.normalized(tags)
        self.subtasks = subtasks
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        type = try container.decode(String.self, forKey: .type)
        taskID = try container.decode(String.self, forKey: .taskID)
        title = try container.decode(String.self, forKey: .title)
        notes = try container.decode(String.self, forKey: .notes)
        priority = try container.decode(String.self, forKey: .priority)
        dueAt = try container.decode(String.self, forKey: .dueAt)
        isDone = try container.decode(Bool.self, forKey: .isDone)
        clearDueAt = try container.decode(Bool.self, forKey: .clearDueAt)
        tags = TaskTags.normalized(try container.decodeIfPresent([String].self, forKey: .tags) ?? [])
        subtasks = try container.decodeIfPresent([GrokTaskSubtask].self, forKey: .subtasks) ?? []
    }

    var taskPriority: TaskPriority {
        TaskPriority(rawValue: priority) ?? .medium
    }

    var parsedDueAt: Date? {
        GrokDateParser.parse(dueAt)
    }

    var summary: String {
        switch type {
        case "add":
            return "新增：\(title)"
        case "update":
            return "修改：\(title.isEmpty ? taskID : title)"
        case "delete":
            return "刪除：\(title.isEmpty ? taskID : title)"
        default:
            return "略過：\(type)"
        }
    }
}

struct GrokAssistantPlan: Codable, Equatable {
    var reply: String
    var actions: [GrokTaskAction]
}

enum GrokDateParser {
    static func parse(_ value: String) -> Date? {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = iso.date(from: trimmed) {
            return date
        }
        iso.formatOptions = [.withInternetDateTime]
        if let date = iso.date(from: trimmed) {
            return date
        }

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = .current
        for format in ["yyyy-MM-dd HH:mm", "yyyy-MM-dd'T'HH:mm:ss", "yyyy-MM-dd"] {
            formatter.dateFormat = format
            if let date = formatter.date(from: trimmed) {
                return date
            }
        }
        return nil
    }

    static func string(from date: Date) -> String {
        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withInternetDateTime]
        iso.timeZone = .current
        return iso.string(from: date)
    }
}

enum GrokClientError: LocalizedError {
    case missingAPIKey
    case invalidResponse
    case httpStatus(Int, String)
    case emptyOutput

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "請先在設定頁貼上 XAI_API_KEY。"
        case .invalidResponse:
            return "Grok 回傳格式無法解析。"
        case .httpStatus(let status, let message):
            return "Grok API 錯誤（\(status)）：\(message)"
        case .emptyOutput:
            return "Grok 沒有回傳內容。"
        }
    }
}

struct GrokClient {
    static let baseURL = URL(string: "https://api.grok.com/v1")!
    static let model = "grok-4.7"

    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func completeJSON(
        apiKey: String,
        system: String,
        user: String,
        schemaName: String,
        schema: [String: Any]
    ) async throws -> Data {
        let body: [String: Any] = [
            "model": Self.model,
            "store": false,
            "input": [
                ["role": "system", "content": system],
                ["role": "user", "content": user]
            ],
            "text": [
                "format": [
                    "type": "json_schema",
                    "name": schemaName,
                    "schema": schema,
                    "strict": true
                ]
            ]
        ]

        var request = URLRequest(url: Self.baseURL.appending(path: "responses"))
        request.httpMethod = "POST"
        request.timeoutInterval = 180
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw GrokClientError.invalidResponse
        }

        guard (200..<300).contains(http.statusCode) else {
            throw GrokClientError.httpStatus(http.statusCode, Self.errorMessage(from: data))
        }

        let text = try Self.extractText(from: data)
        guard let jsonData = text.data(using: .utf8) else {
            throw GrokClientError.emptyOutput
        }
        return jsonData
    }

    func assistantReply(apiKey: String, prompt: String, tasks: [TaskItem]) async throws -> GrokAssistantPlan {
        let data = try await completeJSON(
            apiKey: apiKey,
            system: TaskAssistantPrompts.assistantSystem(providerName: "Grok"),
            user: TaskAssistantPrompts.assistantUser(prompt: prompt, tasks: tasks),
            schemaName: "taskflow_assistant",
            schema: TaskAssistantPrompts.assistantSchema
        )
        return try JSONDecoder().decode(GrokAssistantPlan.self, from: data)
    }

    func breakdown(apiKey: String, task: TaskItem) async throws -> GrokAssistantReply {
        let data = try await completeJSON(
            apiKey: apiKey,
            system: TaskAssistantPrompts.breakdownSystem(providerName: "Grok"),
            user: TaskAssistantPrompts.breakdownUser(task: task),
            schemaName: "taskflow_breakdown",
            schema: TaskAssistantPrompts.breakdownSchema
        )
        return try JSONDecoder().decode(GrokAssistantReply.self, from: data)
    }

    func enrichDraft(apiKey: String, title: String, notes: String) async throws -> GrokSuggestedTask {
        let data = try await completeJSON(
            apiKey: apiKey,
            system: TaskAssistantPrompts.enrichSystem(providerName: "Grok"),
            user: TaskAssistantPrompts.enrichUser(title: title, notes: notes),
            schemaName: "taskflow_enrich",
            schema: TaskAssistantPrompts.enrichSchema
        )
        return try JSONDecoder().decode(GrokSuggestedTask.self, from: data)
    }

    private static func extractText(from data: Data) throws -> String {
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw GrokClientError.invalidResponse
        }

        if let outputText = json["output_text"] as? String,
           !outputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return outputText
        }

        guard let output = json["output"] as? [[String: Any]] else {
            throw GrokClientError.invalidResponse
        }

        var parts: [String] = []
        for item in output {
            guard item["type"] as? String == "message",
                  let content = item["content"] as? [[String: Any]] else {
                continue
            }
            for block in content where block["type"] as? String == "output_text" {
                if let text = block["text"] as? String {
                    parts.append(text)
                }
            }
        }

        let combined = parts.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !combined.isEmpty else {
            throw GrokClientError.emptyOutput
        }
        return combined
    }

    private static func errorMessage(from data: Data) -> String {
        if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            if let error = json["error"] as? [String: Any],
               let message = error["message"] as? String,
               !message.isEmpty {
                return message
            }
            if let message = json["error"] as? String, !message.isEmpty {
                return message
            }
        }
        return String(data: data, encoding: .utf8) ?? "未知錯誤"
    }
}
