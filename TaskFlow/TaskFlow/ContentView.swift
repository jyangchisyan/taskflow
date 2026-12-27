import SwiftUI

struct ContentView: View {
    @Environment(AuthStore.self) private var authStore
    @Environment(TaskStore.self) private var taskStore

    var body: some View {
        Group {
            if authStore.isLoggedIn {
                TaskListView()
            } else {
                LoginView()
            }
        }
        .animation(LaunchConfiguration.isUITesting ? nil : .easeInOut(duration: 0.2), value: authStore.isLoggedIn)
        .onChange(of: authStore.username) { _, newValue in
            if let username = newValue {
                taskStore.load(for: username, seedIfEmpty: !LaunchConfiguration.isUITesting)
            } else {
                taskStore.resetMemory()
            }
        }
    }
}

#Preview {
    ContentView()
        .environment(AuthStore())
        .environment(TaskStore())
}
