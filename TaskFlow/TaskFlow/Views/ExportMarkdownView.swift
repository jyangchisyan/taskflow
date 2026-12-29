import SwiftUI
import UIKit

struct ExportMarkdownView: View {
    @Environment(TaskStore.self) private var taskStore
    @Environment(\.dismiss) private var dismiss

    @State private var copied = false
    @State private var shareURL: URL?

    private var markdown: String {
        TaskMarkdownExporter.markdown(from: taskStore.tasks)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                Text(markdown)
                    .font(.body)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .textSelection(.enabled)
                    .padding(20)
                    .accessibilityIdentifier(AccessibilityID.Export.preview)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("匯出 Markdown")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("關閉") { dismiss() }
                        .accessibilityIdentifier(AccessibilityID.Export.close)
                }
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button("複製") {
                        UIPasteboard.general.string = markdown
                        copied = true
                    }
                    .accessibilityIdentifier(AccessibilityID.Export.copy)

                    if let shareURL {
                        ShareLink(item: shareURL) {
                            Image(systemName: "square.and.arrow.up")
                        }
                        .accessibilityIdentifier(AccessibilityID.Export.share)
                        .accessibilityLabel("分享 Markdown")
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                if copied {
                    Text("已複製 Markdown。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(.bar)
                        .accessibilityIdentifier(AccessibilityID.Export.copied)
                }
            }
            .onAppear {
                shareURL = try? TaskMarkdownExporter.writeTemporaryFile(from: taskStore.tasks)
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier(AccessibilityID.Export.screen)
        }
    }
}

#Preview {
    ExportMarkdownView()
        .environment(TaskStore())
}
