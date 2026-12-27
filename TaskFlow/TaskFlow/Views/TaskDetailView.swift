import SwiftUI

struct TaskDetailView: View {
    @Environment(TaskStore.self) private var taskStore
    @Environment(\.dismiss) private var dismiss

    let taskID: UUID
    @State private var isConfirmingDelete = false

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
}
