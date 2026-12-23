import Foundation

public enum ApplicationField: CaseIterable, Sendable {
    case instagram, tiktok, facebook, youtube, code, method, details
    public static let links: [ApplicationField] = [.instagram, .tiktok, .facebook, .youtube]
}

/// The same rules as the website's form, so most mistakes are caught before sending.
public func validateApplication(_ values: [ApplicationField: String]) -> [ApplicationField: String] {
    func value(_ field: ApplicationField) -> String { values[field]?.trimmed ?? "" }
    func matches(_ text: String, _ pattern: String) -> Bool {
        text.range(of: pattern, options: [.regularExpression, .caseInsensitive]) != nil
    }
    var errors: [ApplicationField: String] = [:]
    let links = ApplicationField.links.filter { !value($0).isEmpty }
    if links.isEmpty {
        errors[.instagram] = L("أضف رابطاً واحداً على الأقل يجد فيه جمهورك حسابك.",
                               "Add at least one link where your audience can find you.")
    }
    for field in links where !matches(value(field), #"^https?://\S+\.\S+"#) {
        errors[field] = L("اكتب رابطاً كاملاً يبدأ بـ https://", "Enter a full link that starts with https://")
    }
    let code = value(.code)
    if !code.isEmpty && !matches(code, "^[A-Za-z0-9_-]{3,30}$") {
        errors[.code] = L("استخدم من 3 إلى 30 حرفاً أو رقماً إنجليزياً دون مسافات.",
                          "Use 3 to 30 letters or numbers, with no spaces.")
    }
    return errors
}
