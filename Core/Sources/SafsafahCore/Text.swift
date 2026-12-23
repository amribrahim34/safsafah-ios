import Foundation

extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
    var isBlank: Bool { trimmed.isEmpty }
    /// Trimmed, or nil when nothing is left.
    var nonBlank: String? { isBlank ? nil : trimmed }
}

/// Rich-text descriptions as plain text.
func stripHTML(_ html: String?) -> String {
    guard let html, !html.isBlank else { return "" }
    return html
        .replacingOccurrences(of: "<[^>]*>", with: " ", options: .regularExpression)
        .replacingOccurrences(of: "&nbsp;", with: " ")
        .replacingOccurrences(of: "&amp;", with: "&")
        .replacingOccurrences(of: "&quot;", with: "\"")
        .replacingOccurrences(of: "&#39;", with: "'")
        .replacingOccurrences(of: "[ \\t\\r\\n\\f]+", with: " ", options: .regularExpression)
        .trimmed
}
