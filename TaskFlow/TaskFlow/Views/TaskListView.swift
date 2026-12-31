import SwiftUI

struct TaskListView: View {
    @Environment(TaskStore.self) private var taskStore
    @Environment(APIKeyStore.self) private var apiKeyStore
    @Environment(AIProviderStore.self) private var providerStore

    @State private var isPresentingAdd = false
    @State private var isPresentingSettings = false
    @State private var isPresentingGrok = false
    @State private var selectedTaskID: UUID?
    @State private var editMode: EditMode = .inactive
    @State private var isAutoSorting = false
    @State private var autoSortMessage = ""
    @State private var autoSortError = ""

    private let client = TaskAssistantClient()

    var body: some View {
        @Bindable var taskStore = taskStore

        NavigationStack {
            VStack(spacing: 0) {
                titleHeader
                summaryBar
                filterBar
                content
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("任務")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Color.clear
                        .frame(width: 1, height: 1)
                        .accessibilityHidden(true)
                }

                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        isPresentingSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                    .accessibilityIdentifier(AccessibilityID.Tasks.settings)
                    .accessibilityLabel("設定")
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isPresentingGrok = true
                    } label: {
                        Image(systemName: "sparkles")
                    }
                    .accessibilityIdentifier(AccessibilityID.Tasks.grok)
                    .accessibilityLabel("\(providerStore.provider.title) 助理")
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isPresentingAdd = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityIdentifier(AccessibilityID.Tasks.add)
                    .accessibilityLabel("新增任務")
                }
            }
            .sheet(isPresented: $isPresentingAdd) {
                AddTaskView()
            }
            .sheet(isPresented: $isPresentingSettings) {
                SettingsView()
            }
            .sheet(isPresented: $isPresentingGrok) {
                GrokAssistantView()
            }
            .navigationDestination(item: $selectedTaskID) { taskID in
                TaskDetailView(taskID: taskID)
            }
            .onChange(of: taskStore.sort) { _, newSort in
                if newSort != .manual {
                    editMode = .inactive
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier(AccessibilityID.Tasks.screen)
        }
    }

    private var titleHeader: some View {
        HStack(alignment: .center, spacing: 8) {
            Text("任務")
                .font(.largeTitle.bold())
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            tagFilterMenu
            sortMenu
        }
        .padding(.horizontal, 20)
        .padding(.top, 2)
        .padding(.bottom, 2)
    }

    private var summaryBar: some View {
        HStack {
            Text(summaryText)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .accessibilityIdentifier(AccessibilityID.Tasks.summary)
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, 4)
        .padding(.bottom, 8)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(AccessibilityID.Tasks.title)
    }

    private var filterBar: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                filterChips
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, editMode == .active ? 6 : 12)

            if editMode == .active {
                HStack {
                    Text("拖曳右側把手可調整任務順序")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button("完成") {
                        editMode = .inactive
                    }
                    .accessibilityIdentifier(AccessibilityID.Tasks.reorderDone)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
            }

            if isAutoSorting {
                HStack(spacing: 8) {
                    ProgressView()
                    Text("正在請 \(providerStore.provider.title) 排序任務…")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier(AccessibilityID.Tasks.autoSortStatus)
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
            } else if !autoSortError.isEmpty {
                Text(autoSortError)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .accessibilityIdentifier(AccessibilityID.Tasks.autoSortError)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 12)
            } else if !autoSortMessage.isEmpty {
                Text(autoSortMessage)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier(AccessibilityID.Tasks.autoSortStatus)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 12)
            }
        }
    }

    private var filterChips: some View {
        HStack(spacing: 8) {
            ForEach(TaskFilter.allCases) { filter in
                Button {
                    taskStore.filter = filter
                } label: {
                    Text(filter.title)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(
                            taskStore.filter == filter ? Color.accentColor : Color(.secondarySystemGroupedBackground),
                            in: Capsule()
                        )
                        .foregroundStyle(taskStore.filter == filter ? Color.white : Color.primary)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier(filter.accessibilityID)
                .accessibilityAddTraits(taskStore.filter == filter ? .isSelected : [])
            }
        }
    }

    private var tagFilterMenu: some View {
        Menu {
            if taskStore.availableTags.isEmpty {
                Text("目前沒有標籤")
                    .accessibilityIdentifier(AccessibilityID.Tasks.tagFilterEmpty)
            } else {
                ForEach(taskStore.availableTags, id: \.self) { tag in
                    Toggle(tag, isOn: tagFilterBinding(tag))
                        .accessibilityIdentifier(AccessibilityID.Tasks.tagFilterOption(tag))
                }

                if !taskStore.selectedTags.isEmpty {
                    Button("顯示全部標籤") {
                        taskStore.clearTagFilter()
                    }
                    .accessibilityIdentifier(AccessibilityID.Tasks.tagFilterClear)
                }
            }
        } label: {
            Image(systemName: taskStore.selectedTags.isEmpty ? "tag" : "tag.fill")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(taskStore.selectedTags.isEmpty ? Color.primary : Color.accentColor)
                .frame(width: 36, height: 36)
                .background(Color(.secondarySystemGroupedBackground), in: Circle())
        }
        .accessibilityIdentifier(AccessibilityID.Tasks.tagFilter)
        .accessibilityLabel(tagFilterLabel)
        .fixedSize()
    }

    @ViewBuilder
    private var sortMenu: some View {
        Menu {
            ForEach(TaskSort.allCases) { option in
                Button {
                    if option == .auto {
                        Task { await runAutoSort() }
                    } else {
                        autoSortMessage = ""
                        autoSortError = ""
                        taskStore.setSort(option)
                        if option == .manual {
                            editMode = .active
                        }
                    }
                } label: {
                    if taskStore.sort == option {
                        Label(option.title, systemImage: "checkmark")
                    } else {
                        Text(option.title)
                    }
                }
                .accessibilityIdentifier(option.accessibilityID)
            }
        } label: {
            Image(systemName: "arrow.up.arrow.down")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.primary)
                .frame(width: 36, height: 36)
                .background(Color(.secondarySystemGroupedBackground), in: Circle())
        }
        .accessibilityIdentifier(AccessibilityID.Tasks.sort)
        .accessibilityLabel("排序，\(taskStore.sort.title)")
        .fixedSize()

        if taskStore.sort == .manual && editMode != .active {
            Button {
                editMode = .active
            } label: {
                Image(systemName: "line.3.horizontal")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.primary)
                    .frame(width: 36, height: 36)
                    .background(Color(.secondarySystemGroupedBackground), in: Circle())
            }
            .accessibilityIdentifier(AccessibilityID.Tasks.reorder)
            .accessibilityLabel("排列任務")
            .fixedSize()
        }
    }

    @ViewBuilder
    private var content: some View {
        if taskStore.visibleTasks.isEmpty {
            VStack(spacing: 12) {
                Spacer()
                Image(systemName: "tray")
                    .font(.system(size: 42))
                    .foregroundStyle(.secondary)
                Text(emptyMessage)
                    .font(.headline)
                Text("點右上角的加號，新增第一筆任務。")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
            }
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier(AccessibilityID.Tasks.empty)
        } else {
            List {
                ForEach(taskStore.visibleTasks) { task in
                    TaskRowView(task: task) {
                        selectedTaskID = task.id
                    }
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .swipeActions(edge: .leading, allowsFullSwipe: true) {
                        Button {
                            taskStore.toggle(task.id)
                        } label: {
                            Label(
                                task.isDone ? "未完成" : "完成",
                                systemImage: task.isDone ? "circle" : "checkmark"
                            )
                        }
                        .tint(task.isDone ? Color.orange : Color.green)
                        .accessibilityIdentifier(AccessibilityID.Tasks.swipeToggle(task.id))
                        .accessibilityLabel(task.isDone ? "標示為未完成" : "標示為完成")
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            taskStore.delete(task.id)
                        } label: {
                            Label("刪除", systemImage: "trash")
                        }
                        .accessibilityIdentifier(AccessibilityID.Tasks.delete(task.id))
                        .accessibilityLabel("刪除")
                    }
                }
                .onMove(perform: editMode == .active ? { source, destination in
                    taskStore.moveVisibleTasks(from: source, to: destination)
                } : nil)
                .deleteDisabled(true)
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .environment(\.editMode, editMode == .active ? $editMode : .constant(.inactive))
            .accessibilityIdentifier(AccessibilityID.Tasks.list)
        }
    }

    private var summaryText: String {
        "未完成 \(taskStore.activeCount) 項 · 已完成 \(taskStore.doneCount) 項"
    }

    private var emptyMessage: String {
        if !taskStore.selectedTags.isEmpty {
            return "沒有符合標籤的任務"
        }
        switch taskStore.filter {
        case .all: return "目前沒有任務"
        case .active: return "沒有進行中的任務"
        case .done: return "還沒有完成的任務"
        }
    }

    private var tagFilterLabel: String {
        if taskStore.selectedTags.isEmpty {
            return "標籤篩選"
        }
        return "標籤篩選，\(TaskTags.display(taskStore.selectedTags))"
    }

    private func runAutoSort() async {
        guard !isAutoSorting else { return }
        autoSortMessage = ""
        autoSortError = ""
        editMode = .inactive

        let tasks = taskStore.tasks
        guard !tasks.isEmpty else {
            autoSortError = "目前沒有任務可以排序。"
            return
        }

        let provider = providerStore.provider
        if LaunchConfiguration.isUITesting {
            taskStore.applyAutoOrder(Array(tasks.map(\.id).reversed()))
            autoSortMessage = "UI 測試模式已略過 \(provider.title) API，並套用測試排序。"
            return
        }

        guard let apiKey = apiKeyStore.resolvedKey(for: provider) else {
            autoSortError = provider.missingKeyMessage
            return
        }

        isAutoSorting = true
        defer { isAutoSorting = false }

        do {
            let result = try await client.sortTasks(provider: provider, apiKey: apiKey, tasks: tasks)
            let orderedIDs = result.orderedIds.compactMap(UUID.init(uuidString:))
            taskStore.applyAutoOrder(orderedIDs)
            autoSortMessage = result.reply.isEmpty ? "已依 \(provider.title) 的建議重新排序。" : result.reply
        } catch {
            autoSortError = error.localizedDescription
        }
    }

    private func tagFilterBinding(_ tag: String) -> Binding<Bool> {
        Binding(
            get: { taskStore.isTagSelected(tag) },
            set: { isOn in
                if isOn != taskStore.isTagSelected(tag) {
                    taskStore.toggleTagFilter(tag)
                }
            }
        )
    }
}

