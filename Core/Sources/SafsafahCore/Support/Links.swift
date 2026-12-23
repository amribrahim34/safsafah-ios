import Foundation

/// Links for the chat button, the same rules as the website's chat widget.
public enum ChatLinks {
    /// Same result as JavaScript's encodeURIComponent for the text we send.
    public static func encode(_ value: String) -> String {
        // The unreserved set of Java's URLEncoder, which the Android app uses.
        var allowed = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789")
        allowed.insert(charactersIn: "-_.*")
        return value.addingPercentEncoding(withAllowedCharacters: allowed) ?? value
    }

    /// Digits only, international form without "+" or "00". Egyptian local numbers get the country code.
    public static func whatsappNumber(_ raw: String?) -> String {
        var digits = (raw ?? "").filter { ("0"..."9").contains($0) }
        if digits.hasPrefix("00") { digits.removeFirst(2) }
        if digits.count == 11, digits.hasPrefix("0") { digits = "2" + digits }
        return digits
    }

    /// The wa.me link to the store, or nil when no usable number is set.
    public static func whatsappURL(number: String?, message: String, pageURL: String, pageLabel: String) -> String? {
        let digits = whatsappNumber(number)
        guard digits.count >= 8 else { return nil }
        var parts = [message.trimmed]
        if !pageURL.isBlank { parts.append("\(pageLabel) \(pageURL)") }
        return "https://wa.me/\(digits)?text=\(encode(parts.joined(separator: "\n\n")))"
    }

    private static let facebookHosts: Set<String> = [
        "facebook.com", "www.facebook.com", "m.facebook.com", "web.facebook.com", "fb.com", "www.fb.com",
    ]
    /// First path segments that are Facebook sections, not the page's own name.
    private static let facebookSections: Set<String> = ["pages", "people", "p", "profile.php", "share", "groups", "public"]

    /// The page name or numeric ID that m.me needs; nil when the address is not a Facebook page link.
    public static func messengerHandle(_ facebookURL: String?) -> String? {
        guard let raw = facebookURL?.nonBlank else { return nil }
        let hasScheme = raw.range(of: "^https?://", options: [.regularExpression, .caseInsensitive]) != nil
        guard let url = URLComponents(string: hasScheme ? raw : "https://\(raw)"),
              let host = url.host?.lowercased(), facebookHosts.contains(host) else { return nil }
        let id = url.percentEncodedQuery?.split(separator: "&").first { $0.hasPrefix("id=") }?.dropFirst(3)
        if let id, id.count >= 5, id.allSatisfy({ ("0"..."9").contains($0) }) { return String(id) }
        let segments = url.path.split(separator: "/").map(String.init)
        guard let first = segments.first else { return nil }
        if facebookSections.contains(first.lowercased()) {
            // A numeric ID at the end of the path, on its own or after a dash.
            for segment in segments.reversed() {
                if let match = segment.range(of: "(^|-)[0-9]{8,}$", options: .regularExpression) {
                    return segment[match].filter { $0 != "-" }
                }
            }
            return nil
        }
        return first.range(of: "^[A-Za-z0-9._-]+$", options: .regularExpression) != nil ? first : nil
    }

    public static func messengerURL(_ facebookURL: String?) -> String? {
        messengerHandle(facebookURL).map { "https://m.me/\(encode($0))" }
    }
}

/// The same links the website's share buttons use.
public enum ShareLinks {
    public enum Network: CaseIterable, Sendable { case whatsapp, telegram, facebook, x }

    /// Opens the network's own share screen with the page already filled in.
    public static func href(_ network: Network, url: String, title: String) -> String {
        let u = ChatLinks.encode(url)
        let text = ChatLinks.encode(title)
        switch network {
        case .whatsapp: return "https://wa.me/?text=\(ChatLinks.encode(plainText(url: url, title: title)))"
        case .telegram: return "https://t.me/share/url?url=\(u)&text=\(text)"
        case .facebook: return "https://www.facebook.com/sharer/sharer.php?u=\(u)"
        case .x: return "https://twitter.com/intent/tweet?text=\(text)&url=\(u)"
        }
    }

    /// A plain "share via..." message: the title, then the link.
    public static func plainText(url: String, title: String) -> String {
        title.isBlank ? url : "\(title)\n\(url)"
    }
}

/// Pages the app links to on the website, in the app's language.
public enum Site {
    public static let base = "https://safsafah.com"
    public static let privacy = "privacy-policy"
    public static let shipping = "shipping-policy"
    public static let refund = "refund-policy"
    public static let sourcing = "how-we-choose-suppliers"
    public static let blog = "blog"
    public static let about = "about"
    public static let contact = "contact"
    public static let collaboratorDashboard = "collaborator"

    public static func url(_ page: String) -> String { "\(base)/\(AppLanguage.current().rawValue)/\(page)" }
    public static func productURL(_ slug: String) -> String { url("product/\(slug)") }
    public static func routineURL(_ slug: String) -> String { url("routine/\(slug)") }
}
