import SwiftUI

struct GrokAssistantView: View {
    @Environment(TaskStore.self) private var taskStore
    @Environment(APIKeyStore.self) private var apiKeyStore
    @Environment(AIProviderStore.self) private var providerStore
    @Environment(\.dismiss) private var dismiss

    @State private var prompt = ""
    @State private var reply = ""
    @State private var pendingActions: [GrokTaskAction] = []
    @State private var applyResult = ""
    @State private var errorMessage = ""
    @State private var isLoading = false

    private let client = TaskAssistantClient()

    private var provider: AIProvider { providerStore.provider }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                content
                composer
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("\(provider.title) 助理")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("關閉") { dismiss() }
                        .accessibilityIdentifier(AccessibilityID.Grok.close)
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier(AccessibilityID.Grok.screen)
        }
    }

    @ViewBuilder
    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if !apiKeyStore.hasKey(for: provider) {
                    missingKeyCard
                }

                if LaunchConfiguration.isUITesting {
                    Text("UI 測試模式不會呼叫 \(provider.title) API。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier(AccessibilityID.Grok.testingHint)
                }

                if reply.isEmpty && pendingActions.isEmpty && errorMessage.isEmpty && !isLoading {
                    suggestionChips
                }

                if isLoading {
                    ProgressView("\(provider.title) 思考中…")
                        .frame(maxWidth: .infinity)
                        .padding(.top, 24)
                        .accessibilityIdentifier(AccessibilityID.Grok.loading)
                }

                if !errorMessage.isEmpty {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                        .accessibilityIdentifier(AccessibilityID.Grok.error)
                }

                if !reply.isEmpty {
                    Text(reply)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .accessibilityIdentifier(AccessibilityID.Grok.reply)
                }

                if !pendingActions.isEmpty {
                    actionList
                }

                if !applyResult.isEmpty {
                    Text(applyResult)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier(AccessibilityID.Grok.applyResult)
                }
            }
            .padding(20)
        }
    }

    private var missingKeyCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("尚未設定 API 金鑰")
                .font(.headline)
            Text("到設定頁貼上 \(provider.keyName) 後，就能讓 \(provider.title) 讀取任務並提出建議。")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityIdentifier(AccessibilityID.Grok.missingKey)
    }

    private var suggestionChips: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("可以這樣問")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)

            ForEach(Self.suggestions, id: \.self) { suggestion in
                Button(suggestion) {
                    prompt = suggestion
                    Task { await send() }
                }
                .buttonStyle(.bordered)
            }
        }
        .accessibilityIdentifier(AccessibilityID.Grok.suggestions)
    }

    private var actionList: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("JSON 任務變更")
                    .font(.headline)
                Spacer()
                Button("套用變更") {
                    applyPendingActions()
                }
                .accessibilityIdentifier(AccessibilityID.Grok.applyActions)
            }

            ForEach(pendingActions) { action in
                VStack(alignment: .leading, spacing: 6) {
                    Text(action.summary)
                        .font(.headline)
                    if !action.notes.isEmpty {
                        Text(action.notes)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Text(actionDetail(action))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(AccessibilityID.Grok.actions)
    }

    private func actionDetail(_ action: GrokTaskAction) -> String {
        var parts = ["優先 \(action.taskPriority.title)"]
        if action.isDone {
            parts.append("已完成")
        }
        if action.clearDueAt {
            parts.append("清除到期日")
        } else if let dueAt = action.parsedDueAt {
            parts.append("到期 " + TaskDateFormat.due.string(from: dueAt))
        }
        if !action.tags.isEmpty {
            parts.append("標籤 " + TaskTags.display(action.tags))
        }
        if !action.subtasks.isEmpty {
            let done = action.subtasks.filter(\.isDone).count
            parts.append("子任務 \(done)/\(action.subtasks.count)")
        }
        return parts.joined(separator: " · ")
    }

    private var composer: some View {
        HStack(alignment: .bottom, spacing: 10) {
            TextField("問 \(provider.title)，或請它幫你規劃任務", text: $prompt, axis: .vertical)
                .lineLimit(1...4)
                .textFieldStyle(.roundedBorder)
                .accessibilityIdentifier(AccessibilityID.Grok.prompt)
                .accessibilityLabel("\(provider.title) 提問")

            Button("送出") {
                Task { await send() }
            }
            .buttonStyle(.borderedProminent)
            .disabled(isLoading || prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .accessibilityIdentifier(AccessibilityID.Grok.send)
            .accessibilityLabel("送出")
        }
        .padding(16)
        .background(.bar)
        .accessibilityElement(children: .contain)
    }

    private func send() async {
        let trimmed = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        errorMessage = ""
        reply = ""
        pendingActions = []
        applyResult = ""

        if LaunchConfiguration.isUITesting {
            if trimmed.contains("更新任務列表") {
                reply = "UI 測試模式已依 JSON 準備任務變更。"
                pendingActions = Self.uiTestingActions(for: taskStore.tasks, provider: provider)
            } else {
                reply = provider.uiTestingSkipReply
            }
            return
        }

        guard let apiKey = apiKeyStore.resolvedKey(for: provider) else {
            errorMessage = provider.missingKeyMessage
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            let result = try await client.assistantReply(
                provider: provider,
                apiKey: apiKey,
                prompt: trimmed,
                tasks: taskStore.tasks
            )
            reply = result.reply
            pendingActions = result.actions
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func applyPendingActions() {
        applyResult = taskStore.apply(pendingActions)
        pendingActions = []
    }

    private static func uiTestingActions(for tasks: [TaskItem], provider: AIProvider) -> [GrokTaskAction] {
        var actions = [
            GrokTaskAction(
                type: "add",
                taskID: "",
                title: "UI測試新增任務",
                notes: "由 JSON 新增",
                priority: "medium",
                dueAt: "",
                isDone: false,
                clearDueAt: false,
                tags: ["UI測試"],
                subtasks: [
                    GrokTaskSubtask(title: "UI測試子任務")
                ]
            )
        ]

        if let task = tasks.first(where: { $0.title == "待修改任務" }) {
            actions.append(
                GrokTaskAction(
                    type: "update",
                    taskID: task.id.uuidString,
                    title: task.title,
                    notes: "已由 \(provider.title) 修改",
                    priority: task.priority.rawValue,
                    dueAt: "",
                    isDone: true,
                    clearDueAt: false,
                    tags: ["已修改"],
                    subtasks: [
                        GrokTaskSubtask(title: "已修改子任務", isDone: true)
                    ]
                )
            )
        }

        if let task = tasks.first(where: { $0.title == "待刪除任務" }) {
            actions.append(
                GrokTaskAction(
                    type: "delete",
                    taskID: task.id.uuidString,
                    title: task.title,
                    notes: "",
                    priority: task.priority.rawValue,
                    dueAt: "",
                    isDone: task.isDone,
                    clearDueAt: false,
                    tags: task.tags,
                    subtasks: task.subtasks.map {
                        GrokTaskSubtask(id: $0.id.uuidString, title: $0.title, isDone: $0.isDone)
                    }
                )
            )
        }

        return actions
    }

    private static let suggestions = [
        "幫我排出今天先做哪幾件事",
        "根據目前任務，建議下一步",
        "把已完成的任務刪掉，並新增一筆明天要做的事"
    ]
}

#Preview {
    GrokAssistantView()
        .environment(TaskStore())
        .environment(APIKeyStore())
        .environment(AIProviderStore())
}
