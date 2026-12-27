import SwiftUI

struct SettingsView: View {
    @Environment(AuthStore.self) private var authStore
    @Environment(TaskStore.self) private var taskStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("帳號") {
                    LabeledContent("目前使用者", value: authStore.username ?? "-")
                        .accessibilityElement(children: .combine)
                        .accessibilityIdentifier(AccessibilityID.Settings.username)

                    LabeledContent("任務數量", value: "\(taskStore.tasks.count)")
                        .accessibilityElement(children: .combine)
                        .accessibilityIdentifier(AccessibilityID.Settings.taskCount)
                }

                Section("關於") {
                    LabeledContent("App", value: "TaskFlow")
                    LabeledContent("用途", value: "iOS + Appium 自動化測試範例")
                        .accessibilityElement(children: .combine)
                        .accessibilityIdentifier(AccessibilityID.Settings.about)
                }

                Section {
                    Button("登出", role: .destructive) {
                        authStore.logout()
                        dismiss()
                    }
                    .accessibilityIdentifier(AccessibilityID.Settings.logout)
                }
            }
            .navigationTitle("設定")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("關閉") { dismiss() }
                        .accessibilityIdentifier(AccessibilityID.Settings.close)
                }
            }
            .accessibilityIdentifier(AccessibilityID.Settings.screen)
        }
    }
}

#Preview {
    SettingsView()
        .environment(AuthStore())
        .environment(TaskStore())
}
