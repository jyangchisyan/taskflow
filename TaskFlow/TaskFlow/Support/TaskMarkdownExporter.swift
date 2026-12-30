import Foundation

enum TaskMarkdownExporter {
    static func markdown(from tasks: [TaskItem], exportedAt: Date = Date()) -> String {
        let active = tasks.filter { !$0.isDone }
        let done = tasks.filter(\.isDone)

        var lines = [
            "# TaskFlow 任務清單",
            "",
            "匯出時間：\(TaskDateFormat.export.string(from: exportedAt))",
            "未完成 \(active.count) 項 · 已完成 \(done.count) 項",
            ""
        ]

        if tasks.isEmpty {
            lines.append("目前沒有任務。")
            return lines.joined(separator: "\n")
        }

        lines.append(contentsOf: section(title: "進行中", tasks: active, emptyText: "沒有進行中的任務。"))
        lines.append("")
        lines.append(contentsOf: section(title: "已完成", tasks: done, emptyText: "還沒有完成的任務。"))
        return lines.joined(separator: "\n")
    }

    static func writeTemporaryFile(from tasks: [TaskItem]) throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("TaskFlow-tasks.md")
        try markdown(from: tasks).write(to: url, atomically: true, encoding: .utf8)
        return url
    }

    private static func section(title: String, tasks: [TaskItem], emptyText: String) -> [String] {
        var lines = ["## \(title)", ""]
        if tasks.isEmpty {
            lines.append(emptyText)
            return lines
        }

        for task in tasks {
            lines.append("- [\(task.isDone ? "x" : " ")] **\(escape(task.title))**")
            lines.append("  - 優先順序：\(task.priority.title)")
            if let dueAt = task.dueAt {
                lines.append("  - 到期：\(TaskDateFormat.due.string(from: dueAt))")
            }
            if !task.tags.isEmpty {
                lines.append("  - 標籤：\(escape(task.tagsText))")
            }
            if !task.notes.isEmpty {
                lines.append("  - 備註：\(escape(task.notes))")
            }
            if !task.subtasks.isEmpty {
                lines.append("  - 子任務：")
                for subtask in task.subtasks {
                    lines.append("    - [\(subtask.isDone ? "x" : " ")] \(escape(subtask.title))")
                }
            }
            lines.append("")
        }

        if lines.last == "" {
            lines.removeLast()
        }
        return lines
    }

    private static func escape(_ text: String) -> String {
        text
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "*", with: "\\*")
            .replacingOccurrences(of: "_", with: "\\_")
            .replacingOccurrences(of: "`", with: "\\`")
            .replacingOccurrences(of: "[", with: "\\[")
            .replacingOccurrences(of: "]", with: "\\]")
    }
}

extension TaskDateFormat {
    static let export: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_TW")
        formatter.dateFormat = "yyyy年M月d日 HH:mm"
        return formatter
    }()
}
