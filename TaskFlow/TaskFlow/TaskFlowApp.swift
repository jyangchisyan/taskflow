import SwiftUI

@main
struct TaskFlowApp: App {
    @State private var taskStore = TaskStore()
    @State private var apiKeyStore = APIKeyStore()
    @State private var providerStore = AIProviderStore()

    init() {
        LaunchConfiguration.prepare()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(taskStore)
                .environment(apiKeyStore)
                .environment(providerStore)
                .onAppear {
                    taskStore.load(seedIfEmpty: !LaunchConfiguration.isUITesting)
                    apiKeyStore.refresh()
                    providerStore.refresh()
                }
        }
    }
}
