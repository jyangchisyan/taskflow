import Foundation
import Observation

@Observable
final class APIKeyStore {
    static let keychainAccount = "xai.api.key"
    static let geminiKeychainAccount = "gemini.api.key"

    private(set) var hasKey = false
    private(set) var hasGeminiKey = false
    private(set) var lastError = ""
    private(set) var lastGeminiError = ""

    init() {
        refresh()
    }

    func refresh() {
        hasKey = !(resolvedKey()?.isEmpty ?? true)
        hasGeminiKey = !(resolvedGeminiKey()?.isEmpty ?? true)
    }

    func resolvedKey() -> String? {
        storedKey(account: Self.keychainAccount)
    }

    func resolvedGeminiKey() -> String? {
        storedKey(account: Self.geminiKeychainAccount)
    }

    func resolvedKey(for provider: AIProvider) -> String? {
        switch provider {
        case .grok: return resolvedKey()
        case .gemini: return resolvedGeminiKey()
        }
    }

    func hasKey(for provider: AIProvider) -> Bool {
        switch provider {
        case .grok: return hasKey
        case .gemini: return hasGeminiKey
        }
    }

    func save(_ key: String) {
        lastError = save(key, account: Self.keychainAccount, hasKey: { self.hasKey })
    }

    func saveGemini(_ key: String) {
        lastGeminiError = save(key, account: Self.geminiKeychainAccount, hasKey: { self.hasGeminiKey })
    }

    func clear() {
        lastError = ""
        KeychainStore.delete(account: Self.keychainAccount)
        refresh()
    }

    func clearGemini() {
        lastGeminiError = ""
        KeychainStore.delete(account: Self.geminiKeychainAccount)
        refresh()
    }

    private func storedKey(account: String) -> String? {
        guard let stored = KeychainStore.load(account: account)?
            .trimmingCharacters(in: .whitespacesAndNewlines),
              !stored.isEmpty else {
            return nil
        }
        return stored
    }

    private func save(_ key: String, account: String, hasKey: () -> Bool) -> String {
        let trimmed = key.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            KeychainStore.delete(account: account)
            refresh()
            return "請輸入有效金鑰。"
        }

        do {
            try KeychainStore.save(trimmed, account: account)
            refresh()
            if !hasKey() {
                return "金鑰沒有寫入 Keychain。"
            }
            return ""
        } catch {
            refresh()
            return error.localizedDescription
        }
    }
}
