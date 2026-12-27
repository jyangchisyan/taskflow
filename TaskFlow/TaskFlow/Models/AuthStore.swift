import Foundation
import Observation

@Observable
final class AuthStore {
    static let sessionKey = "taskflow.session.username"
    static let demoUsername = "demo"
    static let demoPassword = "TaskFlow123"

    private(set) var username: String?
    var isLoggedIn: Bool { username != nil }

    init() {
        username = UserDefaults.standard.string(forKey: Self.sessionKey)
    }

    @discardableResult
    func login(username: String, password: String) -> Bool {
        let trimmedUser = username.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPassword = password.trimmingCharacters(in: .whitespacesAndNewlines)

        guard trimmedUser == Self.demoUsername, trimmedPassword == Self.demoPassword else {
            return false
        }

        self.username = trimmedUser
        UserDefaults.standard.set(trimmedUser, forKey: Self.sessionKey)
        return true
    }

    func logout() {
        username = nil
        UserDefaults.standard.removeObject(forKey: Self.sessionKey)
    }

    func reload() {
        username = UserDefaults.standard.string(forKey: Self.sessionKey)
    }
}
