import SwiftUI

struct AddTaskView: View {
    @Environment(TaskStore.self) private var taskStore
    @Environment(APIKeyStore.self) private var apiKeyStore
    @Environment(AIProviderStore.self) private var providerStore
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var notes = ""
    @State private var tagsText = ""
    @State private var priority: TaskPriority = .medium
    @State private var hasDueDate = false
    @State private var dueAt = TaskItem.defaultDueDate
    @State private var errorMessage = ""
    @State private var isAskingGrok = false

    private let client = TaskAssistantClient()

    private var provider: AIProvider { providerStore.provider }

    var body: some View {
        NavigationStack {
            Form {
                Section("內容") {
                    TextField("任務名稱", text: $title)
                        .accessibilityIdentifier(AccessibilityID.AddTask.title)

                    TextField("備註（選填）", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                        .accessibilityIdentifier(AccessibilityID.AddTask.notes)

                    TextField("標籤（選填，用頓號或逗號分隔）", text: $tagsText)
                        .accessibilityIdentifier(AccessibilityID.AddTask.tags)
                }

                Section("優先順序") {
                    Picker("優先順序", selection: $priority) {
                        ForEach(TaskPriority.allCases) { item in
                            Text(item.title).tag(item)
                        }
                    }
                    .pickerStyle(.segmented)
                    .accessibilityIdentifier(AccessibilityID.AddTask.priority)
                }

                Section("到期日") {
                    Toggle("設定到期日", isOn: $hasDueDate)
                        .accessibilityIdentifier(AccessibilityID.AddTask.hasDueDate)

                    if hasDueDate {
                        DatePicker(
                            "到期日",
                            selection: $dueAt,
                            displayedComponents: [.date, .hourAndMinute]
                        )
                        .environment(\.locale, Locale(identifier: "zh_TW"))
                        .accessibilityIdentifier(AccessibilityID.AddTask.dueDate)

                        Text("到期 " + TaskDateFormat.due.string(from: dueAt))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .accessibilityIdentifier(AccessibilityID.AddTask.dueDateLabel)
                    }
                }

                Section {
                    Button {
                        Task { await enrichWithGrok() }
                    } label: {
                        if isAskingGrok {
                            ProgressView()
                        } else {
                            Text("用 \(provider.title) 補完備註")
                        }
                    }
                    .disabled(isAskingGrok || title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .accessibilityIdentifier(AccessibilityID.AddTask.grok)
                }

                if !errorMessage.isEmpty {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                            .accessibilityIdentifier(AccessibilityID.AddTask.error)
                    }
                }
            }
            .navigationTitle("新增任務")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                        .accessibilityIdentifier(AccessibilityID.AddTask.cancel)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("儲存", action: save)
                        .accessibilityIdentifier(AccessibilityID.AddTask.save)
                }
            }
            .accessibilityIdentifier(AccessibilityID.AddTask.screen)
        }
    }

    private func save() {
        if taskStore.add(
            title: title,
            notes: notes,
            priority: priority,
            dueAt: hasDueDate ? dueAt : nil,
            tags: TaskTags.parse(tagsText)
        ) != nil {
            dismiss()
        } else {
            errorMessage = "請輸入任務名稱"
        }
    }

    private func enrichWithGrok() async {
        errorMessage = ""

        if LaunchConfiguration.isUITesting {
            notes = notes.isEmpty ? provider.uiTestingSkipNote : notes
            return
        }

        guard let apiKey = apiKeyStore.resolvedKey(for: provider) else {
            errorMessage = provider.missingKeyMessage
            return
        }

        isAskingGrok = true
        defer { isAskingGrok = false }

        do {
            let suggestion = try await client.enrichDraft(
                provider: provider,
                apiKey: apiKey,
                title: title,
                notes: notes
            )
            if !suggestion.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                title = suggestion.title
            }
            notes = suggestion.notes
            priority = suggestion.taskPriority
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    AddTaskView()
        .environment(TaskStore())
        .environment(APIKeyStore())
        .environment(AIProviderStore())
}
