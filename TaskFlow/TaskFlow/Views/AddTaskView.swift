import SwiftUI

struct AddTaskView: View {
    @Environment(TaskStore.self) private var taskStore
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var notes = ""
    @State private var priority: TaskPriority = .medium
    @State private var errorMessage = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("內容") {
                    TextField("任務名稱", text: $title)
                        .accessibilityIdentifier(AccessibilityID.AddTask.title)

                    TextField("備註（選填）", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                        .accessibilityIdentifier(AccessibilityID.AddTask.notes)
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
        if taskStore.add(title: title, notes: notes, priority: priority) != nil {
            dismiss()
        } else {
            errorMessage = "請輸入任務名稱"
        }
    }
}

#Preview {
    AddTaskView()
        .environment(TaskStore())
}