private struct TaskRowView: View {
    @Environment(TaskStore.self) private var taskStore
    let task: TaskItem
    let onOpen: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button {
                taskStore.toggle(task.id)
            } label: {
                Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(task.isDone ? Color.accentColor : Color.secondary)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier(AccessibilityID.Tasks.toggle(task.id))
            .accessibilityLabel(task.isDone ? "標示為未完成" : "標示為完成")

            Button(action: onOpen) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(task.title)
                        .font(.headline)
                        .strikethrough(task.isDone)
                        .foregroundStyle(task.isDone ? .secondary : .primary)
                        .accessibilityIdentifier(AccessibilityID.Tasks.title(task.id))

                    HStack(spacing: 8) {
                        Text(task.priority.title)
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(priorityColor.opacity(0.15), in: Capsule())
                            .foregroundStyle(priorityColor)
                            .accessibilityIdentifier(AccessibilityID.Tasks.priority(task.id))

                        if !task.notes.isEmpty {
                            Text(task.notes)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    }

                    if let dueDateText = task.dueDateText {
                        Text(dueDateText)
                            .font(.caption)
                            .foregroundStyle(task.isOverdue ? Color.red : Color.secondary)
                            .accessibilityIdentifier(AccessibilityID.Tasks.dueDate(task.id))
                    }

                    if !task.tags.isEmpty {
                        Text(task.tagsText)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .accessibilityIdentifier(AccessibilityID.Tasks.tags(task.id))
                            .accessibilityLabel("標籤 \(task.tagsText)")
                    }

                    if let subtaskProgressText = task.subtaskProgressText {
                        Text(subtaskProgressText)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .accessibilityIdentifier(AccessibilityID.Tasks.subtasks(task.id))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(AccessibilityID.Tasks.row(task.id))
    }

    private var priorityColor: Color {
        switch task.priority {
        case .low: return .green
        case .medium: return .orange
        case .high: return .red
        }
    }
}

#Preview {
    TaskListView()
        .environment(TaskStore())
        .environment(APIKeyStore())
        .environment(AIProviderStore())
}
