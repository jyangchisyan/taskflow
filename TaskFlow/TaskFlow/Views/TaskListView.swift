import SwiftUI

struct TaskListView: View {
    @Environment(TaskStore.self) private var taskStore

    @State private var isPresentingAdd = false
    @State private var isPresentingSettings = false
    @State private var selectedTaskID: UUID?

    var body: some View {
        @Bindable var taskStore = taskStore

        NavigationStack {
            VStack(spacing: 0) {
                summaryBar
                filterBar
                content
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("任務")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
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
            .navigationDestination(item: $selectedTaskID) { taskID in
                TaskDetailView(taskID: taskID)
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier(AccessibilityID.Tasks.screen)
        }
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
        HStack(spacing: 8) {
            ForEach(TaskFilter.allCases) { filter in
                Button {
                    taskStore.filter = filter
                } label: {
                    Text(filter.title)
                        .font(.subheadline.weight(.semibold))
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
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 12)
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
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .accessibilityIdentifier(AccessibilityID.Tasks.list)
        }
    }

    private var summaryText: String {
        "未完成 \(taskStore.activeCount) 項 · 已完成 \(taskStore.doneCount) 項"
    }

    private var emptyMessage: String {
        switch taskStore.filter {
        case .all: return "目前沒有任務"
        case .active: return "沒有進行中的任務"
        case .done: return "還沒有完成的任務"
        }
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
        .environment(AuthStore())
        .environment(TaskStore())
}
