import Foundation

enum GeminiClientError: LocalizedError {
    case missingAPIKey
    case invalidResponse
    case httpStatus(Int, String)
    case incomplete(String)
    case emptyOutput

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return AIProvider.gemini.missingKeyMessage
        case .invalidResponse:
            return "Gemini 回傳格式無法解析。"
        case .httpStatus(let status, let message):
            return "Gemini API 錯誤（\(status)）：\(message)"
        case .incomplete(let status):
            return "Gemini 尚未完成回覆（\(status)）。"
        case .emptyOutput:
            return "Gemini 沒有回傳內容。"
        }
    }
}

struct GeminiClient {
    static let endpoint = URL(string: "https://generativelanguage.googleapis.com/v1beta/interactions")!
    static let model = "gemini-helium"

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
            "input": user,
            "system_instruction": system,
            "store": false,
            "response_format": [
                "type": "text",
                "mime_type": "application/json",
                "schema": schema
            ]
        ]

        var request = URLRequest(url: Self.endpoint)
        request.httpMethod = "POST"
        request.timeoutInterval = 180
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-goog-api-key")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw GeminiClientError.invalidResponse
        }

        guard (200..<300).contains(http.statusCode) else {
            throw GeminiClientError.httpStatus(http.statusCode, Self.errorMessage(from: data))
        }

        let text = TaskAssistantJSON.payload(from: try Self.extractText(from: data))
        guard let jsonData = text.data(using: .utf8), !text.isEmpty else {
            throw GeminiClientError.emptyOutput
        }
        return jsonData
    }

    func assistantReply(apiKey: String, prompt: String, tasks: [TaskItem]) async throws -> GrokAssistantPlan {
        let data = try await completeJSON(
            apiKey: apiKey,
            system: TaskAssistantPrompts.assistantSystem(providerName: "Gemini"),
            user: TaskAssistantPrompts.assistantUser(prompt: prompt, tasks: tasks),
            schema: TaskAssistantPrompts.assistantSchema
        )
        return try JSONDecoder().decode(GrokAssistantPlan.self, from: data)
    }

    func breakdown(apiKey: String, task: TaskItem) async throws -> GrokAssistantReply {
        let data = try await completeJSON(
            apiKey: apiKey,
            system: TaskAssistantPrompts.breakdownSystem(providerName: "Gemini"),
            user: TaskAssistantPrompts.breakdownUser(task: task),
            schema: TaskAssistantPrompts.breakdownSchema
        )
        return try JSONDecoder().decode(GrokAssistantReply.self, from: data)
    }

    func enrichDraft(apiKey: String, title: String, notes: String) async throws -> GrokSuggestedTask {
        let data = try await completeJSON(
            apiKey: apiKey,
            system: TaskAssistantPrompts.enrichSystem(providerName: "Gemini"),
            user: TaskAssistantPrompts.enrichUser(title: title, notes: notes),
            schema: TaskAssistantPrompts.enrichSchema
        )
        return try JSONDecoder().decode(GrokSuggestedTask.self, from: data)
    }

    private static func extractText(from data: Data) throws -> String {
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw GeminiClientError.invalidResponse
        }

        if let status = json["status"] as? String, status != "completed" {
            throw GeminiClientError.incomplete(status)
        }

        if let outputText = json["output_text"] as? String,
           !outputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return outputText
        }

        guard let steps = json["steps"] as? [[String: Any]] else {
            throw GeminiClientError.invalidResponse
        }

        var parts: [String] = []
        for step in steps where step["type"] as? String == "model_output" {
            guard let content = step["content"] as? [[String: Any]] else { continue }
            for block in content where block["type"] as? String == "text" {
                if let text = block["text"] as? String {
                    parts.append(text)
                }
            }
        }

        let combined = parts.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !combined.isEmpty else {
            throw GeminiClientError.emptyOutput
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
