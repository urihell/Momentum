import Foundation

struct ParsedInput {
    let title: String
    let priority: TaskPriority
}

enum InputParser {
    static func parse(_ raw: String) -> ParsedInput {
        let trimmed = raw.trimmingCharacters(in: .whitespaces)

        // Suffix: "My task !h"
        if trimmed.hasSuffix(" !h") {
            let title = String(trimmed.dropLast(3)).trimmingCharacters(in: .whitespaces)
            return ParsedInput(title: title, priority: .high)
        }
        if trimmed.hasSuffix(" !l") {
            let title = String(trimmed.dropLast(3)).trimmingCharacters(in: .whitespaces)
            return ParsedInput(title: title, priority: .low)
        }

        // Prefix: "!h My task"
        if trimmed.hasPrefix("!h ") {
            let title = String(trimmed.dropFirst(3)).trimmingCharacters(in: .whitespaces)
            return ParsedInput(title: title, priority: .high)
        }
        if trimmed.hasPrefix("!l ") {
            let title = String(trimmed.dropFirst(3)).trimmingCharacters(in: .whitespaces)
            return ParsedInput(title: title, priority: .low)
        }

        return ParsedInput(title: trimmed, priority: .medium)
    }
}
