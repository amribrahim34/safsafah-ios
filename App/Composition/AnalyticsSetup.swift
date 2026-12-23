import Foundation
import SafsafahCore

/// Picks where events go. Without keys in the build, nowhere.
enum AnalyticsSetup {
    static func make() -> Analytics {
        #if DEBUG
        if UITestMode.isOn { return Analytics() }
        #endif
        let posthog = PostHogSink(key: info("PostHogKey"), host: info("PostHogHost"))
        return Analytics([posthog].compactMap { $0 })
    }

    private static func info(_ key: String) -> String? {
        Bundle.main.object(forInfoDictionaryKey: key) as? String
    }
}
