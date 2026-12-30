import Foundation

enum OpenAIClientError: LocalizedError {
    case missingAPIKey
    case invalidResponse
    case httpStatus(Int, String)
    case incomplete(String)
    case emptyOutput

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return AIProvider.openai.missingKeyMessage
        case .invalidResponse:
            return "OpenAI 回傳格式無法解析。"
        case .httpStatus(let status, let message):
            return "OpenAI API 錯誤（\(status)）：\(message)"
        case .incomplete(let status):
            return "OpenAI 尚未完成回覆（\(status)）。"
        case .emptyOutput:
            return "OpenAI 沒有回傳內容。"
        }
    }
}

struct OpenAIClient {
    static let endpoint = URL(string: "https://api.openai.com/v1/responses")!
    static let model = "gpt-6.3-astra"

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

        var request = URLRequest(url: Self.endpoint)
        request.httpMethod = "POST"
        request.timeoutInterval = 180
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw OpenAIClientError.invalidResponse
        }

        guard (200..<300).contains(http.statusCode) else {
            throw OpenAIClientError.httpStatus(http.statusCode, Self.errorMessage(from: data))
        }

        let text = TaskAssistantJSON.payload(from: try Self.extractText(from: data))
        guard let jsonData = text.data(using: .utf8), !text.isEmpty else {
            throw OpenAIClientError.emptyOutput
        }
        return jsonData
    }

    func assistantReply(apiKey: String, prompt: String, tasks: [TaskItem]) async throws -> GrokAssistantPlan {
        let data = try await completeJSON(
            apiKey: apiKey,
            system: TaskAssistantPrompts.assistantSystem(providerName: "OpenAI"),
            user: TaskAssistantPrompts.assistantUser(prompt: prompt, tasks: tasks),
            schemaName: "taskflow_assistant",
            schema: TaskAssistantPrompts.assistantSchema
        )
        return try JSONDecoder().decode(GrokAssistantPlan.self, from: data)
    }

    func breakdown(apiKey: String, task: TaskItem) async throws -> GrokAssistantReply {
        let data = try await completeJSON(
            apiKey: apiKey,
            system: TaskAssistantPrompts.breakdownSystem(providerName: "OpenAI"),
            user: TaskAssistantPrompts.breakdownUser(task: task),
            schemaName: "taskflow_breakdown",
            schema: TaskAssistantPrompts.breakdownSchema
        )
        return try JSONDecoder().decode(GrokAssistantReply.self, from: data)
    }

    func enrichDraft(apiKey: String, title: String, notes: String) async throws -> GrokSuggestedTask {
        let data = try await completeJSON(
            apiKey: apiKey,
            system: TaskAssistantPrompts.enrichSystem(providerName: "OpenAI"),
            user: TaskAssistantPrompts.enrichUser(title: title, notes: notes),
            schemaName: "taskflow_enrich",
            schema: TaskAssistantPrompts.enrichSchema
        )
        return try JSONDecoder().decode(GrokSuggestedTask.self, from: data)
    }

    private static func extractText(from data: Data) throws -> String {
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw OpenAIClientError.invalidResponse
        }

        if let status = json["status"] as? String, status != "completed" {
            throw OpenAIClientError.incomplete(status)
        }

        if let outputText = json["output_text"] as? String,
           !outputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return outputText
        }

        guard let output = json["output"] as? [[String: Any]] else {
            throw OpenAIClientError.invalidResponse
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
            throw OpenAIClientError.emptyOutput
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
