import SwiftUI

struct SettingsView: View {
    private enum KeyField: Hashable {
        case grok
        case gemini
        case openai
        case claude
    }

    @Environment(TaskStore.self) private var taskStore
    @Environment(APIKeyStore.self) private var apiKeyStore
    @Environment(AIProviderStore.self) private var providerStore
    @Environment(\.dismiss) private var dismiss
    @FocusState private var focusedKeyField: KeyField?

    @State private var apiKeyDraft = ""
    @State private var geminiKeyDraft = ""
    @State private var openAIKeyDraft = ""
    @State private var claudeKeyDraft = ""
    @State private var statusMessage = ""
    @State private var geminiStatusMessage = ""
    @State private var openAIStatusMessage = ""
    @State private var claudeStatusMessage = ""
    @State private var isPresentingExport = false

    var body: some View {
        NavigationStack {
            List {
                Section("資料") {
                    LabeledContent("任務數量", value: "\(taskStore.tasks.count)")
                        .accessibilityElement(children: .combine)
                        .accessibilityIdentifier(AccessibilityID.Settings.taskCount)

                    Button("匯出 Markdown") {
                        isPresentingExport = true
                    }
                    .accessibilityIdentifier(AccessibilityID.Settings.exportMarkdown)
                }

                Section("AI 服務") {
                    HStack {
                        providerButton(.grok)
                        providerButton(.gemini)
                    }
                    HStack {
                        providerButton(.openai)
                        providerButton(.claude)
                    }

                    Text("目前使用 \(providerStore.provider.title)。助理、補完備註與拆解任務都會呼叫這個服務。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("Grok API") {
                    LabeledContent("狀態", value: apiKeyStore.hasKey ? "已設定金鑰" : "尚未設定")
                        .accessibilityElement(children: .combine)
                        .accessibilityIdentifier(AccessibilityID.Settings.keyStatus)

                    SecureField("貼上 XAI_API_KEY", text: $apiKeyDraft)
                        .textContentType(.password)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .focused($focusedKeyField, equals: .grok)
                        .accessibilityIdentifier(AccessibilityID.Settings.apiKey)

                    Button("儲存金鑰") {
                        apiKeyStore.save(apiKeyDraft)
                        if apiKeyStore.lastError.isEmpty && apiKeyStore.hasKey {
                            apiKeyDraft = ""
                            statusMessage = "金鑰已儲存在 Keychain。"
                        } else {
                            statusMessage = apiKeyStore.lastError.isEmpty ? "請輸入有效金鑰。" : apiKeyStore.lastError
                        }
                    }
                    .accessibilityIdentifier(AccessibilityID.Settings.saveKey)

                    if apiKeyStore.hasKey {
                        Button("清除金鑰", role: .destructive) {
                            apiKeyStore.clear()
                            apiKeyDraft = ""
                            statusMessage = "Keychain 裡的金鑰已清除。"
                        }
                        .accessibilityIdentifier(AccessibilityID.Settings.clearKey)
                    }

                    if !statusMessage.isEmpty {
                        Text(statusMessage)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }

                    Text("金鑰只存在本機 Keychain，不會寫進 UserDefaults、程式碼或 Git。可到 console.x.ai 建立。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("Gemini API") {
                    LabeledContent("狀態", value: apiKeyStore.hasGeminiKey ? "已設定金鑰" : "尚未設定")
                        .accessibilityElement(children: .combine)
                        .accessibilityIdentifier(AccessibilityID.Settings.geminiKeyStatus)

                    SecureField("貼上 GEMINI_API_KEY", text: $geminiKeyDraft)
                        .textContentType(.password)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .focused($focusedKeyField, equals: .gemini)
                        .accessibilityIdentifier(AccessibilityID.Settings.geminiApiKey)

                    Button("儲存 Gemini 金鑰") {
                        apiKeyStore.saveGemini(geminiKeyDraft)
                        if apiKeyStore.lastGeminiError.isEmpty && apiKeyStore.hasGeminiKey {
                            geminiKeyDraft = ""
                            geminiStatusMessage = "Gemini 金鑰已儲存在 Keychain。"
                        } else {
                            geminiStatusMessage = apiKeyStore.lastGeminiError.isEmpty ? "請輸入有效金鑰。" : apiKeyStore.lastGeminiError
                        }
                    }
                    .accessibilityIdentifier(AccessibilityID.Settings.saveGeminiKey)

                    if apiKeyStore.hasGeminiKey {
                        Button("清除 Gemini 金鑰", role: .destructive) {
                            apiKeyStore.clearGemini()
                            geminiKeyDraft = ""
                            geminiStatusMessage = "Keychain 裡的 Gemini 金鑰已清除。"
                        }
                        .accessibilityIdentifier(AccessibilityID.Settings.clearGeminiKey)
                    }

                    if !geminiStatusMessage.isEmpty {
                        Text(geminiStatusMessage)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }

                    Text("金鑰只存在本機 Keychain，不會寫進 UserDefaults、程式碼或 Git。可到 aistudio.google.com/apikey 建立。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("OpenAI API") {
                    LabeledContent("狀態", value: apiKeyStore.hasOpenAIKey ? "已設定金鑰" : "尚未設定")
                        .accessibilityElement(children: .combine)
                        .accessibilityIdentifier(AccessibilityID.Settings.openAIKeyStatus)

                    SecureField("貼上 OPENAI_API_KEY", text: $openAIKeyDraft)
                        .textContentType(.password)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .focused($focusedKeyField, equals: .openai)
                        .accessibilityIdentifier(AccessibilityID.Settings.openAIApiKey)

                    Button("儲存 OpenAI 金鑰") {
                        apiKeyStore.saveOpenAI(openAIKeyDraft)
                        if apiKeyStore.lastOpenAIError.isEmpty && apiKeyStore.hasOpenAIKey {
                            openAIKeyDraft = ""
                            openAIStatusMessage = "OpenAI 金鑰已儲存在 Keychain。"
                        } else {
                            openAIStatusMessage = apiKeyStore.lastOpenAIError.isEmpty ? "請輸入有效金鑰。" : apiKeyStore.lastOpenAIError
                        }
                    }
                    .accessibilityIdentifier(AccessibilityID.Settings.saveOpenAIKey)

                    if apiKeyStore.hasOpenAIKey {
                        Button("清除 OpenAI 金鑰", role: .destructive) {
                            apiKeyStore.clearOpenAI()
                            openAIKeyDraft = ""
                            openAIStatusMessage = "Keychain 裡的 OpenAI 金鑰已清除。"
                        }
                        .accessibilityIdentifier(AccessibilityID.Settings.clearOpenAIKey)
                    }

                    if !openAIStatusMessage.isEmpty {
                        Text(openAIStatusMessage)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }

                    Text("金鑰只存在本機 Keychain，不會寫進 UserDefaults、程式碼或 Git。可到 platform.openai.com/api-keys 建立。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("Claude API") {
                    LabeledContent("狀態", value: apiKeyStore.hasClaudeKey ? "已設定金鑰" : "尚未設定")
                        .accessibilityElement(children: .combine)
                        .accessibilityIdentifier(AccessibilityID.Settings.claudeKeyStatus)

                    SecureField("貼上 ANTHROPIC_API_KEY", text: $claudeKeyDraft)
                        .textContentType(.password)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .focused($focusedKeyField, equals: .claude)
                        .accessibilityIdentifier(AccessibilityID.Settings.claudeApiKey)

                    Button("儲存 Claude 金鑰") {
                        apiKeyStore.saveClaude(claudeKeyDraft)
                        if apiKeyStore.lastClaudeError.isEmpty && apiKeyStore.hasClaudeKey {
                            claudeKeyDraft = ""
                            claudeStatusMessage = "Claude 金鑰已儲存在 Keychain。"
                        } else {
                            claudeStatusMessage = apiKeyStore.lastClaudeError.isEmpty ? "請輸入有效金鑰。" : apiKeyStore.lastClaudeError
                        }
                    }
                    .accessibilityIdentifier(AccessibilityID.Settings.saveClaudeKey)

                    if apiKeyStore.hasClaudeKey {
                        Button("清除 Claude 金鑰", role: .destructive) {
                            apiKeyStore.clearClaude()
                            claudeKeyDraft = ""
                            claudeStatusMessage = "Keychain 裡的 Claude 金鑰已清除。"
                        }
                        .accessibilityIdentifier(AccessibilityID.Settings.clearClaudeKey)
                    }

                    if !claudeStatusMessage.isEmpty {
                        Text(claudeStatusMessage)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }

                    Text("金鑰只存在本機 Keychain，不會寫進 UserDefaults、程式碼或 Git。可到 platform.claude.com 建立。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("關於") {
                    LabeledContent("App", value: "TaskFlow")
                    LabeledContent("用途", value: "iOS + Appium 自動化測試範例")
                        .accessibilityElement(children: .combine)
                        .accessibilityIdentifier(AccessibilityID.Settings.about)
                }
            }
            .navigationTitle("設定")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("關閉") { dismiss() }
                        .accessibilityIdentifier(AccessibilityID.Settings.close)
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("完成") {
                        focusedKeyField = nil
                    }
                    .accessibilityIdentifier(AccessibilityID.Settings.keyboardDone)
                }
            }
            .accessibilityIdentifier(AccessibilityID.Settings.screen)
            .sheet(isPresented: $isPresentingExport) {
                ExportMarkdownView()
            }
        }
    }

    private func providerButton(_ provider: AIProvider) -> some View {
        Button(provider.title) {
            providerStore.select(provider)
        }
        .buttonStyle(.bordered)
        .tint(providerStore.provider == provider ? Color.accentColor : Color.secondary)
        .accessibilityIdentifier(providerIdentifier(provider))
        .accessibilityAddTraits(providerStore.provider == provider ? .isSelected : [])
    }

    private func providerIdentifier(_ provider: AIProvider) -> String {
        switch provider {
        case .grok: return AccessibilityID.Settings.providerGrok
        case .gemini: return AccessibilityID.Settings.providerGemini
        case .openai: return AccessibilityID.Settings.providerOpenAI
        case .claude: return AccessibilityID.Settings.providerClaude
        }
    }
}

#Preview {
    SettingsView()
        .environment(TaskStore())
        .environment(APIKeyStore())
        .environment(AIProviderStore())
}
