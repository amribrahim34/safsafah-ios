public enum AppLanguage: String, Sendable {
    case ar, en

    /// The App plugs in the shopper's saved choice. Arabic by default.
    public static var current: () -> AppLanguage = { .ar }
}

public func L(_ ar: String, _ en: String) -> String {
    AppLanguage.current() == .ar ? ar : en
}
