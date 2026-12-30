import Foundation

enum ClaudeClientError: LocalizedError {
    case missingAPIKey
    case invalidResponse
    case httpStatus(Int, String)
    case incomplete(String)
    case emptyOutput

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return AIProvider.claude.missingKeyMessage
        case .invalidResponse:
            return "Claude 回傳格式無法解析。"
        case .httpStatus(let status, let message):
            return "Claude API 錯誤（\(status)）：\(message)"
        case .incomplete(let status):
            return "Claude 尚未完成回覆（\(status)）。"
        case .emptyOutput:
            return "Claude 沒有回傳內容。"
        }
    }
}

struct ClaudeClient {
    static let endpoint = URL(string: "https://api.anthropic.com/v1/messages")!
    static let model = "claude-opus-5-6"
    static let apiVersion = "2026-10-21"

    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func completeJSON(
        apiKey: String,
        system: String,
        user: String,
        schema: [String: Any]
    ) async throws -> Data {
        let body: [String: Any] = [
            "model": Self.model,
            "max_tokens": 16384,
            "system": system,
            "messages": [
                ["role": "user", "content": user]
            ],
            "output_config": [
                "format": [
                    "type": "json_schema",
                    "schema": schema
                ]
            ]
        ]

        var request = URLRequest(url: Self.endpoint)
        request.httpMethod = "POST"
        request.timeoutInterval = 180
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue(Self.apiVersion, forHTTPHeaderField: "anthropic-version")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw ClaudeClientError.invalidResponse
        }

        guard (200..<300).contains(http.statusCode) else {
            throw ClaudeClientError.httpStatus(http.statusCode, Self.errorMessage(from: data))
        }

        let text = TaskAssistantJSON.payload(from: try Self.extractText(from: data))
        guard let jsonData = text.data(using: .utf8), !text.isEmpty else {
            throw ClaudeClientError.emptyOutput
        }
        return jsonData
    }

    func assistantReply(apiKey: String, prompt: String, tasks: [TaskItem]) async throws -> GrokAssistantPlan {
        let data = try await completeJSON(
            apiKey: apiKey,
            system: TaskAssistantPrompts.assistantSystem(providerName: "Claude"),
            user: TaskAssistantPrompts.assistantUser(prompt: prompt, tasks: tasks),
            schema: TaskAssistantPrompts.assistantSchema
        )
        return try JSONDecoder().decode(GrokAssistantPlan.self, from: data)
    }

    func breakdown(apiKey: String, task: TaskItem) async throws -> GrokAssistantReply {
        let data = try await completeJSON(
            apiKey: apiKey,
            system: TaskAssistantPrompts.breakdownSystem(providerName: "Claude"),
            user: TaskAssistantPrompts.breakdownUser(task: task),
            schema: TaskAssistantPrompts.breakdownSchema
        )
        return try JSONDecoder().decode(GrokAssistantReply.self, from: data)
    }

    func enrichDraft(apiKey: String, title: String, notes: String) async throws -> GrokSuggestedTask {
        let data = try await completeJSON(
            apiKey: apiKey,
            system: TaskAssistantPrompts.enrichSystem(providerName: "Claude"),
            user: TaskAssistantPrompts.enrichUser(title: title, notes: notes),
            schema: TaskAssistantPrompts.enrichSchema
        )
        return try JSONDecoder().decode(GrokSuggestedTask.self, from: data)
    }

    private static func extractText(from data: Data) throws -> String {
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw ClaudeClientError.invalidResponse
        }

        if let stopReason = json["stop_reason"] as? String, stopReason != "end_turn" {
            throw ClaudeClientError.incomplete(stopReason)
        }

        guard let content = json["content"] as? [[String: Any]] else {
            throw ClaudeClientError.invalidResponse
        }

        var parts: [String] = []
        for block in content where block["type"] as? String == "text" {
            if let text = block["text"] as? String {
                parts.append(text)
            }
        }

        let combined = parts.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !combined.isEmpty else {
            throw ClaudeClientError.emptyOutput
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
