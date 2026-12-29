import SwiftUI

struct TaskDetailView: View {
    @Environment(TaskStore.self) private var taskStore
    @Environment(APIKeyStore.self) private var apiKeyStore
    @Environment(AIProviderStore.self) private var providerStore
    @Environment(\.dismiss) private var dismiss

    let taskID: UUID
    @State private var isConfirmingDelete = false
    @State private var isAskingGrok = false
    @State private var grokReply = ""
    @State private var grokTasks: [GrokSuggestedTask] = []
    @State private var grokError = ""
    @State private var tagsDraft = ""
    @State private var didLoadTags = false

    private let client = TaskAssistantClient()

    private var provider: AIProvider { providerStore.provider }

    var body: some View {
        Group {
            if let task = taskStore.task(id: taskID) {
                List {
                    Section("任務") {
                        Text(task.title)
                            .font(.title3.weight(.semibold))
                            .accessibilityIdentifier(AccessibilityID.Detail.title)

                        Text(task.notes.isEmpty ? "沒有備註" : task.notes)
                            .foregroundStyle(task.notes.isEmpty ? .secondary : .primary)
                            .accessibilityIdentifier(AccessibilityID.Detail.notes)

                        TextField("標籤（選填，用頓號或逗號分隔）", text: $tagsDraft)
                            .accessibilityIdentifier(AccessibilityID.Detail.tags)
                            .onAppear {
                                if !didLoadTags {
                                    tagsDraft = task.tagsText
                                    didLoadTags = true
                                }
                            }
                            .onChange(of: tagsDraft) { _, newValue in
                                taskStore.setTags(task.id, tags: TaskTags.parse(newValue))
                            }
                    }

                    Section("到期日") {
                        Toggle("設定到期日", isOn: dueDateEnabled(for: task))
                            .accessibilityIdentifier(AccessibilityID.Detail.hasDueDate)

                        if let dueAt = task.dueAt {
                            DatePicker(
                                "到期日",
                                selection: dueDateBinding(for: task, fallback: dueAt),
                                displayedComponents: [.date, .hourAndMinute]
                            )
                            .environment(\.locale, Locale(identifier: "zh_TW"))
                            .accessibilityIdentifier(AccessibilityID.Detail.dueDatePicker)

                            Text(task.dueDateText ?? "")
                                .foregroundStyle(task.isOverdue ? Color.red : Color.secondary)
                                .accessibilityIdentifier(AccessibilityID.Detail.dueDate)
                        } else {
                            Text("尚未設定到期日")
                                .foregroundStyle(.secondary)
                                .accessibilityIdentifier(AccessibilityID.Detail.dueDate)
                        }
                    }

                    Section("狀態") {
                        LabeledContent("優先順序", value: task.priority.title)
                        LabeledContent("目前狀態", value: task.isDone ? "已完成" : "進行中")
                            .accessibilityIdentifier(AccessibilityID.Detail.status)

                        Button(task.isDone ? "標示為未完成" : "標示為完成") {
                            taskStore.toggle(task.id)
                        }
                        .accessibilityIdentifier(AccessibilityID.Detail.toggle)
                    }

                    Section(provider.title) {
                        Button {
                            Task { await askGrok(for: task) }
                        } label: {
                            if isAskingGrok {
                                ProgressView()
                            } else {
                                Text("請 \(provider.title) 拆解這筆任務")
                            }
                        }
                        .disabled(isAskingGrok)
                        .accessibilityIdentifier(AccessibilityID.Detail.grok)

                        if !grokError.isEmpty {
                            Text(grokError)
                                .foregroundStyle(.red)
                        }

                        if !grokReply.isEmpty {
                            Text(grokReply)
                                .accessibilityIdentifier(AccessibilityID.Detail.grokReply)
                        }

                        ForEach(grokTasks) { item in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.title)
                                    .font(.headline)
                                if !item.notes.isEmpty {
                                    Text(item.notes)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }

                        if !grokTasks.isEmpty {
                            Button("把拆解步驟加入任務列表") {
                                for item in grokTasks {
                                    _ = taskStore.add(
                                        title: item.title,
                                        notes: item.notes,
                                        priority: item.taskPriority
                                    )
                                }
                                grokTasks = []
                            }
                            .accessibilityIdentifier(AccessibilityID.Detail.grokAdd)
                        }
                    }

                    Section {
                        Button("刪除任務", role: .destructive) {
                            isConfirmingDelete = true
                        }
                        .accessibilityIdentifier(AccessibilityID.Detail.delete)
                    }
                }
                .navigationTitle("任務詳情")
                .navigationBarTitleDisplayMode(.inline)
                .confirmationDialog("確定要刪除這筆任務？", isPresented: $isConfirmingDelete, titleVisibility: .visible) {
                    Button("刪除", role: .destructive) {
                        taskStore.delete(task.id)
                        dismiss()
                    }
                    .accessibilityIdentifier(AccessibilityID.Detail.confirmDelete)

                    Button("取消", role: .cancel) {}
                        .accessibilityIdentifier(AccessibilityID.Detail.cancelDelete)
                }
            } else {
                ContentUnavailableView("找不到任務", systemImage: "exclamationmark.triangle")
            }
        }
        .accessibilityIdentifier(AccessibilityID.Detail.screen)
    }

    private func dueDateEnabled(for task: TaskItem) -> Binding<Bool> {
        Binding(
            get: { task.dueAt != nil },
            set: { enabled in
                taskStore.setDueDate(task.id, dueAt: enabled ? (task.dueAt ?? TaskItem.defaultDueDate) : nil)
            }
        )
    }

    private func dueDateBinding(for task: TaskItem, fallback: Date) -> Binding<Date> {
        Binding(
            get: { taskStore.task(id: task.id)?.dueAt ?? fallback },
            set: { taskStore.setDueDate(task.id, dueAt: $0) }
        )
    }

    private func askGrok(for task: TaskItem) async {
        grokError = ""
        grokReply = ""
        grokTasks = []

        if LaunchConfiguration.isUITesting {
            grokReply = provider.uiTestingSkipReply
            return
        }

        guard let apiKey = apiKeyStore.resolvedKey(for: provider) else {
            grokError = provider.missingKeyMessage
            return
        }

        isAskingGrok = true
        defer { isAskingGrok = false }

        do {
            let result = try await client.breakdown(provider: provider, apiKey: apiKey, task: task)
            grokReply = result.reply
            grokTasks = result.tasks
        } catch {
            grokError = error.localizedDescription
        }
    }
}
