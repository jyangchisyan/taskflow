import Foundation
import Observation

@Observable
final class APIKeyStore {
    static let keychainAccount = "xai.api.key"
    static let geminiKeychainAccount = "gemini.api.key"
    static let openAIKeychainAccount = "openai.api.key"
    static let claudeKeychainAccount = "claude.api.key"

    private(set) var hasKey = false
    private(set) var hasGeminiKey = false
    private(set) var hasOpenAIKey = false
    private(set) var hasClaudeKey = false
    private(set) var lastError = ""
    private(set) var lastGeminiError = ""
    private(set) var lastOpenAIError = ""
    private(set) var lastClaudeError = ""

    init() {
        refresh()
    }

    func refresh() {
        hasKey = !(resolvedKey()?.isEmpty ?? true)
        hasGeminiKey = !(resolvedGeminiKey()?.isEmpty ?? true)
        hasOpenAIKey = !(resolvedOpenAIKey()?.isEmpty ?? true)
        hasClaudeKey = !(resolvedClaudeKey()?.isEmpty ?? true)
    }

    func resolvedKey() -> String? {
        storedKey(account: Self.keychainAccount)
    }

    func resolvedGeminiKey() -> String? {
        storedKey(account: Self.geminiKeychainAccount)
    }

    func resolvedOpenAIKey() -> String? {
        storedKey(account: Self.openAIKeychainAccount)
    }

    func resolvedClaudeKey() -> String? {
        storedKey(account: Self.claudeKeychainAccount)
    }

    func resolvedKey(for provider: AIProvider) -> String? {
        switch provider {
        case .grok: return resolvedKey()
        case .gemini: return resolvedGeminiKey()
        case .openai: return resolvedOpenAIKey()
        case .claude: return resolvedClaudeKey()
        }
    }

    func hasKey(for provider: AIProvider) -> Bool {
        switch provider {
        case .grok: return hasKey
        case .gemini: return hasGeminiKey
        case .openai: return hasOpenAIKey
        case .claude: return hasClaudeKey
        }
    }

    func save(_ key: String) {
        lastError = save(key, account: Self.keychainAccount, hasKey: { self.hasKey })
    }

    func saveGemini(_ key: String) {
        lastGeminiError = save(key, account: Self.geminiKeychainAccount, hasKey: { self.hasGeminiKey })
    }

    func saveOpenAI(_ key: String) {
        lastOpenAIError = save(key, account: Self.openAIKeychainAccount, hasKey: { self.hasOpenAIKey })
    }

    func saveClaude(_ key: String) {
        lastClaudeError = save(key, account: Self.claudeKeychainAccount, hasKey: { self.hasClaudeKey })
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

    func clearOpenAI() {
        lastOpenAIError = ""
        KeychainStore.delete(account: Self.openAIKeychainAccount)
        refresh()
    }

    func clearClaude() {
        lastClaudeError = ""
        KeychainStore.delete(account: Self.claudeKeychainAccount)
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
