import Foundation
import Observation

enum AIProvider: String, CaseIterable, Identifiable {
    case grok
    case gemini

    var id: String { rawValue }

    var title: String {
        switch self {
        case .grok: return "Grok"
        case .gemini: return "Gemini"
        }
    }

    var missingKeyMessage: String {
        switch self {
        case .grok: return "請先在設定頁貼上 XAI_API_KEY。"
        case .gemini: return "請先在設定頁貼上 GEMINI_API_KEY。"
        }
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
