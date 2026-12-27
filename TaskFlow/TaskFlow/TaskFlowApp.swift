import SwiftUI

@main
struct TaskFlowApp: App {
    @State private var authStore = AuthStore()
    @State private var taskStore = TaskStore()

    init() {
        LaunchConfiguration.prepare()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(authStore)
                .environment(taskStore)
                .onAppear {
                    authStore.reload()
                    if let username = authStore.username {
                        taskStore.load(for: username, seedIfEmpty: !LaunchConfiguration.isUITesting)
                    } else {
                        taskStore.resetMemory()
                    }
                }
        }
    }
}
