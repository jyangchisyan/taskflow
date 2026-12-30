import Foundation
import Observation

enum AIProvider: String, CaseIterable, Identifiable {
    case grok
    case gemini
    case openai
    case claude

    var id: String { rawValue }

    var title: String {
        switch self {
        case .grok: return "Grok"
        case .gemini: return "Gemini"
        case .openai: return "OpenAI"
        case .claude: return "Claude"
        }
    }

    var keyName: String {
        switch self {
        case .grok: return "XAI_API_KEY"
        case .gemini: return "GEMINI_API_KEY"
        case .openai: return "OPENAI_API_KEY"
        case .claude: return "ANTHROPIC_API_KEY"
        }
    }

    var missingKeyMessage: String {
        "請先在設定頁貼上 \(keyName)。"
    }

    var uiTestingSkipReply: String {
        "UI 測試模式已略過 \(title) API。"
    }

    var uiTestingSkipNote: String {
        "UI 測試模式略過 \(title)。"
    }
}

@Observable
final class AIProviderStore {
    static let storageKey = "taskflow.aiProvider"

    private(set) var provider: AIProvider = .grok

    init() {
        refresh()
    }

    func refresh() {
        let raw = UserDefaults.standard.string(forKey: Self.storageKey) ?? ""
        provider = AIProvider(rawValue: raw) ?? .grok
    }

    func select(_ provider: AIProvider) {
        self.provider = provider
        UserDefaults.standard.set(provider.rawValue, forKey: Self.storageKey)
    }
}
