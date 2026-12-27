import Foundation
import UIKit

enum LaunchConfiguration {
    static var arguments: [String] {
        ProcessInfo.processInfo.arguments
    }

    static var isUITesting: Bool {
        arguments.contains("-UITesting")
    }

    static var shouldResetState: Bool {
        arguments.contains("-ResetState")
    }

    static func prepare() {
        if shouldResetState {
            resetPersistedState()
        }

        if isUITesting {
            UIView.setAnimationsEnabled(false)
        }
    }

    private static func resetPersistedState() {
        if let bundleID = Bundle.main.bundleIdentifier {
            UserDefaults.standard.removePersistentDomain(forName: bundleID)
        }
        UserDefaults.standard.removeObject(forKey: AuthStore.sessionKey)
        UserDefaults.standard.removeObject(forKey: TaskStore.storageKeyPrefix)
        UserDefaults.standard.synchronize()
    }
}
